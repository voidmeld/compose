--!strict

local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local expectClean, mountKind, tally, worldWith = Spec.expectClean, Spec.mountKind, Support.tally, Spec.worldWith

local function expectDetached(world: Support.World, node: Compose.Node, custody: string?)
	expect({ world.host.isAlive(node), world.host.parentOf(node) }):toEqual { true, nil }
	if custody ~= nil then
		expect(Compose.custodyOf(node)):toBe(custody)
	end
end

local function ownedNode(runtime: Compose.Runtime, kind: string): (Compose.Owner, Compose.Node)
	local owner = Compose.createOwner(runtime.reactor)
	return owner, Compose.withOwner(owner, function()
		return runtime.create(kind) {}
	end)
end

local function expectBuildFails(owner: Compose.Owner, build: () -> Compose.Node)
	expect(function()
		Compose.withOwner(owner, build)
	end):toThrow()
end

describe("ownership", function()
	describe("custody", function()
		it("destroys what it created", function()
			local world = Support.world()
			local dispose, node = mountKind(world, "Frame")
			expect(Compose.custodyOf(node)):toBe "owned"
			dispose()
			expect(world.host.isAlive(node)):toBe(false)
			expectClean(world)
		end)

		it("never destroys a node it did not create", function()
			local world, external = worldWith "External"
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				world.runtime.borrow(external)
				return frame
			end, world.root)

			dispose()
			expect({ world.host.isAlive(external), Compose.custodyOf(external) }):toEqual { true, "borrowed" }
		end)

		it("treats an unknown node as borrowed", function()
			local _, stranger = worldWith "Stranger"
			expect(Compose.custodyOf(stranger)):toBe "borrowed"
		end)

		it("preserves borrowed static children when their containing owner ends", function()
			local world, external = worldWith "External"
			local dispose = mountKind(world, "Frame", { external })
			dispose()
			expectDetached(world, external, "borrowed")
		end)

		it("lets parent destruction release static children from the ending owner", function()
			local world = Support.world()
			local dispose = world.runtime.mount(function()
				local children: { Compose.Node } = {}
				for _ = 1, 100 do
					table.insert(children, world.create "Row" {})
				end
				return world.create "Frame"(children)
			end, world.root)
			world.host.resetCounts()
			dispose()
			expect(world.host.counts().removeChild):toBe(1)
			expectClean(world)
		end)

		it("preserves static children owned by another owner", function()
			local world = Support.world()
			local original, child = ownedNode(world.runtime, "Row")
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { child, world.create "Row" {} }
			end, world.root)
			dispose()
			expectDetached(world, child, "owned")
			Compose.owner.dispose(original)
			expectClean(world)
		end)

		it("keeps owner identities distinct across runtimes after earlier owners end", function()
			local world = Support.world()
			local other = Compose.createRuntime(world.host.adapter)
			local first = ownedNode(world.runtime, "Earlier")
			Compose.owner.dispose(first)
			local original, child = ownedNode(other, "External")
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { world.create "Row" { child } }
			end, world.root)
			dispose()
			expectDetached(world, child, "owned")
			Compose.owner.dispose(original)
			other:dispose()
			expectClean(world)
		end)

		it("releases protected descendants before destroying a static ancestor", function()
			for _, dynamic in { false, true } do
				local world, external = worldWith "External"
				local dispose = world.runtime.mount(function()
					local content = if dynamic
						then world.create "Content" {
							Compose.show(Compose.cell(true), function()
								return external
							end),
						}
						else world.create "Content" { external }
					return world.create "Frame" { world.create "Row" { content } }
				end, world.root)
				dispose()
				expectDetached(world, external)
				expect(world.host.liveNodes()):toBe(2)
			end
		end)

		it("detaches same-owner static children when their parent build fails", function()
			local world = Support.world()
			local owner, child = ownedNode(world.runtime, "Row")
			world.host.failNext("insertChild", 1)
			expectBuildFails(owner, function()
				return world.create "Frame" { child, world.create "Row" {} }
			end)
			expectDetached(world, child)
			Compose.owner.dispose(owner)
			expectClean(world)
		end)

		it("preserves an earlier child borrowed while its new parent build fails", function()
			local world = Support.world()
			local owner, child = ownedNode(world.runtime, "Row")
			expectBuildFails(owner, function()
				return world.create "Frame" {
					child,
					function(_mountPoint: Compose.MountPoint)
						world.runtime.borrow(child)
					end,
					false,
				}
			end)
			expectDetached(world, child, "borrowed")
			Compose.owner.dispose(owner)
			expect(world.host.isAlive(child)):toBe(true)
			world.host.adapter.render.destroyNode(child)
			expectClean(world)
		end)

		it("continues unwinding earlier same-owner children after a detach failure", function()
			local world = Support.world()
			local owner = Compose.createOwner(world.runtime.reactor)
			local first, second = Compose.withOwner(owner, function()
				return world.create "First" {}, world.create "Second" {}
			end)
			world.host.failNext "removeChild"
			expectBuildFails(owner, function()
				return world.create "Frame" { first, second, false }
			end)
			expectDetached(world, first)
			Compose.owner.dispose(owner)
			expectClean(world)
		end)

		it("continues releasing static attachments after one detachment fails", function()
			local world = Support.world()
			local first, second = world.host.makeNode "First", world.host.makeNode "Second"
			local dispose = mountKind(world, "Frame", { first, second })
			world.host.resetCounts()
			world.host.failNext("removeChild", 1)
			expect(dispose):toThrow()
			expectDetached(world, first)
			expect(world.host.counts().removeChild):toBe(2)
		end)

		it("preserves a newer parent when an old static attachment ends", function()
			local world, external = worldWith "External"
			local disposeFirst = mountKind(world, "Frame", { external })
			local disposeSecond, second = mountKind(world, "Frame", { external })
			disposeFirst()
			expect(world.host.parentOf(external)):toBe(second)
			expect(world.host.childrenOf(second)):toEqual { external }
			disposeSecond()
			expectDetached(world, external)
		end)

		it("preserves borrowed children when a later property or child insertion fails", function()
			local world, external = worldWith "External"
			world.host.failNext("insertChild", 1)
			expect(function()
				world.runtime.mount(function()
					return world.create "Frame" { external, world.create "Row" {} }
				end, world.root)
			end):toThrow()
			expectDetached(world, external)
			expect(world.host.liveNodes()):toBe(2)
		end)

		it("destroys an adopted node exactly once", function()
			local world, external = worldWith "External"
			local dispose = world.runtime.mount(function()
				expect(world.runtime.adopt(external)):toBe(external)
				return world.create "Frame" {}
			end, world.root)

			expect(Compose.custodyOf(external)):toBe "adopted"
			dispose()
			expect({ world.host.isAlive(external), world.host.counts().destroyNode }):toEqual { false, 2 }
		end)

		it("immediately destroys a late result adopted through its ended owner's callback", function()
			local world = Support.world()
			local owner = Compose.createOwner(world.runtime.reactor)
			local receive = Compose.withOwner(owner, function()
				return Compose.bindOwner(function(node: Compose.Node)
					return world.runtime.adopt(node)
				end)
			end)
			Compose.owner.dispose(owner)
			local result = world.host.makeNode "LateResult"
			world.host.resetCounts()
			expect(receive(result)):toBe(result)
			expect({ world.host.isAlive(result), world.host.counts().destroyNode }):toEqual { false, 1 }
			Compose.owner.dispose(owner)
			expect({ world.host.counts().destroyNode, world.host.liveNodes() }):toEqual { 1, 1 }
		end)

		it("refuses to adopt a node it already owns", function()
			local world = Support.world()
			Support.invalidCall("owner/already-owned", world.runtime.mount, function()
				local frame = world.create "Frame" {}
				world.runtime.adopt(frame)
				return frame
			end, world.root)
		end)

		it("clears properties it wrote onto a borrowed node", function()
			local world, external = worldWith("External", "Poked")
			local tint = Compose.cell "red"
			local pokes, poke = tally()
			local dispose = world.runtime.mount(function()
				world.runtime.decorate(external, { Tint = Support.readOf(tint), Label = "static", Poked = poke })
				return world.create "Frame" {}
			end, world.root)
			expect(world.host.propertyOf(external, "Tint")):toBe "red"
			Spec.publish(world, tint, "blue")
			expect(world.host.propertyOf(external, "Tint")):toBe "blue"
			world.host.dispatch(external, "Poked")
			expect(pokes.count):toBe(1)

			dispose()
			expect(world.host.isAlive(external)):toBe(true)
			expect(world.host.propertyOf(external, "Tint")):toBeNil()
			expect(world.host.propertyOf(external, "Label")):toBeNil()
			world.host.dispatch(external, "Poked")
			expect({ pokes.count, world.host.liveSubscriptions() }):toEqual { 1, 0 }
		end)

		it("keeps no owner for a decoration that holds nothing", function()
			local world = Support.world()
			world.host.declareEvent("Frame", "Poked")
			local owner = Compose.createOwner(world.runtime.reactor)
			local pokes, poke = tally()
			local frame = Compose.withOwner(owner, function()
				local made = world.create "Frame" {}
				local held = Compose.owner.size(owner)
				world.runtime.decorate(made, { Label = "static", Tint = "red" })
				expect(Compose.owner.size(owner)):toBe(held)
				world.runtime.decorate(made, { Poked = poke })
				expect(Compose.owner.size(owner)):toBe(held + 1)
				return made
			end)
			expect(world.host.propertyOf(frame, "Label")):toBe "static"
			expect(world.host.propertyOf(frame, "Tint")):toBe "red"
			world.host.dispatch(frame, "Poked")
			expect(pokes.count):toBe(1)
			Compose.owner.dispose(owner)
			expect({ world.host.isAlive(frame), world.host.liveSubscriptions() }):toEqual { false, 0 }
		end)

		it("mounts one nested node with one insertion and removes it when the mount ends", function()
			local world = Support.world()
			local nested: { stop: () -> (), node: Compose.Node }? = nil
			local dispose, holder = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				world.host.resetCounts()
				local stop, node = world.runtime.mount(function()
					return world.create "Row" {}
				end, frame)
				nested = { stop = stop, node = node }
				expect(world.host.counts().insertChild):toBe(1)
				return frame
			end, world.root)
			local inner = Support.required(nested)
			expect(world.host.parentOf(inner.node)):toBe(holder)
			world.host.resetCounts()
			inner.stop()
			inner.stop()
			expect(world.host.counts().removeChild):toBe(1)
			expect({ world.host.isAlive(inner.node), world.host.isAlive(holder) }):toEqual { false, true }
			dispose()
			expectClean(world)
		end)

		it("keeps a nested mount that returns no node or several nodes", function()
			local world = Support.world()
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				local _, none = Support.invoke(world.runtime.mount, function()
					return nil
				end, frame)
				expect(none):toBeNil()
				Support.invoke(world.runtime.mount, function()
					return world.create "Row" {}, world.create "Row" {}
				end, frame)
				expect(#world.host.childrenOf(frame)):toBe(2)
				Support.invalidCall("mount/not-a-node", world.runtime.mount, function()
					return 5
				end, frame)
				expect(#world.host.childrenOf(frame)):toBe(2)
				return frame
			end, world.root)
			dispose()
			expectClean(world)
		end)

		it("refuses to add children through decorate", function()
			local world, external = worldWith "External"
			Support.invalidCall("props/decorate-has-children", world.runtime.mount, function()
				world.runtime.decorate(external, { world.create "Text" {} })
				return world.create "Frame" {}
			end, world.root)
		end)
	end)
end)

return nil
