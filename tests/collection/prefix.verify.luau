--!strict
local Prefix = require "../../src/core/collection/prefix"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

describe("prefix tree", function()
	it("starts every row at the seeded extent", function()
		local tree = Prefix.create(8, 10)
		expect({ tree.sum, Prefix.startOf(tree, 1), Prefix.startOf(tree, 5) }):toEqual { 80, 0, 40 }
		expect(Prefix.extentOf(tree, 3)):toBe(10)
	end)
	it("finds the row covering an offset, and where it starts", function()
		local tree = Prefix.create(8, 10)
		for _, offset in { 40, 45 } do
			expect({ Prefix.find(tree, offset) }):toEqual { 5, 40 }
		end
	end)
	it("moves every later row when one is corrected", function()
		local tree = Prefix.create(8, 10)
		expect(Prefix.set(tree, 3, 30)):toBe(true)
		expect({ tree.sum, Prefix.startOf(tree, 3), Prefix.startOf(tree, 4) }):toEqual { 100, 20, 50 }
		expect({ Prefix.find(tree, 55) }):toEqual { 4, 50 }
	end)
	it("reports a measurement that changed nothing, so a caller can skip the work", function()
		local tree = Prefix.create(4, 10)
		expect(Prefix.set(tree, 2, 10)):toBe(false)
		expect(Prefix.set(tree, 2, 25)):toBe(true)
		expect(Prefix.set(tree, 2, 25)):toBe(false)
	end)
	it("clamps an over-scrolled offset to the last row rather than raising", function()
		expect({ Prefix.find(Prefix.create(5, 10), 1000) }):toEqual { 5, 40 }
	end)
	it("answers an empty tree without raising", function()
		local tree = Prefix.create(0, 10)
		expect(tree.sum):toBe(0)
		expect((Prefix.find(tree, 25))):toBe(0)
	end)
	it("agrees with a linear accumulation over a run of corrections", function()
		local count, running = 64, 0
		local tree, extents: { number } = Prefix.create(count, 7), table.create(count, 7)
		for index = 1, count, 3 do
			extents[index] = 3 + index % 11
			Prefix.set(tree, index, extents[index])
		end
		for index = 1, count do
			expect({ Prefix.startOf(tree, index), Prefix.find(tree, running) }):toEqual { running, index, running }
			running += extents[index]
		end
		expect(tree.sum):toBe(running)
	end)
end)

return nil
