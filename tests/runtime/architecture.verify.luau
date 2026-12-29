--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

describe("component architecture", function()
	it("gives each instance of a component its own state", function()
		local bumps: { () -> () } = {}
		Spec.withMount(function(world)
			local function Counter()
				local count = Compose.cell(0)
				local function bump()
					count:set(count:peek() + 1)
				end
				table.insert(bumps, bump)
				return world.create "Frame" { Value = Support.readOf(count), OnBump = Compose.static(bump) }
			end
			return world.create "Model" { Counter(), Counter() }
		end, function(world, root)
			local children = world.host.childrenOf(root)
			expect(world.host.propertyOf(children[1], "OnBump")):toBe(bumps[1])
			bumps[1]()
			world.settle()
			expect({
				world.host.propertyOf(children[1], "Value"),
				world.host.propertyOf(children[2], "Value"),
			}):toEqual { 1, 0 }
		end)
	end)
	it("builds a constructor once and reuses it across invocations", function()
		local seen: { unknown } = {}
		Spec.withMount(function(world)
			local Frame = world.create "Frame"
			local function Leaf()
				table.insert(seen, Frame)
				return Frame {}
			end
			return world.create "Model" { Leaf(), Leaf(), Leaf() }
		end, function()
			expect({ #seen, seen[1] == seen[2], seen[2] == seen[3] }):toEqual { 3, true, true }
		end)
	end)
	it("gives a component's nodes to the owner it was built under", function()
		local before = 0
		Spec.withMount(function(world)
			before = world.host.liveNodes()
			local Frame = world.create "Frame"
			return world.create "Model" { Frame {}, Frame {} }
		end, function(world, _, close)
			expect(world.host.liveNodes()):toBe(before + 3)
			close()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)
	it("does not give a self-mounted subtree to the tree that contains it", function()
		local nested: (() -> ())? = nil
		Spec.withMount(function(world)
			local shell = world.create "Model" {}
			nested = world.runtime.mount(function()
				return world.create "Frame" {}
			end, shell)
			return shell
		end, function(world, _, close)
			local before = world.host.liveNodes()
			close()
			expect(world.host.liveNodes() < before):toBe(true)
			Support.required(nested)()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end)
	it("releases every subscription a component made through the runtime", function()
		Spec.withMount(function(world)
			world.host.declareEvent("Frame", "Activated")
			return world.create "Frame" { [Compose.event "Activated"] = function() end }
		end, function(world, root, close)
			expect(world.host.handlerCount(root, "Activated")):toBe(1)
			close()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end)
end)

return nil
