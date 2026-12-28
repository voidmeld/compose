--!strict
local Test = require "../harness"
local Kit = require "../../src/design/roblox-3d-library"
local UI = require "../../src/design/ui"
local Design = require "../../src/design"
local describe, it, expect = Test.describe, Test.it, Test.expect
describe("Design kit", function()
	it("places repeated frames and courses", function()
		local bays = Kit.parts("bay", { count = 2, width = 6 })
		expect(#bays):toBe(5)
		expect(bays[3].position[1]):toBe(12)
		local wall = Kit.parts("masonry", { count = 3, courses = 2, width = 2 })
		expect(#wall):toBe(7)
		expect(wall[4].size[1]):toBe(1)
		expect(wall[7].position[1]):toBe(5.5)
	end)
end)
describe("Part plans", function()
	it("orients an arch and paired roof slopes", function()
		local arch = Kit.parts("arch", { count = 5, width = 8 })
		expect(arch[3].position[2]):toBe(4)
		expect(arch[3].rotation[3]):toBe(0)
		local roof = Kit.parts("roof", { count = 2, depth = 4 })
		expect(roof[1].rotation[3]):toBe(-roof[2].rotation[3])
		expect(roof[4].position[3]):toBe(4)
		local beams = Kit.parts("timber", { count = 2, position = { 1, 2, 3 }, prefix = "Post" })
		expect(beams[2].position):toEqual { 5, 3.5, 3 }
		expect(beams[2].id):toBe "Post2"
	end)
	it("rejects invalid dimensions and oversized plans", function()
		local ok = pcall(function()
			Kit.parts("arch", { count = 2 })
		end)
		expect(ok):toBe(false)
		local valid = pcall(function()
			Kit.parts("roof", { count = 251 })
		end)
		expect(valid):toBe(false)
	end)
	it("keeps decorative physics opt in", function()
		local fields = Kit.decorative { canTouch = true }
		expect(fields.canTouch):toBe(true)
		expect(fields.canQuery):toBe(false)
		expect(fields.canCollide):toBe(false)
	end)
end)
describe("Contract shorthand", function()
	it("shares ordered inputs and keeps false values", function()
		local spec = UI.contract(
			{ title = "string", active = { type = "boolean", preview = false, kind = "readable", required = false } },
			{ { id = "press" } }
		)
		expect(spec.inputs[1].id):toBe "active"
		expect(spec.inputs[1].preview):toBe(false)
		expect(spec.inputs[1].required):toBe(false)
		expect(spec.inputs[2].required):toBe(true)
		expect(spec.outputs[1].id):toBe "press"
		expect(Kit.contract({ origin = "vector3" }).outputs):toEqual {}
	end)
	it("generates stable combinations and a single empty default", function()
		local function sample(row: { [string]: string }): string
			return (row.size or "") .. (row.state or "")
		end
		expect(Design.variants.matrix({ state = { "a", "b" }, size = { "1", "2" } }, sample)):toEqual {
			"1a",
			"1b",
			"2a",
			"2b",
		}
		expect(Design.variants.matrix({}, sample)):toEqual { "" }
		local ok = pcall(function()
			Design.variants.matrix({ state = { "a", "a" } }, sample)
		end)
		expect(ok):toBe(false)
	end)
end)
return nil
