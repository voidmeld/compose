--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function expectClean(world: Support.World)
	expect(world.host.leaked()):toEqual { "Root#1" }
	expect({ world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual { 0, 0 }
end

local function ownedContainer(world: Support.World): (Compose.Node, Compose.Owner)
	return Support.owned(function()
		return world.create "Frame" { Name = "Container" }
	end)
end

local function mountContainer(world: Support.World, fill: (Compose.Node) -> ()): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		local frame = world.create "Frame" {}
		fill(frame)
		return frame
	end, world.root)
end

local function expectDestroyed(world: Support.World, target: Compose.Node)
	expect(world.host.isAlive(target)):toBe(false)
	expectClean(world)
end

local function recordTarget(world: Support.World, order: { string }, target: Compose.Node)
	Compose.cleanup(function()
		table.insert(order, if world.host.isAlive(target) then "block:target-alive" else "block:target-gone")
	end)
end

local function mountText(world: Support.World, target: Compose.Node, text: string?): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create "Text" { Text = text or "inner" }
	end, target)
end

describe("the custody of a mount target", function()
	describe("a target Compose destroys", function()
		it("keeps owned custody, and stays in the destruction set", function()
			local world = Support.world()
			local child: Compose.Node? = nil
			local dispose, owned = mountContainer(world, function(frame)
				local _, mounted = mountText(world, frame)
				child = mounted
			end)
			expect(Compose.custodyOf(owned)):toBe "owned"
			expect(world.host.childrenOf(owned)):toEqual { child }
			dispose()
			expect({ world.host.isAlive(owned), world.host.isAlive(assert(child)) }):toEqual { false, false }
			expectClean(world)
		end)

		it("keeps adopted custody, so an adopted target is still destroyed", function()
			local world = Support.world()
			local external = world.host.makeNode "External"
			local dispose = world.runtime.mount(function()
				world.runtime.adopt(external)
				mountText(world, external)
				return world.create "Frame" {}
			end, world.root)
			expect(Compose.custodyOf(external)):toBe "adopted"
			dispose()
			expectDestroyed(world, external)
		end)

		it("disposes what was mounted there before destroying the target", function()
			local world = Support.world()
			local order: { string } = {}
			local dispose, owned = mountContainer(world, function(frame)
				Support.recordCleanup(order, "target-scope")
				world.runtime.mount(function()
					Support.recordCleanup(order, "mounted-into-target")
					return world.create "Text" {}
				end, frame)
			end)
			dispose()
			expect(order):toEqual { "mounted-into-target", "target-scope" }
			expectDestroyed(world, owned)
		end)

		it("leaves the target standing when only the mounted child is unmounted", function()
			local world = Support.world()
			local detach: (() -> ())? = nil
			local dispose, owned = mountContainer(world, function(frame)
				detach = mountText(world, frame)
			end)
			expect(#world.host.childrenOf(owned)):toBe(1)
			world.host.resetCounts()
			assert(detach)()
			expect({ world.host.isAlive(owned), Compose.custodyOf(owned), world.host.counts().destroyNode }):toEqual {
				true,
				"owned",
				1,
			}
			expect(world.host.childrenOf(owned)):toEqual {}
			dispose()
			expectDestroyed(world, owned)
		end)

		it("keeps owned custody for a fragment mounted into it", function()
			local world = Support.world()
			local dispose, owned = mountContainer(world, function(frame)
				world.runtime.mountFragment(function()
					return { world.create "Text" { Text = "a" }, world.create "Text" { Text = "b" } }
				end, frame)
			end)
			expect({ Compose.custodyOf(owned), #world.host.childrenOf(owned) }):toEqual { "owned", 2 }
			dispose()
			expectDestroyed(world, owned)
		end)
	end)

	describe("a target Compose does not destroy", function()
		it("is borrowed and left standing, as before", function()
			local world = Support.world()
			local external = world.host.makeNode "External"
			local dispose = world.runtime.mount(function()
				mountText(world, external)
				return world.create "Frame" {}
			end, world.root)
			expect(Compose.custodyOf(external)):toBe "borrowed"
			dispose()
			expect({ world.host.isAlive(external), Compose.custodyOf(external) }):toEqual { true, "borrowed" }
			expect(world.host.childrenOf(external)):toEqual {}
		end)

		it("is borrowed at the top level, and the mount target is never destroyed", function()
			local world = Support.world()
			world.runtime.mount(function()
				return world.create "Frame" {}
			end, world.root)()
			expect({ world.host.isAlive(world.root), Compose.custodyOf(world.root) }):toEqual { true, "borrowed" }
		end)

		it("is borrowed when a fragment is mounted into it", function()
			local world = Support.world()
			local external = world.host.makeNode "External"
			local dispose = world.runtime.mountFragment(function()
				return { world.create "Text" { Text = "a" } }
			end, external)
			expect(Compose.custodyOf(external)):toBe "borrowed"
			dispose()
			expect({ world.host.isAlive(external), Compose.custodyOf(external) }):toEqual { true, "borrowed" }
		end)
	end)

	describe("a top-level mount into a target Compose destroys", function()
		it("keeps the target owned, and mounts into it", function()
			local world = Support.world()
			local container, owner = ownedContainer(world)
			local detach, child = mountText(world, container)
			expect({ Compose.custodyOf(container), Compose.outstandingMounts() }):toEqual { "owned", 1 }
			expect(world.host.childrenOf(container)):toEqual { child }
			detach()
			Compose.owner.dispose(owner)
			expectClean(world)
		end)

		it("disposes the block before destroying the target when the owning tree goes", function()
			local world = Support.world()
			local order: { string } = {}
			local container, owner = Support.owned(function()
				Support.recordCleanup(order, "target-scope")
				return world.create "Frame" { Name = "Container" }
			end)
			world.runtime.mount(function()
				recordTarget(world, order, container)
				return world.create "Text" { Text = "inner" }
			end, container)
			Compose.owner.dispose(owner)
			expect(order):toEqual { "block:target-alive", "target-scope" }
			expectDestroyed(world, container)
		end)

		it("leaves the target alive and owned when the block is unmounted by hand", function()
			local world = Support.world()
			local container, owner = ownedContainer(world)
			local detach = mountText(world, container)
			world.host.resetCounts()
			detach()
			expect({
				world.host.isAlive(container),
				Compose.custodyOf(container),
				world.host.counts().destroyNode,
				Compose.outstandingMounts(),
			}):toEqual { true, "owned", 1, 0 }
			expect(world.host.childrenOf(container)):toEqual {}
			detach()
			expect(world.host.isAlive(container)):toBe(true)
			Compose.owner.dispose(owner)
			expectDestroyed(world, container)
		end)

		it("disposes two blocks in one target in reverse mount order", function()
			local world = Support.world()
			local order: { string } = {}
			local container, owner = ownedContainer(world)
			for _, name in { "first", "second" } do
				world.runtime.mount(function()
					Support.recordCleanup(order, name)
					return world.create "Text" { Text = name }
				end, container)
			end
			expect(Compose.outstandingMounts()):toBe(2)
			Compose.owner.dispose(owner)
			expect(order):toEqual { "second", "first" }
			expectClean(world)
		end)

		it("orders a fragment against an adopted target the same way", function()
			local world = Support.world()
			local order: { string } = {}
			local external = world.host.makeNode "External"
			local _, owner = Support.owned(function()
				return world.runtime.adopt(external)
			end)
			expect(Compose.custodyOf(external)):toBe "adopted"
			world.runtime.mountFragment(function()
				recordTarget(world, order, external)
				return { world.create "Text" { Text = "a" } }
			end, external)
			expect({ Compose.custodyOf(external), #world.host.childrenOf(external) }):toEqual { "adopted", 1 }
			Compose.owner.dispose(owner)
			expect(order):toEqual { "block:target-alive" }
			expectDestroyed(world, external)
		end)

		it("still holds only the mount when the target is one Compose does not destroy", function()
			local world = Support.world()
			local external = world.host.makeNode "External"
			local detach = mountText(world, external)
			expect(Compose.custodyOf(external)):toBe "borrowed"
			detach()
			expect({ world.host.isAlive(external), Compose.outstandingMounts() }):toEqual { true, 0 }
			expect(world.host.childrenOf(external)):toEqual {}
		end)

		it("unwinds a failed top-level mount and leaves the target orderable", function()
			local world = Support.world()
			local order: { string } = {}
			local container, owner = ownedContainer(world)
			world.host.failNext "createNode"
			Support.invalidCall("createNode", mountText, world, container, "never built")
			expect({ Compose.custodyOf(container), world.host.isAlive(container), Compose.outstandingMounts() }):toEqual {
				"owned",
				true,
				0,
			}
			expect(world.host.childrenOf(container)):toEqual {}
			world.runtime.mount(function()
				Support.recordCleanup(order, "retry")
				return world.create "Text" { Text = "second" }
			end, container)
			Compose.owner.dispose(owner)
			expect(order):toEqual { "retry" }
			expectClean(world)
		end)
	end)

	describe("refusals", function()
		it("still refuses a target that is not a node at all", function()
			local world = Support.world()
			Support.invalidCall("mount/target-not-a-node", world.runtime.mount, function()
				return world.create "Text" {}
			end, 7)
		end)
	end)

	describe("failure injection", function()
		it("unwinds a failed mount into an owned target and leaves the target intact", function()
			local world = Support.world()
			local raised = false
			local dispose, owned = mountContainer(world, function(frame)
				world.host.failNext "createNode"
				raised = not pcall(mountText, world, frame, "never built")
			end)
			expect({ raised, Compose.custodyOf(owned), world.host.isAlive(owned) }):toEqual { true, "owned", true }
			expect(world.host.childrenOf(owned)):toEqual {}
			mountText(world, world.root, "second")()
			dispose()
			expectDestroyed(world, owned)
		end)

		it("unwinds a failed insert into an owned target without demoting it", function()
			local world = Support.world()
			local raised = false
			local dispose, owned = mountContainer(world, function(frame)
				world.host.failNext "insertChild"
				raised = not pcall(world.runtime.mountFragment, function()
					return { world.create "Text" { Text = "never placed" } }
				end, frame)
			end)
			expect({ raised, Compose.custodyOf(owned) }):toEqual { true, "owned" }
			expect(world.host.childrenOf(owned)):toEqual {}
			dispose()
			expectDestroyed(world, owned)
		end)
	end)
end)

return nil
