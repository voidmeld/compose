--!strict
--!nolint DeprecatedApi

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "./support"

local assertThat, instance = Support.assertThat, Support.instance

local function font(value: unknown): Font
	assert(typeof(value) == "Font", "expected a native Font")
	return value
end

local function vector2(value: unknown): Vector2
	assert(typeof(value) == "Vector2", "expected a native Vector2")
	return value
end

local checks: { Support.Check } = {
	{
		id = "styled-property-observation",
		name = "observes native style changes, raw overrides and resets through shared channels",
		requires = { "roblox-engine", "roblox-client" },
		run = function(_container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			return Compose.withRootOwner(function(): string
				Compose.cleanup(function()
					runtime:dispose()
				end)
				local screen = Instance.new "ScreenGui"
				runtime.adopt(screen)
				screen.Enabled = false
				local sheet = Instance.new "StyleSheet"
				sheet.Parent = screen
				local rule = Instance.new "StyleRule"
				rule.Selector = "TextLabel"
				rule:SetProperties { TextSize = 23, FontFace = Font.fromEnum(Enum.Font.SourceSans) }
				rule.Parent = sheet
				local link = Instance.new "StyleLink"
				link.StyleSheet = sheet
				link.Parent = screen
				local label = Instance.new "TextLabel"
				label.Parent = screen
				screen.Parent = assert(game:GetService("Players").LocalPlayer):WaitForChild "PlayerGui"
				local render = game:GetService("RunService").PreRender
				local function settled(expected: number)
					local deadline = os.clock() + 2
					repeat
						render:Wait()
					until label:GetStyled "TextSize" == expected or os.clock() >= deadline
					assertThat(
						label:GetStyled "TextSize" == expected,
						"native stylesheet did not settle: " .. rule.SelectorError
					)
				end
				settled(23)
				local raw = runtime.observe(label, "TextSize")
				local size = runtime.observe(label, "TextSize", { styled = true })
				local fontValue = runtime.observe(label, "FontFace", { styled = true })
				assertThat(raw ~= size, "raw and styled observations shared a cache entry")
				assertThat(
					size == runtime.observe(label, "TextSize", { styled = true }),
					"styled acquisition was not shared"
				)
				assertThat(size:peek() == 23, "the initial stylesheet value was not observed")
				rule:SetProperties { TextSize = 31, FontFace = Font.fromEnum(Enum.Font.Gotham) }
				settled(31)
				assertThat(size:peek() == 31, "a stylesheet write did not update TextSize")
				assertThat(
					font(fontValue:peek()).Family == font(label:GetStyled "FontFace").Family,
					"FontFace did not update"
				)
				assertThat(raw:peek() == label.TextSize, "style changes corrupted the raw observation")
				label.TextSize = 41
				settled(41)
				assertThat(size:peek() == 41 and raw:peek() == 41, "a raw override did not update both observations")
				rule:SetProperties { TextSize = 35, FontFace = Font.fromEnum(Enum.Font.SourceSans) }
				render:Wait()
				assertThat(size:peek() == 41, "a masked stylesheet write replaced the raw override")
				label:ResetPropertyToDefault "TextSize"
				settled(35)
				assertThat(size:peek() == 35, "reset did not reveal the current stylesheet value")
				assertThat(raw:peek() == label.TextSize, "reset left the raw observation stale")
				return "styled TextSize and FontFace followed native style changes; raw overrides masked style until reset; cache identities remained distinct"
			end, runtime.reactor)
		end,
	},
	{
		id = "styled-valuebase-observation",
		name = "observes ValueBase Value and Name writes and resets without depending on Changed",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			return Compose.withRootOwner(function(): string
				Compose.cleanup(function()
					runtime:dispose()
				end)
				local nodes: { StringValue | NumberValue } = { Instance.new "StringValue", Instance.new "NumberValue" }
				for _, node in nodes do
					local class = node.ClassName
					runtime.adopt(node)
					node.Parent = container
					local originalName = node.Name
					local originalValue = node:GetStyled "Value"
					local name = runtime.observe(node, "Name", { styled = true })
					local value = runtime.observe(node, "Value", { styled = true })
					node.Name = "ChangedName"
					if node:IsA "StringValue" then
						node.Value = "changed value"
					elseif node:IsA "NumberValue" then
						node.Value = 42
					end
					game:GetService("RunService").Heartbeat:Wait()
					assertThat(name:peek() == "ChangedName", class .. " Name write was missed")
					assertThat(
						value:peek() == (if class == "StringValue" then "changed value" else 42),
						class .. " Value write was missed"
					)
					node:ResetPropertyToDefault "Name"
					node:ResetPropertyToDefault "Value"
					game:GetService("RunService").Heartbeat:Wait()
					assertThat(name:peek() == originalName, class .. " Name reset was missed")
					assertThat(value:peek() == originalValue, class .. " Value reset was missed")
				end
				return "StringValue and NumberValue Name and Value writes and resets matched GetStyled"
			end, runtime.reactor)
		end,
	},
	{
		id = "property-readables-before-render",
		name = "shares property readables and samples settled layout before showing it",
		requires = { "roblox-engine", "roblox-client" },
		run = function(_container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local player = assert(game:GetService("Players").LocalPlayer)
			local render = game:GetService("RunService").PreRender
			return Compose.withRootOwner(function(): string
				local screen = Instance.new "ScreenGui"
				runtime.adopt(screen)
				screen.Enabled = false
				screen.Parent = player:WaitForChild "PlayerGui"
				local _, node = runtime.mount(function()
					return runtime.constructors.TextLabel {
						Size = UDim2.fromOffset(300, 80),
						Position = UDim2.fromOffset(24, 32),
						Text = "Measured before presentation",
						TextSize = 20,
					}
				end, screen)
				local bounds = runtime.observe(node, "TextBounds")
				assertThat(bounds == runtime.observe(node, "TextBounds"), "TextBounds acquisition was not shared")
				local position = runtime.observe(node, "AbsolutePosition")
				local size = runtime.observe(node, "AbsoluteSize")
				local read = assert(runtime.host.observation).readProperty
				local settled = runtime.settled {
					sample = function(): string
						return tostring(read(node, "TextBounds"))
							.. tostring(read(node, "AbsoluteSize"))
							.. tostring(read(node, "AbsolutePosition"))
					end,
					ready = function(): boolean
						return vector2(read(node, "TextBounds")).X > 0
					end,
				}
				for _ = 1, 120 do
					if settled:peek() then
						break
					end
					render:Wait()
				end
				assertThat(settled:peek(), "hidden text layout did not settle within 120 render frames")
				assertThat(bounds:peek() == read(node, "TextBounds"), "TextBounds readable lagged the settled property")
				assertThat(
					size:peek() == read(node, "AbsoluteSize"),
					"AbsoluteSize readable lagged the settled property"
				)
				screen.Enabled = true
				render:Wait()
				assertThat(
					position:peek() == read(node, "AbsolutePosition"),
					"AbsolutePosition readable lagged the first visible frame"
				)
				return "hidden layout settled; shared TextBounds, AbsoluteSize and AbsolutePosition matched engine reads before presentation"
			end, runtime.reactor)
		end,
	},
	{
		id = "instance-lifecycle",
		name = "creates and destroys a real Instance",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local dispose, frame = runtime.mount(function()
				return runtime.constructors.Frame { Name = "Probe" }
			end, container)

			assertThat(typeof(frame) == "Instance", "expected an Instance, got " .. typeof(frame))
			assertThat(instance(frame).Parent == container, "the frame was not parented to the container")
			dispose()
			assertThat(instance(frame).Parent == nil, "the frame survived disposal")
			assertThat(container.Parent ~= nil, "Compose destroyed the mount target")
			return "Instance created, parented, and destroyed; mount target untouched"
		end,
	},
	{
		id = "typed-property-refusal",
		name = "the engine rejects a badly typed property, and Compose unwinds",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local before = #container:GetChildren()
			local ok, err = pcall(function()
				runtime.mount(function()
					return runtime.constructors.Frame { BackgroundColor3 = "not a colour" }
				end, container)
			end)
			assertThat(not ok, "the engine accepted a string for a Color3 property")
			assertThat(
				#container:GetChildren() == before,
				("a failed render left %d child(ren) behind"):format(#container:GetChildren() - before)
			)
			return ("engine rejected the write and Compose unwound: %s"):format(
				string.sub(tostring(err):gsub("\n.*", ""), 1, 80)
			)
		end,
	},
	{
		id = "clear-property-default",
		name = "clearProperty restores the real class default on a borrowed Instance",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local borrowed = Instance.new "Frame"
			borrowed.Parent = container
			local originalOrder = borrowed.LayoutOrder
			local originalVisible = borrowed.Visible

			local dispose = runtime.mount(function()
				runtime.decorate(borrowed, { LayoutOrder = 99, Visible = false })
				return runtime.constructors.Frame {}
			end, container)

			assertThat(borrowed.LayoutOrder == 99, "the decoration did not apply")
			dispose()
			assertThat(
				borrowed.LayoutOrder == originalOrder,
				("LayoutOrder left at %d, expected %d"):format(borrowed.LayoutOrder, originalOrder)
			)
			assertThat(borrowed.Visible == originalVisible, "Visible was not restored")
			assertThat(borrowed.Parent == container, "Compose destroyed a borrowed Instance")
			borrowed:Destroy()
			return ("restored LayoutOrder to %d and Visible to %s"):format(originalOrder, tostring(originalVisible))
		end,
	},
	{
		id = "attributes-key",
		name = "the Attributes key writes, clears and refuses on a real Instance",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local initial: number? = 1
			local tier = Compose.cell(initial)

			local dispose, frame = runtime.mount(function()
				return runtime.constructors.Frame {
					Attributes = { Tier = tier, Faction = "north" },
				}
			end, container)

			assertThat(instance(frame):GetAttribute "Tier" == 1, "the attribute was not written")
			assertThat(instance(frame):GetAttribute "Faction" == "north", "the static attribute was not written")

			tier:set(7)
			runtime:settle()
			assertThat(instance(frame):GetAttribute "Tier" == 7, "the attribute did not follow its cell")

			tier:set(nil)
			runtime:settle()
			assertThat(instance(frame):GetAttribute "Tier" == nil, "nil did not clear the attribute")
			dispose()

			local before = #container:GetChildren()
			local ok, err = pcall(function()
				runtime.mount(function()
					return runtime.constructors.Frame { Attributes = { Tier = { deep = true } } }
				end, container)
			end)
			assertThat(not ok, "the engine stored a table in an attribute")
			assertThat(
				string.find(tostring(err), "props/attribute-value", 1, true) ~= nil,
				("the refusal was not reported as props/attribute-value: %s"):format(tostring(err))
			)
			assertThat(
				#container:GetChildren() == before,
				("a refused attribute left %d child(ren) behind"):format(#container:GetChildren() - before)
			)
			return "attribute written, followed a cell, cleared by nil, and a rejected value reported by name"
		end,
	},
	{
		id = "event-connection",
		name = "an event key connects to a real RBXScriptSignal and releases on disposal",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local fired = 0
			local dispose, button = runtime.mount(function()
				return runtime.constructors.TextButton {
					Text = "probe",
					Activated = function()
						fired += 1
					end,
				}
			end, container)

			local nativeButton = instance(button)
			assert(nativeButton:IsA "TextButton")
			assertThat(
				typeof(nativeButton.Activated) == "RBXScriptSignal",
				"Activated was written as a property instead of being connected"
			)
			dispose()
			assertThat(fired == 0, "the handler ran without user input")
			return "Activated resolved to an RBXScriptSignal and was not overwritten"
		end,
	},
	{
		id = "property-changed-signal",
		name = "GetPropertyChangedSignal fires for an engine-driven change",
		run = function(container: Instance): string
			local host = ComposeRoblox.createHost()
			local observation = assert(host.observation)
			local frame = Instance.new "Frame"
			frame.Parent = container

			local seen = 0
			local unsubscribe = observation.observeProperty(frame, "Visible", function()
				seen += 1
			end)
			frame.Visible = false
			task.wait()
			assertThat(seen >= 1, "the property observer did not fire")

			local afterFirst = seen
			unsubscribe()
			unsubscribe()
			frame.Visible = true
			task.wait()
			assertThat(seen == afterFirst, "the observer fired after being unsubscribed")
			frame:Destroy()
			return ("fired %d time(s), then stopped after unsubscribe"):format(afterFirst)
		end,
	},
}

return checks
