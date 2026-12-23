--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local noop = function() end

local function withRuntime(fn: (Support.Emulator, Compose.Runtime, Compose.Owner) -> ())
	Compose.__resetForTests()
	local emulator = Support.emulator()
	local runtime = Compose.createRuntime(emulator.adapter)
	local owner = Compose.createOwner(runtime.reactor)
	fn(emulator, runtime, owner)
	if not Compose.owner.isDisposed(owner) then
		Compose.owner.dispose(owner)
	end
	runtime:dispose()
end

describe("constructor event ownership", function()
	it("keeps fresh explicit events in the node cleanup batch", function()
		withRuntime(function(emulator, runtime, owner)
			local env, calls = emulator.environment, 0
			local buttons = Compose.withOwner(owner, function()
				local nodes: { Compose.Node } = {}
				for index = 1, 2 do
					nodes[index] = runtime.constructors.TextButton {
						[Compose.event "Activated"] = function()
							calls += 1
						end,
					}
				end
				return nodes
			end)
			expect({ Compose.owner.size(owner), env.liveConnections() }):toEqual { 2, 2 }
			for _, node in buttons do
				env.fire(Support.instance(node), "Activated")
				runtime.borrow(node)
			end
			expect(calls):toBe(2)
			Compose.owner.dispose(owner)
			Compose.owner.dispose(owner)
			expect(env.liveConnections()):toBe(0)
			for _, node in buttons do
				local instance = Support.instance(node)
				env.fire(instance, "Activated")
				expect(env.isAlive(instance)):toBe(true)
				instance:Destroy()
			end
			expect(calls):toBe(2)
		end)
	end)

	it("keeps event children in their creating owner's static node batch", function()
		withRuntime(function(emulator, runtime, owner)
			local child = Compose.withOwner(owner, function()
				local button = runtime.constructors.TextButton { [Compose.event "Activated"] = noop }
				runtime.constructors.Frame { button }
				return button
			end)
			expect({ Compose.custodyOf(child), Compose.owner.size(owner) }):toEqual { "owned", 2 }
			Compose.owner.dispose(owner)
			expect({ emulator.environment.liveConnections(), emulator.environment.isAlive(Support.instance(child)) }):toEqual {
				0,
				false,
			}
		end)
	end)

	it("preserves event children owned by a different owner", function()
		withRuntime(function(emulator, runtime, creator)
			local env = emulator.environment
			local parentOwner = Compose.createOwner(runtime.reactor)
			local child = Compose.withOwner(creator, function()
				return runtime.constructors.TextButton { [Compose.event "Activated"] = noop }
			end)
			Compose.withOwner(parentOwner, function()
				runtime.constructors.Frame { child }
			end)
			Compose.owner.dispose(parentOwner)
			local instance = Support.instance(child)
			expect({ env.isAlive(instance), instance.Parent == nil, Compose.custodyOf(child), env.liveConnections() }):toEqual {
				true,
				true,
				"owned",
				1,
			}
			Compose.owner.dispose(creator)
			expect({ env.liveConnections(), env.isAlive(instance) }):toEqual { 0, false }
		end)
	end)

	it("separates same-owner and foreign event children under one parent", function()
		withRuntime(function(emulator, runtime, creator)
			local env = emulator.environment
			local parentOwner = Compose.createOwner(runtime.reactor)
			local function button(): Compose.Node
				return runtime.constructors.TextButton { [Compose.event "Activated"] = noop }
			end
			local foreign = Compose.withOwner(creator, function()
				return { button(), button() }
			end)
			local own = Compose.withOwner(parentOwner, function()
				local first, plain, last = button(), runtime.constructors.Frame {}, button()
				runtime.constructors.Frame { first, foreign[1], plain, foreign[2], last }
				return { first, plain, last }
			end)
			expect(Compose.owner.size(parentOwner)):toBe(5)
			Compose.owner.dispose(parentOwner)
			for _, node in own do
				expect(env.isAlive(Support.instance(node))):toBe(false)
			end
			for _, node in foreign do
				local instance = Support.instance(node)
				expect({ env.isAlive(instance), instance.Parent == nil, Compose.custodyOf(node) }):toEqual {
					true,
					true,
					"owned",
				}
			end
			expect(env.liveConnections()):toBe(2)
			Compose.owner.dispose(creator)
			expect(env.liveConnections()):toBe(0)
		end)
	end)

	it("keeps many same-owner event children out of the static cleanup", function()
		withRuntime(function(emulator, runtime, owner)
			local title = Compose.cell "Row"
			local children = Compose.withOwner(owner, function()
				local nodes: { Compose.Node } = {}
				for index = 1, 200 do
					nodes[index] = runtime.constructors.TextButton { Text = title, [Compose.event "Activated"] = noop }
				end
				runtime.constructors.Frame(table.clone(nodes))
				return nodes
			end)
			local held = Compose.owner.size(owner)
			Compose.withOwner(owner, function()
				runtime.constructors.Frame {}
			end)
			expect(Compose.owner.size(owner)):toBe(held + 1)
			Compose.owner.dispose(owner)
			expect(emulator.environment.liveConnections()):toBe(0)
			for _, node in children do
				expect(emulator.environment.isAlive(Support.instance(node))):toBe(false)
			end
		end)
	end)

	it("classifies event children around a directive sibling", function()
		withRuntime(function(emulator, runtime, creator)
			local env, parentOwner, visible =
				emulator.environment, Compose.createOwner(runtime.reactor), Compose.cell(true)
			local foreign = Compose.withOwner(creator, function()
				return runtime.constructors.TextButton {}
			end)
			local own = Compose.withOwner(parentOwner, function()
				local first = runtime.constructors.TextButton { [Compose.event "Activated"] = noop }
				local last = runtime.constructors.TextButton { [Compose.event "Activated"] = noop }
				runtime.constructors.Frame {
					first,
					Compose.show(visible, function()
						Compose.withOwner(creator, function()
							runtime.decorate(foreign, { [Compose.event "Activated"] = noop })
						end)
						return runtime.constructors.TextLabel {}
					end),
					foreign,
					last,
				}
				return { first, last }
			end)
			Compose.owner.dispose(parentOwner)
			for _, node in own do
				expect(env.isAlive(Support.instance(node))):toBe(false)
			end
			local instance = Support.instance(foreign)
			expect({ env.isAlive(instance), instance.Parent == nil }):toEqual { true, true }
			Compose.owner.dispose(creator)
			expect({ env.isAlive(instance), env.liveConnections() }):toEqual { false, 0 }
		end)
	end)

	it("detaches borrowed event children before their same-owner parent is destroyed", function()
		withRuntime(function(emulator, runtime, owner)
			local child = Compose.withOwner(owner, function()
				local button = runtime.borrow(runtime.constructors.TextButton { [Compose.event "Activated"] = noop })
				runtime.constructors.Frame { button }
				return button
			end)
			expect(Compose.custodyOf(child)):toBe "borrowed"
			Compose.owner.dispose(owner)
			local instance = Support.instance(child)
			expect({
				emulator.environment.isAlive(instance),
				instance.Parent == nil,
				emulator.environment.liveConnections(),
			}):toEqual {
				true,
				true,
				0,
			}
			instance:Destroy()
		end)
	end)

	it("preserves cleanup for a borrowed event node with directive children", function()
		withRuntime(function(emulator, runtime, owner)
			local visible = Compose.cell(true)
			local node = Compose.withOwner(owner, function()
				return runtime.borrow(runtime.constructors.TextButton {
					[Compose.event "Activated"] = noop,
					Compose.show(visible, function()
						return runtime.constructors.TextLabel {}
					end),
				})
			end)
			Compose.owner.dispose(owner)
			local instance = Support.instance(node)
			expect({ emulator.environment.isAlive(instance), emulator.environment.liveConnections() }):toEqual { true, 0 }
			expect(emulator.environment.childrenOf(instance)):toEqual {}
			instance:Destroy()
		end)
	end)

	it("releases multiple fast events on a borrowed constructor node", function()
		withRuntime(function(emulator, runtime, owner)
			local env, calls = emulator.environment, 0
			local function bump()
				calls += 1
			end
			local node = Compose.withOwner(owner, function()
				return runtime.constructors.TextButton {
					[Compose.event "Activated"] = bump,
					[Compose.event "Destroying"] = bump,
				}
			end)
			expect({ Compose.owner.size(owner), env.liveConnections() }):toEqual { 1, 2 }
			runtime.borrow(node)
			Compose.owner.dispose(owner)
			expect(env.liveConnections()):toBe(0)
			local instance = Support.instance(node)
			env.fire(instance, "Activated")
			runtime:dispose()
			expect(env.isAlive(instance)):toBe(true)
			instance:Destroy()
			expect(calls):toBe(0)
		end)
	end)

	it("preserves event cleanup when decoration retires the last fast binding", function()
		withRuntime(function(emulator, runtime, owner)
			local env, title, calls = emulator.environment, Compose.cell "First", 0
			local node = Compose.withOwner(owner, function()
				local button = runtime.constructors.TextButton {
					Text = title,
					[Compose.event "Activated"] = function()
						calls += 1
					end,
				}
				runtime.decorate(button, { Text = "Replaced" })
				return runtime.borrow(button)
			end)
			local instance = Support.instance(node)
			env.fire(instance, "Activated")
			expect(calls):toBe(1)
			Compose.owner.dispose(owner)
			expect(env.liveConnections()):toBe(0)
			title:set "Later"
			runtime:settle()
			env.fire(instance, "Activated")
			expect({ calls, instance.Text, env.isAlive(instance) }):toEqual { 1, "Replaced", true }
			instance:Destroy()
		end)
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
			return runtime.borrow(runtime.constructors.TextButton {
				[Compose.event "Activated"] = noop,
				[Compose.event "Destroying"] = noop,
			})
		end)
		Compose.owner.dispose(owner)
		expect({ attached, detached, emulator.environment.liveConnections() }):toEqual { 2, 2, 0 }
		Support.instance(node):Destroy()
		runtime:dispose()
	end)

	it("unwinds fast explicit events when constructor children fail", function()
		withRuntime(function(emulator, runtime, owner)
			local before = emulator.environment.liveObjects()
			local ok = pcall(Compose.withOwner, owner, function()
				runtime.constructors.TextButton { [Compose.event "Activated"] = noop, false }
			end)
			expect({ ok, emulator.environment.liveConnections(), emulator.environment.liveObjects() }):toEqual {
				false,
				0,
				before,
			}
		end)
	end)
end)

return nil
