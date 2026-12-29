--!strict

local Test = require "../harness"
local CompileMap = require "../../tools/lib/compile-map"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function compile(source: string): CompileMap.Result
	return CompileMap.compile(source, "Compose")
end

local function expectUntouched(source: string)
	local result = compile(source)
	expect(result.rewritten):toBe(0)
	expect(result.source):toBe(source)
end

local function expectRewrite(source: string, count: number, contained: string)
	local result = compile(source)
	expect(result.rewritten):toBe(count)
	expect(string.find(result.source, contained, 1, true) ~= nil):toBe(true)
end

describe("compile-map", function()
	it("rewrites a single-source property body into Compose.map", function()
		expectRewrite(
			[[
local Compose = require(script.Compose)
local index = Compose.cell(1)
local props = {
	LayoutOrder = function(use: Compose.Use): number
		return use(index) * 2
	end,
}
]],
			1,
			"LayoutOrder = Compose.map(index, function(__value) return __value * 2 end),"
		)
	end)

	it("leaves a body alone when the source local is reassigned", function()
		expectUntouched [[
local Compose = require(script.Compose)
local index = Compose.cell(1)
local bind = function(use) return use(index) end
index = Compose.cell(2)
]]
	end)

	it("leaves a body alone when use is read twice, passed on, or reads a field", function()
		expectUntouched [[
local Compose = require(script.Compose)
local a, b = Compose.cell(1), Compose.cell(2)
local state = { value = Compose.cell(3) }
local twice = function(use) return use(a) + use(b) end
local passed = function(use) return helper(use) end
local field = function(use) return use(state.value) end
local statements = function(use) local x = use(a) return x end
]]
	end)

	it("leaves named function declarations alone", function()
		expectUntouched [[
local Compose = require(script.Compose)
local palette = Compose.cell("red")
local function outfit(use)
	return use(palette)
end
function shared(use)
	return use(palette)
end
]]
	end)

	it("needs the Compose binding in the file", function()
		local source = [[
local index = 1
local bind = function(use) return use(index) end
]]
		expect(compile(source).rewritten):toBe(0)
	end)

	it("rewrites an outer body and keeps a nested function verbatim", function()
		expectRewrite(
			[[
local Compose = require(script.Compose)
local rows = Compose.cell({})
local outer = function(use) return #use(rows) + (function(other) return other(rows) end)(nil) end
]],
			1,
			"Compose.map(rows, function(__value) return #__value + (function(other) return other(rows) end)(nil) end)"
		)
		expectRewrite(
			[[
local Compose = require(script.Compose)
local count = Compose.cell(1)
local first = function(use) return use(count) end
local second = function(use) return tostring(use(count)) end
]],
			2,
			"Compose.map(count, function(__value) return tostring(__value) end)"
		)
	end)
end)

return nil
