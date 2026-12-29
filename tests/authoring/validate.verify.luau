--!strict
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local function makeSet(name: string, entries: { Author.Entry })
	return Author.set { name = name, idKey = "id", entries = entries }
end
local function models()
	return makeSet("models", { { id = "torch-a" }, { id = "crate-a" } })
end
local function reportsOne(title: string, entries: { Author.Entry }, rules: Author.Rules, id: string, rule: string)
	return function(detail: string)
		it(title, function()
			local ok, got = Author.validate(makeSet("props", entries), rules)
			expect({ ok, got }):toEqual { false, { { setName = "props", entryId = id, rule = rule, detail = detail } } }
		end)
	end
end

describe("Author.validate", function()
	it("answers ok with no violations for a clean set", function()
		local ok, got = Author.validate(models(), { idPattern = "^%l+%-%l$", unique = true })
		expect({ ok, #got }):toEqual { true, 0 }
	end)
	local p1: Author.Rules = { idPattern = "^%l[%l%d%-]*$" }
	local r1: Author.Rules = { refs = { { field = "model", into = models() } } }
	local r2: Author.Rules = { refs = { { field = "tier", oneOf = { "near", "mid", "far" } } } }
	reportsOne(
		"reports an id that does not match idPattern, as a structured record",
		{ { id = "Torch" } },
		p1,
		"Torch",
		"idPattern"
	) 'id "Torch" does not match pattern "^%l[%l%d%-]*$"'
	reportsOne(
		"reports a duplicated id once per extra occurrence",
		{ { id = "torch" }, { id = "torch" } },
		{ unique = true },
		"torch",
		"unique"
	) 'id "torch" appears more than once (first at entry 1, again at entry 2)'
	reportsOne(
		"reports a missing required field",
		{ { id = "torch", model = "TorchA" }, { id = "crate" } },
		{ required = { "model" } },
		"crate",
		"required"
	) 'required field "model" is missing'
	reportsOne(
		"reports a reference whose target id is not in the other set",
		{ { id = "torch", model = "torch-a" }, { id = "ghost", model = "phantom-x" } },
		r1,
		"ghost",
		"refs"
	) 'field "model" = "phantom-x" is not an id in set "models"'
	reportsOne(
		"reports a field value outside a declared oneOf list",
		{ { id = "torch", tier = "near" }, { id = "crate", tier = "cosmic" } },
		r2,
		"crate",
		"refs"
	) 'field "tier" = "cosmic" is not one of: "near", "mid", "far"'
	it("collects every violation in entry order rather than stopping at the first", function()
		local e: { Author.Entry } = { { id = "Bad One" }, { id = "torch" }, { id = "Bad One" } }
		local ok, got = Author.validate(makeSet("props", e), { idPattern = "^%l+$", unique = true })
		expect({ ok, #got, got[1].rule, got[1].entryId, got[2].rule, got[3].rule }):toEqual {
			false,
			3,
			"idPattern",
			"Bad One",
			"idPattern",
			"unique",
		}
	end)
	it("refuses a refs rule that names neither into nor oneOf", function()
		Support.invalidCall("refs", Author.validate, models(), { refs = { { field = "model" } } })
	end)
end)

return nil
