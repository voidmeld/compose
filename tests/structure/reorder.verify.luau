--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Item = List.Item
local world: Support.World

local function numbered(count: number): { Item }
	return List.numbered(count, "k")
end
local function generator(seed: number): () -> number
	local state = seed % 4294967296
	return function(): number
		state = (state * 1664525 + 1013904223) % 4294967296
		return state
	end
end
local function shuffled(list: { Item }, next: () -> number): { Item }
	local result = table.clone(list)
	for index = #result, 2, -1 do
		local swap = (next() % index) + 1
		result[index], result[swap] = result[swap], result[index]
	end
	return result
end
local function mountList(initial: { Item })
	local list = Compose.cell(initial)
	local dispose, root = List.frame(world, function()
		return Compose.keyed { from = Support.readOf(list), render = List.idRow(world, "Row"), key = List.idOf }
	end)
	local set = List.setter(world, list)
	local function nodes(): { [string]: Compose.Node }
		return Support.nodesByKey(world, root)
	end
	local function apply(following: { Item })
		set(following)
		local wanted: { string } = {}
		for index, item in following do
			wanted[index] = item.id
		end
		expect(Support.idsOf(world, root)):toEqual(wanted)
	end
	local function arrange(following: { Item })
		local before = nodes()
		world.host.resetCounts()
		apply(following)
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
		expect(List.keptAll(before, nodes())):toBe(true)
	end
	return { dispose = dispose, root = root, set = set, nodes = nodes, apply = apply, arrange = arrange }
end
local function finish(dispose: () -> ())
	dispose()
	expect(world.host.leaked()):toEqual { "Root#1" }
end

describe("keyed reordering under permutations", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("keeps order and identity through random permutations, without a single rebuild", function()
		for seed = 1, 5 do
			world = Support.world()
			local next, current = generator(seed * 7919), numbered(24)
			local list = mountList(current)
			for _ = 1, 8 do
				current = shuffled(current, next)
				list.arrange(current)
			end
			finish(list.dispose)
		end
	end)
	it("keeps identity through permutations mixed with churn", function()
		local next, current, population = generator(99991), numbered(12), 12
		local list = mountList(numbered(12))
		for _ = 1, 10 do
			local before, mutated = list.nodes(), table.clone(current)
			for _ = 1, 2 do
				table.remove(mutated, (next() % #mutated) + 1)
			end
			for _ = 1, 2 do
				population += 1
				table.insert(mutated, { id = "k" .. population })
			end
			current = shuffled(mutated, next)
			list.apply(current)
			for key, node in list.nodes() do
				expect(before[key] == nil or before[key] == node):toBe(true)
			end
		end
		finish(list.dispose)
	end)
	describe("edge shapes", function()
		it("grows from empty to many", function()
			local list = mountList {}
			expect(Support.idsOf(world, list.root)):toEqual {}
			list.apply(numbered(8))
			list.dispose()
		end)
		it("shrinks from many to empty and destroys every row", function()
			local list = mountList(numbered(8))
			local rows = world.host.childrenOf(list.root)
			list.apply {}
			for _, row in rows do
				expect(world.host.isAlive(row)):toBe(false)
			end
			finish(list.dispose)
		end)
		it("replaces every key wholesale", function()
			local list = mountList(numbered(6))
			local before = world.host.childrenOf(list.root)
			list.apply(List.numbered(6, "fresh"))
			for _, old in before do
				expect(world.host.isAlive(old)):toBe(false)
			end
			list.dispose()
		end)
		it("performs a single move without touching identity", function()
			local list, moved = mountList(numbered(10)), numbered(10)
			table.insert(moved, 4, assert(table.remove(moved, 9)))
			list.arrange(moved)
			list.dispose()
		end)
		it("reverses, which defeats a diff whose increasing-run logic is inverted", function()
			local list, flipped: { Item } = mountList(numbered(16)), {}
			for index = 16, 1, -1 do
				table.insert(flipped, { id = "k" .. index })
			end
			list.arrange(flipped)
			list.dispose()
		end)
		it("rejects a duplicate key introduced by an update, not only at mount", function()
			local list = mountList(numbered(3))
			Support.invalidCall("duplicate-key", list.set, List.words "k1 k2 k1")
			list.dispose()
		end)
		it("handles a permutation of two", function()
			local list = mountList(numbered(2))
			list.arrange(List.words "k2 k1")
			list.dispose()
		end)
	end)
end)

return nil
