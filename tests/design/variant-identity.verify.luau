--!strict

local Design = require "../../src/design"
local Fixture = require "./design-support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document

local library = Fixture.library {
	Stack = Fixture.kind("Stack", {}, "list"),
	Label = Fixture.kind("Label", { text = { type = "string" } }, "none", { text = "Label" }),
	Flash = Fixture.kind("Flash", { target = { type = "node" } }, "list"),
}
library.keyed = "Toy.keyed"

local ROW_FIELDS: { Design.ItemField } = {
	{ id = "id", type = "string" },
	{ id = "kind", type = "string", options = { "plain", "flash" } },
}

local function variantRows(root: string): Fixture.Draft
	return Fixture.draft("Rows", library, root, {
		Fixture.listInput("rows", ROW_FIELDS),
		Fixture.listInput("details", { { id = "id", type = "string" } }),
	})
end

local function flashCase(target: string?): Design.RowVariant
	local props: Fixture.Values = if target then { target = { node = target } } else {}
	return { item = "kind", cases = { { value = "flash", kind = "Flash", props = props, children = {} } } }
end

describe("design variant node identity", function()
	it("remaps ids inside row-variant case properties when a node is duplicated or pasted", function()
		local draft = variantRows "Stack"
		local group = draft.add("n1", "Stack")
		draft.add(group, "Label", nil, "Target")
		local list = draft.add(group, "Stack")
		local row = draft.add(list, "Stack")
		draft.bind(list, "rows", "id")
		draft.doc = Doc.setRowVariant(draft.doc, library, row, flashCase "n3")

		local session = Design.session(library, draft.doc)
		session.select(group)
		expect(session.duplicate()):toBe(true)
		expect(session.copy()):toBe(true)
		expect(session.paste()):toBe(true)

		local copies = 0
		for _, entry in Doc.nodes(session.document:peek().root) do
			local target, holder = entry.node.children[1], entry.node.children[2]
			if target and holder and target.name == "Target" then
				copies += 1
				local variant = assert(holder.children[1].rowVariant)
				expect(assert(variant.cases[1].props.target).node):toBe(target.id)
			end
		end
		expect(copies):toBe(3)
	end)

	it("renumbers the bound row of a variant node once when source is parsed", function()
		local draft = variantRows "Stack"
		local list = draft.add("n1", "Stack")
		local row = draft.add(list, "Stack")
		draft.bind(list, "rows", "id")
		draft.add(row, "Label", nil, "Header")
		draft.add(row, "Label", nil, "Divider")
		local detail = draft.add(row, "Label", nil, "Detail")
		draft.bind(row, "details", "id", detail)
		local plain = Design.emit(draft.doc, library)
		expect(Design.parse(plain, library)):toEqual(draft.doc)

		local head = "render = function(current: Toy.Readable<RowsItem>)\n"
		local at = select(2, string.find(plain, head, 1, true))
		assert(at, "the emitted row function changed shape")
		local case = 'if current:peek().kind == "flash" then return UI.Flash "Stack" {} end\n'
		local varied = string.sub(plain, 1, at) .. case .. string.sub(plain, at + 1)
		expect(function()
			Design.parse(varied, library)
		end):toThrow(`Flash repeats unknown row {detail}`)
	end)
end)

return nil
