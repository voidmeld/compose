--!strict
local Test, Support, Design = require "../harness", require "../support", require "../../src/design"
local Kit, UI = require "../../src/design/roblox-3d-library", require "../../src/design/ui"
local describe, it, expect = Test.describe, Test.it, Test.expect
local parts, matrix, expectThrows = Kit.parts, Design.variants.matrix, Support.invalidCall
describe("Design kit", function()
	it("places repeated frames and courses", function()
		local b, w = parts("bay", { count = 2, width = 6 }), parts("masonry", { count = 3, courses = 2, width = 2 })
		expect({ #b, b[3].position[1], #w, w[4].size[1], w[7].position[1] }):toEqual { 5, 12, 7, 1, 5.5 }
	end)
end)
describe("Part plans", function()
	it("orients an arch and paired roof slopes", function()
		local a, r = parts("arch", { count = 5, width = 8 }), parts("roof", { count = 2, depth = 4 })
		local b = parts("timber", { count = 2, position = { 1, 2, 3 }, prefix = "Post" })
		expect({ a[3].position[2], a[3].rotation[3], r[1].rotation[3] == -r[2].rotation[3] }):toEqual { 4, 0, true }
		expect({ r[4].position[3], b[2].id, b[2].position }):toEqual { 4, "Post2", { 5, 3.5, 3 } }
	end)
	it("rejects invalid dimensions and oversized plans", function()
		expectThrows("", parts, "arch", { count = 2 })
		expectThrows("", parts, "roof", { count = 251 })
	end)
	it("keeps decorative physics opt in", function()
		local fields = Kit.decorative { canTouch = true }
		expect({ fields.canTouch, fields.canQuery, fields.canCollide }):toEqual { true, false, false }
	end)
end)
describe("Contract shorthand", function()
	it("shares ordered inputs and keeps false values", function()
		local s = UI.contract(
			{ title = "string", active = { type = "boolean", preview = false, kind = "readable", required = false } },
			{ { id = "press" } }
		)
		local i = s.inputs
		expect({ i[1].id, i[1].preview, i[1].required, i[2].required }):toEqual { "active", false, false, true }
		expect({ s.outputs[1].id, Kit.contract({ origin = "vector3" }).outputs }):toEqual { "press", {} }
	end)
	it("generates stable combinations and a single empty default", function()
		local function f(r: { [string]: string }): string
			return (r.size or "") .. (r.state or "")
		end
		expect({ matrix({ state = { "a", "b" }, size = { "1", "2" } }, f), matrix({}, f) }):toEqual {
			{ "1a", "1b", "2a", "2b" },
			{ "" },
		}
		expectThrows("", matrix, { state = { "a", "a" } }, f)
	end)
end)
return nil
