--!strict
local Author = require "../../authoring"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function props(entries: { Author.Entry }?)
	return Author.set {
		name = "props",
		idKey = "id",
		roleKey = "role",
		entries = entries or {
			{ id = "torch", role = "light" },
			{ id = "lantern", role = "light" },
			{ id = "crate", role = "clutter" },
		},
	}
end

describe("Author.coverage", function()
	it("answers full coverage when every id is in the key list", function()
		local r = Author.coverage(props(), { "torch", "lantern", "crate" })
		expect({ #r.missingIds, #r.missingRoles, #r.unknownKeys }):toEqual { 0, 0, 0 }
	end)
	it("surfaces a registry key that names no authored entry", function()
		local r = Author.coverage(props(), { "torch", "lantern", "crate", "throne" })
		expect({ #r.missingIds, r.unknownKeys }):toEqual { 0, { "throne" } }
	end)
	it("reports missing ids and roles sorted, regardless of authored order", function()
		local r =
			Author.coverage(props { { id = "zeppelin", role = "vehicle" }, { id = "anvil", role = "clutter" } }, {})
		expect({ r.missingIds, r.missingRoles }):toEqual { { "anvil", "zeppelin" }, { "clutter", "vehicle" } }
	end)
	it("reports a role as soon as any one of its entries falls through", function()
		local a, b = Author.coverage(props(), { "torch", "crate" }), Author.coverage(props(), { "torch", "lantern" })
		expect({ a.missingIds, a.missingRoles, b.missingIds, b.missingRoles }):toEqual {
			{ "lantern" },
			{ "light" },
			{ "crate" },
			{ "clutter" },
		}
	end)
end)

return nil
