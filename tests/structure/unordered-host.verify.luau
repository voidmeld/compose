--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local TestScene = require "../../test-scene"
local Test = require "../harness"

local function numberValue(value: unknown, ...: unknown): number
	assert(type(value) == "number")
	return value
end

local describe, it, expect = Test.describe, Test.it, Test.expect

type Row = { id: number, label: string }

local function rows(ids: { number }): { Row }
	local allocateMade: (number, Row?) -> { Row } = table.create
	local made: { Row } = allocateMade(#ids)
	for index, id in ids do
		made[index] = { id = id, label = ("row-%d"):format(id) }
	end
	return made
end

local function mountRows(options: TestScene.Options, initial: { number })
	local world = Support.world(options)
	local list = Compose.cell(rows(initial))
	local seenIndex: { [number]: number } = {}
	local dispose = world.runtime.mount(function()
		return world.create "Frame" {
			Compose.keyed {
				from = function(use: Compose.Use)
					return use(list)
				end,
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
			},
		}
	end, world.root)
	local function set(ids: { number })
		list:set(rows(ids))
		world.settle()
	end
	return world, set, dispose, seenIndex
end

local function idsUnder(world: Support.World, frame: Compose.Node): { number }
	local found: { number } = {}
	for _, child in world.host.childrenOf(frame) do
		table.insert(found, numberValue(world.host.propertyOf(child, "Order")))
	end
	return found
end

describe("a host that cannot order children", function()
	it("validates identity permutations before writing indexes and recovers after a duplicate", function()
		local world = Support.world { ordersChildren = false }
		local a, b, c, d = {}, {}, {}, {}
		local list = Compose.cell { a, b, c, d }
		local positions: { [{}]: Compose.ReadOnlyValue<number> } = {}
		local dispose = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.keyed {
					from = list,
					render = function(value: Compose.ReadOnlyValue<{}>, index: Compose.ReadOnlyValue<number>)
						positions[value:peek()] = index
						return world.create "Row" { Order = index }
					end,
				},
			}
		end, world.root)
		world.host.resetCounts()
		expect(function()
			list:set { c, b, a, b }
		end):toThrow "structure/duplicate-key"
		expect(world.host.counts().setProperty):toBe(0)
		list:set { c, b, d, a }
		expect({ positions[a]:peek(), positions[b]:peek(), positions[c]:peek(), positions[d]:peek() }):toEqual {
			4,
			2,
			1,
			3,
		}
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().destroyNode):toBe(0)
		list:set { b, {}, a, c }
		expect(world.host.counts().createNode):toBe(1)
		expect(world.host.counts().destroyNode):toBe(1)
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
		expect(function()
			Support.invoke(Compose.createRuntime, {
				name = "broken",
				render = {
					createNode = function()
						return {}
					end,
					setProperty = function() end,
					clearProperty = function() end,
					insertChild = function() end,

					destroyNode = function() end,
				},
			})
		end):toThrow "removeChild"
	end)

	it("reverses without asking the host to move anything", function()
		local world, set, dispose = mountRows({ ordersChildren = false }, { 1, 2, 3, 4, 5 })
		local frame = world.host.childrenOf(world.root)[1]
		local before = world.host.childrenOf(frame)

		world.host.resetCounts()
		set { 5, 4, 3, 2, 1 }

		local counts = world.host.counts()
		expect(counts.moveChild):toBe(0)
		expect(counts.createNode):toBe(0)
		expect(counts.destroyNode):toBe(0)
		expect(counts.insertChild):toBe(0)
		expect(counts.removeChild):toBe(0)

		local after = world.host.childrenOf(frame)
		expect(#after):toBe(5)
		for index = 1, 5 do
			expect(after[index]):toBe(before[index])
		end
		dispose()
	end)

	it("keeps each row's reactive index correct through a reversal", function()
		local _world, set, dispose, seenIndex = mountRows({ ordersChildren = false }, { 1, 2, 3, 4, 5 })
		expect(seenIndex):toEqual { [1] = 1, [2] = 2, [3] = 3, [4] = 4, [5] = 5 }

		set { 5, 4, 3, 2, 1 }
		expect(seenIndex):toEqual { [1] = 5, [2] = 4, [3] = 3, [4] = 2, [5] = 1 }

		set { 3, 1, 5 }
		expect(seenIndex[3]):toBe(1)
		expect(seenIndex[1]):toBe(2)
		expect(seenIndex[5]):toBe(3)
		dispose()
	end)

	it("adds, removes, and reuses the right rows", function()
		local world, set, dispose = mountRows({ ordersChildren = false }, { 1, 2, 3 })
		local frame = world.host.childrenOf(world.root)[1]
		local rowTwo = world.host.childrenOf(frame)[2]

		world.host.resetCounts()
		set { 1, 2, 3, 4 }
		expect(world.host.counts().createNode):toBe(1)
		expect(world.host.counts().destroyNode):toBe(0)

		world.host.resetCounts()
		set { 2, 4 }
		expect(world.host.counts().destroyNode):toBe(2)
		expect(world.host.counts().createNode):toBe(0)

		expect(world.host.isAlive(rowTwo)):toBe(true)
		expect(#world.host.childrenOf(frame)):toBe(2)
		dispose()
	end)

	it("destroys every row on disposal, leaving the borrowed root standing", function()
		local world, set, dispose = mountRows({ ordersChildren = false }, { 1, 2, 3, 4 })
		local frame = world.host.childrenOf(world.root)[1]
		local made = world.host.childrenOf(frame)

		set { 4, 3, 2, 1 }
		dispose()

		for _, node in made do
			expect(world.host.isAlive(node)):toBe(false)
		end
		expect(world.host.isAlive(world.root)):toBe(true)
		expect(#world.host.childrenOf(world.root)):toBe(0)
	end)

	it("produces the same rows an ordering host produces, with the same reactive indexes", function()
		local steps = { { 6, 5, 4, 3, 2, 1 }, { 3, 6, 1 }, { 1, 2, 3, 7, 8 }, { 8, 7, 3, 2, 1 } }

		local function run(options: TestScene.Options)
			local world, set, dispose, seenIndex = mountRows(options, { 1, 2, 3, 4, 5, 6 })
			local frame = world.host.childrenOf(world.root)[1]
			for _, step in steps do
				set(step)
			end
			local indexes = table.clone(seenIndex)
			local held = #world.host.childrenOf(frame)
			local arranged = idsUnder(world, frame)
			dispose()
			return indexes, held, arranged
		end

		local orderingIndexes, orderingHeld, arranged = run {}
		local plainIndexes, plainHeld = run { ordersChildren = false }

		expect(plainIndexes):toEqual(orderingIndexes)
		expect(plainHeld):toBe(orderingHeld)
		expect(plainHeld):toBe(5)
		expect(arranged):toEqual { 1, 2, 3, 4, 5 }
	end)

	it("costs the same whether or not the arrangement is skipped, in host writes", function()
		local function trace(options: TestScene.Options): { [string]: number }
			local world, set, dispose = mountRows(options, { 1, 2, 3, 4, 5, 6, 7, 8 })
			world.host.resetCounts()
			set { 8, 1, 7, 2, 6, 3, 5, 4 }
			set { 4, 5, 3, 6, 2, 7, 1, 8 }
			set { 1, 2, 3 }
			local counts = world.host.counts()
			dispose()
			return {
				createNode = counts.createNode,
				destroyNode = counts.destroyNode,
				setProperty = counts.setProperty,
				insertChild = counts.insertChild,
				removeChild = counts.removeChild,
			}
		end

		expect(trace { ordersChildren = false }):toEqual(trace {})
	end)
end)

return nil
