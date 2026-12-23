--!strict

local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local TestScene = require "../test-scene"

local function document(cards: Design.Library): Design.Document
	local doc = Design.document
	local fields: { Design.ItemField } = { { id = "id", type = "string" }, { id = "name", type = "string" } }
	local v = doc.setContract(doc.new("Roster", cards, "Stack"), cards, {
		inputs = {
			{ id = "title", kind = "readable", type = "string", preview = "Roster" },
			{ id = "members", kind = "readable", type = "list", fields = fields, preview = {} },
			{ id = "canInvite", kind = "readable", type = "boolean", preview = true },
		},
		outputs = { { id = "onInvite" } },
	})
	v = Cards.addNode(v, cards, "n1", "Label", nil, "text", { input = "title" })
	local list, row, invite
	v, list = Cards.addNode(v, cards, "n1", "Stack", "Members")
	v, row = doc.insert(v, cards, list, "Label")
	v = doc.bind(v, cards, list, { from = "members", key = "id" })
	v = doc.change(v, cards, row, "text", { item = "name" })
	v, invite = Cards.addNode(v, cards, "n1", "Button", nil, "label", { literal = "Invite" })
	v = doc.change(v, cards, invite, "onActivate", { output = "onInvite" })
	return doc.showWhen(v, cards, invite, "canInvite")
end

local function run(): string
	local test = TestScene.create()
	test.declareEvent("Button", "Activated")
	local runtime = Compose.createRuntime(test.adapter)
	local cards = Cards.library(runtime)
	local source = Design.emit(document(cards), cards)
	local parsed = Design.parse(source, cards)
	assert(Design.emit(parsed, cards) == source, "round-trip mismatch")

	local ada: Design.Row, bo: Design.Row = { id = "a", name = "Ada" }, { id = "b", name = "Bo" }
	local title, members, canInvite =
		Compose.cell<<Design.Literal?>> "Guild", Compose.cell { ada }, Compose.cell<<Design.Literal?>>(true)
	local invited = 0
	local dispose, root = runtime.mount(function(): Compose.Node
		return Cards.render(parsed, cards, {
			bindings = {
				title = { readable = title },
				members = { rows = members },
				canInvite = { readable = canInvite },
			},
			outputs = {
				onInvite = function()
					invited += 1
				end,
			},
		})
	end, test.root)
	runtime:settle()

	local function shape(): string
		local names: { string } = {}
		for _, child in test.childrenOf(root) do
			local own = test.childrenOf(child)
			table.insert(names, `{test.kindOf(child)}{if #own > 0 then `[{#own}]` else ""}`)
		end
		return table.concat(names, " ")
	end
	local first = shape()
	test.dispatch(test.childrenOf(root)[3], "Activated")
	members:set { ada, bo }
	title:set "Guild of two"
	canInvite:set(false)
	runtime:settle()
	local second, heading = shape(), test.propertyOf(test.childrenOf(root)[1], "Text")
	dispose()
	assert(test.liveNodes() == 1, "leaked nodes")
	return ("%s -> %s, %s, invited %d"):format(first, second, tostring(heading), invited)
end

return {
	name = "design-render",
	what = "authoring a design document, emitting and parsing its source, then rendering it live with bindings",
	expected = "Label Stack[1] Button -> Label Stack[2], Guild of two, invited 1",
	run = run,
}
