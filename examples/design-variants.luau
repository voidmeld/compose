--!strict

local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local TestScene = require "../test-scene"

local function stall(cards: Design.Library): Design.Document
	local value = Design.document.new("Stall", cards, "Stack")
	value = Design.document.setContract(value, cards, {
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
	local sign, awning, lamp
	value, sign = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.rename(value, cards, sign, "Sign")
	value = Design.document.change(value, cards, sign, "text", { literal = "Fruit" })
	value, awning = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.rename(value, cards, awning, "Awning")
	value = Design.document.change(value, cards, awning, "text", { literal = "Striped" })
	value, lamp = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.rename(value, cards, lamp, "Lamp")
	value = Design.document.change(value, cards, lamp, "text", { literal = "Lit" })
	return Design.document.showWhen(value, cards, lamp, "season", { "autumn", "winter" })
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

	local recorded = Design.variants.diff(base, resolved)
	local module = Design.variants.emit(recorded)
	local again = Design.variants.apply(base, Design.variants.parse(module), cards)
	assert(Design.emit(again, cards) == Design.emit(resolved, cards), "a recorded variant rebuilds the same design")
	assert(#module < #Design.emit(resolved, cards), "the variant module is smaller than the design it describes")

	local function texts(document: Design.Document, season: string): string
		local dispose, root = runtime.mount(function(): Compose.Node
			local built = Design.render(document, cards, { inputs = { season = season } })
			assert(type(built) == "table" or type(built) == "userdata")
			return built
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
