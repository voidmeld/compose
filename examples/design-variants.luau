--!strict

local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local TestScene = require "../test-scene"

local function stall(cards: Design.Library): Design.Document
	local doc = Design.document
	local v = doc.setContract(doc.new("Stall", cards, "Stack"), cards, {
		inputs = {
			{
				id = "season",
				kind = "value",
				type = "string",
				required = true,
				options = { "summer", "autumn", "winter" },
				preview = "summer",
			},
		},
		outputs = {},
	})
	v = Cards.addNode(v, cards, "n1", "Label", "Sign", "text", { literal = "Fruit" })
	v = Cards.addNode(v, cards, "n1", "Label", "Awning", "text", { literal = "Striped" })
	local lamp
	v, lamp = Cards.addNode(v, cards, "n1", "Label", "Lamp", "text", { literal = "Lit" })
	return doc.showWhen(v, cards, lamp, "season", { "autumn", "winter" })
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local cards = Cards.library(runtime)
	local base = stall(cards)
	local bakery = Design.variants.parse [[
return {
	schema = "compose-design-variant/1",
	name = "StallBakery",
	change = { ["/Sign"] = { props = { text = "Bread" } } },
	remove = { "/Awning" },
	insert = { { into = "/", after = "Sign", node = { kind = "Label", name = "Oven", props = { text = "Warm" } } } },
}
]]
	local resolved = Design.variants.apply(base, bakery, cards)
	local module = Design.variants.emit(Design.variants.diff(base, resolved))
	assert(
		Design.emit(Design.variants.apply(base, Design.variants.parse(module), cards), cards)
			== Design.emit(resolved, cards),
		"variant round-trip mismatch"
	)
	assert(#module < #Design.emit(resolved, cards), "variant larger than design")

	local function texts(document: Design.Document, season: string): string
		local dispose, root = runtime.mount(function(): Compose.Node
			return Cards.render(document, cards, { inputs = { season = season } })
		end, test.root)
		local found: { string } = {}
		for _, child in test.childrenOf(root) do
			table.insert(found, tostring(test.propertyOf(child, "Text")))
		end
		dispose()
		return table.concat(found, "+")
	end

	return ("%s | %s | %s"):format(texts(base, "summer"), texts(base, "winter"), texts(resolved, "winter"))
end

return {
	name = "design-variants",
	what = "one base design, a variant kept as a small difference, and a node shown for some options of an enum input",
	expected = "Fruit+Striped | Fruit+Striped+Lit | Bread+Warm+Lit",
	run = run,
}
