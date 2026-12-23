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

local function mountText(world: Support.World, target: Compose.Node, text: string?): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create "Text" { Text = text or "inner" }
	end, target)
end

describe("the custody of a mount target", function()
	describe("a target Compose destroys", function()
		it("keeps owned custody, and stays in the destruction set", function()
			local world = Support.world()
			local container: Compose.Node?, child: Compose.Node? = nil, nil
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" { Name = "Container" }
				container = frame
				local _, mounted = mountText(world, frame)
				child = mounted
				return frame
			end, world.root)
			local owned = assert(container)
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
			expect(world.host.isAlive(external)):toBe(false)
			expectClean(world)
		end)

		it("disposes what was mounted there before destroying the target", function()
			local world = Support.world()
			local order: { string } = {}
			local container: Compose.Node? = nil
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				container = frame
				Compose.cleanup(function()
					table.insert(order, "target-scope")
				end)
				world.runtime.mount(function()
					Compose.cleanup(function()
						table.insert(order, "mounted-into-target")
					end)
					return world.create "Text" {}
				end, frame)
				return frame
			end, world.root)
			dispose()
			expect(order):toEqual { "mounted-into-target", "target-scope" }
			expect(world.host.isAlive(assert(container))):toBe(false)
			expectClean(world)
		end)

		it("leaves the target standing when only the mounted child is unmounted", function()
			local world = Support.world()
			local container: Compose.Node?, detach: (() -> ())? = nil, nil
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				container = frame
				detach = mountText(world, frame)
				return frame
			end, world.root)
			local owned = assert(container)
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
			expect(world.host.isAlive(owned)):toBe(false)
			expectClean(world)
		end)

		it("keeps owned custody for a fragment mounted into it", function()
			local world = Support.world()
			local container: Compose.Node? = nil
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				container = frame
				world.runtime.mountFragment(function()
					return { world.create "Text" { Text = "a" }, world.create "Text" { Text = "b" } }
				end, frame)
				return frame
			end, world.root)
			local owned = assert(container)
			expect({ Compose.custodyOf(owned), #world.host.childrenOf(owned) }):toEqual { "owned", 2 }
			dispose()
			expect(world.host.isAlive(owned)):toBe(false)
			expectClean(world)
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
				Compose.cleanup(function()
					table.insert(order, "target-scope")
				end)
				return world.create "Frame" { Name = "Container" }
			end)
			world.runtime.mount(function()
				Compose.cleanup(function()
					table.insert(
						order,
						if world.host.isAlive(container) then "block:target-alive" else "block:target-gone"
					)
				end)
				return world.create "Text" { Text = "inner" }
			end, container)
			Compose.owner.dispose(owner)
			expect(order):toEqual { "block:target-alive", "target-scope" }
			expect(world.host.isAlive(container)):toBe(false)
			expectClean(world)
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
			expect(world.host.isAlive(container)):toBe(false)
			expectClean(world)
		end)

		it("disposes two blocks in one target in reverse mount order", function()
			local world = Support.world()
			local order: { string } = {}
			local container, owner = ownedContainer(world)
			for _, name in { "first", "second" } do
				world.runtime.mount(function()
					Compose.cleanup(function()
						table.insert(order, name)
					end)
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
				Compose.cleanup(function()
					table.insert(
						order,
						if world.host.isAlive(external) then "block:target-alive" else "block:target-gone"
					)
				end)
				return { world.create "Text" { Text = "a" } }
			end, external)
			expect({ Compose.custodyOf(external), #world.host.childrenOf(external) }):toEqual { "adopted", 1 }
			Compose.owner.dispose(owner)
			expect(order):toEqual { "block:target-alive" }
			expect(world.host.isAlive(external)):toBe(false)
			expectClean(world)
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
			expect(function()
				mountText(world, container, "never built")
			end):toThrow "createNode"
			expect({ Compose.custodyOf(container), world.host.isAlive(container), Compose.outstandingMounts() }):toEqual {
				"owned",
				true,
				0,
			}
			expect(world.host.childrenOf(container)):toEqual {}
			world.runtime.mount(function()
				Compose.cleanup(function()
					table.insert(order, "retry")
				end)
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
			expect(function()
				Support.invoke(world.runtime.mount, function()
					return world.create "Text" {}
				end, 7)
			end):toThrow "mount/target-not-a-node"
		end)
	end)

	describe("failure injection", function()
		it("unwinds a failed mount into an owned target and leaves the target intact", function()
			local world = Support.world()
			local container: Compose.Node?, raised = nil, false
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				container = frame
				world.host.failNext "createNode"
				raised = not pcall(mountText, world, frame, "never built")
				return frame
			end, world.root)
			local owned = assert(container)
			expect({ raised, Compose.custodyOf(owned), world.host.isAlive(owned) }):toEqual { true, "owned", true }
			expect(world.host.childrenOf(owned)):toEqual {}
			mountText(world, world.root, "second")()
			dispose()
			expect(world.host.isAlive(owned)):toBe(false)
			expectClean(world)
		end)

		it("unwinds a failed insert into an owned target without demoting it", function()
			local world = Support.world()
			local container: Compose.Node?, raised = nil, false
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				container = frame
				world.host.failNext "insertChild"
				raised = not pcall(function()
					world.runtime.mountFragment(function()
						return { world.create "Text" { Text = "never placed" } }
					end, frame)
				end)
				return frame
			end, world.root)
			local owned = assert(container)
			expect({ raised, Compose.custodyOf(owned) }):toEqual { true, "owned" }
			expect(world.host.childrenOf(owned)):toEqual {}
			dispose()
			expect(world.host.isAlive(owned)):toBe(false)
			expectClean(world)
		end)
	end)
end)

return nil
