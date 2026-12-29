--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local geometry, refuses = Compose.geometry, Support.invalidCall
local NAN = math.huge - math.huge

local function rect(left: number, top: number, width: number, height: number): Compose.GeometryFrame
	return { left = left, top = top, right = left + width, bottom = top + height, width = width, height = height }
end
local function size(width: number, height: number): Compose.GeometrySize
	return { width = width, height = height }
end

describe("geometry safe area", function()
	it("subtracts insets and a margin on every side", function()
		local area = geometry.safeArea(size(1000, 600), { left = 40, top = 30, right = 20, bottom = 10 }, 8)
		expect(area):toEqual(rect(48, 38, 1000 - 40 - 20 - 16, 600 - 30 - 10 - 16))
	end)
	it("takes the whole viewport without insets or margin", function()
		expect(geometry.safeArea(size(320, 480))):toEqual(rect(0, 0, 320, 480))
	end)
	it("clamps an overflowing inset to a zero extent instead of going negative", function()
		local area = geometry.safeArea(size(100, 100), { left = 80, right = 80, top = 120 }, 4)
		expect({ area.width, area.height, area.left, area.right }):toEqual { 0, 0, 84, 84 }
	end)
	it("refuses unusable viewports, insets and margins", function()
		refuses("geometry/invalid-number", geometry.safeArea, size(-1, 10))
		refuses("geometry/invalid-number", geometry.safeArea, size(NAN, 10))
		refuses("geometry/invalid-number", geometry.safeArea, size(10, 10), { left = -1 })
		refuses("geometry/invalid-number", geometry.safeArea, size(10, 10), nil, math.huge)
		refuses("geometry/invalid-insets", geometry.safeArea, size(10, 10), 3)
		refuses("geometry/invalid-size", geometry.safeArea, nil)
	end)
end)

describe("geometry fit", function()
	local available = rect(10, 20, 400, 300)
	it("centers a panel that fits", function()
		expect(geometry.fit(available, size(200, 100))):toEqual(rect(110, 120, 200, 100))
	end)
	it("never overflows the available rect", function()
		expect(geometry.fit(available, size(900, 900))):toEqual(available)
	end)
	it("applies the maximum before the available room", function()
		expect(geometry.fit(available, size(900, 900), { max = size(360, 250) })):toEqual(rect(30, 45, 360, 250))
	end)
	it("raises a small panel to the minimum but not past the available room", function()
		local raised = geometry.fit(available, size(10, 10), { min = size(120, 80) })
		expect({ raised.width, raised.height }):toEqual { 120, 80 }
		expect(geometry.fit(available, size(10, 10), { min = size(500, 80) }).width):toBe(400)
	end)
	it("anchors inside the available rect", function()
		local function anchored(x: number, y: number): Compose.GeometryFrame
			return geometry.fit(available, size(100, 50), { anchor = { x = x, y = y } })
		end
		expect(anchored(0, 0)):toEqual(rect(10, 20, 100, 50))
		expect(anchored(1, 1)):toEqual(rect(310, 270, 100, 50))
		expect(anchored(1, 0.5)):toEqual(rect(310, 145, 100, 50))
	end)
	it("fits into a zero-extent area as a zero-extent frame", function()
		expect(geometry.fit(rect(5, 6, 0, 0), size(50, 50))):toEqual(rect(5, 6, 0, 0))
	end)
	it("fits a safe area result directly", function()
		local area = geometry.safeArea(size(800, 400), { top = 40 }, 10)
		expect(geometry.fit(area, size(300, 1000), { max = size(600, 300) })):toEqual(rect(250, 70, 300, 300))
	end)
	it("refuses degenerate rects, sizes, limits and anchors", function()
		local unit = size(1, 1)
		expect(function()
			geometry.fit({ left = 0, top = 0, right = -1, bottom = 5 }, unit)
		end):toThrow "geometry/invalid-rect"
		refuses("geometry/invalid-number", geometry.fit, { left = 0, top = 0, right = NAN, bottom = 5 }, unit)
		refuses("geometry/invalid-number", geometry.fit, { left = 0, top = 0, right = 5 }, unit)
		refuses("geometry/invalid-rect", geometry.fit, nil, unit)
		refuses("geometry/invalid-number", geometry.fit, available, size(-1, 1))
		refuses("geometry/invalid-size", geometry.fit, available, nil)
		refuses("geometry/invalid-limits", geometry.fit, available, unit, { min = size(9, 1), max = size(5, 1) })
		refuses("geometry/invalid-anchor", geometry.fit, available, unit, { anchor = { x = 2, y = 0 } })
		refuses("geometry/invalid-anchor", geometry.fit, available, unit, { anchor = { x = NAN, y = 0 } })
	end)
end)

describe("geometry overlap and clear placement", function()
	local square = rect(0, 0, 10, 10)
	it("treats touching edges as clear and shared area as overlap", function()
		expect(geometry.overlaps(square, rect(10, 0, 10, 10))):toBe(false)
		expect(geometry.overlaps(square, rect(9, 9, 10, 10))):toBe(true)
		expect(geometry.overlaps(square, rect(2, 2, 2, 2))):toBe(true)
		expect(geometry.overlaps(rect(0, 0, 0, 0), square)):toBe(false)
	end)
	it("reports containment including shared edges", function()
		expect(geometry.contains(square, rect(0, 0, 10, 10))):toBe(true)
		expect(geometry.contains(square, rect(1, 1, 9, 9))):toBe(true)
		expect(geometry.contains(square, rect(1, 1, 10, 9))):toBe(false)
	end)
	it("returns the first candidate inside bounds and clear of every reserved region", function()
		local blocked = { rect(10, 10, 20, 20), rect(-5, 70, 20, 20), rect(55, 55, 10, 10) }
		local expected = rect(55, 5, 20, 20)
		local chosen, index = geometry.firstClear(
			{ blocked[1], blocked[2], blocked[3], expected, rect(70, 5, 20, 20) },
			{ within = rect(0, 0, 100, 100), reserved = { rect(0, 0, 50, 50), rect(60, 60, 40, 40) } }
		)
		expect({ index, chosen == expected }):toEqual { 4, true }
	end)
	it("keeps preference order rather than choosing the nearest", function()
		local _, index = geometry.firstClear({ square, rect(20, 0, 10, 10) }, { reserved = { rect(100, 100, 10, 10) } })
		expect(index):toBe(1)
	end)
	it("returns nothing when every candidate is blocked, so the caller decides the fallback", function()
		local chosen, index = geometry.firstClear(
			{ square, rect(20, 0, 10, 10) },
			{ reserved = { rect(0, 0, 100, 100) } }
		)
		expect({ chosen == nil, index == nil }):toEqual { true, true }
		expect((geometry.firstClear({}, nil))):toBeNil()
	end)
	it("accepts everything when no bounds or reserved regions are given", function()
		local _, index = geometry.firstClear { rect(-50, -50, 10, 10) }
		expect(index):toBe(1)
	end)
	it("refuses malformed candidates, bounds and reserved regions", function()
		local one = rect(0, 0, 1, 1)
		refuses("geometry/invalid-candidates", geometry.firstClear, nil)
		expect(function()
			geometry.firstClear { { left = 0, top = 0, right = 1 } }
		end):toThrow "geometry/invalid-number"
		expect(function()
			geometry.firstClear({ one }, { reserved = { { left = 0, top = 0, right = -3, bottom = 1 } } })
		end):toThrow "geometry/invalid-rect"
		expect(function()
			geometry.firstClear({ one }, { within = 5 })
		end):toThrow "geometry/invalid-rect"
		refuses("geometry/invalid-rect", geometry.overlaps, one, nil)
	end)
end)

return nil
