--!strict
local Relevance = require "../../src/core/collection/relevance"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function tier(name: string, radius: number): Relevance.Tier
	return { name = name, radius = radius }
end
local TIERS: { Relevance.Tier } = { tier("full", 80), tier("simplified", 180), tier("marker", 300) }

local function expectTier(expected: number?, distance: number, current: number?, band: number, importance: number?)
	expect(Relevance.tierFor(distance, current, TIERS, band, importance or 1)):toBe(expected)
end
local function rejects(name: string, code: string, tiers: unknown)
	it(name, function()
		Support.invalidCall(code, Relevance.checkTiers, tiers, "SpatialCollection")
	end)
end

describe("relevance", function()
	describe("tier selection", function()
		it("picks the nearest tier that contains the entity", function()
			expectTier(1, 10, nil, 0)
			expectTier(1, 80, nil, 0)
			expectTier(2, 120, nil, 0)
			expectTier(3, 250, nil, 0)
			expectTier(nil, 301, nil, 0)
		end)
	end)
	describe("hysteresis", function()
		it("holds an entity at its current tier through the band", function()
			expectTier(1, 90, 1, 24)
			expectTier(2, 105, 1, 24)
			expectTier(1, 80, 2, 24)
			expectTier(2, 81, 2, 24)
			expectTier(3, 310, 3, 24)
			expectTier(nil, 330, 3, 24)
		end)
		it("stops an entity oscillating on a boundary from changing tier at all", function()
			local current: number? = Relevance.tierFor(79, nil, TIERS, 24, 1)
			expect(current):toBe(1)
			for _ = 1, 8 do
				for _, distance in { 81, 79 } do
					current = Relevance.tierFor(distance, current, TIERS, 24, 1)
					expect(current):toBe(1)
				end
			end
		end)
	end)
	describe("importance", function()
		it("scales every radius for one entity", function()
			expectTier(2, 160, nil, 0, 1)
			expectTier(1, 160, nil, 0, 2)
		end)
		it("keeps an important entity relevant past the outermost radius", function()
			expectTier(nil, 400, nil, 0, 1)
			expectTier(3, 400, nil, 0, 2)
		end)
	end)
	describe("pinning", function()
		it("retains an entity distance would have dropped", function()
			expect(Relevance.pinnedTier(5000, nil, TIERS, 0, 1)):toBe(3)
		end)
		it("still gives it the tier its distance earns", function()
			expect(Relevance.pinnedTier(10, nil, TIERS, 0, 1)):toBe(1)
			expect(Relevance.pinnedTier(200, nil, TIERS, 0, 1)):toBe(3)
		end)
	end)
	describe("declaration errors", function()
		rejects("rejects an empty tier list", "collection/no-tiers", {})
		rejects(
			"rejects tiers that are not ordered outwards",
			"collection/tiers-unordered",
			{ tier("far", 300), tier("near", 80) }
		)
		rejects("rejects a tier with no name", "collection/tier-unnamed", { { name = 4, radius = 10 } })
		rejects(
			"rejects a tier with no usable radius",
			"collection/tier-radius",
			{ { name = "full", radius = "near" } }
		)
	end)
end)

return nil
