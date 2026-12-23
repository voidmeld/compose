--!strict

local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local TestScene = require "../test-scene"

local function badge(cards: Design.Library): Design.Document
	local doc = Design.document
	local v = doc.setContract(doc.new("Badge", cards, "Label"), cards, {
		inputs = {
			{ id = "name", kind = "value", type = "string", required = true, preview = "Badge" },
			{ id = "caption", kind = "readable", type = "string", required = true, preview = "New" },
		},
		outputs = {},
	})
	return doc.change(doc.nameFromInput(v, cards, "n1", "name"), cards, "n1", "text", { input = "caption" })
end

local function header(assembly: Design.Library): Design.Document
	local doc = Design.document
	local v = doc.setContract(doc.new("Header", assembly, "Stack"), assembly, {
		inputs = {
			{
				id = "layout",
				kind = "value",
				type = "string",
				required = true,
				options = { "stacked", "inline" },
				preview = "stacked",
			},
			{ id = "status", kind = "readable", type = "string", required = true, preview = "Open" },
		},
		outputs = {},
	})
	v = Cards.addNode(v, assembly, "n1", "Badge", "Status", "caption", { input = "status" })
	return doc.setRootVariant(
		v,
		assembly,
		{ input = "layout", value = "inline", kind = "Row", props = { gap = { literal = 8 } } }
	)
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local cards = Cards.library(runtime)
	local assembly = Design.imports(cards, {
		Badge = {
			source = Compose.cell(Design.emit(badge(cards), cards)),
			call = "Badge",
			prelude = { 'local Badge = require("./Badge")' },
		},
	})
	local document = header(assembly)
	local source = Design.emit(document, assembly)
	assert(string.find(source, "Badge(UI, {", 1, true), "missing component call")
	assert(Design.emit(Design.parse(source, assembly), assembly) == source, "round-trip mismatch")

	local status = Compose.cell<<Design.Literal?>> "Open"
	local function mount(layout: string): (() -> (), Compose.Node)
		return runtime.mount(function(): Compose.Node
			return Cards.render(
				document,
				assembly,
				{ inputs = { layout = layout }, bindings = { status = { readable = status } } }
			)
		end, test.root)
	end
	local function describe(root: Compose.Node): string
		local parts: { string } = {}
		for _, child in test.childrenOf(root) do
			table.insert(parts, `{tostring(test.propertyOf(child, "Name"))}={tostring(test.propertyOf(child, "Text"))}`)
		end
		return `{test.kindOf(root)}({table.concat(parts, ", ")})`
	end

	local disposeStacked, stacked = mount "stacked"
	local disposeInline, inline = mount "inline"
	status:set "Closed"
	runtime:settle()
	local result = `{describe(stacked)} {describe(inline)}`
	disposeStacked()
	disposeInline()
	return result
end

return {
	name = "design-imports",
	what = "a reusable design imported as a kind, and a root variant selected by a static enum input",
	expected = "Stack(Status=Closed) Row(Status=Closed)",
	run = run,
}
