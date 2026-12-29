--!strict
local Layout = require "../../src/core/collection/layout"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function list(count: number, size: number, gap: number?): Layout.Geometry
	return Layout.create { count = count, columns = 1, rowSize = size, gap = gap or 0, crossSize = 100, crossGap = 0 }
end
local function grid(count: number, columns: number, size: number, gap: number): Layout.Geometry
	return Layout.create {
		count = count,
		columns = columns,
		rowSize = size,
		gap = gap,
		crossSize = size,
		crossGap = gap,
	}
end
local function range(geometry: Layout.Geometry, offset: number, size: number, overscan: number?): { number }
	local found = Layout.rangeFor(geometry, offset, size, overscan or 0)
	return { found.first, found.last }
end

describe("scroll geometry", function()
	describe("uniform rows", function()
		it("places an item by arithmetic, without building a tree", function()
			local geometry = list(100, 50)
			expect({ geometry.uniform, geometry.rows == nil }):toEqual { true, true }
			expect(Layout.totalExtent(geometry)):toBe(5000)
			local placement = Layout.placementOf(geometry, 5)
			expect({ placement.offset, placement.size, placement.row, placement.column }):toEqual { 200, 50, 5, 1 }
		end)
		it("retains exactly the rows the viewport covers", function()
			local geometry = list(100, 50)
			expect(range(geometry, 0, 200, 0)):toEqual { 1, 4 }
			expect(range(geometry, 125, 200, 0)):toEqual { 3, 7 }
			expect(range(geometry, 125, 200, 2)):toEqual { 1, 9 }
			expect(range(geometry, 0, 100, 0)):toEqual { 1, 2 }
		end)
		it("counts a gap between rows but not after the last one", function()
			local geometry = list(10, 20, 5)
			expect({ Layout.totalExtent(geometry), Layout.offsetOf(geometry, 3) }):toEqual { 245, 50 }
		end)
	end)
	describe("grids", function()
		it("wraps items into rows at the column count", function()
			local geometry = grid(20, 8, 72, 8)
			local placement = Layout.placementOf(geometry, 10)
			expect({ geometry.rowCount, placement.row, placement.column, placement.crossOffset }):toEqual { 3, 2, 2, 80 }
			expect(range(geometry, 0, 80)):toEqual { 1, 8 }
			expect(range(geometry, 0, 1000)[2]):toBe(20)
		end)
	end)
	describe("measured rows", function()
		it("stays uniform until a measurement disagrees with the estimate", function()
			local geometry = list(5, 10)
			expect({ Layout.setItemSize(geometry, 2, 10), geometry.uniform }):toEqual { false, true }
			expect(Layout.setItemSize(geometry, 2, 40)):toBe(true)
			expect(geometry.uniform):toBe(false)
			expect({ Layout.totalExtent(geometry), Layout.offsetOf(geometry, 3) }):toEqual { 80, 50 }
			expect(range(geometry, 50, 10)):toEqual { 3, 3 }
		end)
		it("gives a grid row the height of its tallest item", function()
			local geometry = grid(4, 2, 10, 0)
			Layout.setItemSize(geometry, 1, 30)
			Layout.setItemSize(geometry, 2, 20)
			expect(Layout.offsetOf(geometry, 3)):toBe(30)
			Layout.setItemSize(geometry, 1, 5)
			expect(Layout.offsetOf(geometry, 3)):toBe(20)
		end)
		it("ignores a measurement for an item that is no longer there", function()
			local geometry = list(3, 10)
			expect(Layout.setItemSize(geometry, 9, 50)):toBe(false)
			expect(Layout.totalExtent(geometry)):toBe(30)
		end)
	end)
	describe("alignment and edges", function()
		it("reports an empty range for an empty collection", function()
			local geometry = list(0, 10)
			expect(range(geometry, 0, 100, 3)):toEqual { 1, 0 }
			expect(Layout.totalExtent(geometry)):toBe(0)
		end)
		it("retains one row for a viewport with no size", function()
			expect(range(list(10, 10), 25, 0)):toEqual { 3, 3 }
		end)
		it("clamps a negative offset to the start", function()
			expect(range(list(10, 10), -500, 20)[1]):toBe(1)
		end)
	end)
end)

return nil
