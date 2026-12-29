--!strict

local Document = require "./document"
local Literals = require "./source-literal"
local Tree = require "./tree"
local Types = require "./types"

type Node = Types.Node
type Literal = Types.Literal
type Record = Literals.Record

local text, optional, optStr, flag = Literals.text, Literals.optional, Literals.optStr, Literals.flag
local list, stringList = Literals.list, Literals.stringList
local INPUT_KINDS: { [string]: Types.InputKind } = { value = "value", readable = "readable", cell = "cell" }
local INPUT_TYPES: { [string]: Types.InputType } = {
	string = "string",
	number = "number",
	boolean = "boolean",
	color = "color",
	image = "image",
	vector3 = "vector3",
	list = "list",
	record = "record",
	slot = "slot",
	node = "node",
}

local Header = {}

function Header.sequences(sequences: { Types.Sequence }): Literal
	local entries: Record = {}
	for index, sequence in sequences do
		local steps: Record = {}
		for at, step in sequence.steps do
			steps[at] = {
				delay = step.delay,
				duration = step.duration,
				easing = step.easing,
				state = step.state,
				output = step.output,
				to = step.to,
			}
		end
		entries[index] = { id = sequence.id, steps = steps, autoplay = if sequence.autoplay then true else nil }
	end
	return entries
end

function Header.targets(targets: { Types.Target }): Literal
	local entries: Record = {}
	for i, t in targets do
		entries[i] = {
			id = t.id,
			kind = t.kind,
			path = t.path,
			view = t.view,
			sequence = t.sequence,
			audio = t.audio,
			note = t.note,
		}
	end
	return entries
end

function Header.readTargets(data: Literal?): { Types.Target }?
	if data == nil then
		return nil
	end
	assert(type(data) == "table", "Targets must be a list")
	local result: { Types.Target } = {}
	for i, t in data do
		assert(type(i) == "number" and i == #result + 1 and type(t) == "table", "Targets must be an ordered list")
		local id, kind, path = t.id, t.kind, t.path
		local view, sequence, audio, note = t.view, t.sequence, t.audio, t.note
		assert(type(id) == "string" and type(path) == "string", "Targets need an id and path")
		assert(kind == "still" or kind == "clip", "Unknown target kind")
		assert(view == nil or type(view) == "string", "Invalid target view")
		assert(sequence == nil or type(sequence) == "string", "Invalid target sequence")
		assert(audio == nil or type(audio) == "boolean", "Invalid target audio")
		assert(note == nil or type(note) == "string", "Invalid target note")
		result[i] = { id = id, kind = kind, path = path, view = view, sequence = sequence, audio = audio, note = note }
	end
	return result
end

local function arrayLiteral(items: { read [number]: Literal }?): Record?
	if items == nil then
		return nil
	end
	local list: Record = {}
	for index, item in items do
		list[index] = item
	end
	return list
end

local function fieldsLiteral(fields: { Types.ItemField }): Record
	local list: Record = {}
	for _, field in fields do
		list[#list + 1] = {
			id = field.id,
			type = field.type,
			luauType = field.luauType,
			options = arrayLiteral(field.options),
			fields = if field.fields then fieldsLiteral(field.fields) else nil,
		}
	end
	return list
end

function Header.contract(contract: Types.Contract): Literal
	local inputs: Record = {}
	for _, input in contract.inputs do
		inputs[#inputs + 1] = {
			id = input.id,
			kind = input.kind,
			type = input.type,
			luauType = input.luauType,
			preview = input.preview,
			required = if input.required then true else nil,
			fields = if input.fields then fieldsLiteral(input.fields) else nil,
			options = arrayLiteral(input.options),
		}
	end
	local outputs: Record = {}
	for _, output in contract.outputs do
		outputs[#outputs + 1] = { id = output.id, row = output.row, args = arrayLiteral(output.args) }
	end
	return { inputs = inputs, outputs = outputs }
end

function Header.state(state: { Types.State }): Literal
	local list: Record = {}
	for index, entry in state do
		list[index] = { id = entry.id, type = entry.type, initial = entry.initial }
	end
	return list
end

local function inputKind(name: string): Types.InputKind
	return INPUT_KINDS[name] or error(`Unknown input kind {name}`, 0)
end

local function inputType(name: string): Types.InputType
	return INPUT_TYPES[name] or error(`Unknown input type {name}`, 0)
end

local function readState(entry: Record): Types.State
	assert(entry.initial ~= nil, "State needs an initial value")
	return { id = text(entry, "id"), type = inputType(text(entry, "type")), initial = entry.initial }
end

local function readStep(step: Record): Types.SequenceStep
	return {
		delay = optStr(step, "delay"),
		duration = optStr(step, "duration"),
		easing = optStr(step, "easing"),
		state = optStr(step, "state"),
		to = step.to,
		output = optStr(step, "output"),
	}
end

local function readSequence(entry: Record): Types.Sequence
	local steps = list(entry, "steps", readStep)
	return { id = text(entry, "id"), autoplay = flag(entry, "autoplay"), steps = steps }
end

function Header.readState(header: Record): { Types.State }?
	return if header.state == nil then nil else list(header, "state", readState)
end

function Header.readSequences(header: Record): { Types.Sequence }?
	return if header.sequences == nil then nil else list(header, "sequences", readSequence)
end

local function readField(field: Record): Types.ItemField
	return {
		id = text(field, "id"),
		type = inputType(text(field, "type")),
		luauType = optional(field, "luauType"),
		fields = if field.fields ~= nil then list(field, "fields", readField) else nil,
		options = stringList(field.options, nil, "Item options are text"),
	}
end

local function readInput(entry: Record): Types.Input
	return {
		id = text(entry, "id"),
		kind = inputKind(text(entry, "kind")),
		luauType = optional(entry, "luauType"),
		type = inputType(text(entry, "type")),
		preview = entry.preview,
		fields = if entry.fields ~= nil then list(entry, "fields", readField) else nil,
		required = flag(entry, "required"),
		options = stringList(entry.options, "Input options are a list", "Input options are text"),
	}
end

local function readOutput(entry: Record): Types.Output
	local names = stringList(entry.args, "Output arguments are a list", "Output arguments name input types")
	local args: { Types.InputType }? = nil
	if names then
		local typed: { Types.InputType } = {}
		for index, argument in names do
			typed[index] = inputType(argument)
		end
		args = typed
	end
	return { id = text(entry, "id"), args = args, row = optStr(entry, "row") }
end

function Header.readContract(header: Record): Types.Contract
	local found = header.contract
	assert(type(found) == "table", "The design header needs a contract")
	return { inputs = list(found, "inputs", readInput), outputs = list(found, "outputs", readOutput) }
end

local function editorNodes(node: Node, path: string, visit: (Node, string) -> ())
	visit(node, path)
	local content: { [string]: string } = {}
	local function templates(value: Literal, at: string)
		if type(value) ~= "table" then
			return
		end
		local id = value["$template"]
		if type(id) == "string" and (content[id] == nil or at < content[id]) then
			content[id] = at
		end
		for key, child in value do
			templates(child, `{at}/{tostring(key)}`)
		end
	end
	for key, property in node.props do
		if property.literal ~= nil then
			templates(property.literal, tostring(key))
		end
	end
	local index = 0
	for _, child in node.children do
		local slot = content[child.id]
		if slot == nil then
			index += 1
		end
		editorNodes(child, if slot then `{path}/content/{slot}` else `{path}/{index}`, visit)
	end
	if node.rowVariant then
		for _, case in node.rowVariant.cases do
			editorNodes(Tree.caseNode(node, nil, case.props, case.children), `{path}/variant/{case.value}`, visit)
		end
	end
end

function Header.editor(value: Types.Document): Literal?
	local editor: Record = {}
	local function record(node: Node, path: string)
		local input = if node.nameInput then Document.input(value, node.nameInput) else nil
		local name = if node.nameField or (input and input.required) then node.name else nil
		if node.hidden or node.locked or name then
			editor[path] = {
				hidden = if node.hidden then true else nil,
				locked = if node.locked then true else nil,
				name = name,
			}
		end
	end
	local variant = value.rootVariant
	editorNodes(value.root, "root", record)
	if variant and variant.children then
		editorNodes(Tree.caseNode(value.root, nil, variant.props, variant.children), "alternative", record)
	end
	return if next(editor) ~= nil then editor else nil
end

function Header.restoreEditor(editor: Literal?, root: Node, alternative: Node?)
	if editor == nil then
		return
	end
	assert(type(editor) == "table", "The editor header is a table")
	local function restore(current: Node, path: string)
		local flags = editor[path]
		if flags ~= nil then
			assert(type(flags) == "table", "Editor flags are a table")
			assert(flags.hidden == nil or type(flags.hidden) == "boolean", "Hidden is a boolean")
			assert(flags.locked == nil or type(flags.locked) == "boolean", "Locked is a boolean")
			if flags.name ~= nil then
				current.name = text(flags, "name")
			end
			current.hidden = flag(flags, "hidden")
			current.locked = flag(flags, "locked")
		end
	end
	editorNodes(root, "root", restore)
	if alternative then
		editorNodes(alternative, "alternative", restore)
	end
end

return Header
