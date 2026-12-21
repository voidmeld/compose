--!strict

local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local TestScene = require "../test-scene"

local function badge(cards: Design.Library): Design.Document
	local value = Design.document.new("Badge", cards, "Label")
	value = Design.document.setContract(value, cards, {
		inputs = {
			{ id = "name", kind = "value", type = "string", required = true, preview = "Badge" },
			{ id = "caption", kind = "readable", type = "string", required = true, preview = "New" },
		},
		outputs = {},
	})
	value = Design.document.nameFromInput(value, cards, "n1", "name")
	return Design.document.change(value, cards, "n1", "text", { input = "caption" })
end

local function header(assembly: Design.Library): Design.Document
	local value = Design.document.new("Header", assembly, "Stack")
	value = Design.document.setContract(value, assembly, {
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
	local status
	value, status = Design.document.insert(value, assembly, "n1", "Badge")
	value = Design.document.rename(value, assembly, status, "Status")
	value = Design.document.change(value, assembly, status, "caption", { input = "status" })
	return Design.document.setRootVariant(value, assembly, {
		input = "layout",
		value = "inline",
		kind = "Row",
		props = { gap = { literal = 8 } },
	})
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local cards = Cards.library(runtime)

	local badgeSource = Compose.cell(Design.emit(badge(cards), cards))
	local assembly = Design.imports(cards, {
		Badge = { source = badgeSource, call = "Badge", prelude = { 'local Badge = require("./Badge")' } },
	})
	local document = header(assembly)
	local source = Design.emit(document, assembly)
	assert(string.find(source, "Badge(UI, {", 1, true), "an imported design emits as a call to its component")
	assert(Design.emit(Design.parse(source, assembly), assembly) == source, "the assembly round-trips through source")

	local status = Compose.cell<<Design.Literal?>> "Open"
	local function mount(layout: string): (() -> (), Compose.Node)
		return runtime.mount(function(): Compose.Node
			local built = Design.render(document, assembly, {
				inputs = { layout = layout },
				bindings = { status = { readable = status } },
			})
			assert(type(built) == "table" or type(built) == "userdata")
			return built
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
