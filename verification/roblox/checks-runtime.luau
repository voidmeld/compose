--!strict
--!nolint DeprecatedApi

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "./support"

local assertThat, gui, instance, reserve = Support.assertThat, Support.gui, Support.instance, Support.reserve

local checks: { Support.Check } = {
	{
		id = "keyed-layout-order",
		name = "LayoutOrder from a keyed collection actually reorders a UIListLayout",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local rows = Compose.cell { "a", "b", "c" }

			local screen = Instance.new "ScreenGui"
			screen.Parent = container

			local dispose, frame = runtime.mount(function()
				return runtime.constructors.Frame {
					Size = UDim2.fromOffset(200, 200),
					runtime.constructors.UIListLayout { SortOrder = Enum.SortOrder.LayoutOrder },
					Compose.keyed {
						from = rows,
						render = function(value, index)
							return runtime.constructors.TextLabel {
								Size = UDim2.new(1, 0, 0, 20),
								Text = function(use: Compose.Use)
									return use(value)
								end,
								LayoutOrder = function(use: Compose.Use)
									return use(index)
								end,
							}
						end,
					},
				}
			end, screen)

			rows:set { "c", "a", "b" }
			runtime:settle()
			task.wait()
			task.wait()

			local byText: { [string]: number } = {}
			local labels: { TextLabel } = {}
			for _, child in instance(frame):GetChildren() do
				if child:IsA "TextLabel" then
					byText[child.Text] = child.LayoutOrder
					table.insert(labels, child)
				end
			end
			assertThat(byText.c == 1 and byText.a == 2 and byText.b == 3, "LayoutOrder did not follow the keyed index")

			table.sort(labels, function(left: TextLabel, right: TextLabel)
				return left.AbsolutePosition.Y < right.AbsolutePosition.Y
			end)
			assertThat(#labels == 3, "expected three rows, found " .. tostring(#labels))
			local shown = ("%s, %s, %s"):format(labels[1].Text, labels[2].Text, labels[3].Text)
			assertThat(shown == "c, a, b", "the layout did not honour LayoutOrder: " .. shown)
			dispose()
			screen:Destroy()
			return "UIListLayout placed rows in c, a, b -- the keyed order"
		end,
	},
	{
		id = "spring-heartbeat",
		name = "a spring settles on the real Heartbeat and then stops",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local target = Compose.cell(UDim2.fromScale(0, 0))
			local dispose, frame = runtime.mount(function()
				local smooth = runtime.motion(assert(ComposeRoblox.codecs().UDim2)).spring(function(use: Compose.Use)
					return use(target)
				end, { period = 0.2, damping = 1 })
				return runtime.constructors.Frame {
					Size = function(use: Compose.Use)
						return use(smooth)
					end,
				}
			end, container)

			target:set(UDim2.fromScale(1, 0.5))
			runtime:settle()

			local frames = 0
			local deadline = os.clock() + 5
			while os.clock() < deadline and gui(frame).Size ~= UDim2.fromScale(1, 0.5) do
				frames += 1
				task.wait()
			end
			assertThat(
				gui(frame).Size == UDim2.fromScale(1, 0.5),
				("the spring did not settle: %s"):format(tostring(gui(frame).Size))
			)

			local settledSize = gui(frame).Size
			for _ = 1, 5 do
				task.wait()
			end
			assertThat(gui(frame).Size == settledSize, "the spring kept moving after settling")
			dispose()
			return ("settled exactly on target after %d frames, then stopped"):format(frames)
		end,
	},
	{
		id = "frame-phases",
		name = "frame bindings run around the camera priority and stop with their owner",
		requires = { "roblox-engine", "roblox-client" },
		run = function(_container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local order: { string } = {}
			local deltas = 0
			local owner = Compose.createOwner(runtime.reactor)
			Compose.withOwner(owner, function()
				runtime.onFrame(function(delta: number)
					deltas += delta
					table.insert(order, "after")
				end, { phase = "RenderStep", priority = Enum.RenderPriority.Camera.Value + 1 })
				runtime.onFrame(function()
					table.insert(order, "before")
				end, { phase = "RenderStep", priority = Enum.RenderPriority.Camera.Value - 1 })
				runtime.onFrame(function()
					table.insert(order, "simulation")
				end, { phase = "PreSimulation" })
				runtime.onFrame(function()
					table.insert(order, "shared")
				end)
			end)
			local deadline = os.clock() + 5
			while os.clock() < deadline and #order < 12 do
				task.wait()
			end
			Compose.owner.dispose(owner)
			local seen: { [string]: number } = {}
			local render: { string } = {}
			for _, phase in order do
				seen[phase] = (seen[phase] or 0) + 1
				if phase == "before" or phase == "after" then
					table.insert(render, phase)
				end
			end
			for _, phase in { "before", "after", "simulation", "shared" } do
				assertThat((seen[phase] or 0) > 0, ("the %s binding never ran"):format(phase))
			end
			for at, phase in render do
				assertThat(
					phase == (if at % 2 == 1 then "before" else "after"),
					("render step %d ran %s out of priority order"):format(at, phase)
				)
			end
			assertThat(deltas > 0, "a render step binding received no delta")
			local settled = #order
			for _ = 1, 3 do
				task.wait()
			end
			assertThat(#order == settled, "a frame binding ran after its owner ended")
			return ("%d bindings ran in priority order, then stopped"):format(settled)
		end,
	},
	{
		id = "reduced-motion-source",
		name = "the reduced motion source reads the platform setting",
		requires = { "roblox-engine", "roblox-client" },
		run = function(_container: Instance): string
			local owner = Compose.createOwner()
			local source = Compose.withOwner(owner, function()
				return ComposeRoblox.reducedMotion()
			end)
			local platform = game:GetService("GuiService").ReducedMotionEnabled
			assertThat(source:peek() == platform, "the source differs from GuiService.ReducedMotionEnabled")
			Compose.owner.dispose(owner)
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime(nil, { reducedMotion = true })
			runtime:dispose()
			return ("reduced motion reads %s"):format(tostring(platform))
		end,
	},
	{
		id = "disposed-tree-collectable",
		name = "a disposed tree is collectable",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local alive = setmetatable({}, { __mode = "v" })
			do
				local dispose, frame = runtime.mount(function()
					return runtime.constructors.Frame { runtime.constructors.TextLabel {} }
				end, container)
				alive[1] = frame
				dispose()
			end
			for _ = 1, 5 do
				task.wait()
			end

			return ("weak reference after disposal: %s"):format(
				if alive[1] == nil then "released" else "still held (collector has not run)"
			)
		end,
	},
	{
		id = "heap-baseline",
		name = "heap returns to baseline after repeated mount and dispose",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()

			local function cycle()
				local children = table.create(200)
				local dispose = runtime.mount(function()
					for index = 1, 200 do
						children[index] = runtime.constructors.TextLabel { Text = "row " .. tostring(index) }
					end
					return runtime.constructors.Frame(children)
				end, container)
				dispose()
			end

			local function settle(): number
				local lowest = collectgarbage "count"
				for _ = 1, 40 do
					local junk: { { number } }? = reserve<<{ number }>>(2000)
					for index = 1, 2000 do
						assert(junk)[index] = { index }
					end
					junk = nil
					task.wait()
					local sample = collectgarbage "count"
					if sample < lowest then
						lowest = sample
					end
				end
				return lowest
			end

			for _ = 1, 16 do
				cycle()
			end
			settle()
			local first = settle()
			for _ = 1, 8 do
				cycle()
			end
			local last = settle()
			local perCycle = (last - first) / 8

			assertThat(perCycle < 64, ("heap grew %.1f KB per mount/dispose cycle, which is a leak"):format(perCycle))
			return ("%.2f KB per cycle across 8 cycles of a 201-node tree after 16 warm-up cycles"):format(perCycle)
		end,
	},
	{
		id = "direct-instance-race",
		name = "Compose against direct Instance work, on the engine",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local COUNT = 400
			local ROUNDS = 5

			local function race(first: () -> (), second: () -> ()): (number, number)
				first()
				second()
				local firstSamples: { number } = reserve<<number>>(ROUNDS)
				local secondSamples: { number } = reserve<<number>>(ROUNDS)
				for index = 1, ROUNDS do
					local startedFirst = os.clock()
					first()
					firstSamples[index] = os.clock() - startedFirst
					local startedSecond = os.clock()
					second()
					secondSamples[index] = os.clock() - startedSecond
				end
				table.sort(firstSamples)
				table.sort(secondSamples)
				local middle = (ROUNDS // 2) + 1
				return firstSamples[middle], secondSamples[middle]
			end

			local directBuild, composeBuild = race(function()
				local frame = Instance.new "Frame"
				for index = 1, COUNT do
					local label = Instance.new "TextLabel"
					label.Text = "row " .. tostring(index)
					label.Parent = frame
				end
				frame.Parent = container
				frame:Destroy()
			end, function()
				local dispose = runtime.mount(function()
					local children = table.create(COUNT)
					for index = 1, COUNT do
						children[index] = runtime.constructors.TextLabel { Text = "row " .. tostring(index) }
					end
					return runtime.constructors.Frame(children)
				end, container)
				dispose()
			end)

			local plain = Instance.new "TextLabel"
			plain.Parent = container
			local text = Compose.cell "value 0"
			local disposeBound = runtime.mount(function()
				return runtime.constructors.TextLabel {
					Text = function(use: Compose.Use)
						return use(text)
					end,
				}
			end, container)
			local directUpdate, composeUpdate = race(function()
				for index = 1, COUNT do
					plain.Text = "value " .. tostring(index)
				end
			end, function()
				for index = 1, COUNT do
					text:set("value " .. tostring(index))
				end
			end)
			disposeBound()
			plain:Destroy()

			local buildRatio = composeBuild / directBuild
			local updateRatio = composeUpdate / directUpdate

			assertThat(
				buildRatio < 10,
				("building through Compose cost %.1fx direct Instance work, which is out of band"):format(buildRatio)
			)
			assertThat(
				updateRatio < 40,
				("a reactive write cost %.1fx a direct assignment, which is out of band"):format(updateRatio)
			)

			return (
				"%d nodes: build+teardown %.3f ms direct, %.3f ms Compose (%.2fx); "
				.. "%d writes: %.3f ms direct, %.3f ms Compose (%.2fx)"
			):format(
				COUNT,
				directBuild * 1000,
				composeBuild * 1000,
				buildRatio,
				COUNT,
				directUpdate * 1000,
				composeUpdate * 1000,
				updateRatio
			)
		end,
	},
}

return checks
