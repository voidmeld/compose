--!strict

local fs = require "@std/fs"

local Bytecode = require "../support/bytecode"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local RECORDED: { [string]: { [string]: number } } = {
	["src/core/reactive/cell.luau"] = { ["publish"] = 129, ["set"] = 74, ["set 2"] = 18, ["set 3"] = 37 },
	["src/core/reactive/graph.luau"] = { ["link"] = 61, ["markStale"] = 187, ["subscribe"] = 41 },
	["src/core/reactive/listeners.luau"] = { ["deliver"] = 64, ["run"] = 68 },
	["src/core/reactive/reactor.luau"] = { ["drain"] = 211, ["runNow"] = 101, ["runQueue"] = 184 },
	["src/core/reactive/tracking.luau"] = {
		["evaluateFormula"] = 253,
		["fastUse"] = 40,
		["runFastFormula"] = 22,
		["useNode"] = 66,
		["useSlow"] = 114,
	},
}

local function measure(path: string): { [string]: number }
	local words: { [string]: number } = {}
	for _, size in Bytecode.sizes(fs.readFileToString(path)) do
		words[size.name] = size.words
	end
	return words
end

describe("compiled size of the read and write paths", function()
	it("matches the recorded sizes", function()
		local changed: { string } = {}
		for path, recorded in RECORDED do
			local measured = measure(path)
			for name, words in recorded do
				if measured[name] ~= words then
					table.insert(
						changed,
						("%s: %s has %s instruction words, recorded %d"):format(
							path,
							name,
							tostring(measured[name]),
							words
						)
					)
				end
			end
		end
		if #changed > 0 then
			table.sort(changed)
			error(
				table.concat(changed, "\n")
					.. "\nA longer function costs time on every read or write. Find the cause first. When the change is intended, update RECORDED in tests/runtime/code-size.lute.verify.luau and give the reason in the pull request.",
				0
			)
		end
	end)

	it("sees one added comparison", function()
		local short = Bytecode.sizes "local function same(a, b) return a == b end return same"
		local long = Bytecode.sizes "local function same(a, b) return a ~= nil and a == b end return same"
		expect(short[1].name):toBe "same"
		expect(long[1].words > short[1].words):toBe(true)
	end)
end)

return nil
