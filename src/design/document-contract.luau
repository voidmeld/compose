--!strict

local Types = require "./types"

type Document = Types.Document
type Value = Types.Value
type Literal = Types.Literal

local OUTPUT = "^on%u[%w]*$"
local IDENTIFIER = "^%l[%w]*$"

local function findById<T>(items: { T & { read id: string } }?, id: string): T?
	for _, item in items or {} do
		if item.id == id then
			return item
		end
	end
	return nil
end

local function plain(value: Literal, depth: number): boolean
	if type(value) == "string" then
		return #value <= 10000
	elseif type(value) == "number" then
		return value == value and math.abs(value) < 1e9
	elseif type(value) == "table" then
		if depth >= 8 then
			return false
		end
		local count = 0
		for _, item in value do
			count += 1
			if count > 500 or not plain(item, depth + 1) then
				return false
			end
		end
	end
	return true
end

local function inputOf(value: Document, id: string): Types.Input?
	return findById(value.contract.inputs, id)
end

local function outputOf(value: Document, id: string): Types.Output?
	return findById(value.contract.outputs, id)
end

local function stateOf(value: Document, id: string): Types.State?
	return findById(value.state, id)
end

local function sequenceOf(value: Document, id: string): Types.Sequence?
	return findById(value.sequences, id)
end

local function present(value: Value): number
	return (if value.literal ~= nil then 1 else 0)
		+ (if value.input ~= nil then 1 else 0)
		+ (if value.item ~= nil then 1 else 0)
		+ (if value.output ~= nil then 1 else 0)
		+ (if value.token ~= nil then 1 else 0)
		+ (if value.node ~= nil then 1 else 0)
		+ (if value.nodeFrom ~= nil then 1 else 0)
		+ (if value.state ~= nil then 1 else 0)
		+ (if value.play ~= nil then 1 else 0)
end

local function checkTypeName(name: string?)
	if name == nil then
		return
	end
	assert(string.match(name, "^[%a_][%w_%.]*$") ~= nil, "A Luau type names a type or a qualified type")
	assert(
		string.sub(name, -1) ~= "." and not string.find(name, "..", 1, true),
		"A Luau type has no empty path segments"
	)
	for segment in string.gmatch(name, "[^%.]+") do
		assert(string.match(segment, "^[%a_][%w_]*$") ~= nil, "A Luau type has identifier path segments")
	end
end

local function checkUniqueOptions(options: { string }, message: string): { [string]: true }
	local seen: { [string]: true } = {}
	for _, option in options do
		assert(#option > 0 and not seen[option], message)
		seen[option] = true
	end
	return seen
end

local function checkFields(fields: { Types.ItemField }?)
	if fields == nil then
		return
	end
	for _, field in fields do
		assert(field.type ~= "node", `Item field {field.id} cannot be a node`)
		checkTypeName(field.luauType)
		if field.options then
			assert(
				field.type == "string" and field.luauType == nil and #field.options >= 2,
				"Item options need a text enum"
			)
			checkUniqueOptions(field.options, "Item options must be unique nonempty text")
		end
		checkFields(field.fields)
	end
end

local function checkContract(contract: Types.Contract)
	local seen: { [string]: true } = {}
	for _, input in contract.inputs do
		assert(string.match(input.id, IDENTIFIER) ~= nil, "Input ids are lower camel case")
		assert(not seen[input.id], `Duplicate contract id {input.id}`)
		seen[input.id] = true
		checkTypeName(input.luauType)
		checkFields(input.fields)
		local options = input.options
		if options then
			assert(
				input.kind == "value" and input.type == "string" and #options >= 2,
				`Input {input.id} options need a static text enum`
			)
			local choices = checkUniqueOptions(options, `Input {input.id} options must be unique nonempty text`)
			assert(
				input.preview == nil or (type(input.preview) == "string" and choices[input.preview] == true),
				`Input {input.id} preview must be an option`
			)
		end
		local preview = input.preview
		assert(preview == nil or plain(preview, 0), `Preview for {input.id} must be plain data`)
		assert(input.type ~= "slot" or input.kind == "value", `Slot input {input.id} must be a value`)
		assert(
			input.type ~= "node"
				or (input.kind ~= "cell" and preview == nil and input.fields == nil and input.options == nil),
			`Node input {input.id} is a value or readable without preview or fields`
		)
	end
	for _, output in contract.outputs do
		assert(string.match(output.id, OUTPUT) ~= nil, "Outputs are named onSomething")
		assert(not seen[output.id], `Duplicate contract id {output.id}`)
		seen[output.id] = true
		for _, argument in output.args or {} do
			assert(argument ~= "node", `{output.id} cannot pass a node`)
		end
		local row = output.row
		if row ~= nil then
			local found = false
			for _, input in contract.inputs do
				found = found or (input.id == row and input.type == "list" and input.fields ~= nil)
			end
			assert(found, `{output.id} carries a row of {row}, which is not a list input with fields`)
		end
	end
end

local function listOf(value: Document, from: string, collection: Types.Input?): Types.Input?
	local declared = inputOf(value, from)
	if declared ~= nil then
		return declared
	end
	local fields = if collection then collection.fields else nil
	local qualifier, selected = string.match(from, "^([%w]+)%.([%w_]+)$")
	if qualifier ~= nil and (collection == nil or qualifier ~= collection.id) then
		return nil
	end
	local field = findById(fields, selected or from)
	if field ~= nil and field.type == "list" then
		return { id = field.id, kind = "readable", type = "list", fields = field.fields }
	end
	return nil
end

return {
	IDENTIFIER = IDENTIFIER,
	findById = findById,
	plain = plain,
	input = inputOf,
	output = outputOf,
	state = stateOf,
	sequence = sequenceOf,
	present = present,
	check = checkContract,
	listOf = listOf,
}
