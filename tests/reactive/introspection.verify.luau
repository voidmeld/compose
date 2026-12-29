--!strict
local Compose = require "../../src/core"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local currentOwner, isValue, withOwner = Compose.currentOwner, Compose.isValue, Compose.withOwner
local function one(): number
	return 1
end
describe("isReadable", function()
	it("is true for a cell and for a formula", function()
		expect({ isValue(Compose.cell(1)), isValue(Compose.formula(one)) }):toEqual { true, true }
	end)
	it("is false for everything that merely looks reactive", function()
		expect(isValue(nil)):toBe(false)
		local subjects: { unknown } = { 5, "text", {}, one, { peek = one, set = function() end } }
		for _, subject in subjects do
			expect(isValue(subject)):toBe(false)
		end
	end)
end)
describe("currentOwner", function()
	it("is nil outside any mount or withOwner", function()
		expect(currentOwner()):toBeNil()
	end)
	it("is the active owner inside withOwner, and pops afterwards", function()
		local owner = Compose.createOwner()
		expect(withOwner(owner, currentOwner)):toBe(owner)
		expect(currentOwner()):toBeNil()
		Compose.owner.dispose(owner)
	end)
	it("pops even when the body raises", function()
		local owner = Compose.createOwner()
		pcall(withOwner, owner, function()
			error "body failed"
		end)
		expect(currentOwner()):toBeNil()
		Compose.owner.dispose(owner)
	end)
	it("nests: the innermost owner wins and the outer one is restored", function()
		local outer, inner = Compose.createOwner(), Compose.createOwner()
		withOwner(outer, function()
			expect(currentOwner()):toBe(outer)
			expect(withOwner(inner, currentOwner)):toBe(inner)
			expect(currentOwner()):toBe(outer)
		end)
		Compose.owner.dispose(inner)
		Compose.owner.dispose(outer)
	end)
end)
return nil
