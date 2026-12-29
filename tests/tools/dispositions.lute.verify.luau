--!strict

local Dispositions = require "../../tools/dispositions"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function finding(code: string, path: string, line: number, excerpt: string): Dispositions.Finding
	return {
		code = code,
		confidence = "likely",
		path = path,
		line = line,
		excerpt = excerpt,
		why = "why",
		fix = "fix",
		caveat = nil,
	}
end

local function disposition(code: string, consumerId: string, bodyName: string): Dispositions.Disposition
	return {
		code = code,
		consumerId = consumerId,
		reactiveBodyName = bodyName,
		reason = "the name refers to a reactive body",
	}
end

local OPTION = disposition("CMP011", "a.luau", "option")

local function option(path: string, line: number): Dispositions.Finding
	return finding("CMP011", path, line, "option(reader)")
end

describe("dispositions.bodyNameOf", function()
	for _, case in
		{
			{ "names the call the finding points at", "CMP011", "option(reader)", "option" },
			{ "names a method call the finding points at", "CMP029", ":peek()", "peek" },
			{ "names a call written with a leading dot", "CMP011", ".getOpen(reader)", "getOpen" },
			{ "is empty when the excerpt names no call", "CMP011", "local x = 1", "" },
		}
	do
		it(case[1], function()
			expect(Dispositions.bodyNameOf(finding(case[2], "a.luau", 4, case[3]))):toBe(case[4])
		end)
	end
end)

describe("dispositions.keyOf", function()
	it("ignores the line, so moving a finding keeps its disposition", function()
		local before = option("a.luau", 4)
		local after = option("a.luau", 900)
		expect(Dispositions.keyOf(before)):toBe(Dispositions.keyOf(after))
	end)

	it("separates two findings of the same code in different consumers", function()
		local left = option("a.luau", 4)
		local right = option("b.luau", 4)
		expect(Dispositions.keyOf(left) ~= Dispositions.keyOf(right)):toBe(true)
	end)

	it("separates two bodies of the same code in one consumer", function()
		local left = option("a.luau", 4)
		local right = finding("CMP011", "a.luau", 8, "entryHeight(reader)")
		expect(Dispositions.keyOf(left) ~= Dispositions.keyOf(right)):toBe(true)
	end)
end)

describe("dispositions.apply", function()
	it("clears a finding its disposition names", function()
		local remaining, stale = Dispositions.apply({ option("a.luau", 4) }, { OPTION })
		expect(#remaining):toBe(0)
		expect(#stale):toBe(0)
	end)

	it("clears a finding that moved to another line", function()
		local remaining = Dispositions.apply({ option("a.luau", 512) }, { OPTION })
		expect(#remaining):toBe(0)
	end)

	it("spends one entry per finding", function()
		local remaining, stale = Dispositions.apply({
			option("a.luau", 4),
			option("a.luau", 9),
		}, { OPTION })
		expect(#remaining):toBe(1)
		expect(#stale):toBe(0)
	end)

	it("reports an entry nothing matched as stale", function()
		local remaining, stale = Dispositions.apply({}, { OPTION })
		expect(#remaining):toBe(0)
		expect(#stale):toBe(1)
		expect(stale[1].reactiveBodyName):toBe "option"
	end)

	it("keeps a finding whose code was dispositioned elsewhere", function()
		local remaining = Dispositions.apply({ option("b.luau", 4) }, { OPTION })
		expect(#remaining):toBe(1)
	end)

	it("refuses an entry that is not a complete disposition", function()
		Support.invalidCall("complete disposition", Dispositions.apply, {}, { { code = "CMP011" } })
	end)
end)

describe("dispositions.findings", function()
	it("reads a compose-check report", function()
		local read = Dispositions.findings {
			schemaVersion = 1,
			findings = { option("a.luau", 4) },
		}
		expect(#read):toBe(1)
		expect(read[1].code):toBe "CMP011"
	end)

	it("refuses a report of another schema", function()
		Support.invalidCall("malformed", Dispositions.findings, { schemaVersion = 2, findings = {} })
	end)

	it("refuses a finding without the fields the key needs", function()
		Support.invalidCall(
			"malformed",
			Dispositions.findings,
			{ schemaVersion = 1, findings = { { code = "CMP011" } } }
		)
	end)
end)

return nil
