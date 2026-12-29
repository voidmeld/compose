--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local TestScene = require "../../test-scene"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function expectLabels(world: Support.World, root: Compose.Node, expected: { string }): { Compose.Node }
	local children = world.host.childrenOf(root)
	local labels: { unknown } = {}
	for index, child in children do
		labels[index] = Compose.labelOf(child)
	end
	expect(#children):toBe(#expected)
	expect(labels):toEqual(expected)
	return children
end
local function mountRefuses(message: string, world: Support.World, build: () -> Compose.Node)
	expect(function()
		world.runtime.mount(build, world.root)
	end):toThrow(message)
end

describe("named constructors", function()
	it("keeps name-first constructors lazy and reusable", function()
		Spec.withMount(function(world)
			local named = world.runtime.constructors.Part "Ground"
			expect(world.host.liveNodes()):toBe(1)
			return world.runtime.constructors.Model { named { Anchored = true }, named {} }
		end, function(world, root, close)
			local children = expectLabels(world, root, { "Ground", "Ground" })
			expect(world.host.propertyOf(children[1], "Anchored")):toBe(true)
			close()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end)
	it("rejects unapplied named constructors in trees and fragments", function()
		local world = Support.world()
		local named = world.create "Part" "Ground"
		mountRefuses("mount/constructor-not-applied", world, function()
			return world.runtime.constructors.Model { named }
		end)
		Support.invalidCall("mount/constructor-not-applied", world.runtime.mountFragment, function()
			return { named }
		end, world.root)
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("shows how to finish a computed name when a builder escapes the mount", function()
		local world, name = Support.world(), "Ground"
		Support.invalidCall("Control(expression) {}", world.runtime.mount, function()
			return world.runtime.constructors.Part(name)
		end, world.root)
		mountRefuses("Part(expression) {}", world, function()
			return world.runtime.constructors.Model { world.runtime.constructors.Part(name) }
		end)
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("caches runtime constructors without allocating nodes", function()
		local world = Support.world()
		local Host = world.runtime.constructors
		expect({ Host.Text == Host.Text, Host.Text == Host.Panel }):toEqual { true, false }
		expect(world.host.liveNodes()):toBe(1)
		expect(function()
			Host.Text {}
		end):toThrow "owner/no-active-owner"
	end)
	it("binds constructor namespaces to separate hosts", function()
		local world, other = Support.world(), TestScene.create()
		local runtime = Compose.createRuntime(other.adapter)
		local first, second = world.runtime.constructors, runtime.constructors
		expect(first.Text == second.Text):toBe(false)
		local disposeFirst, nodeFirst = world.runtime.mount(function()
			return first.Text({ Value = 1 }, "First")
		end, world.root)
		local disposeSecond, nodeSecond = runtime.mount(function()
			return second.Text({ Value = 2 }, "Second")
		end, other.root)
		local firstChildren, secondChildren = world.host.childrenOf(world.root), other.childrenOf(other.root)
		expect({ #firstChildren, firstChildren[1] == nodeFirst }):toEqual { 1, true }
		expect({ #secondChildren, secondChildren[1] == nodeSecond }):toEqual { 1, true }
		disposeFirst()
		expect(other.isAlive(nodeSecond)):toBe(true)
		disposeSecond()
		expect({ world.host.liveNodes(), other.liveNodes() }):toEqual { 1, 1 }
	end)
	it("updates namespace-built nodes and disposes them once", function()
		local value = Compose.cell(1)
		Spec.withMount(function(world)
			return world.runtime.constructors.Text({ Value = value }, "Counter")
		end, function(world, node, close)
			Spec.publish(world, value, 2)
			expect({ world.host.propertyOf(node, "Value"), Compose.labelOf(node) }):toEqual { 2, "Counter" }
			world.host.resetCounts()
			close()
			close()
			expect({ world.host.counts().destroyNode, world.host.isAlive(world.root) }):toEqual { 1, true }
		end)
	end)
	it("unwinds a failed namespace-built tree", function()
		local world = Support.world()
		local Host = world.runtime.constructors
		expect(function()
			world.runtime.mount(function()
				return Host.Panel { Host.Text({}, "Good"), Host.Text({ [Compose.event "Activated"] = 3 }, "Bad") }
			end, world.root)
		end):toThrow()
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("builds the same node the anonymous form does", function()
		local kind = "Part"
		Spec.withMount(function(world)
			return world.create(kind)({ Anchored = true }, "Ground")
		end, function(world, node, close)
			expect({ world.host.kindOf(node), world.host.propertyOf(node, "Anchored") }):toEqual { "Part", true }
			expect({ Compose.labelOf(node), world.host.nameOf(node), Compose.inspect.node(node).label }):toEqual {
				"Ground",
				"Ground",
				"Ground",
			}
			close()
			expect(Compose.labelOf(node)):toBe(nil)
		end)
	end)
	it("leaves an anonymous node with no label", function()
		Spec.withMount(function(world)
			return world.create "Part" {}
		end, function(_, node)
			expect(Compose.labelOf(node)):toBe(nil)
		end)
	end)
	it("keeps the label on a host that cannot name nodes", function()
		Spec.withMount(function(world)
			return world.create "Part"({ Anchored = true }, "Ground")
		end, function(world, node)
			expect({ Compose.labelOf(node), world.host.nameOf(node) }):toEqual { "Ground", nil }
			expect(world.host.propertyOf(node, "Anchored")):toBe(true)
		end, { namesNodes = false })
	end)
	it("lets an explicit Name property win the host property", function()
		Spec.withMount(function(world)
			return world.create "Part"({ Name = "Floor" }, "Ground")
		end, function(world, node)
			expect({ Compose.labelOf(node), world.host.propertyOf(node, "Name") }):toEqual { "Ground", "Floor" }
		end)
	end)
	it("is a label, not a key: duplicates are legal and order is unchanged", function()
		Spec.withMount(function(world)
			local Part = world.create "Part"
			return world.create "Model" { Part({}, "Tree"), Part({}, "Tree"), Part({}, "Rock") }
		end, function(world, root)
			local children = expectLabels(world, root, { "Tree", "Tree", "Rock" })
			expect(children[1] == children[2]):toBe(false)
		end)
	end)
	it("refuses props that are not a table, after a label", function()
		local world = Support.world()
		mountRefuses("props/not-a-table", world, function()
			Support.invoke(world.create "Part", 3, "Ground")
			return world.root
		end)
	end)
	it("refuses a constructor that was never given props", function()
		local world = Support.world()
		mountRefuses("mount/constructor-not-applied", world, function()
			return world.create "Model" { world.create "Part" }
		end)
	end)
	it("leaves nothing behind when the host's naming raises", function()
		local world, escaped: Compose.Node? = Support.world(), nil
		local before, tracked = world.host.liveNodes(), Compose.inspect.snapshot().trackedNodes
		world.host.failNext "setName"
		local ok = pcall(world.runtime.mount, function()
			local node = world.create "Part"({}, "Ground")
			escaped = node
			return node
		end, world.root)
		expect({ ok, world.host.liveNodes(), escaped == nil }):toEqual { false, before, true }
		expect(Compose.inspect.snapshot().trackedNodes):toBe(tracked)
	end)
end)

return nil
