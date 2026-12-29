--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local activated = Compose.event "Activated"
local destroying = Compose.event "Destroying"
local noop = function() end

type Fixture = {
	runtime: Compose.Runtime,
	host: { [string]: Compose.Constructor },
	env: typeof(Support.emulator().environment),
	owner: Compose.Owner,
	button: () -> Compose.Node,
	alive: (node: Compose.Node) -> boolean,
	press: (node: Compose.Node) -> (),
}

local function owning(name: string, body: (Fixture) -> ())
	it(name, function()
		local emulator, runtime = Support.emulatedRuntime()
		local env = emulator.environment
		local owner = Compose.createOwner(runtime.reactor)
		body {
			runtime = runtime,
			host = runtime.constructors,
			env = env,
			owner = owner,
			button = function(): Compose.Node
				return runtime.constructors.TextButton { [activated] = noop }
			end,
			alive = function(node: Compose.Node): boolean
				return env.isAlive(Support.instance(node))
			end,
			press = function(node: Compose.Node)
				env.fire(Support.instance(node), "Activated")
			end,
		}
		if not Compose.owner.isDisposed(owner) then
			Compose.owner.dispose(owner)
		end
		runtime:dispose()
	end)
end

local function expectDetached(fixture: Fixture, node: Compose.Node, connections: number)
	expect({ fixture.alive(node), Support.instance(node).Parent == nil, fixture.env.liveConnections() }):toEqual {
		true,
		true,
		connections,
	}
end

describe("constructor event ownership", function()
	owning("keeps fresh explicit events in the node cleanup batch", function(fixture)
		local env, owner, calls = fixture.env, fixture.owner, 0
		local function count()
			calls += 1
		end
		local buttons = Compose.withOwner(owner, function()
			return { fixture.host.TextButton { [activated] = count }, fixture.host.TextButton { [activated] = count } }
		end)
		expect({ Compose.owner.size(owner), env.liveConnections() }):toEqual { 2, 2 }
		for _, node in buttons do
			fixture.press(node)
			fixture.runtime.borrow(node)
		end
		expect(calls):toBe(2)
		Compose.owner.dispose(owner)
		Compose.owner.dispose(owner)
		expect(env.liveConnections()):toBe(0)
		for _, node in buttons do
			fixture.press(node)
			expect(fixture.alive(node)):toBe(true)
			Support.instance(node):Destroy()
		end
		expect(calls):toBe(2)
	end)
	owning("keeps event children in their creating owner's static node batch", function(fixture)
		local owner = fixture.owner
		local child = Compose.withOwner(owner, function()
			local button = fixture.button()
			fixture.host.Frame { button }
			return button
		end)
		expect({ Compose.custodyOf(child), Compose.owner.size(owner) }):toEqual { "owned", 2 }
		Compose.owner.dispose(owner)
		expect({ fixture.env.liveConnections(), fixture.alive(child) }):toEqual { 0, false }
	end)
	owning("preserves event children owned by a different owner", function(fixture)
		local parentOwner = Compose.createOwner(fixture.runtime.reactor)
		local child = Compose.withOwner(fixture.owner, fixture.button)
		Compose.withOwner(parentOwner, function()
			fixture.host.Frame { child }
		end)
		Compose.owner.dispose(parentOwner)
		expectDetached(fixture, child, 1)
		expect(Compose.custodyOf(child)):toBe "owned"
		Compose.owner.dispose(fixture.owner)
		expect({ fixture.env.liveConnections(), fixture.alive(child) }):toEqual { 0, false }
	end)
	owning("separates same-owner and foreign event children under one parent", function(fixture)
		local button, host = fixture.button, fixture.host
		local parentOwner = Compose.createOwner(fixture.runtime.reactor)
		local foreign = Compose.withOwner(fixture.owner, function()
			return { button(), button() }
		end)
		local own = Compose.withOwner(parentOwner, function()
			local first, plain, last = button(), host.Frame {}, button()
			host.Frame { first, foreign[1], plain, foreign[2], last }
			return { first, plain, last }
		end)
		expect(Compose.owner.size(parentOwner)):toBe(5)
		Compose.owner.dispose(parentOwner)
		for _, node in own do
			expect(fixture.alive(node)):toBe(false)
		end
		for _, node in foreign do
			expectDetached(fixture, node, 2)
			expect(Compose.custodyOf(node)):toBe "owned"
		end
		Compose.owner.dispose(fixture.owner)
		expect(fixture.env.liveConnections()):toBe(0)
	end)
	owning("keeps many same-owner event children out of the static cleanup", function(fixture)
		local owner, title = fixture.owner, Compose.cell "Row"
		local children = Compose.withOwner(owner, function()
			local nodes: { Compose.Node } = {}
			for index = 1, 200 do
				nodes[index] = fixture.host.TextButton { Text = title, [activated] = noop }
			end
			fixture.host.Frame(table.clone(nodes))
			return nodes
		end)
		local held = Compose.owner.size(owner)
		Compose.withOwner(owner, function()
			fixture.host.Frame {}
		end)
		expect(Compose.owner.size(owner)):toBe(held + 1)
		Compose.owner.dispose(owner)
		expect(fixture.env.liveConnections()):toBe(0)
		for _, node in children do
			expect(fixture.alive(node)):toBe(false)
		end
	end)
	owning("classifies event children around a directive sibling", function(fixture)
		local creator, host = fixture.owner, fixture.host
		local parentOwner, visible = Compose.createOwner(fixture.runtime.reactor), Compose.cell(true)
		local foreign = Compose.withOwner(creator, function()
			return host.TextButton {}
		end)
		local own = Compose.withOwner(parentOwner, function()
			local first, last = fixture.button(), fixture.button()
			local directive = Compose.show(visible, function()
				Compose.withOwner(creator, function()
					fixture.runtime.decorate(foreign, { [activated] = noop })
				end)
				return host.TextLabel {}
			end)
			host.Frame { first, directive, foreign, last }
			return { first, last }
		end)
		Compose.owner.dispose(parentOwner)
		for _, node in own do
			expect(fixture.alive(node)):toBe(false)
		end
		expectDetached(fixture, foreign, 1)
		Compose.owner.dispose(creator)
		expect({ fixture.alive(foreign), fixture.env.liveConnections() }):toEqual { false, 0 }
	end)
	owning("detaches borrowed event children before their same-owner parent is destroyed", function(fixture)
		local child = Compose.withOwner(fixture.owner, function()
			local button = fixture.runtime.borrow(fixture.button())
			fixture.host.Frame { button }
			return button
		end)
		expect(Compose.custodyOf(child)):toBe "borrowed"
		Compose.owner.dispose(fixture.owner)
		expectDetached(fixture, child, 0)
		Support.instance(child):Destroy()
	end)
	owning("preserves cleanup for a borrowed event node with directive children", function(fixture)
		local visible = Compose.cell(true)
		local node = Compose.withOwner(fixture.owner, function()
			local label = Compose.show(visible, function()
				return fixture.host.TextLabel {}
			end)
			return fixture.runtime.borrow(fixture.host.TextButton { [activated] = noop, label })
		end)
		Compose.owner.dispose(fixture.owner)
		expect({ fixture.alive(node), fixture.env.liveConnections() }):toEqual { true, 0 }
		expect(fixture.env.childrenOf(Support.instance(node))):toEqual {}
		Support.instance(node):Destroy()
	end)
	owning("releases multiple fast events on a borrowed constructor node", function(fixture)
		local env, owner, calls = fixture.env, fixture.owner, 0
		local function count()
			calls += 1
		end
		local node = Compose.withOwner(owner, function()
			return fixture.host.TextButton { [activated] = count, [destroying] = count }
		end)
		expect({ Compose.owner.size(owner), env.liveConnections() }):toEqual { 1, 2 }
		fixture.runtime.borrow(node)
		Compose.owner.dispose(owner)
		expect(env.liveConnections()):toBe(0)
		fixture.press(node)
		fixture.runtime:dispose()
		expect(fixture.alive(node)):toBe(true)
		Support.instance(node):Destroy()
		expect(calls):toBe(0)
	end)
	owning("preserves event cleanup when decoration retires the last fast binding", function(fixture)
		local title, calls = Compose.cell "First", 0
		local function count()
			calls += 1
		end
		local node = Compose.withOwner(fixture.owner, function()
			local button = fixture.host.TextButton { Text = title, [activated] = count }
			fixture.runtime.decorate(button, { Text = "Replaced" })
			return fixture.runtime.borrow(button)
		end)
		fixture.press(node)
		expect(calls):toBe(1)
		Compose.owner.dispose(fixture.owner)
		expect(fixture.env.liveConnections()):toBe(0)
		title:set "Later"
		fixture.runtime:settle()
		fixture.press(node)
		expect({ calls, Support.instance(node).Text, fixture.alive(node) }):toEqual { 1, "Replaced", true }
		Support.instance(node):Destroy()
	end)
	it("preserves opaque non-reference event tokens alongside reference connections", function()
		Compose.__resetForTests()
		local emulator = Support.emulator()
		local adapter = table.clone(emulator.adapter)
		local events = table.clone(assert(adapter.events))
		adapter.events = events
		local attach, detach = assert(events.attachEvent), assert(events.detachEvent)
		local first: unknown, attached, detached = nil, 0, 0
		events.attachEvent = function<Args...>(node: Compose.Node, name: string, handler: (Args...) -> ()): unknown
			local connection = attach(node, name, handler)
			attached += 1
			if attached == 1 then
				first = connection
				return false
			end
			return connection
		end
		events.detachEvent = function(connection: unknown)
			detached += 1
			detach(if connection == false then first else connection)
		end
		local runtime = Compose.createRuntime(adapter)
		local owner = Compose.createOwner(runtime.reactor)
		local node = Compose.withOwner(owner, function()
			return runtime.borrow(runtime.constructors.TextButton { [activated] = noop, [destroying] = noop })
		end)
		Compose.owner.dispose(owner)
		expect({ attached, detached, emulator.environment.liveConnections() }):toEqual { 2, 2, 0 }
		Support.instance(node):Destroy()
		runtime:dispose()
	end)
	owning("unwinds fast explicit events when constructor children fail", function(fixture)
		local env = fixture.env
		local before = env.liveObjects()
		local ok = pcall(Compose.withOwner, fixture.owner, function()
			fixture.host.TextButton { [activated] = noop, false }
		end)
		expect({ ok, env.liveConnections(), env.liveObjects() }):toEqual { false, 0, before }
	end)
end)

return nil
