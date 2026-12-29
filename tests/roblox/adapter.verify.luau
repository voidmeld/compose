--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Spec = require "../support/spec"
local Support = require "../support"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local tally = Support.tally

describe("nodes parented across owners", function()
	local function raising()
		Compose.__resetForTests()
		local emulator = Support.emulator { handlerErrors = "raise" }
		local runtime = Compose.createRuntime(emulator.adapter)
		local Frame = runtime.create "Frame"
		local function mountAround(child: Compose.Node): (() -> (), Compose.Node)
			return runtime.mount(function()
				return Frame { child }
			end, emulator.root)
		end
		return emulator.environment, Frame, Compose.createOwner(runtime.reactor), mountAround
	end
	it("ends the containing owner before a child's destruction can rerun its original watches", function()
		local env, Frame, original, mountAround = raising()
		local before = env.liveObjects()
		local shown = Compose.cell(true)
		local function hide()
			shown:set(false)
		end
		local foreign = Compose.withOwner(original, function()
			return Frame {
				Compose.show(shown, function()
					return Frame { [Compose.event "Destroying"] = hide }
				end),
			}
		end)
		mountAround(foreign)()
		local instance = Support.instance(foreign)
		expect({ env.isAlive(instance), env.parentOf(instance) == nil }):toEqual { true, true }
		Compose.owner.dispose(original)
		expect({ env.isAlive(instance), env.liveObjects() == before }):toEqual { false, true }
	end)
	it("preserves a newer native parent when an older attachment ends", function()
		local env, Frame, original, mountAround = raising()
		local child = Compose.withOwner(original, function()
			return Frame {}
		end)
		local disposeFirst = mountAround(child)
		local disposeSecond, second = mountAround(child)
		disposeFirst()
		expect(env.parentOf(Support.instance(child))):toBe(second)
		Compose.owner.dispose(original)
		disposeSecond()
		expect(env.liveObjects()):toBe(0)
	end)
end)

local function world()
	local emulator = RobloxSupport.fresh()
	local env = emulator.environment
	local runtime = ComposeRoblox.createRuntime(emulator.engine)
	local root = emulator.engine.new "Folder"
	return {
		emulator = emulator,
		env = env,
		runtime = runtime,
		create = runtime.create,
		root = root,
		new = function(class: string): Support.Instance
			return Support.instance(emulator.engine.new(class))
		end,
		mount = function(fn: () -> Compose.Node): (() -> (), Compose.Node)
			return runtime.mount(fn, root)
		end,
		show = function(class: string, props: Compose.Props): (() -> (), Compose.Node)
			return runtime.mount(function()
				return runtime.create(class)(props)
			end, root)
		end,
		set = function<T>(cell: Compose.Value<T>, value: T)
			cell:set(value)
			runtime:settle()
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

type World = typeof(world())

local function springing<T>(
	w: World,
	property: string,
	codec: Compose.Codec<T>?,
	source: (Compose.Use) -> T,
	damping: number
): (() -> (), Compose.Node)
	return w.mount(function()
		local smooth = w.runtime.motion(assert(codec)).spring(source, { period = 0.2, damping = damping })
		return w.create "Frame" { [property] = Support.readOf(smooth) }
	end)
end

describe("roblox adapter", function()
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
			local dispose, frame = w.show("Frame", { Name = "Panel" })
			expect(w.prop(frame, "Name")):toBe "Panel"
			expect(w.children(w.root)):toEqual { frame }
			dispose()
			expect(w.children(w.root)):toEqual {}
			expect(w.env.liveObjects()):toBe(before)
		end)
		it("detaches live children and accepts already detached or externally destroyed children", function()
			local w = world()
			local render = ComposeRoblox.createHost(w.emulator.engine).render
			local parent, child = w.new "Folder", w.new "Frame"
			render.insertChild(parent, child)
			render.removeChild(parent, child)
			expect({ child.Parent == nil, w.env.isAlive(child) }):toEqual { true, true }
			render.removeChild(parent, child)
			child:Destroy()
			expect(child.Parent):toBe(nil)
			render.removeChild(parent, child)
			expect(w.children(parent)):toEqual {}
			parent:Destroy()
		end)
		it("names a destroyed node that is placed again", function()
			local w = world()
			local parent, child = w.new "Frame", w.new "Frame"
			parent.Name, child.Name = "Race", "Feed"
			child:Destroy()
			local render = ComposeRoblox.createHost(w.emulator.engine).render
			local ok, failure = pcall(render.insertChild, parent, child, nil)
			expect(ok):toBe(false)
			expect(tostring(failure)):toContain "host/node-destroyed"
			expect(tostring(failure)):toContain "Feed was placed in Race after it was destroyed"
			parent:Destroy()
		end)
		it("disposes once after an external subtree reset and releases borrowed-node subscriptions", function()
			local w = world()
			local borrowed = w.new "TextButton"
			borrowed.Parent = Support.instance(w.root)
			local released, release = tally()
			local clicks, click = tally()
			local dispose, frame = w.mount(function()
				Compose.cleanup(release)
				w.runtime.connect(borrowed, "Activated", click)
				return w.create "Frame" { w.create "TextLabel" { Text = "owned" } }
			end)
			w.fire(borrowed, "Activated")
			expect(clicks.count):toBe(1)
			local nativeFrame = Support.instance(frame)
			nativeFrame:Destroy()
			expect(nativeFrame.Parent):toBe(nil)
			dispose()
			dispose()
			w.fire(borrowed, "Activated")
			expect({ clicks.count, released.count, w.env.liveConnections() }):toEqual { 1, 1, 0 }
			expect({ w.env.isAlive(borrowed), borrowed.Parent == w.root }):toEqual { true, true }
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
			expect({ w.env.liveObjects(), w.env.liveConnections() }):toEqual { before, 0 }
		end)
	end)
	describe("properties and events", function()
		it("binds a property reactively", function()
			local w = world()
			local text = Compose.cell "first"
			local dispose, label = w.show("TextLabel", { Text = Support.readOf(text) })
			expect(w.prop(label, "Text")):toBe "first"
			w.set(text, "second")
			expect(w.prop(label, "Text")):toBe "second"
			dispose()
		end)
		it("discovers that a connectable member is an event", function()
			local w = world()
			local clicks, click = tally()
			local dispose, button = w.show("TextButton", { Text = "Press", Activated = click })
			expect(w.prop(button, "Activated")):toBeNil()
			w.fire(button, "Activated")
			expect(clicks.count):toBe(1)
			dispose()
			expect(w.env.liveConnections()):toBe(0)
			w.fire(button, "Activated")
			expect(clicks.count):toBe(1)
		end)
		it("honours an explicit event key", function()
			local w = world()
			local touched, touch = tally()
			local dispose, part = w.show("Part", { [Compose.event "Touched"] = touch })
			w.fire(part, "Touched")
			expect(touched.count):toBe(1)
			dispose()
		end)
		it("raises a named diagnostic for an event that does not exist", function()
			local w = world()
			Support.invalidCall(
				"host/not-an-event",
				w.show,
				"Frame",
				{ [Compose.event "NoSuchEvent"] = function() end }
			)
		end)
		it("restores a class default when clearing a borrowed object's property", function()
			local w = world()
			local borrowed = w.new "Frame"
			expect(w.prop(borrowed, "LayoutOrder")):toBe(0)
			local dispose = w.mount(function()
				w.runtime.decorate(borrowed, { LayoutOrder = 42, Visible = false })
				return w.create "Frame" {}
			end)
			expect({ w.prop(borrowed, "LayoutOrder"), w.prop(borrowed, "Visible") }):toEqual { 42, false }
			dispose()
			expect({ w.prop(borrowed, "LayoutOrder"), w.prop(borrowed, "Visible") }):toEqual { 0, true }
		end)
		it("observes a property changed from outside Compose", function()
			local w = world()
			local frame = w.new "Frame"
			local observation = assert(ComposeRoblox.createHost(w.emulator.engine).observation)
			local seen, see = tally()
			local unsubscribe = observation.observeProperty(frame, "Visible", see)
			w.env.poke(frame, "Visible", false)
			expect(seen.count):toBe(1)
			frame.Visible = false
			expect(seen.count):toBe(1)
			unsubscribe()
			unsubscribe()
			w.env.poke(frame, "Visible", true)
			expect(seen.count):toBe(1)
		end)
	end)
	describe("attributes", function()
		it("writes and follows an attribute", function()
			local w = world()
			local tier = Compose.cell(1)
			local dispose, frame = w.show("Frame", { Attributes = { Tier = tier, Faction = "north" } })
			expect({ w.attr(frame, "Tier"), w.attr(frame, "Faction") }):toEqual { 1, "north" }
			expect(w.prop(frame, "Tier")):toBe(nil)
			w.set(tier, 4)
			expect(w.attr(frame, "Tier")):toBe(4)
			dispose()
		end)
		it("clears an attribute when its value becomes nil", function()
			local w = world()
			local tier = Compose.cell<<number?>>(1)
			local dispose, frame = w.show("Frame", { Attributes = { Tier = tier } })
			w.set(tier, nil)
			expect(w.attr(frame, "Tier")):toBe(nil)
			dispose()
		end)
		it("reports a value the store will not hold rather than raising raw", function()
			local w = world()
			Spec.expectDiag(function()
				w.show("Frame", { Attributes = { Tier = { deep = true } } })
			end, "props/attribute-value")
			expect(#w.children(w.root)):toBe(0)
		end)
	end)
	describe("structure", function()
		it("mounts a keyed collection and keeps identity across a reorder", function()
			local w = world()
			local rows = Compose.cell { "a", "b", "c" }
			local function render(
				value: Compose.ReadOnlyValue<string>,
				index: Compose.ReadOnlyValue<number>
			): Compose.Node
				return w.create "TextLabel" { Text = Support.readOf(value), LayoutOrder = Support.readOf(index) }
			end
			local dispose, frame = w.mount(function()
				return w.create "Frame" { Compose.keyed { from = Support.readOf(rows), render = render } }
			end)
			local before = w.children(frame)
			w.set(rows, { "c", "a", "b" })
			local after = w.children(frame)
			expect(#after):toBe(3)
			local byText: { [string]: number } = {}
			for _, child in after do
				byText[tostring(w.prop(child, "Text"))] = Support.numberValue(w.prop(child, "LayoutOrder"))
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
				local function vector2(x: number, y: number)
					return { X = x + offset, Y = y }
				end
				return { datatypes = { Vector2 = vector2 } }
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
			local types = ComposeRoblox.animatableTypes(Support.emulator().engine)
			expect(types):toEqual { "CFrame", "Color3", "UDim", "UDim2", "Vector2", "Vector3" }
		end)
		it("springs a UDim2 to its target on the heartbeat", function()
			local w = world()
			local UDim2 = Support.datatypes.UDim2.new
			local target = Compose.cell(UDim2(0, 0, 0, 0))
			local dispose, frame =
				springing(w, "Size", ComposeRoblox.codecs(w.emulator.engine).UDim2, Support.readOf(target), 1)
			w.set(target, UDim2(1, 100, 0.5, 20))
			w.step(240)
			local size = w.prop(frame, "Size")
			local x, y = Support.read(size, "X"), Support.read(size, "Y")
			expect(Support.read(x, "Scale")):toBeCloseTo(1, 1e-6)
			expect(Support.read(y, "Scale")):toBeCloseTo(0.5, 1e-6)
			expect({ Support.read(x, "Offset"), Support.read(y, "Offset") }):toEqual { 100, 20 }
			dispose()
		end)
		it("clamps a Color3 that a spring overshoots past", function()
			local w = world()
			local Color3 = Support.datatypes.Color3.new
			local target = Compose.cell(Color3(0, 0, 0))
			local codec = ComposeRoblox.codecs(w.emulator.engine).Color3
			local dispose, frame = springing(w, "BackgroundColor3", codec, Support.readOf(target), 0.25)
			w.set(target, Color3(1, 1, 1))
			local sawOvershoot = false
			for _ = 1, 200 do
				w.env.step(1 / 60)
				local r = Support.read(w.prop(frame, "BackgroundColor3"), "R")
				expect(r):toBeLessThanOrEqual(1)
				expect(r):toBeGreaterThanOrEqual(0)
				sawOvershoot = sawOvershoot or r == 1
			end
			expect(sawOvershoot):toBe(true)
			dispose()
		end)
		it("disconnects from the heartbeat once settled and after disposal", function()
			local w = world()
			local target = Compose.cell(0)
			local dispose = w.mount(function()
				local smooth = w.runtime.spring(Support.readOf(target), { period = 0.1 })
				local function rounded(use: Compose.Use): number
					return math.round(use(smooth))
				end
				return w.create "Frame" { LayoutOrder = rounded }
			end)
			local idle = w.env.liveConnections()
			w.set(target, 10)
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
			local button = w.new "TextButton"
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
			local extra = w.new "Folder"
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
