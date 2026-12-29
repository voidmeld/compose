--!strict

local Document = require "./document"
local Header = require "./source-header"
local Literals = require "./source-literal"
local Tokens = require "./tokens"
local Types = require "./types"

type Node = Types.Node
type Props = { [string]: Types.Value }
type Record = Literals.Record

local text, optional, flag = Literals.text, Literals.optional, Literals.flag
local list, stringList = Literals.list, Literals.stringList
local SCENE_BINDINGS: { [string]: boolean } = { literal = true, input = true, item = true, node = true, token = true }

local function sceneProps(record: Record): Props
	local fields = record.props
	assert(type(fields) == "table", "Scene nodes need props")
	local props: Props = {}
	for key, entry in fields do
		assert(type(key) == "string" and type(entry) == "table", "Invalid scene property")
		for field in entry do
			assert(type(field) == "string" and SCENE_BINDINGS[field], `Unsupported scene property binding {field}`)
		end
		props[key] = {
			literal = entry.literal,
			input = optional(entry, "input"),
			item = optional(entry, "item"),
			node = optional(entry, "node"),
			token = optional(entry, "token"),
		}
	end
	return props
end

local sceneNode: (Record) -> Node

local function sceneCase(case: Record): Types.VariantCase
	return {
		value = text(case, "value"),
		kind = text(case, "kind"),
		props = sceneProps(case),
		children = list(case, "children", sceneNode),
	}
end

function sceneNode(record: Record): Node
	local bind = record.bind
	local row = record.rowVariant
	local variant: Types.RowVariant? = nil
	if row ~= nil then
		assert(type(row) == "table", "Invalid scene row variant")
		local cases = list(row, "cases", sceneCase)
		variant = { item = text(row, "item"), cases = cases }
	end
	assert(bind == nil or type(bind) == "table", "Invalid scene binding")
	assert(record.tags == nil and record.tagBinding == nil, "Scene tags are not supported in a literal preview")
	return {
		id = text(record, "id"),
		name = text(record, "name"),
		kind = text(record, "kind"),
		props = sceneProps(record),
		children = list(record, "children", sceneNode),
		nameField = optional(record, "nameField"),
		nameInput = optional(record, "nameInput"),
		when = optional(record, "when"),
		whenIs = stringList(
			record.whenIs,
			"Scene enum conditions list text options",
			"Scene enum conditions list text options"
		),
		slot = optional(record, "slot"),
		hidden = flag(record, "hidden"),
		locked = flag(record, "locked"),
		bind = if bind
			then { from = text(bind, "from"), key = text(bind, "key"), row = optional(bind, "row") }
			else nil,
		rowVariant = variant,
	}
end

local function returnedTable(cursor: Tokens.Cursor): Record
	local tokens = cursor.tokens
	local last = #tokens
	local start = last - 1
	if tokens[start] and tokens[start].text == "return" and tokens[last].kind == "name" then
		local name = tokens[last].text
		last -= 2
		while start > 1 and tokens[start].text ~= "local" do
			start -= 1
		end
		assert(tokens[start].text == "local" and tokens[start + 1].text == name, "Expected a returned scene local")
		start += 2
		if tokens[start].text == ":" then
			start += 1
			while start < last and (tokens[start].kind == "name" or tokens[start].text == ".") do
				start += 1
			end
		end
		assert(tokens[start].text == "=", "Expected a scene initializer")
	else
		while start > 1 and tokens[start].text ~= "return" do
			start -= 1
		end
		assert(tokens[start] and tokens[start].text == "return", "Expected a returned scene table")
	end
	cursor.at = start + 1
	local value = Literals.read(cursor)
	assert(cursor.at == last + 1 and type(value) == "table", "Expected a single scene literal")
	return value
end

return function(code: string, library: Types.Library): Types.Document
	local data = returnedTable(Tokens.cursor(code))
	assert(data.schema == "compose-design/1" and data.library == "Roblox3D", "Expected a Roblox3D design")
	local root, nextId = data.root, data.nextId
	assert(type(root) == "table" and type(nextId) == "number", "Missing scene root or nextId")
	local other = data.rootVariant
	local variant: Types.RootVariant? = nil
	if other ~= nil then
		assert(type(other) == "table", "Invalid scene root variant")
		variant = {
			input = text(other, "input"),
			value = text(other, "value"),
			kind = text(other, "kind"),
			props = sceneProps(other),
			children = if other.children ~= nil then list(other, "children", sceneNode) else nil,
		}
	end
	return Document.validate({
		schema = "compose-design/1",
		name = text(data, "name"),
		library = "Roblox3D",
		nextId = nextId,
		contract = Header.readContract(data),
		state = Header.readState(data),
		sequences = Header.readSequences(data),
		targets = Header.readTargets(data.targets),
		root = sceneNode(root),
		rootVariant = variant,
	}, library)
end
