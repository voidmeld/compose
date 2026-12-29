--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Unit = { id: string, x: number, y: number, z: number }
type Options = {
	hysteresis: number?,
	cellSize: number?,
	budget: Compose.SpatialCollectionBudget?,
	pinned: Compose.Value<{ [string]: boolean }>?,
	importance: ((unit: Unit) -> number)?,
	status: Compose.Value<Compose.SpatialCollectionStatus>?,
}

local TIERS: { Compose.SpatialCollectionTier } =
	{ { name = "full", radius = 80 }, { name = "simplified", radius = 180 }, { name = "marker", radius = 300 } }
local world: Support.World

local function line(count: number, spacing: number): { Unit }
	local units: { Unit } = {}
	for index = 1, count do
		units[index] = { id = "u" .. index, x = (index - 1) * spacing, y = 0, z = 0 }
	end
	return units
end
local function positionOf(unit: Unit): (number, number, number)
	return unit.x, unit.y, unit.z
end
local function originAt(x: number): Compose.Value<Compose.SpatialCollectionPoint>
	return Compose.cell<<Compose.SpatialCollectionPoint>> { x = x, y = 0, z = 0 }
end
local function mount(initial: { Unit }, originX: number, options: Options)
	local units, origin = Compose.cell(initial), originAt(originX)
	local dispose, root = List.frame(world, function()
		return Compose.SpatialCollection {
			from = units,
			key = List.idOf,
			position = positionOf,
			origin = origin,
			tiers = TIERS,
			hysteresis = options.hysteresis,
			cellSize = options.cellSize,
			budget = options.budget,
			pinned = options.pinned,
			importance = options.importance,
			status = options.status,
			render = function(value, representation)
				return world.create "Unit" {
					Id = List.idFrom(value),
					Tier = function(use)
						return use(representation).name
					end,
				}
			end,
		}
	end)
	local crowd = { dispose = dispose, set = List.setter(world, units) }
	function crowd.move(x: number)
		List.setter(world, origin) { x = x, y = 0, z = 0 }
	end
	function crowd.ids(): string
		return List.order(world, root)
	end
	function crowd.count(): number
		return #Support.idsOf(world, root)
	end
	function crowd.tier(id: string): unknown
		local node = Support.nodesByKey(world, root)[id]
		return if node == nil then nil else world.host.propertyOf(node, "Tier")
	end
	return crowd
end

describe("SpatialCollection", function()
	beforeEach(function()
		world = Support.world()
	end)
	describe("retention", function()
		it("retains only what is inside the outermost radius", function()
			local crowd = mount(line(20, 50), 0, {})
			expect(crowd.ids()):toBe "u1 u2 u3 u4 u5 u6 u7"
			expect({ crowd.tier "u1", crowd.tier "u3", crowd.tier "u6" }):toEqual { "full", "simplified", "marker" }
			crowd.dispose()
		end)
		it("follows the origin, keeping what stays relevant", function()
			local crowd = mount(line(20, 50), 0, {})
			world.host.resetCounts()
			crowd.move(50)
			expect(crowd.ids()):toBe "u1 u2 u3 u4 u5 u6 u7 u8"
			expect(List.counts(world, "createNode", "moveChild")):toEqual { 1, 0 }
			crowd.dispose()
		end)
		it("re-tiers a retained entity without rebuilding it", function()
			local crowd = mount(line(20, 50), 0, {})
			expect(crowd.tier "u3"):toBe "simplified"
			world.host.resetCounts()
			crowd.move(100)
			expect({ crowd.tier "u3", world.host.counts().destroyNode }):toEqual { "full", 0 }
			crowd.dispose()
		end)
	end)
	describe("hysteresis", function()
		local function oscillate(hysteresis: number, cycles: number)
			local crowd = mount({ { id = "edge", x = 299, y = 0, z = 0 } }, 0, { hysteresis = hysteresis })
			expect(crowd.ids()):toBe "edge"
			world.host.resetCounts()
			for _ = 1, cycles do
				crowd.move(-5)
				crowd.move(5)
			end
			return crowd
		end
		it("builds an entity oscillating on a boundary exactly once", function()
			local crowd = oscillate(24, 10)
			expect(crowd.ids()):toBe "edge"
			expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
			crowd.move(-100)
			expect(crowd.ids()):toBe ""
			crowd.dispose()
		end)
		it("thrashes without a band, which is what the band is for", function()
			local crowd = oscillate(0, 5)
			expect(world.host.counts().createNode):toBeGreaterThan(0)
			crowd.dispose()
		end)
	end)
	describe("pinning", function()
		local function pins(name: string, states: { boolean })
			it(name, function()
				local function pinnedAt(state: boolean): { [string]: boolean }
					return if state then { u15 = true } else {}
				end
				local pinned = Compose.cell(pinnedAt(states[1]))
				local crowd = mount(line(20, 50), 0, { pinned = pinned })
				expect(crowd.tier "u15"):toBe(if states[1] then "marker" else nil)
				List.setter(world, pinned)(pinnedAt(states[2]))
				expect(crowd.tier "u15"):toBe(if states[2] then "marker" else nil)
				crowd.dispose()
			end)
		end
		pins("retains a pinned entity the radius would have dropped", { false, true })
		pins("releases it when it is unpinned", { true, false })
	end)
	describe("importance", function()
		it("keeps an important entity relevant further out", function()
			local crowd = mount(line(20, 50), 0, {
				importance = function(unit: Unit): number
					return if unit.id == "u10" then 3 else 1
				end,
			})
			expect(crowd.tier "u9"):toBeNil()
			expect(crowd.tier "u10"):toBe "simplified"
			crowd.dispose()
		end)
	end)
	describe("admission budget", function()
		it("admits a bounded number of entities per frame", function()
			local status = Support.spatialStatus()
			local crowd = mount(line(20, 10), 10000, { budget = { mountsPerFrame = 3 }, status = status })
			expect(crowd.count()):toBe(0)
			crowd.move(0)
			expect({ crowd.count(), status:peek().pending }):toEqual { 3, 17 }
			for _, count in { 6, 9 } do
				Support.stepFrames(world)
				expect(crowd.count()):toBe(count)
			end
			crowd.dispose()
		end)
		it("drains, and then stops taking frames at all", function()
			local status = Support.spatialStatus()
			local crowd = mount(line(9, 10), 10000, { budget = { mountsPerFrame = 3 }, status = status })
			crowd.move(0)
			Support.stepFrames(world, 5)
			expect({ crowd.count(), status:peek().pending, world.host.counts().frameListeners }):toEqual { 9, 0, 0 }
			crowd.dispose()
		end)
		it("admits the nearest entities first", function()
			local crowd = mount(line(20, 10), 10000, { budget = { mountsPerFrame = 2 } })
			crowd.move(0)
			expect(crowd.ids()):toBe "u1 u2"
			crowd.dispose()
		end)
		it("keeps source order when the closest admissions are at the end of the list", function()
			local crowd = mount(line(6, 10), 50, { budget = { mountsPerFrame = 2 } })
			expect(crowd.ids()):toBe "u5 u6"
			Support.stepFrames(world)
			expect(crowd.ids()):toBe "u3 u4 u5 u6"
			crowd.dispose()
		end)
		it("never budgets a departure", function()
			local crowd = mount(line(20, 10), 0, { budget = { mountsPerFrame = 2 } })
			Support.stepFrames(world, 20)
			expect(crowd.count()):toBe(20)
			crowd.move(10000)
			expect(crowd.count()):toBe(0)
			crowd.dispose()
		end)
	end)
	describe("cost", function()
		it("looks at its own neighbourhood rather than the whole world", function()
			local status = Support.spatialStatus()
			local crowd = mount(line(4000, 10), 0, { cellSize = 100, status = status })
			local published = status:peek()
			expect({ published.total, published.retained, published.cells }):toEqual { 4000, 31, 4 }
			expect(published.queried):toBeLessThan(200)
			crowd.dispose()
		end)
		it("scans a fresh moving snapshot instead of building a one-use grid", function()
			local status, moved = Support.spatialStatus(), line(200, 10)
			local crowd = mount(line(200, 10), 0, { status = status })
			for _, unit in moved do
				unit.x += 1
			end
			crowd.set(moved)
			expect({ status:peek().queried, status:peek().cells }):toEqual { 200, 0 }
			crowd.dispose()
		end)
		it("reports how many entities are at each tier", function()
			local status = Support.spatialStatus()
			local crowd = mount(line(20, 50), 0, { status = status })
			expect(status:peek().perTier):toEqual { 2, 2, 3 }
			crowd.dispose()
		end)
	end)
	describe("lifetime", function()
		it("returns every node after a long traversal", function()
			local before = world.host.liveNodes()
			local crowd = mount(line(500, 10), 0, {})
			for step = 1, 60 do
				crowd.move(step * 50)
			end
			crowd.dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)
		it("unwinds completely when an entity fails to build", function()
			local before = world.host.liveNodes()
			world.host.failNext("createNode", 1)
			expect(function()
				mount(line(50, 10), 0, {})
			end):toThrow()
			world.host.clearFailures()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)
	describe("arguments", function()
		local function rejects(name: string, message: string, overrides: { [string]: unknown })
			it(name, function()
				expect(function()
					List.frame(world, function()
						local options = table.clone(overrides)
						options.from, options.position, options.origin =
							Compose.cell(line(2, 10)), positionOf, originAt(0)
						options.render = function()
							return world.create "Unit" {}
						end
						return Support.invoke(Compose.SpatialCollection, options)
					end)
				end):toThrow(message)
			end)
		end
		local unordered = { { name = "far", radius = 300 }, { name = "near", radius = 80 } }
		rejects(
			"refuses an unordered tier list where it was written",
			"collection/tiers-unordered",
			{ key = List.idOf, tiers = unordered }
		)
		rejects("names an option it does not have", "structure/unknown-option", { tiers = TIERS, radius = 100 })
	end)
end)

return nil
