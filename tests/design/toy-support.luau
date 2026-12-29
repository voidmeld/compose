--!strict

local Fixture = require "./design-support"
local Design = require "../../src/design"

local kind = Fixture.kind

local idField: Design.ItemField = { id = "id", type = "string" }
local nameField: Design.ItemField = { id = "name", type = "string" }
local labelField: Design.ItemField = { id = "label", type = "string" }
local rowFields = { idField, nameField }
local ada: Design.Row = { id = "a", name = "Ada" }
local bo: Design.Row = { id = "b", name = "Bo" }
local previewRows = Fixture.listInput("rows", rowFields, nil, { ada, bo })

local CONTENT: Design.Field, FLAG: Design.Field = { type = "content" }, { type = "boolean" }
local TEXT: Design.Field, VALUE: Design.Field = { type = "string" }, { type = "value" }
local tones: Design.Field = { type = "choice", options = { "body", "title" } }

local library = Fixture.library {
	Stack = kind("Stack", { gap = { type = "number", tokens = true }, Visible = FLAG }, "list", { gap = 4 }),
	Label = kind("Label", { text = TEXT, tone = tones }, "none", { text = "Label" }),
	Button = kind("Button", { label = TEXT, onActivate = { type = "event" } }),
	List = kind("List", { itemSize = { type = "number" } }, "template"),
	Flash = kind("Flash", { target = { type = "node" } }),
	Panel = kind("Panel", { title = TEXT }, "slot"),
	Slot = kind("Slot", { content = CONTENT }),
}
library.token = "UI.token"
library.kinds.Panel.slot = "content"
local listKind = library.kinds.List
listKind.template, listKind.source, listKind.key = "render", "from", "key"

local function toyWith(kinds: { [string]: Design.Kind }): Design.Library
	return Fixture.withKinds(library, kinds)
end

local function sample(): Fixture.Draft
	local draft = Fixture.draft("Scores", library, "Stack", {
		{ id = "title", kind = "readable", type = "string", preview = "High scores" },
		previewRows,
		{ id = "showClose", kind = "value", type = "boolean", preview = true },
	}, { { id = "onClose" } })
	draft.add("n1", "Label", { text = { input = "title" } })
	local list = draft.list("n1", "rows")
	draft.add(list, "Label", { text = { item = "name" } })
	draft.add("n1", "Button", { onActivate = { output = "onClose", args = { "back" } } })
	draft.set("n1", { Visible = { input = "showClose" }, gap = { token = "space.m" } })
	return draft
end

return {
	CONTENT = CONTENT,
	TEXT = TEXT,
	VALUE = VALUE,
	idField = idField,
	labelField = labelField,
	nameField = nameField,
	rowFields = rowFields,
	ada = ada,
	bo = bo,
	previewRows = previewRows,
	library = library,
	toyWith = toyWith,
	sample = sample,
	required = function(
		id: string,
		valueType: Design.InputType,
		inputKind: ("value" | "readable" | "cell")?
	): Design.Input
		return { id = id, kind = inputKind or "value", type = valueType, required = true }
	end,
	childIds = function(node: Design.Node): { string }
		local ids: { string } = {}
		for _, child in node.children do
			table.insert(ids, child.id)
		end
		return ids
	end,
	rootOf = function(session: Design.Session): Design.Node
		return session.document:peek().root
	end,
	collector = function(): ({ { Design.Literal } }, (arguments: { Design.Literal }) -> ())
		local received: { { Design.Literal } } = {}
		return received, function(arguments: { Design.Literal })
			table.insert(received, arguments)
		end
	end,
	taggedToy = function(): (Design.Library, { { string } })
		local toy, applied = toyWith {}, {}
		local function apply(_node: unknown, tags: { string })
			table.insert(applied, tags)
		end
		toy.tags = { call = "UI.tag", apply = apply }
		return toy, applied
	end,
	fixedToken = function(_name: string): Design.Literal
		return 8
	end,
}
