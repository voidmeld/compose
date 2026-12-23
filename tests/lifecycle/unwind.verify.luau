--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local noop = function() end

local function expectNothingLeft(world: Support.World)
	expect(world.host.leaked()):toEqual { "Root#1" }
	expect(world.host.childrenOf(world.root)):toEqual {}
	expect({ world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual { 0, 0 }
end

local function expectMountFailsClean(world: Support.World, body: () -> Compose.Node)
	expect(pcall(world.runtime.mount, body, world.root)):toBe(false)
	expectNothingLeft(world)
end

describe("unwinding a failed render", function()
	it("propagates a nested content failure unchanged without an explicit error boundary", function()
		local world, failure = Support.world(), { message = "content failed" }
		local ok, received = pcall(world.runtime.mount, function()
			return world.create "Frame" {
				Compose.show(Compose.cell(true), function(): Compose.Node
					world.create "Content" {}
					error(failure, 0)
				end),
			}
		end, world.root)
		expect(ok):toBe(false)
		expect(received):toBe(failure)
		expectNothingLeft(world)
	end)

	it("leaves nothing behind when createNode fails at the root", function()
		local world = Support.world()
		world.host.failNext "createNode"
		expectMountFailsClean(world, function()
			return world.create "Frame" {}
		end)
	end)

	it("destroys the node whose property write failed", function()
		local world = Support.world()
		world.host.failNext "setProperty"
		expectMountFailsClean(world, function()
			return world.create "Frame" { Title = "x" }
		end)
	end)

	it("unwinds a deep subtree when a leaf's property write fails", function()
		local world = Support.world()
		world.host.failNext("setProperty", 1)
		expectMountFailsClean(world, function()
			return world.create "Frame" { world.create "Row" { world.create "Text" { Text = "deep" } } }
		end)
	end)

	it("unwinds when a component raises before returning", function()
		local world = Support.world()
		expectMountFailsClean(world, function(): Compose.Node
			world.create "Frame" {}
			world.create "Text" {}
			error "component gave up"
		end)
	end)

	it("unwinds when insertChild fails", function()
		local world = Support.world()
		world.host.failNext "insertChild"
		expectMountFailsClean(world, function()
			return world.create "Frame" {}
		end)
	end)

	it("removes the nodes it already inserted when a later insert fails", function()
		local world = Support.world()
		world.host.failNext("insertChild", 1)
		expect(pcall(world.runtime.mountFragment, function()
			return { world.create "A" {}, world.create "B" {}, world.create "C" {} }
		end, world.root)):toBe(false)
		expectNothingLeft(world)
	end)

	it("unwinds when connectEvent fails", function()
		local world = Support.world()
		world.host.failNext "connectEvent"
		expectMountFailsClean(world, function()
			return world.create "Button" { [Compose.event "Activated"] = noop }
		end)
	end)

	it("releases the subscriptions it already made when a later one fails", function()
		local world = Support.world()
		world.host.failNext("connectEvent", 1)
		expectMountFailsClean(world, function()
			return world.create "Button" {
				[Compose.event "First"] = noop,
				[Compose.event "Second"] = noop,
				[Compose.event "Third"] = noop,
			}
		end)
	end)

	it("unwinds a failing show branch without disturbing its siblings", function()
		local world, open = Support.world(), Compose.cell(false)
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				world.create "Header" {},
				Compose.show(open, function()
					return world.create "Panel" { Title = "boom" }
				end),
				world.create "Footer" {},
			}
		end, world.root)
		local before = world.host.liveNodes()
		world.host.failNext "setProperty"
		local ok = pcall(function()
			open:set(true)
			world.settle()
		end)
		expect({ ok, world.host.liveNodes(), #world.host.childrenOf(root) }):toEqual { false, before, 2 }
		world.host.clearFailures()
		open:set(false)
		open:set(true)
		world.settle()
		expect(world.host.childrenOf(root)):toHaveLength(3)
		dispose()
		expectNothingLeft(world)
	end)

	it("unwinds a failing keyed row without disturbing the rows around it", function()
		local world, list = Support.world(), Compose.cell { "a", "b" }
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.keyed {
					from = list,
					render = function(value)
						return world.create "Row" { Id = value }
					end,
				},
			}
		end, world.root)
		local before = world.host.liveNodes()
		world.host.failNext "createNode"
		local ok = pcall(function()
			list:set { "a", "b", "c" }
			world.settle()
		end)
		expect({ ok, world.host.liveNodes(), #world.host.childrenOf(root) }):toEqual { false, before, 2 }
		dispose()
		expectNothingLeft(world)
	end)

	it("still destroys the rest of a subtree when one destructor raises", function()
		local world = Support.world()
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { world.create "A" {}, world.create "B" {} }
		end, world.root)
		world.host.failNext "destroyNode"
		expect(pcall(dispose)):toBe(false)
		expect(world.host.liveNodes()):toBeLessThanOrEqual(2)
		expect(Compose.outstandingMounts()):toBe(0)
	end)

	describe("when several disposers raise", function()
		it("runs all of them and reports every error", function()
			local owner, ran: { string } = Compose.createOwner(), {}
			local function add(tag: string, fail: string?)
				Compose.owner.own(owner, function()
					table.insert(ran, tag)
					if fail then
						error(fail)
					end
				end)
			end
			add "first"
			add("second", "second failed")
			add "third"
			add("fourth", "fourth failed")
			add "fifth"
			local ok, err: unknown = pcall(Compose.owner.dispose, owner)
			expect(ok):toBe(false)
			expect(ran):toEqual { "fifth", "fourth", "third", "second", "first" }
			local msg = tostring(err)
			expect(msg):toContain "2 errors while disposing an owner"
			expect(msg):toContain "fourth failed"
			expect(msg):toContain "second failed"
			expect({ Compose.owner.isDisposed(owner), Compose.owner.size(owner) }):toEqual { true, 0 }
		end)

		it("reports a single failure on its own, unwrapped", function()
			local owner, ran = Compose.createOwner(), 0
			Compose.owner.own(owner, function()
				ran += 1
			end)
			Compose.owner.own(owner, function()
				error "only failure"
			end)
			expect(function()
				Compose.owner.dispose(owner)
			end):toThrow "only failure"
			expect(ran):toBe(1)
		end)

		it("releases the rest of a subtree when a child's disposer raises", function()
			local root, released: { string } = Compose.createOwner(), {}
			local function addChild(tag: string, fail: string?): Compose.Owner
				local child = Compose.owner.createChild(root)
				Compose.owner.own(child, function()
					table.insert(released, tag)
					if fail then
						error(fail)
					end
				end)
				return child
			end
			local first, failing, last = addChild "first", addChild("failing", "child failed"), addChild "last"
			expect(pcall(Compose.owner.dispose, root)):toBe(false)
			expect(released):toEqual { "last", "failing", "first" }
			expect({
				Compose.owner.isDisposed(first),
				Compose.owner.isDisposed(failing),
				Compose.owner.isDisposed(last),
			}):toEqual { true, true, true }
		end)

		it("keeps a rollback going past a disposer that raises", function()
			local owner, ran: { string } = Compose.createOwner(), {}
			local function add(tag: string, fail: string?)
				Compose.owner.own(owner, function()
					table.insert(ran, tag)
					if fail then
						error(fail)
					end
				end)
			end
			add "kept"
			local mark = Compose.owner.checkpoint(owner)
			add "a"
			add("b", "b failed")
			add("c", "c failed")
			local ok, err: unknown = pcall(Compose.owner.rollbackTo, owner, mark)
			expect(ok):toBe(false)
			expect(ran):toEqual { "c", "b", "a" }
			expect(tostring(err)):toContain "2 errors while disposing an owner"
			expect(Compose.owner.size(owner)):toBe(1)
			Compose.owner.dispose(owner)
			expect(ran):toEqual { "c", "b", "a", "kept" }
		end)
	end)

	it("does not leave the scheduler wedged after an unwind", function()
		local world = Support.world()
		world.host.failNext "createNode"
		pcall(world.runtime.mount, function()
			return world.create "Frame" {}
		end, world.root)
		expect(world.pending()):toBe(0)
		local dispose = world.runtime.mount(function()
			return world.create "Frame" {}
		end, world.root)
		expect(world.host.childrenOf(world.root)):toHaveLength(1)
		dispose()
		expectNothingLeft(world)
	end)
end)

return nil
