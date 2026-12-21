--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local Cards = require "./cards"
local TestScene = require "../test-scene"

local function document(cards: Design.Library): Design.Document
	local fields: { Design.ItemField } = { { id = "id", type = "string" }, { id = "name", type = "string" } }
	local value = Design.document.new("Roster", cards, "Stack")
	value = Design.document.setContract(value, cards, {
		inputs = {
			{ id = "title", kind = "readable", type = "string", preview = "Roster" },
			{ id = "members", kind = "readable", type = "list", fields = fields, preview = {} },
			{ id = "canInvite", kind = "readable", type = "boolean", preview = true },
		},
		outputs = { { id = "onInvite" } },
	})
	local title, list, row, invite
	value, title = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.change(value, cards, title, "text", { input = "title" })
	value, list = Design.document.insert(value, cards, "n1", "Stack")
	value = Design.document.rename(value, cards, list, "Members")
	value, row = Design.document.insert(value, cards, list, "Label")
	value = Design.document.bind(value, cards, list, { from = "members", key = "id" })
	value = Design.document.change(value, cards, row, "text", { item = "name" })
	value, invite = Design.document.insert(value, cards, "n1", "Button")
	value = Design.document.change(value, cards, invite, "label", { literal = "Invite" })
	value = Design.document.change(value, cards, invite, "onActivate", { output = "onInvite" })
	value = Design.document.showWhen(value, cards, invite, "canInvite")
	return value
end

local function run(): string
	local test = TestScene.create()
	test.declareEvent("Button", "Activated")
	local runtime = Compose.createRuntime(test.adapter)
	local cards = Cards.library(runtime)
	local authored = document(cards)

	local source = Design.emit(authored, cards)
	local parsed = Design.parse(source, cards)
	assert(Design.emit(parsed, cards) == source, "emitted source parses back to the same document")

	local ada: Design.Row = { id = "a", name = "Ada" }
	local bo: Design.Row = { id = "b", name = "Bo" }
	local title = Compose.cell<<Design.Literal?>> "Guild"
	local members = Compose.cell { ada }
	local canInvite = Compose.cell<<Design.Literal?>>(true)
	local invited = 0

	local dispose, root = runtime.mount(function(): Compose.Node
		local built = Design.render(parsed, cards, {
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
		assert(type(built) == "table" or type(built) == "userdata")
		return built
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

	local button = test.childrenOf(root)[3]
	test.dispatch(button, "Activated")
	members:set { ada, bo }
	title:set "Guild of two"
	canInvite:set(false)
	runtime:settle()
	local second = shape()
	local heading = test.propertyOf(test.childrenOf(root)[1], "Text")

	dispose()
	assert(test.liveNodes() == 1, "disposing the mount releases every node the design built")
	return ("%s -> %s, %s, invited %d"):format(first, second, tostring(heading), invited)
end

return {
	name = "design-render",
	what = "authoring a design document, emitting and parsing its source, then rendering it live with bindings",
	expected = "Label Stack[1] Button -> Label Stack[2], Guild of two, invited 1",
	run = run,
}
