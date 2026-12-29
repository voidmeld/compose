--!strict
local Grid = require "../../src/core/collection/grid"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function alongX(x: number): (number, number, number)
	return x, 0, 0
end

describe("spatial grid", function()
	it("retains bucket capacity without retaining cells a population left", function()
		local grid = Grid.create(10)
		for step = 1, 200 do
			Grid.build(grid, { step * 1000 }, alongX)
		end
		local buckets, lengths = Support.record(grid.buckets), Support.record(grid.lengths)
		expect({ #grid.activeKeys, Support.fieldCount(buckets), Support.fieldCount(lengths), #grid.pool }):toEqual {
			1,
			1,
			1,
			0,
		}
	end)
	it("reports the actual cells visited after intersecting occupied bounds", function()
		local grid, candidates = Grid.create(10), 0
		Grid.build(grid, { 0, 25 }, alongX)
		local visited = Grid.query(grid, 0, 0, 0, 1000, function()
			candidates += 1
		end)
		expect({ visited, candidates }):toEqual { 3, 2 }
	end)
end)

return nil
