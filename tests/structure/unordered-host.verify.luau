--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local TestScene = require "../../test-scene"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

type Row = { id: number, label: string }

local function rows(ids: { number }): { Row }
	local made: { Row } = {}
	for index, id in ids do
		made[index] = { id = id, label = ("row-%d"):format(id) }
	end
	return made
end
local function mountRows(options: TestScene.Options, initial: { number })
	local world, list = Support.world(options), Compose.cell(rows(initial))
	local seenIndex: { [number]: number } = {}
	local dispose, frame = List.frame(world, function()
		return Compose.keyed {
			from = Support.readOf(list),
			render = function(value: Compose.ReadOnlyValue<Row>, index: Compose.ReadOnlyValue<number>, key: number)
				return world.create "Row" {
					Label = function()
						return Compose.sample(value).label
					end,
					Order = function(use)
						local at = use(index)
						seenIndex[key] = at
						return at
					end,
				}
			end,
			key = function(row: Row)
				return row.id
			end,
		}
	end)
	local write = List.setter(world, list)
	return world, function(ids: { number })
		write(rows(ids))
	end, dispose, seenIndex, frame
end

describe("a host that cannot order children", function()
	it("validates identity permutations before writing indexes and recovers after a duplicate", function()
		local world = Support.world { ordersChildren = false }
		local a, b, c, d = {}, {}, {}, {}
		local list = Compose.cell { a, b, c, d }
		local positions: { [{}]: Compose.ReadOnlyValue<number> } = {}
		local dispose = List.frame(world, function()
			return Compose.keyed {
				from = list,
				render = function(value: Compose.ReadOnlyValue<{}>, index: Compose.ReadOnlyValue<number>)
					positions[value:peek()] = index
					return world.create "Row" { Order = index }
				end,
			}
		end)
		world.host.resetCounts()
		expect(function()
			list:set { c, b, a, b }
		end):toThrow "structure/duplicate-key"
		expect(world.host.counts().setProperty):toBe(0)
		list:set { c, b, d, a }
		local seen = { positions[a]:peek(), positions[b]:peek(), positions[c]:peek(), positions[d]:peek() }
		expect(seen):toEqual { 4, 2, 1, 3 }
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
		list:set { b, {}, a, c }
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 1, 1 }
		dispose()
	end)
	Test.beforeEach(function()
		Compose.__resetForTests()
	end)
	it("accepts a renderer with no moveChild", function()
		local world = Support.world { ordersChildren = false }
		expect(world.runtime).never:toBe(nil)
		local dispose = world.runtime.mount(function()
			return world.create "Frame" {}
		end, world.root)
		expect(#world.host.childrenOf(world.root)):toBe(1)
		dispose()
	end)
	it("still rejects a renderer missing a method that is not optional", function()
		local function noop() end
		Support.invalidCall("removeChild", Compose.createRuntime, {
			name = "broken",
			render = {
				createNode = function()
					return {}
				end,
				setProperty = noop,
				clearProperty = noop,
				insertChild = noop,
				destroyNode = noop,
			},
		})
	end)
	it("reverses without asking the host to move anything", function()
		local world, set, dispose, _, frame = mountRows({ ordersChildren = false }, { 1, 2, 3, 4, 5 })
		local before = world.host.childrenOf(frame)
		world.host.resetCounts()
		set { 5, 4, 3, 2, 1 }
		local counts = List.counts(world, "moveChild", "createNode", "destroyNode", "insertChild", "removeChild")
		expect(counts):toEqual { 0, 0, 0, 0, 0 }
		local after = world.host.childrenOf(frame)
		expect({ #after, List.kept(before, after, 1, 2, 3, 4, 5) }):toEqual { 5, true }
		dispose()
	end)
	it("keeps each row's reactive index correct through a reversal", function()
		local _, set, dispose, seenIndex = mountRows({ ordersChildren = false }, { 1, 2, 3, 4, 5 })
		expect(seenIndex):toEqual { 1, 2, 3, 4, 5 }
		set { 5, 4, 3, 2, 1 }
		expect(seenIndex):toEqual { 5, 4, 3, 2, 1 }
		set { 3, 1, 5 }
		expect({ seenIndex[3], seenIndex[1], seenIndex[5] }):toEqual { 1, 2, 3 }
		dispose()
	end)
	it("adds, removes, and reuses the right rows", function()
		local world, set, dispose, _, frame = mountRows({ ordersChildren = false }, { 1, 2, 3 })
		local rowTwo = world.host.childrenOf(frame)[2]
		for _, step in { { ids = { 1, 2, 3, 4 }, counts = { 1, 0 } }, { ids = { 2, 4 }, counts = { 0, 2 } } } do
			world.host.resetCounts()
			set(step.ids)
			expect(List.counts(world, "createNode", "destroyNode")):toEqual(step.counts)
		end
		expect({ world.host.isAlive(rowTwo), #world.host.childrenOf(frame) }):toEqual { true, 2 }
		dispose()
	end)
	it("destroys every row on disposal, leaving the borrowed root standing", function()
		local world, set, dispose, _, frame = mountRows({ ordersChildren = false }, { 1, 2, 3, 4 })
		local made = world.host.childrenOf(frame)
		set { 4, 3, 2, 1 }
		dispose()
		for _, node in made do
			expect(world.host.isAlive(node)):toBe(false)
		end
		expect({ world.host.isAlive(world.root), #world.host.childrenOf(world.root) }):toEqual { true, 0 }
	end)
	it("produces the same rows an ordering host produces, with the same reactive indexes", function()
		local function run(options: TestScene.Options)
			local world, set, dispose, seenIndex, frame = mountRows(options, { 1, 2, 3, 4, 5, 6 })
			for _, step in { { 6, 5, 4, 3, 2, 1 }, { 3, 6, 1 }, { 1, 2, 3, 7, 8 }, { 8, 7, 3, 2, 1 } } do
				set(step)
			end
			local indexes, arranged: { unknown } = table.clone(seenIndex), {}
			for position, child in world.host.childrenOf(frame) do
				arranged[position] = world.host.propertyOf(child, "Order")
			end
			dispose()
			return indexes, #arranged, arranged
		end
		local orderingIndexes, orderingHeld, arranged = run {}
		local plainIndexes, plainHeld = run { ordersChildren = false }
		expect(plainIndexes):toEqual(orderingIndexes)
		expect({ plainHeld, orderingHeld }):toEqual { 5, 5 }
		expect(arranged):toEqual { 1, 2, 3, 4, 5 }
	end)
	it("costs the same whether or not the arrangement is skipped, in host writes", function()
		local function trace(options: TestScene.Options): { number }
			local world, set, dispose = mountRows(options, { 1, 2, 3, 4, 5, 6, 7, 8 })
			world.host.resetCounts()
			set { 8, 1, 7, 2, 6, 3, 5, 4 }
			set { 4, 5, 3, 6, 2, 7, 1, 8 }
			set { 1, 2, 3 }
			local writes = List.counts(world, "createNode", "destroyNode", "setProperty", "insertChild", "removeChild")
			dispose()
			return writes
		end
		expect(trace { ordersChildren = false }):toEqual(trace {})
	end)
end)

return nil
