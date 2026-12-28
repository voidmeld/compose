--!strict

local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("keyed after a render failure", function()
	for _, ordered in { false, true } do
		for _, nextKeys in { { "a", "c", "d" }, { "d", "c", "a" }, { "e", "c", "d" } } do
			it(
				("repairs survivor indices with ordered=%s and next=%s"):format(
					tostring(ordered),
					table.concat(nextKeys, ",")
				),
				function()
					local world = Support.world { ordersChildren = ordered }
					local failing: { [string]: boolean } = { x = true }
					local dispose, root, list = List.mount(world, List.items(), failing)
					expect(function()
						list:set(List.items("a", "x", "c", "d"))
					end):toThrow "row render exploded for x"
					local before = Support.nodesByKey(world, root)
					list:set(List.items(table.unpack(nextKeys)))
					world.settle()
					local after = Support.nodesByKey(world, root)
					for index, key in nextKeys do
						expect(world.host.propertyOf(after[key], "Order")):toBe(index)
						if before[key] ~= nil then
							expect(after[key]):toBe(before[key])
						end
					end
					list:set(List.items("d", "c", "a"))
					world.settle()
					after = Support.nodesByKey(world, root)
					for index, key in { "d", "c", "a" } do
						expect(world.host.propertyOf(after[key], "Order")):toBe(index)
					end
					dispose()
					expect(world.host.leaked()):toEqual { "Root#1" }
				end
			)
		end
	end

	it("finishes independent rows before reporting a failed factory", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { c = true }
		local dispose, root, list = List.mount(world, List.items("a", "b"), failing)
		local before = Support.nodesByKey(world, root)
		expect(function()
			list:set(List.items("d", "c", "a", "e"))
		end):toThrow "row render exploded for c"
		expect(Support.idsOf(world, root)):toEqual { "d", "a", "e" }
		expect(Support.nodesByKey(world, root).a):toBe(before.a)
		list:set(List.items())
		expect(Support.idsOf(world, root)):toEqual {}
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("continues reordering around multiple failed factories and reports each failure", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { x = true, y = true }
		local dispose, root, list = List.mount(world, List.items("a", "b", "c"), failing)
		local before = Support.nodesByKey(world, root)
		local ok, err = pcall(function()
			list:set(List.items("d", "x", "c", "y", "a", "b", "e"))
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "row render exploded for x"
		expect(tostring(err)):toContain "row render exploded for y"
		expect(Support.idsOf(world, root)):toEqual { "d", "c", "a", "b", "e" }
		expect(Support.nodesByKey(world, root).a):toBe(before.a)
		expect(Support.nodesByKey(world, root).b):toBe(before.b)
		expect(Support.nodesByKey(world, root).c):toBe(before.c)
		failing.x = false
		failing.y = false
		list:set(List.items("d", "x", "c", "y", "a", "b", "e"))
		expect(Support.idsOf(world, root)):toEqual { "d", "x", "c", "y", "a", "b", "e" }
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("retries a failed prefix addition without remounting successful rows", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { c = true }
		local dispose, root, list = List.mount(world, List.items("a", "b"), failing)
		local before = Support.nodesByKey(world, root)
		expect(function()
			list:set(List.items("d", "c", "a"))
		end):toThrow "row render exploded for c"
		local partial = Support.nodesByKey(world, root)
		failing.c = false
		list:set(List.items("d", "c", "a"))
		expect(Support.idsOf(world, root)):toEqual { "d", "c", "a" }
		expect(Support.nodesByKey(world, root).a):toBe(before.a)
		expect(Support.nodesByKey(world, root).d):toBe(partial.d)
		list:set(List.items())
		expect(Support.idsOf(world, root)):toEqual {}
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("clears unordered survivors after a mixed reorder and failed insertion", function()
		local world = Support.world { ordersChildren = false }
		local failing: { [string]: boolean } = { e = true }
		local dispose, root, list = List.mount(world, List.items("a", "b", "c"), failing)
		expect(function()
			list:set(List.items("c", "d", "e", "a"))
		end):toThrow "row render exploded for e"
		list:set(List.items())
		expect(Support.idsOf(world, root)):toEqual {}
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("clears retained rows after a new prefix row succeeds and the next factory fails", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { c = true }
		local dispose, root, list = List.mount(world, List.items("a", "b"), failing)
		local before = Support.nodesByKey(world, root)
		expect(function()
			list:set(List.items("d", "c", "a"))
		end):toThrow "row render exploded for c"
		expect(world.host.isAlive(before.a)):toBe(true)
		list:set(List.items())
		expect(Support.idsOf(world, root)):toEqual {}
		expect(world.host.isAlive(before.a)):toBe(false)
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("recovers fully when the failed key is later removed, then re-added", function()
		local world = Support.world()
		local failing: { [string]: boolean } = {}
		local dispose, root, list = List.mount(world, List.items("a", "b", "c"), failing)
		local before = Support.nodesByKey(world, root)
		local liveBefore = world.host.liveNodes()
		world.host.resetCounts()

		failing.d = true
		local ok, err: unknown = pcall(function()
			list:set(List.items("a", "b", "c", "d"))
			world.settle()
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "row render exploded for d"
		expect(Support.idsOf(world, root)):toEqual { "a", "b", "c" }
		expect(world.host.liveNodes()):toBe(liveBefore)
		expect(world.host.counts().destroyNode):toBe(0)
		local held = Support.nodesByKey(world, root)
		expect(held.a):toBe(before.a)
		expect(held.b):toBe(before.b)
		expect(held.c):toBe(before.c)

		list:set(List.items("a", "c"))
		world.settle()
		expect(Support.idsOf(world, root)):toEqual { "a", "c" }
		expect(world.host.isAlive(before.b)):toBe(false)
		expect(Support.nodesByKey(world, root).a):toBe(before.a)
		expect(Support.nodesByKey(world, root).c):toBe(before.c)

		failing.d = false
		list:set(List.items("a", "c", "d"))
		world.settle()
		expect(Support.idsOf(world, root)):toEqual { "a", "c", "d" }

		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("applies a reorder of the survivors after a failed addition", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { d = true }
		local dispose, root, list = List.mount(world, List.items("a", "b", "c"), failing)
		local before = Support.nodesByKey(world, root)

		local ok = pcall(function()
			list:set(List.items("a", "b", "c", "d"))
			world.settle()
		end)
		expect(ok):toBe(false)
		expect(Support.idsOf(world, root)):toEqual { "a", "b", "c" }

		list:set(List.items("c", "a", "b"))
		world.settle()
		expect(Support.idsOf(world, root)):toEqual { "c", "a", "b" }
		local after = Support.nodesByKey(world, root)
		expect(after.a):toBe(before.a)
		expect(after.b):toBe(before.b)
		expect(after.c):toBe(before.c)

		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("survives an update that removes one key while another key's render raises", function()
		local world = Support.world()
		local failing: { [string]: boolean } = {}
		local dispose, root, list = List.mount(world, List.items("a", "b", "c"), failing)
		local before = Support.nodesByKey(world, root)

		failing.e = true
		local ok, err: unknown = pcall(function()
			list:set(List.items("a", "c", "e"))
			world.settle()
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "row render exploded for e"

		local held = Support.nodesByKey(world, root)
		expect(held.a):toBe(before.a)
		expect(held.c):toBe(before.c)
		expect(held.e):toBe(nil)

		list:set(List.items("a", "c"))
		world.settle()
		expect(Support.idsOf(world, root)):toEqual { "a", "c" }

		failing.e = false
		list:set(List.items("a", "c", "e"))
		world.settle()
		expect(Support.idsOf(world, root)):toEqual { "a", "c", "e" }

		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("unwinds a failure at initial mount and mounts cleanly on retry", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { d = true }

		local ok, err: unknown = pcall(function()
			List.mount(world, List.items("a", "b", "c", "d"), failing)
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "row render exploded for d"
		expect(world.host.liveNodes()):toBe(1)

		failing.d = false
		local dispose, root = List.mount(world, List.items("a", "b", "c", "d"), failing)
		expect(Support.idsOf(world, root)):toEqual { "a", "b", "c", "d" }
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)
end)

return nil
