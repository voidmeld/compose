--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Emulator = require "../../test-scene/roblox"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function numberValue(value: unknown, ...: unknown): number
	assert(type(value) == "number")
	return value
end

local function signalWithConnect(connect: (unknown, () -> ()) -> Emulator.Connection): Emulator.Signal<()>
	return {
		Connect = connect,
		Wait = function() end,
		Once = connect,
		Fire = function() end,
		DisconnectAll = function() end,
	}
end

describe("nodes parented across owners", function()
	it("ends the containing owner before a child's destruction can rerun its original watches", function()
		Compose.__resetForTests()
		local emulator = Support.emulator { handlerErrors = "raise" }
		local env = emulator.environment
		local before = env.liveObjects()
		local runtime = Compose.createRuntime(emulator.adapter)
		local Frame = runtime.create "Frame"
		local original = Compose.createOwner(runtime.reactor)
		local shown = Compose.cell(true)
		local foreign = Compose.withOwner(original, function()
			return Frame {
				Compose.show(shown, function()
					return Frame {
						[Compose.event "Destroying"] = function()
							shown:set(false)
						end,
					}
				end),
			}
		end)
		local dispose = runtime.mount(function()
			return Frame { foreign }
		end, emulator.root)
		dispose()
		expect(env.isAlive(Support.instance(foreign))):toBe(true)
		expect(env.parentOf(Support.instance(foreign))):toBe(nil)
		Compose.owner.dispose(original)
		expect(env.isAlive(Support.instance(foreign))):toBe(false)
		expect(env.liveObjects()):toBe(before)
	end)

	it("preserves a newer native parent when an older attachment ends", function()
		Compose.__resetForTests()
		local emulator = Support.emulator { handlerErrors = "raise" }
		local runtime = Compose.createRuntime(emulator.adapter)
		local Frame = runtime.create "Frame"
		local original = Compose.createOwner(runtime.reactor)
		local child = Compose.withOwner(original, function()
			return Frame {}
		end)
		local disposeFirst = runtime.mount(function()
			return Frame { child }
		end, emulator.root)
		local disposeSecond, second = runtime.mount(function()
			return Frame { child }
		end, emulator.root)
		disposeFirst()
		expect(emulator.environment.parentOf(Support.instance(child))):toBe(second)
		Compose.owner.dispose(original)
		disposeSecond()
		expect(emulator.environment.liveObjects()):toBe(0)
	end)
end)

local function world(raiseHandlers: boolean?)
	Compose.__resetForTests()
	ComposeRoblox.__resetForTests()
	local emulator = Support.emulator(if raiseHandlers then { handlerErrors = "raise" } else nil)
	local env = emulator.environment
	local runtime = ComposeRoblox.createRuntime(emulator.engine)
	local root = emulator.engine.new "Folder"
	return {
		emulator = emulator,
		env = env,
		runtime = runtime,
		create = runtime.create,
		root = root,
		mount = function(fn: () -> Compose.Node): (() -> (), Compose.Node)
			return runtime.mount(fn, root)
		end,
		prop = function(node: unknown, key: string): unknown
			return env.propertyOf(Support.instance(node), key)
		end,
		attr = function(node: unknown, key: string): unknown
			return env.attributeOf(Support.instance(node), key)
		end,
		fire = function(node: unknown, event: string)
			env.fire(Support.instance(node), event)
		end,
		children = function(node: unknown)
			return env.childrenOf(Support.instance(node))
		end,
		step = function(frames: number)
			for _ = 1, frames do
				env.step(1 / 60)
			end
		end,
	}
end

local function styledWorld(isValueBase: boolean?, initial: { [string]: unknown }?)
	local w = world(true)
	local raw: Emulator.Signal<unknown> = w.env.newSignal()
	local styled: Emulator.Signal<()> = w.env.newSignal()
	local values: { [string]: unknown } = initial or { BackgroundTransparency = 0.4, LayoutOrder = 7 }
	local overrides: { [string]: unknown } = {}
	local signals: { [string]: Emulator.Signal<()> } = {}
	local node = {
		Changed = raw,
		StyledPropertiesChanged = styled,
		IsA = function(_self: unknown, class: string): boolean
			return if isValueBase then class == "ValueBase" else false
		end,
		GetStyled = function(_self: unknown, property: string): unknown
			local override = overrides[property]
			return if override ~= nil then override else values[property]
		end,
		GetPropertyChangedSignal = function(_self: unknown, property: string): Emulator.Signal<()>
			if signals[property] == nil then
				signals[property] = w.env.newSignal()
			end
			return signals[property]
		end,
	}
	return w, ComposeRoblox.createHost(w.emulator.engine), raw, styled, values, overrides, node, signals
end

describe("roblox adapter", function()
	describe("styled observation", function()
		it("observes ValueBase Value and Name through property signals instead of Changed payloads", function()
			for _, kind in { "StringValue", "NumberValue" } do
				local initial: unknown = if kind == "StringValue" then "" else 0
				local nextValue: unknown = if kind == "StringValue" then "next" else 12
				local w, _, changed, _, values, _, node, signals =
					styledWorld(true, { Value = initial, Name = "Value" })
				local observed, owner = Support.owned(function()
					return {
						w.runtime.observe(node, "Value", { styled = true }),
						w.runtime.observe(node, "Name", { styled = true }),
					}
				end)
				values.Value = nextValue
				changed:Fire(nextValue)
				signals.Value:Fire()
				expect(observed[1]:peek()):toBe(nextValue)
				values.Name = "renamed"
				signals.Name:Fire()
				expect(observed[2]:peek()):toBe "renamed"
				values.Value, values.Name = initial, "Value"
				changed:Fire(initial)
				signals.Value:Fire()
				signals.Name:Fire()
				expect(observed[1]:peek()):toBe(initial)
				expect(observed[2]:peek()):toBe "Value"
				Compose.owner.dispose(owner)
				expect(w.env.liveConnections()):toBe(0)
			end
		end)

		it("shares the style channel and observes only the requested raw properties", function()
			local w, host, raw, styled, values, overrides, node = styledWorld()
			local runtime = Compose.createRuntime(host)
			local before = w.env.liveConnections()
			local first = Compose.createOwner(runtime.reactor)
			local second = Compose.createOwner(runtime.reactor)
			local alpha = Compose.withOwner(first, function()
				return runtime.observe(node, "BackgroundTransparency", { styled = true })
			end)
			local order = Compose.withOwner(second, function()
				expect(runtime.observe(node, "BackgroundTransparency", { styled = true })):toBe(alpha)
				return runtime.observe(node, "LayoutOrder", { styled = true })
			end)
			expect(w.env.liveConnections() - before):toBe(3)
			overrides.LayoutOrder = 11
			raw:Fire "LayoutOrder"
			expect(order:peek()):toBe(7)
			overrides.LayoutOrder = nil
			expect(alpha:peek()):toBe(0.4)
			expect(order:peek()):toBe(7)
			local notifications = 0
			Compose.withOwner(first, function()
				Compose.watch(function(use)
					use(alpha)
					notifications += 1
				end)
			end)
			overrides.BackgroundTransparency = 0.8
			node:GetPropertyChangedSignal("BackgroundTransparency"):Fire()
			expect(alpha:peek()):toBe(0.8)
			local masked = notifications
			values.BackgroundTransparency, values.LayoutOrder = 0.2, 9
			styled:Fire()
			expect(alpha:peek()):toBe(0.8)
			expect(notifications):toBe(masked)
			expect(order:peek()):toBe(9)
			overrides.BackgroundTransparency = nil
			node:GetPropertyChangedSignal("BackgroundTransparency"):Fire()
			expect(alpha:peek()):toBe(0.2)
			Compose.owner.dispose(first)
			expect(w.env.liveConnections() - before):toBe(3)
			Compose.owner.dispose(second)
			Compose.owner.dispose(second)
			expect(w.env.liveConnections()):toBe(before)
		end)

		it("delivers remaining subscribers after errors and handles reentrant removal and acquisition", function()
			local w, host, _, styled, _, _, node = styledWorld()
			local observe = assert(assert(host.observation).observeStyledProperty)
			local seen = 0
			local stopBroken = observe(node, "BackgroundTransparency", function()
				error "observer refused"
			end)
			local stopGood = observe(node, "LayoutOrder", function()
				seen += 1
			end)
			expect(function()
				styled:Fire()
			end):toThrow "observer refused"
			expect(seen):toBe(1)
			stopBroken()
			stopGood()
			local later = 0
			local stopLater: (() -> ())? = nil
			local stopSelf: (() -> ())? = nil
			stopSelf = observe(node, "LayoutOrder", function()
				assert(stopSelf)()
				stopLater = observe(node, "LayoutOrder", function()
					later += 1
				end)
			end)
			styled:Fire()
			expect(later):toBe(0)
			styled:Fire()
			expect(later):toBe(1)
			assert(stopLater)()
			expect(w.env.liveConnections()):toBe(0)
		end)

		it("unwinds failed style or property channel acquisition", function()
			local w, host, _, styled, _, _, node = styledWorld()
			local runtime = Compose.createRuntime(host)
			local function expectUnwind(err: string)
				Compose.withRootOwner(function(owner)
					expect(function()
						runtime.observe(node, "BackgroundTransparency", { styled = true })
					end):toThrow(err)
					expect(Compose.owner.size(owner)):toBe(0)
				end)
				expect(w.env.liveConnections()):toBe(0)
			end
			node.StyledPropertiesChanged = signalWithConnect(function(): Emulator.Connection
				error "style channel refused"
			end)
			expectUnwind "style channel refused"
			node.StyledPropertiesChanged = styled
			node.GetPropertyChangedSignal = function(): Emulator.Signal<()>
				return signalWithConnect(function(): Emulator.Connection
					error "property channel refused"
				end)
			end
			expectUnwind "property channel refused"
		end)

		it("skips subscribers removed during fanout and disconnects both channels after a cleanup error", function()
			local w, host, _, styled, _, _, node = styledWorld()
			local observe = assert(assert(host.observation).observeStyledProperty)
			local calls = 0
			local first: (() -> ())? = nil
			local second: (() -> ())? = nil
			first = observe(node, "LayoutOrder", function()
				calls += 1
				assert(second)()
			end)
			second = observe(node, "LayoutOrder", function()
				calls += 1
				assert(first)()
			end)
			styled:Fire()
			expect(calls):toBe(1)
			assert(first)()
			assert(second)()
			local signal = node:GetPropertyChangedSignal "LayoutOrder"
			node.GetPropertyChangedSignal = function()
				return signalWithConnect(function(_self: unknown, listener: () -> ())
					local connection = signal:Connect(listener)
					return {
						Connected = connection.Connected,
						Disconnect = function(): ()
							connection:Disconnect()
							error "raw disconnect refused"
						end,
					}
				end)
			end
			local stop = observe(node, "LayoutOrder", function() end)
			expect(stop):toThrow "raw disconnect refused"
			expect(w.env.liveConnections()):toBe(0)
			stop()
		end)
	end)

	describe("the host contract", function()
		it("satisfies the protocol Compose validates", function()
			local host = ComposeRoblox.createHost(Support.emulator().engine)
			expect(host.name):toBe "roblox"
			expect(host.events):toBeOk()
			expect(host.observation):toBeOk()
			expect(host.frames):toBeOk()
			expect(Compose.createRuntime(host)):toBeOk()
		end)

		it("creates, parents, and destroys engine objects", function()
			local w = world()
			local before = w.env.liveObjects()
			local dispose, frame = w.mount(function()
				return w.create "Frame" { Name = "Panel" }
			end)
			expect(w.prop(frame, "Name")):toBe "Panel"
			expect(w.children(w.root)):toEqual { frame }
			dispose()
			expect(w.children(w.root)):toEqual {}
			expect(w.env.liveObjects()):toBe(before)
		end)

		it("detaches live children and accepts already detached or externally destroyed children", function()
			local emulator = Support.emulator()
			local host = ComposeRoblox.createHost(emulator.engine)
			local parent = Support.instance(emulator.engine.new "Folder")
			local child = Support.instance(emulator.engine.new "Frame")
			host.render.insertChild(parent, child)
			host.render.removeChild(parent, child)
			expect(child.Parent):toBe(nil)
			expect(emulator.environment.isAlive(child)):toBe(true)
			host.render.removeChild(parent, child)
			child:Destroy()
			expect(child.Parent):toBe(nil)
			host.render.removeChild(parent, child)
			expect(emulator.environment.childrenOf(parent)):toEqual {}
			parent:Destroy()
		end)

		it("names a destroyed node that is placed again", function()
			local emulator = Support.emulator()
			local host = ComposeRoblox.createHost(emulator.engine)
			local parent = Support.instance(emulator.engine.new "Frame")
			parent.Name = "Race"
			local child = Support.instance(emulator.engine.new "Frame")
			child.Name = "Feed"
			child:Destroy()
			local ok, failure = pcall(host.render.insertChild, parent, child, nil)
			expect(ok):toBe(false)
			local message = tostring(failure)
			expect(message):toContain "host/node-destroyed"
			expect(message):toContain "Feed was placed in Race after it was destroyed"
			parent:Destroy()
		end)

		it("disposes once after an external subtree reset and releases borrowed-node subscriptions", function()
			local w = world()
			local borrowed = Support.instance(w.emulator.engine.new "TextButton")
			borrowed.Parent = Support.instance(w.root)
			local released, clicks = 0, 0
			local dispose, frame = w.mount(function()
				Compose.cleanup(function()
					released += 1
				end)
				w.runtime.connect(borrowed, "Activated", function()
					clicks += 1
				end)
				return w.create "Frame" { w.create "TextLabel" { Text = "owned" } }
			end)
			w.fire(borrowed, "Activated")
			expect(clicks):toBe(1)
			local nativeFrame = Support.instance(frame)
			nativeFrame:Destroy()
			expect(nativeFrame.Parent):toBe(nil)
			dispose()
			dispose()
			w.fire(borrowed, "Activated")
			expect(clicks):toBe(1)
			expect(released):toBe(1)
			expect(w.env.isAlive(borrowed)):toBe(true)
			expect(borrowed.Parent):toBe(w.root)
			expect(w.env.liveConnections()):toBe(0)
			borrowed:Destroy()
		end)

		it("destroys the whole subtree and leaks nothing", function()
			local w = world()
			local before = w.env.liveObjects()
			local dispose = w.mount(function()
				return w.create "Frame" {
					w.create "TextLabel" { Text = "a" },
					w.create "Frame" { w.create "TextLabel" { Text = "b" } },
				}
			end)
			expect(w.env.liveObjects()):toBe(before + 4)
			dispose()
			expect(w.env.liveObjects()):toBe(before)
			expect(w.env.liveConnections()):toBe(0)
		end)
	end)

	describe("properties and events", function()
		it("binds a property reactively", function()
			local w = world()
			local text = Compose.cell "first"
			local dispose, label = w.mount(function()
				return w.create "TextLabel" {
					Text = function(use)
						return use(text)
					end,
				}
			end)
			expect(w.prop(label, "Text")):toBe "first"
			text:set "second"
			w.runtime:settle()
			expect(w.prop(label, "Text")):toBe "second"
			dispose()
		end)

		it("discovers that a connectable member is an event", function()
			local w = world()
			local clicks = 0
			local dispose, button = w.mount(function()
				return w.create "TextButton" {
					Text = "Press",
					Activated = function()
						clicks += 1
					end,
				}
			end)
			expect(w.prop(button, "Activated")):toBeNil()
			w.fire(button, "Activated")
			expect(clicks):toBe(1)
			dispose()
			expect(w.env.liveConnections()):toBe(0)
			w.fire(button, "Activated")
			expect(clicks):toBe(1)
		end)

		it("honours an explicit event key", function()
			local w = world()
			local touched = 0
			local dispose, part = w.mount(function()
				return w.create "Part" {
					[Compose.event "Touched"] = function()
						touched += 1
					end,
				}
			end)
			w.fire(part, "Touched")
			expect(touched):toBe(1)
			dispose()
		end)

		it("raises a named diagnostic for an event that does not exist", function()
			local w = world()
			expect(function()
				w.mount(function()
					return w.create "Frame" { [Compose.event "NoSuchEvent"] = function() end }
				end)
			end):toThrow "host/not-an-event"
		end)

		it("restores a class default when clearing a borrowed object's property", function()
			local w = world()
			local borrowed = Support.instance(w.emulator.engine.new "Frame")
			expect(w.prop(borrowed, "LayoutOrder")):toBe(0)
			local dispose = w.mount(function()
				w.runtime.decorate(borrowed, { LayoutOrder = 42, Visible = false })
				return w.create "Frame" {}
			end)
			expect(w.prop(borrowed, "LayoutOrder")):toBe(42)
			expect(w.prop(borrowed, "Visible")):toBe(false)
			dispose()
			expect(w.prop(borrowed, "LayoutOrder")):toBe(0)
			expect(w.prop(borrowed, "Visible")):toBe(true)
		end)

		it("observes a property changed from outside Compose", function()
			local w = world()
			local frame = Support.instance(w.emulator.engine.new "Frame")
			local observation = assert(ComposeRoblox.createHost(w.emulator.engine).observation)
			local seen = 0
			local unsubscribe = observation.observeProperty(frame, "Visible", function()
				seen += 1
			end)
			w.env.poke(frame, "Visible", false)
			expect(seen):toBe(1)
			frame.Visible = false
			expect(seen):toBe(1)
			unsubscribe()
			unsubscribe()
			w.env.poke(frame, "Visible", true)
			expect(seen):toBe(1)
		end)
	end)

	describe("attributes", function()
		it("writes and follows an attribute", function()
			local w = world()
			local tier = Compose.cell(1)
			local dispose, frame = w.mount(function()
				return w.create "Frame" { Attributes = { Tier = tier, Faction = "north" } }
			end)
			expect(w.attr(frame, "Tier")):toBe(1)
			expect(w.attr(frame, "Faction")):toBe "north"
			expect(w.prop(frame, "Tier")):toBe(nil)
			tier:set(4)
			w.runtime:settle()
			expect(w.attr(frame, "Tier")):toBe(4)
			dispose()
		end)

		it("clears an attribute when its value becomes nil", function()
			local w = world()
			local tier = Compose.cell<<number?>>(1)
			local dispose, frame = w.mount(function()
				return w.create "Frame" { Attributes = { Tier = tier } }
			end)
			tier:set(nil)
			w.runtime:settle()
			expect(w.attr(frame, "Tier")):toBe(nil)
			dispose()
		end)

		it("reports a value the store will not hold rather than raising raw", function()
			local w = world()
			local ok, err: unknown = pcall(function()
				w.mount(function()
					return w.create "Frame" { Attributes = { Tier = { deep = true } } }
				end)
			end)
			expect(ok):toBe(false)
			local report = Compose.parseDiagnostic(tostring(err))
			expect(report ~= nil):toBe(true)
			expect(assert(report).code):toBe "props/attribute-value"
			expect(#w.children(w.root)):toBe(0)
		end)
	end)

	describe("structure", function()
		it("mounts a keyed collection and keeps identity across a reorder", function()
			local w = world()
			local rows = Compose.cell { "a", "b", "c" }
			local dispose, frame = w.mount(function()
				return w.create "Frame" {
					Compose.keyed {
						from = function(use: Compose.Use)
							return use(rows)
						end,
						render = function(value, index)
							return w.create "TextLabel" {
								Text = function(use)
									return use(value)
								end,
								LayoutOrder = function(use)
									return use(index)
								end,
							}
						end,
					},
				}
			end)
			local before = w.children(frame)
			rows:set { "c", "a", "b" }
			w.runtime:settle()
			local after = w.children(frame)
			expect(#after):toBe(3)
			local byText: { [string]: number } = {}
			for _, child in after do
				byText[tostring(w.prop(child, "Text"))] = numberValue(w.prop(child, "LayoutOrder"))
			end
			expect(byText):toEqual { c = 1, a = 2, b = 3 }
			for _, child in before do
				expect(after):toContain(child)
			end
			dispose()
		end)
	end)

	describe("animation", function()
		it("builds isolated codecs from datatype constructors without a scene engine", function()
			local function source(offset: number): ComposeRoblox.CodecSource
				return {
					datatypes = {
						Vector2 = function(x: number, y: number)
							return { X = x + offset, Y = y }
						end,
					},
				}
			end
			local first, second = ComposeRoblox.codecs(source(0)), ComposeRoblox.codecs(source(100))
			local components: { number } = {}
			local codec = assert(first.Vector2)
			codec.encode({ X = 2, Y = 4 }, components)
			expect(codec.decode(components)):toEqual { X = 2, Y = 4 }
			expect(assert(second.Vector2).decode(components)):toEqual { X = 102, Y = 4 }
			expect(first.Vector3):toBeNil()
			expect(second.CFrame):toBeNil()
		end)

		it("supplies a codec for every datatype the engine supplies", function()
			expect(ComposeRoblox.animatableTypes(Support.emulator().engine)):toEqual {
				"CFrame",
				"Color3",
				"UDim",
				"UDim2",
				"Vector2",
				"Vector3",
			}
		end)

		it("springs a UDim2 to its target on the heartbeat", function()
			local w = world()
			local UDim2 = Support.datatypes.UDim2.new
			local target = Compose.cell(UDim2(0, 0, 0, 0))
			local dispose, frame = w.mount(function()
				local smooth = w.runtime
					.motion(assert(ComposeRoblox.codecs(w.emulator.engine).UDim2))
					.spring(function(use)
						return use(target)
					end, { period = 0.2, damping = 1 })
				return w.create "Frame" {
					Size = function(use)
						return use(smooth)
					end,
				}
			end)
			target:set(UDim2(1, 100, 0.5, 20))
			w.runtime:settle()
			w.step(240)
			local size = w.prop(frame, "Size")
			local x, y = Support.read(size, "X"), Support.read(size, "Y")
			expect(Support.read(x, "Scale")):toBeCloseTo(1, 1e-6)
			expect(Support.read(x, "Offset")):toBe(100)
			expect(Support.read(y, "Scale")):toBeCloseTo(0.5, 1e-6)
			expect(Support.read(y, "Offset")):toBe(20)
			dispose()
		end)

		it("clamps a Color3 that a spring overshoots past", function()
			local w = world()
			local Color3 = Support.datatypes.Color3.new
			local target = Compose.cell(Color3(0, 0, 0))
			local dispose, frame = w.mount(function()
				local smooth = w.runtime
					.motion(assert(ComposeRoblox.codecs(w.emulator.engine).Color3))
					.spring(function(use)
						return use(target)
					end, { period = 0.2, damping = 0.25 })
				return w.create "Frame" {
					BackgroundColor3 = function(use)
						return use(smooth)
					end,
				}
			end)
			target:set(Color3(1, 1, 1))
			w.runtime:settle()
			local sawOvershoot = false
			for _ = 1, 200 do
				w.env.step(1 / 60)
				local r = Support.read(w.prop(frame, "BackgroundColor3"), "R")
				expect(r):toBeLessThanOrEqual(1)
				expect(r):toBeGreaterThanOrEqual(0)
				if r == 1 then
					sawOvershoot = true
				end
			end
			expect(sawOvershoot):toBe(true)
			dispose()
		end)

		it("disconnects from the heartbeat once settled and after disposal", function()
			local w = world()
			local target = Compose.cell(0)
			local dispose = w.mount(function()
				local smooth = w.runtime.spring(function(use)
					return use(target)
				end, { period = 0.1 })
				return w.create "Frame" {
					LayoutOrder = function(use)
						return math.round(use(smooth))
					end,
				}
			end)
			local idle = w.env.liveConnections()
			target:set(10)
			w.runtime:settle()
			expect(w.env.liveConnections()):toBe(idle + 1)
			w.step(200)
			expect(w.env.liveConnections()):toBe(idle)
			dispose()
			expect(w.env.liveConnections()):toBe(0)
		end)

		it("round-trips a CFrame through the quaternion codec", function()
			local Codecs = require "../../src/roblox/codecs"
			local rotation = { 0, 0, 1, 0, 1, 0, -1, 0, 0 }
			local x, y, z, wComponent = Codecs.quaternionFromRotation(rotation)
			local rebuilt = Codecs.rotationFromQuaternion(x, y, z, wComponent)
			for index = 1, 9 do
				expect(rebuilt[index]):toBeCloseTo(rotation[index], 1e-9)
			end
		end)
	end)

	describe("cleanup", function()
		it("disconnects an engine connection", function()
			local w = world()
			local cleanup = ComposeRoblox.createCleanup(w.emulator.engine.typeName)
			local button = Support.instance(w.emulator.engine.new "TextButton")
			local dispose = w.mount(function()
				local connection = Support.invokeMethod(button.Activated, "Connect", function() end)
				cleanup(connection)
				return w.create "Frame" {}
			end)
			expect(w.env.liveConnections()):toBe(1)
			dispose()
			expect(w.env.liveConnections()):toBe(0)
		end)

		it("destroys an engine object handed to it", function()
			local w = world()
			local cleanup = ComposeRoblox.createCleanup(w.emulator.engine.typeName)
			local extra = Support.instance(w.emulator.engine.new "Folder")
			local before = w.env.liveObjects()
			local dispose = w.mount(function()
				cleanup(extra)
				return w.create "Frame" {}
			end)
			dispose()
			expect(w.env.liveObjects()):toBe(before - 1)
		end)
	end)
end)

return nil
