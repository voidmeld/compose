--!strict

local Design = require "../../src/design"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local library: Design.Library = {
	name = "Test",
	parameter = "UI",
	parameterType = "Controls",
	prelude = {},
	returnType = "Target",
	readable = "Readable",
	cell = "Cell",
	sequence = { call = "play", toward = "toward" },
	kinds = {
		Box = {
			fields = {},
			children = "list",
			call = "UI.Box",
			build = function(): unknown
				return nil
			end,
		},
	},
}

local function sample(): Design.Document
	local doc = Doc.new("Panel", library, "Box")
	doc.sequences = { { id = "open", steps = { { delay = "short" } } } }
	doc.targets = {
		{ id = "wide", kind = "still", path = "refs/front.png", view = "front", audio = false },
		{
			id = "intro",
			kind = "clip",
			path = "refs/open.mp4",
			sequence = "open",
			audio = true,
			note = 'Check "start"',
		},
	}
	return Doc.validate(doc, library)
end

describe("design capture plans", function()
	it("preserves target order and overrides fallback views", function()
		local doc = sample()
		local plan = Design.capturePlan(doc, { "unused" }, "3d")
		expect(plan):toEqual {
			{
				document = "Panel",
				space = "3d",
				id = "wide",
				kind = "still",
				targetPath = "refs/front.png",
				view = "front",
				audio = false,
			},
			{
				document = "Panel",
				space = "3d",
				id = "intro",
				kind = "clip",
				targetPath = "refs/open.mp4",
				sequence = "open",
				audio = true,
				note = 'Check "start"',
			},
		}
		expect(Design.capturePlan(doc, nil, "3d")):toEqual(plan)
	end)

	it("uses default views only when targets are absent or empty", function()
		local doc = Doc.new("Panel", library, "Box")
		expect(Design.capturePlan(doc)):toEqual {}
		local views = { "side", "top" }
		local plan = Design.capturePlan(doc, views)
		expect(plan):toEqual {
			{ document = "Panel", space = "2d", id = "side", kind = "still", view = "side" },
			{ document = "Panel", space = "2d", id = "top", kind = "still", view = "top" },
		}
		local source = Design.emit(doc, library)
		expect(string.find(source, "targets")):toBe(nil)
		doc.targets = {}
		expect(Design.emit(doc, library)):toBe(source)
		expect(Design.capturePlan(doc, views)):toEqual(plan)
	end)

	it("round trips metadata exactly and refuses an invalid kind", function()
		local doc = sample()
		local code = Design.emit(doc, library)
		local parsed = Design.parse(code, library)
		expect(parsed.targets):toEqual(doc.targets)
		expect(Design.emit(parsed, library)):toBe(code)
		expect(function()
			Design.parse((string.gsub(code, '"clip"', '"other"')), library)
		end):toThrow "Unknown target kind"
	end)

	it("isolates copies and keeps snapshots through mutations, undo and redo", function()
		local doc = sample()
		local history = Design.history(doc)
		local edited = Doc.rename(doc, library, doc.root.id, "Frame")
		expect(edited.targets):toEqual(doc.targets)
		assert(edited.targets)[1].path = "new.png"
		history.commit(edited)
		expect(history.undo()):toBe(true)
		expect(assert(history.current().targets)[1].path):toBe "refs/front.png"
		expect(history.redo()):toBe(true)
		expect(assert(history.current().targets)[1].path):toBe "new.png"
	end)

	it("replaces and clears variant targets without sharing records", function()
		local base = sample()
		local edited = Doc.copy(base)
		edited.targets = { { id = "side", kind = "still", path = "side.png" } }
		local variants = Design.variants
		local delta = variants.parse(variants.emit(variants.diff(base, edited)))
		local result = variants.apply(base, delta, library)
		assert(delta.targets)[1].path = "changed.png"
		expect(result.targets):toEqual(edited.targets)
		edited.targets = nil
		expect(variants.apply(base, variants.diff(base, edited), library).targets):toBe(nil)
	end)

	it("requires unique identifiers and reserves audio for clips", function()
		local doc = sample()
		local still = assert(doc.targets)[1]
		for _, id in { "", "bad id", "intro" } do
			still.id = id
			expect(function()
				Doc.validate(doc, library)
			end):toThrow()
		end
		still.id = "wide"
		still.audio = true
		expect(function()
			Doc.validate(doc, library)
		end):toThrow "Only clips"
	end)

	it("requires a declared sequence even when the document has none", function()
		local doc = sample()
		assert(doc.targets)[2].sequence = "missing"
		expect(function()
			Doc.validate(doc, library)
		end):toThrow "Unknown target sequence"
		doc.sequences = nil
		expect(function()
			Doc.validate(doc, library)
		end):toThrow "Unknown target sequence"
	end)

	it("limits paths to 256 bytes and rejects traversal and absolute paths", function()
		local doc = sample()
		local still = assert(doc.targets)[1]
		still.path = string.rep("a", 256)
		Doc.validate(doc, library)
		for _, path in { "", " ", "/root", "../file", "a/../b", "a/..", "..\\file", "C:/file", string.rep("a", 257) } do
			still.path = path
			expect(function()
				Doc.validate(doc, library)
			end):toThrow "relative target path"
		end
	end)
end)

return nil
