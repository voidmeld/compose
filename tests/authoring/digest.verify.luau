--!strict
local Author = require "../../authoring"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function dig(entries: { Author.Entry }, name: string?): string
	return Author.digest(Author.set { name = name or "props", idKey = "id", entries = entries })
end

describe("Author.digest", function()
	local cases: { { title: string, a: { Author.Entry }, b: { Author.Entry }, same: boolean, bName: string? } } = {
		{
			title = "is stable across entry key order",
			a = { { id = "torch", model = "TorchA", tier = 2, lit = true } },
			b = { { lit = true, tier = 2, model = "TorchA", id = "torch" } },
			same = true,
		},
		{
			title = "is stable across entry array order",
			a = { { id = "torch" }, { id = "crate" } },
			b = { { id = "crate" }, { id = "torch" } },
			same = true,
		},
		{
			title = "changes when a field value changes",
			a = { { id = "torch", tier = 2 } },
			b = { { id = "torch", tier = 3 } },
			same = false,
		},
		{
			title = "changes when the set name changes",
			a = { { id = "torch" } },
			b = { { id = "torch" } },
			same = false,
			bName = "clutter",
		},
		{
			title = "distinguishes the string 2 from the number 2",
			a = { { id = "torch", tier = 2 } },
			b = { { id = "torch", tier = "2" } },
			same = false,
		},
	}
	it("is deterministic for the same set", function()
		local set =
			Author.set { name = "props", idKey = "id", entries = { { id = "torch", model = "TorchA", tier = 2 } } }
		expect(Author.digest(set)):toBe(Author.digest(set))
	end)
	for _, case in cases do
		it(case.title, function()
			expect(dig(case.a) == dig(case.b, case.bName)):toBe(case.same)
		end)
	end
	it("renders as fixed-width lowercase hex", function()
		local d = dig {}
		expect({ string.match(d, "^%x+$") ~= nil, #d, d }):toEqual { true, 16, string.lower(d) }
	end)
end)

return nil
