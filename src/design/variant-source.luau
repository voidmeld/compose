--!strict

local Copies = require "./document-copy"
local Header = require "./source-header"
local Paths = require "./variant-paths"
local Source = require "./source"
local Types = require "./types"

type Literal = Types.Literal
type Variant = Types.Variant
type Record = { [string | number]: Literal }

local checked = Paths.erase<<(data: Record) -> Variant>>(Paths.identity)

local function schemaMap(spec: string, base: { [string]: string }?): { [string]: string }
	local map: { [string]: string } = if base then table.clone(base) else {}
	for _, entry in string.split(spec, ",") do
		local colon = string.find(entry, ":", 1, true)
		assert(colon)
		map[string.sub(entry, 1, colon - 1)] = string.sub(entry, colon + 1)
	end
	return map
end

local KEYS =
	schemaMap "schema:string,expect:table,name:string,previews:table,contract:table,state:table,sequences:table,targets:table,typeImports:table,rootVariant:table,clear:table,remove:table,change:table,insert:table"
local CHANGE_FIELDS = schemaMap "name:string,kind:string,props:table,unset:table,node:table,clear:table"
local NODE_FIELDS =
	schemaMap "when:string,whenIs:table,tags:table,bind:table,nameField:string,nameInput:string,hidden:boolean,locked:boolean,tagBinding:table,rowVariant:table,slot:string"
local INSERTED_FIELDS = schemaMap("id:string,kind:string,name:string,props:table,children:table", NODE_FIELDS)

local function tableOf(value: Literal?, message: string): Record
	if value == nil then
		return {}
	end
	assert(type(value) == "table", message)
	return value
end

local function known(record: Record, fields: { [string]: string }, what: string)
	for key, value in record do
		local wanted = if type(key) == "string" then fields[key] else nil
		assert(wanted ~= nil, `{what} has no field {key}`)
		assert(type(value) == wanted, `{what} field {key} is not a {wanted}`)
	end
end

local function expandProps(props: Record)
	for key, property in props do
		if type(property) ~= "table" or property[1] ~= nil then
			props[key] = { literal = property }
		end
	end
end

local function compactProps(props: Record)
	for key, property in props do
		if type(property) == "table" then
			local held = property.literal
			local only = true
			for field in property do
				only = only and field == "literal"
			end
			if held ~= nil and only and (type(held) ~= "table" or held[1] ~= nil) then
				props[key] = held
			end
		end
	end
end

local function completeNode(current: Literal)
	local node = tableOf(current, "A design variant inserts node records")
	known(node, INSERTED_FIELDS, "An inserted node")
	assert(type(node.kind) == "string" and type(node.name) == "string", "An inserted node needs a kind and a name")
	local props = tableOf(node.props, "An inserted node holds props in a table")
	local children = tableOf(node.children, "An inserted node holds children in a list")
	if node.id == nil then
		node.id = ""
	end
	node.props, node.children = props, children
	expandProps(props)
	for _, child in children do
		completeNode(child)
	end
end

local function compactNode(current: Literal)
	local node = tableOf(current, "A design variant inserts node records")
	local props = tableOf(node.props, "An inserted node holds props in a table")
	local children = tableOf(node.children, "An inserted node holds children in a list")
	node.id = nil
	compactProps(props)
	node.props = if next(props) == nil then nil else props
	node.children = if next(children) == nil then nil else children
	for _, child in children do
		compactNode(child)
	end
end

local function entries(value: Literal?, what: string)
	for _, entry in tableOf(value, `{what} is a list`) do
		local declared = tableOf(entry, `{what} holds records`)
		assert(type(declared.id) == "string", `{what} holds records with an id`)
	end
end

local function shape(data: Record): Variant
	assert(data.schema == Paths.SCHEMA, "Unsupported design variant format")
	known(data, KEYS, "A design variant")
	for _, list in { data.remove, data.clear, data.typeImports } do
		for _, entry in tableOf(list, "A design variant lists text") do
			assert(type(entry) == "string", "A design variant lists paths and field names as text")
		end
	end
	for path, wanted in tableOf(data.expect, "A design variant expects kinds by path") do
		assert(type(path) == "string" and type(wanted) == "string", "A design variant expects kinds by path")
	end
	local contract = data.contract
	if contract ~= nil then
		local declared = tableOf(contract, "A design variant contract is a table")
		known(declared, { inputs = "table", outputs = "table" }, "A design variant contract")
		local inputs, outputs = declared.inputs, declared.outputs
		assert(inputs ~= nil and outputs ~= nil, "A design variant contract has inputs and outputs")
		entries(inputs, "A design variant contract input list")
		entries(outputs, "A design variant contract output list")
	end
	entries(data.state, "A design variant state list")
	entries(data.sequences, "A design variant sequence list")
	for path, entry in tableOf(data.change, "A design variant changes nodes by path") do
		local change = tableOf(entry, "A design variant changes nodes by path")
		assert(type(path) == "string", "A design variant changes nodes by path")
		known(change, CHANGE_FIELDS, "A design variant change")
		known(
			tableOf(change.node, "A design variant sets node fields in a table"),
			NODE_FIELDS,
			"A design variant node change"
		)
		for _, field in tableOf(change.clear, "A design variant clears node fields by name") do
			assert(
				type(field) == "string" and NODE_FIELDS[field] ~= nil,
				`A design variant cannot clear node field {field}`
			)
		end
		expandProps(tableOf(change.props, "A design variant sets properties to values"))
	end
	for _, entry in tableOf(data.insert, "A design variant inserts records") do
		local insertion = tableOf(entry, "A design variant inserts records")
		known(
			insertion,
			{ into = "string", after = "string", first = "boolean", node = "table" },
			"A design variant insertion"
		)
		local inserted = insertion.node
		assert(insertion.into ~= nil and inserted ~= nil, "A design variant inserts a node into a path")
		completeNode(inserted)
	end
	local variant = checked(data)
	variant.targets = Header.readTargets(data.targets)
	return variant
end

local function parse(code: string): Variant
	local body = string.match(code, "^%-%-!strict%s+return%s+(.-)%s*$") or string.match(code, "^%s*return%s+(.-)%s*$")
	local data = Source.parseLiteral(assert(body, "A design variant module returns one table"))
	assert(type(data) == "table", "A design variant module returns one table")
	return shape(data)
end

local function emit(variant: Variant): string
	assert(variant.schema == Paths.SCHEMA, "Unsupported design variant format")
	local data = tableOf(Copies.literal(assert(Paths.plain(variant))), "A design variant is a table")
	for _, change in tableOf(data.change, "A design variant changes nodes by path") do
		compactProps(tableOf(tableOf(change, "A design variant changes nodes by path").props, "props"))
	end
	for _, insertion in tableOf(data.insert, "A design variant inserts records") do
		local node = tableOf(insertion, "A design variant inserts records").node
		compactNode(assert(node, "A design variant inserts a node into a path"))
	end
	return "--!strict\n\nreturn " .. Source.layout(data) .. "\n"
end

return { parse = parse, emit = emit }
