--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Unit = { id: string, x: number, y: number, z: number }

local TIERS: { Compose.SpatialCollectionTier } = {
	{ name = "full", radius = 80 },
	{ name = "simplified", radius = 180 },
	{ name = "marker", radius = 300 },
}

local function line(count: number, spacing: number): { Unit }
	local allocateUnits: (number, Unit?) -> { Unit } = table.create
	local units: { Unit } = allocateUnits(count)
	for index = 1, count do
		units[index] = { id = "u" .. index, x = (index - 1) * spacing, y = 0, z = 0 }
	end
	return units
end

local function idOf(unit: Unit): string
	return unit.id
end

local function positionOf(unit: Unit): (number, number, number)
	return unit.x, unit.y, unit.z
end

local function originAt(x: number?): Compose.Value<Compose.SpatialCollectionPoint>
	return Compose.cell<<Compose.SpatialCollectionPoint>> { x = x or 0, y = 0, z = 0 }
end

local world: Support.World

describe("SpatialCollection", function()
	beforeEach(function()
		world = Support.world()
	end)

	local function stepFrames(count: number?)
		for _ = 1, count or 1 do
			world.host.step(1 / 60)
			world.settle()
		end
	end

	local function mount(options: {
		units: { Unit },
		origin: Compose.Value<Compose.SpatialCollectionPoint>,
		hysteresis: number?,
		cellSize: number?,
		budget: Compose.SpatialCollectionBudget?,
		pinned: Compose.Value<{ [string]: boolean }>?,
		importance: ((unit: Unit) -> number)?,
		status: Compose.Value<Compose.SpatialCollectionStatus>?,
	})
		local units = Compose.cell(options.units)
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.SpatialCollection {
					from = units,
					key = idOf,
					position = positionOf,
					origin = options.origin,
					tiers = TIERS,
					hysteresis = options.hysteresis,
					cellSize = options.cellSize,
					budget = options.budget,
					pinned = options.pinned,
					importance = options.importance,
					status = options.status,
					render = function(value, representation)
						return world.create "Unit" {
							Id = function(use)
								return use(value).id
							end,
							Tier = function(use)
								return use(representation).name
							end,
						}
					end,
				},
			}
		end, world.root)
		return dispose, root, units
	end

	local function idsOf(root: Compose.Node): { string }
		local names: { string } = {}
		for _, child in world.host.childrenOf(root) do
			table.insert(names, tostring(world.host.propertyOf(child, "Id")))
		end
		return names
	end

	local function tierOf(root: Compose.Node, id: string): string?
		for _, child in world.host.childrenOf(root) do
			if world.host.propertyOf(child, "Id") == id then
				return tostring(world.host.propertyOf(child, "Tier"))
			end
		end
		return nil
	end

	describe("retention", function()
		it("retains only what is inside the outermost radius", function()
			local dispose, root = mount { units = line(20, 50), origin = originAt() }
			expect(idsOf(root)):toEqual { "u1", "u2", "u3", "u4", "u5", "u6", "u7" }
			expect({ tierOf(root, "u1"), tierOf(root, "u3"), tierOf(root, "u6") }):toEqual {
				"full",
				"simplified",
				"marker",
			}
			dispose()
		end)

		it("follows the origin, keeping what stays relevant", function()
			local origin = originAt()
			local dispose, root = mount { units = line(20, 50), origin = origin }
			world.host.resetCounts()
			origin:set { x = 50, y = 0, z = 0 }
			world.settle()
			expect(idsOf(root)):toEqual { "u1", "u2", "u3", "u4", "u5", "u6", "u7", "u8" }
			expect({ world.host.counts().createNode, world.host.counts().moveChild }):toEqual { 1, 0 }
			dispose()
		end)

		it("re-tiers a retained entity without rebuilding it", function()
			local origin = originAt()
			local dispose, root = mount { units = line(20, 50), origin = origin }
			expect(tierOf(root, "u3")):toBe "simplified"
			world.host.resetCounts()
			origin:set { x = 100, y = 0, z = 0 }
			world.settle()
			expect({ tierOf(root, "u3"), world.host.counts().destroyNode }):toEqual { "full", 0 }
			dispose()
		end)
	end)

	describe("hysteresis", function()
		it("builds an entity oscillating on a boundary exactly once", function()
			local origin = originAt()
			local dispose, root = mount {
				units = { { id = "edge", x = 299, y = 0, z = 0 } },
				origin = origin,
				hysteresis = 24,
			}
			expect(idsOf(root)):toEqual { "edge" }
			world.host.resetCounts()
			for _ = 1, 10 do
				origin:set { x = -5, y = 0, z = 0 }
				world.settle()
				origin:set { x = 5, y = 0, z = 0 }
				world.settle()
			end
			expect(idsOf(root)):toEqual { "edge" }
			expect({ world.host.counts().createNode, world.host.counts().destroyNode }):toEqual { 0, 0 }
			origin:set { x = -100, y = 0, z = 0 }
			world.settle()
			expect(idsOf(root)):toEqual {}
			dispose()
		end)

		it("thrashes without a band, which is what the band is for", function()
			local origin = originAt()
			local dispose = mount {
				units = { { id = "edge", x = 299, y = 0, z = 0 } },
				origin = origin,
				hysteresis = 0,
			}
			world.host.resetCounts()
			for _ = 1, 5 do
				origin:set { x = -5, y = 0, z = 0 }
				world.settle()
				origin:set { x = 5, y = 0, z = 0 }
				world.settle()
			end
			expect(world.host.counts().createNode):toBeGreaterThan(0)
			dispose()
		end)
	end)

	describe("pinning", function()
		it("retains a pinned entity the radius would have dropped", function()
			local pinned = Compose.cell<<{ [string]: boolean }>> {}
			local dispose, root = mount { units = line(20, 50), origin = originAt(), pinned = pinned }
			expect(tierOf(root, "u15")):toBeNil()
			pinned:set { u15 = true }
			world.settle()
			expect(tierOf(root, "u15")):toBe "marker"
			dispose()
		end)

		it("releases it when it is unpinned", function()
			local pinned = Compose.cell<<{ [string]: boolean }>> { u15 = true }
			local dispose, root = mount { units = line(20, 50), origin = originAt(), pinned = pinned }
			expect(tierOf(root, "u15")):toBe "marker"
			pinned:set {}
			world.settle()
			expect(tierOf(root, "u15")):toBeNil()
			dispose()
		end)
	end)

	describe("importance", function()
		it("keeps an important entity relevant further out", function()
			local dispose, root = mount {
				units = line(20, 50),
				origin = originAt(),
				importance = function(unit: Unit): number
					return if unit.id == "u10" then 3 else 1
				end,
			}
			expect(tierOf(root, "u9")):toBeNil()
			expect(tierOf(root, "u10")):toBe "simplified"
			dispose()
		end)
	end)

	describe("admission budget", function()
		it("admits a bounded number of entities per frame", function()
			local origin, status = originAt(10000), Support.spatialStatus()
			local dispose, root = mount {
				units = line(20, 10),
				origin = origin,
				budget = { mountsPerFrame = 3 },
				status = status,
			}
			expect(#idsOf(root)):toBe(0)
			origin:set { x = 0, y = 0, z = 0 }
			world.settle()
			expect({ #idsOf(root), status:peek().pending }):toEqual { 3, 17 }
			stepFrames()
			expect(#idsOf(root)):toBe(6)
			stepFrames()
			expect(#idsOf(root)):toBe(9)
			dispose()
		end)

		it("drains, and then stops taking frames at all", function()
			local origin, status = originAt(10000), Support.spatialStatus()
			local dispose, root = mount {
				units = line(9, 10),
				origin = origin,
				budget = { mountsPerFrame = 3 },
				status = status,
			}
			origin:set { x = 0, y = 0, z = 0 }
			world.settle()
			stepFrames(5)
			expect({ #idsOf(root), status:peek().pending, world.host.counts().frameListeners }):toEqual { 9, 0, 0 }
			dispose()
		end)

		it("admits the nearest entities first", function()
			local origin = originAt(10000)
			local dispose, root = mount { units = line(20, 10), origin = origin, budget = { mountsPerFrame = 2 } }
			origin:set { x = 0, y = 0, z = 0 }
			world.settle()
			expect(idsOf(root)):toEqual { "u1", "u2" }
			dispose()
		end)

		it("keeps source order when the closest admissions are at the end of the list", function()
			local dispose, root = mount { units = line(6, 10), origin = originAt(50), budget = { mountsPerFrame = 2 } }
			expect(idsOf(root)):toEqual { "u5", "u6" }
			stepFrames()
			expect(idsOf(root)):toEqual { "u3", "u4", "u5", "u6" }
			dispose()
		end)

		it("never budgets a departure", function()
			local origin = originAt()
			local dispose, root = mount { units = line(20, 10), origin = origin, budget = { mountsPerFrame = 2 } }
			stepFrames(20)
			expect(#idsOf(root)):toBe(20)
			origin:set { x = 10000, y = 0, z = 0 }
			world.settle()
			expect(#idsOf(root)):toBe(0)
			dispose()
		end)
	end)

	describe("cost", function()
		it("looks at its own neighbourhood rather than the whole world", function()
			local status = Support.spatialStatus()
			local dispose = mount { units = line(4000, 10), origin = originAt(), cellSize = 100, status = status }
			local published = status:peek()
			expect({ published.total, published.queried < 200, published.retained, published.cells }):toEqual {
				4000,
				true,
				31,
				4,
			}
			dispose()
		end)

		it("scans a fresh moving snapshot instead of building a one-use grid", function()
			local status = Support.spatialStatus()
			local dispose, _, units = mount { units = line(200, 10), origin = originAt(), status = status }
			local moved = line(200, 10)
			for _, unit in moved do
				unit.x += 1
			end
			units:set(moved)
			world.settle()
			expect({ status:peek().queried, status:peek().cells }):toEqual { 200, 0 }
			dispose()
		end)

		it("reports how many entities are at each tier", function()
			local status = Support.spatialStatus()
			local dispose = mount { units = line(20, 50), origin = originAt(), status = status }
			expect(status:peek().perTier):toEqual { 2, 2, 3 }
			dispose()
		end)
	end)

	describe("lifetime", function()
		it("returns every node after a long traversal", function()
			local before, origin = world.host.liveNodes(), originAt()
			local dispose = mount { units = line(500, 10), origin = origin }
			for step = 1, 60 do
				origin:set { x = step * 50, y = 0, z = 0 }
				world.settle()
			end
			dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)

		it("unwinds completely when an entity fails to build", function()
			local before = world.host.liveNodes()
			world.host.failNext("createNode", 1)
			expect(function()
				mount { units = line(50, 10), origin = originAt() }
			end):toThrow()
			world.host.clearFailures()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)

	describe("arguments", function()
		it("refuses an unordered tier list where it was written", function()
			expect(function()
				world.runtime.mount(function()
					return world.create "Frame" {
						Compose.SpatialCollection {
							from = Compose.cell(line(2, 10)),
							key = idOf,
							position = positionOf,
							origin = originAt(),
							tiers = { { name = "far", radius = 300 }, { name = "near", radius = 80 } },
							render = function()
								return world.create "Unit" {}
							end,
						},
					}
				end, world.root)
			end):toThrow "collection/tiers-unordered"
		end)

		it("names an option it does not have", function()
			expect(function()
				world.runtime.mount(function()
					return world.create "Frame" {
						Compose.SpatialCollection {
							from = Compose.cell(line(2, 10)),
							position = positionOf,
							origin = originAt(),
							tiers = TIERS,
							radius = 100,
							render = function()
								return world.create "Unit" {}
							end,
						},
					}
				end, world.root)
			end):toThrow "structure/unknown-option"
		end)
	end)
end)

return nil
