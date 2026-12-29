--!strict

local Header = require "./source-header"
local Tree = require "./tree"
local Types = require "./types"
local Document = require "./document"
local Read = require "./source-read"
local Datatype = require "./datatype"

type Node = Types.Node
type Literal = Types.Literal
type Library = Types.Library
type Value = Types.Value
type Record = { [string | number]: Literal }
type Import = { name: string, line: string, position: number }
type Fields = { Types.ItemField }

export type EmitOptions = Types.EmitOptions

local source = { parse = Read.parse, parseScene = Read.parseScene, parseLiteral = Read.parseLiteral }
local WIDTH = 120
local SCALARS: { [string]: string } = {
	number = "number",
	boolean = "boolean",
	vector3 = "{ number }",
	list = "{ { [string]: unknown } }",
	record = "{ [string]: unknown }",
}

local function before(a: string | number, b: string | number): boolean
	if type(a) == "number" and type(b) == "number" then
		return a < b
	elseif type(a) == "string" and type(b) == "string" then
		return a < b
	end
	return type(a) == "number"
end

local function keysOf(value: Record): { string | number }
	local keys: { string | number } = {}
	for key in value do
		table.insert(keys, key)
	end
	table.sort(keys, before)
	return keys
end

local function prefix(key: string | number, index: number): string
	if key == index then
		return ""
	elseif type(key) == "string" and string.match(key, "^[%a_][%w_]*$") then
		return key .. " = "
	end
	local text = if type(key) == "string" then string.format("%q", key) else tostring(key)
	return "[" .. text .. "] = "
end

local function literal(value: Literal): string
	if type(value) == "string" then
		return string.format("%q", value)
	elseif type(value) == "number" or type(value) == "boolean" then
		return tostring(value)
	end
	local keys = keysOf(value)
	if #keys == 0 then
		return "{}"
	end
	local pieces: { string } = {}
	for index, key in keys do
		pieces[index] = prefix(key, index) .. literal(value[key])
	end
	return "{ " .. table.concat(pieces, ", ") .. " }"
end
source.literal = literal

local function tabs(depth: number): string
	return string.rep("\t", depth)
end

local function block(fields: { string }, depth: number): string
	local lines = { "{" }
	for _, field in fields do
		lines[#lines + 1] = `{tabs(depth + 1)}{field},`
	end
	lines[#lines + 1] = tabs(depth) .. "}"
	return table.concat(lines, "\n")
end

local function returning(params: string, body: string, depth: number, returnType: string?): string
	local annotated = if returnType then `: {returnType}` else ""
	return `function({params}){annotated}\n{tabs(depth + 1)}return {body}\n{tabs(depth)}end`
end

local function layoutHeader(header: Literal): string
	local function lay(current: Literal, depth: number, used: number): string
		local single = literal(current)
		if type(current) ~= "table" or single == "{}" or used + #single <= WIDTH then
			return single
		end
		local fields: { string } = {}
		for index, key in keysOf(current) do
			local lead = prefix(key, index)
			fields[index] = lead .. lay(current[key], depth + 1, (depth + 1) * 4 + #lead + 1)
		end
		return block(fields, depth)
	end
	return lay(header, 0, 16)
end
source.layout = layoutHeader

local function tokenExpression(library: Library, token: string): string
	local call = assert(library.token, `{library.name} has no theme tokens`)
	return if string.sub(call, -1) == "." then call .. token else `{call} {literal(token)}`
end

local function datatypeLiteral(
	document: Types.Document,
	library: Library,
	datatype: string,
	value: Literal,
	depth: number
): string
	if string.sub(datatype, 1, 5) == "Enum." then
		return `{datatype}.{tostring(value)}`
	end
	if datatype == "Color3" and type(value) == "string" then
		return `Color3.fromHex {literal((string.gsub(value, "^#", "")))}`
	end
	local parts: { string } = {}
	local reactive = false
	local function finish(expression: string): string
		return if reactive then returning("use", expression, depth) else expression
	end
	if type(value) == "table" then
		for _, component in value do
			local tok, inp = Datatype.token(component), Datatype.input(component)
			local part = if tok then tokenExpression(library, tok) else literal(component)
			if inp then
				local live = assert(Document.input(document, inp)).kind ~= "value"
				reactive = reactive or live
				part = if live then `use(props.{inp})` else `props.{inp}`
			end
			parts[#parts + 1] = part
		end
		if datatype == "UDim2" then
			if value[1] == 0 and value[3] == 0 then
				return finish(`UDim2.fromOffset({parts[2]}, {parts[4]})`)
			elseif value[2] == 0 and value[4] == 0 then
				return finish(`UDim2.fromScale({parts[1]}, {parts[3]})`)
			end
		elseif datatype == "Vector2" or datatype == "Vector3" then
			local first = value[1]
			if (first == 0 or first == 1) and value[2] == first and (value[3] or first) == first then
				return `{datatype}.{if first == 0 then "zero" else "one"}`
			end
		end
	end
	return finish(`{datatype}.new({table.concat(parts, ", ")})`)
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

local function fieldsLiteral(fields: Fields): Record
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

local function contractLiteral(contract: Types.Contract): Literal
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

local function stateLiteral(state: { Types.State }): Literal
	local list: Record = {}
	for index, entry in state do
		list[index] = { id = entry.id, type = entry.type, initial = entry.initial }
	end
	return list
end

local function scalar(library: Library, kind: string): string
	if kind == "slot" then
		return `() -> {library.returnType}`
	elseif kind == "node" then
		return library.returnType
	end
	return SCALARS[kind] or "string"
end

local function enumType(options: { string }?): string?
	if options == nil then
		return nil
	end
	local choices: { string } = {}
	for index, option in options do
		choices[index] = literal(option)
	end
	return table.concat(choices, " | ")
end

local function rowType(library: Library, fields: Fields, depth: number?, used: number?): string
	local function shapeOf(field: Types.ItemField, level: number?): string
		local shape: string? = enumType(field.options) or field.luauType
		local nested = field.fields
		if shape == nil and nested ~= nil and #nested > 0 then
			local child = if level ~= nil
				then rowType(
					library,
					nested,
					level + 1,
					(level + 1) * 4 + #field.id + 3 + (if field.type == "list" then 2 else 0)
				)
				else rowType(library, nested, nil, 0)
			shape = if field.type == "list" then "{ " .. child .. " }" else child
		end
		return shape or scalar(library, field.type)
	end
	local pieces: { string } = {}
	for index, field in fields do
		pieces[index] = `{field.id}: {shapeOf(field, nil)}`
	end
	local single = "{ " .. table.concat(pieces, ", ") .. " }"
	if depth == nil or (used or 0) + #single <= WIDTH then
		return single
	end
	for index, field in fields do
		pieces[index] = `{field.id}: {shapeOf(field, depth)}`
	end
	return block(pieces, depth)
end

local function listItemName(input: Types.Input): string
	return string.upper(string.sub(input.id, 1, 1)) .. string.sub(input.id, 2) .. "Item"
end

local function baseType(library: Library, input: Types.Input): string
	if input.type == "slot" then
		return `() -> {input.luauType or library.returnType}`
	end
	local choices = enumType(input.options)
	if choices ~= nil then
		return choices
	end
	if input.luauType ~= nil then
		return input.luauType
	end
	local fields = input.fields
	if fields and #fields > 0 then
		if input.type == "list" then
			return "{ " .. listItemName(input) .. " }"
		elseif input.type == "record" then
			return rowType(library, fields, 0)
		end
	end
	return scalar(library, input.type)
end

local function outputType(library: Library, output: Types.Output, contract: Types.Contract): string
	local row = output.row
	if row ~= nil then
		for _, input in contract.inputs do
			if input.id == row then
				return `({listItemName(input)}) -> ()`
			end
		end
	end
	local args = output.args
	if args == nil then
		return "(...unknown) -> ()"
	end
	local pieces: { string } = {}
	for index, argument in args do
		pieces[index] = scalar(library, argument)
	end
	return "(" .. table.concat(pieces, ", ") .. ") -> ()"
end

local function fieldType(library: Library, input: Types.Input): string
	local shape = baseType(library, input)
	if input.kind == "readable" then
		return `{library.readable}<{shape}>`
	elseif input.kind == "cell" then
		return `{library.cell}<{shape}>`
	end
	return if input.type == "slot" and not input.required then `({shape})` else shape
end

local function orderImports(lines: { string })
	local run: { Import } = {}
	local kind: string? = nil
	local function flush(finish: number)
		table.sort(run, function(a: Import, b: Import): boolean
			return if a.name ~= b.name then a.name < b.name else a.position < b.position
		end)
		for offset, entry in run do
			lines[finish - #run + offset] = entry.line
		end
		table.clear(run)
	end
	for position, line in table.clone(lines) do
		local found = Read.importGroup(line)
		if found == nil or found.kind ~= kind then
			flush(position - 1)
		end
		kind = if found then found.kind else nil
		if found then
			table.insert(run, { name = found.name, line = line, position = position })
		end
	end
	flush(#lines)
end

local function appendAll(dst: { string }, src: { string }?)
	for _, line in src or {} do
		dst[#dst + 1] = line
	end
end

function source.emit(value: Types.Document, library: Library, options: EmitOptions?): string
	local settings: EmitOptions = options or {}
	local exported, controls, propsType = settings.name, settings.controls, settings.propsType
	if exported ~= nil then
		assert(string.match(exported, "^[%a_][%w_]*$") ~= nil, "A component name is a Luau identifier")
	end
	Document.validate(value, library)
	local contract = value.contract
	local lines: { string } = { "--!strict", "" }
	local function add(line: string)
		lines[#lines + 1] = line
	end
	appendAll(lines, library.prelude)
	appendAll(lines, settings.prelude)
	appendAll(lines, Read.typeImports(table.concat(value.typeImports or {}, "\n"), table.concat(lines, "\n")))
	if controls ~= nil and not settings.localControls then
		add(controls)
	end
	orderImports(lines)
	if #lines > 2 then
		add ""
	end
	local rowNames: { [string]: boolean } =
		{ props = true, state = true, refs = true, capture = true, rootContent = true }
	rowNames[library.parameter] = true
	for _, kind in library.kinds do
		local lead = string.match(kind.call, "^([%w_]+)")
		if lead then
			rowNames[lead] = true
		end
	end
	local listItemTypes: { [string]: string } = {}
	if propsType == nil and #contract.inputs == 0 and #contract.outputs == 0 then
		appendAll(lines, { "export type Props = {}", "" })
	elseif propsType == nil then
		local members: { string } = {}
		for _, input in contract.inputs do
			local fields = input.fields
			if input.type == "list" and fields and #fields > 0 then
				local name = listItemName(input)
				local lead = `export type {name} = `
				listItemTypes[input.id] = name
				rowNames[name] = true
				appendAll(lines, { lead .. rowType(library, fields, 0, #lead), "" })
			end
			table.insert(members, `{input.id}: {fieldType(library, input)}{if input.required then "" else "?"}`)
		end
		for _, output in contract.outputs do
			table.insert(members, `{output.id}: ({outputType(library, output, contract)})?`)
		end
		appendAll(lines, { "export type Props = " .. block(members, 0), "" })
	end
	local rowTypesAt = #lines + 1
	local header: Record = { name = value.name, contract = contractLiteral(contract) }
	local editor: Record = {}
	local function recordEditor(node: Node, path: string)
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
	Read.editorNodes(value.root, "root", recordEditor)
	if variant and variant.children then
		local other = Tree.caseNode(value.root, nil, variant.props, variant.children)
		Read.editorNodes(other, "alternative", recordEditor)
	end
	if next(editor) ~= nil then
		header.editor = editor
	end
	local state, sequences, targets = value.state or {}, value.sequences or {}, value.targets or {}
	header.state = if #state > 0 then stateLiteral(state) else nil
	header.sequences = if #sequences > 0 then Header.sequences(sequences) else nil
	header.targets = if #targets > 0 then Header.targets(targets) else nil
	appendAll(lines, { "local _design = " .. layoutHeader(header), "" })
	local referenced: { [string]: boolean } = {}
	local referencedIds: { string } = {}
	local chosenNames: { [string]: string } = {}
	local nodeNames: { [string]: string } = {}
	local function markRef(id: string, byName: boolean)
		if byName then
			chosenNames[nodeNames[id]] = id
		end
		if not referenced[id] then
			referenced[id] = true
			referencedIds[#referencedIds + 1] = id
		end
	end
	Tree.references(value.root, markRef, nodeNames)
	local alternative: Node? = nil
	local base = value.root
	local sharedContent: Node? = nil
	if variant then
		local made = Tree.caseNode(value.root, variant.kind, variant.props, variant.children or value.root.children)
		if variant.children == nil then
			base = table.clone(value.root)
			local own, other = Tree.cellsIn(value.root.props), Tree.cellsIn(variant.props)
			base.children, sharedContent = Tree.content(value.root.children, own, other)
			made.children = Tree.content(value.root.children, other, own)
		end
		alternative = made
		Tree.references(made, markRef, nodeNames)
	end
	table.sort(referencedIds)
	local rowDefinitions: { string } = {}
	local emitNode: (node: Node, depth: number) -> string
	local emit: (node: Node, depth: number) -> string
	local function callback(output: string, list: string, depth: number, parameters: string?): string
		return `function({parameters or "..."})\n{tabs(depth + 1)}if props.{output} then\n{tabs(depth + 2)}props.{output}({list})\n`
			.. `{tabs(depth + 1)}end\n{tabs(depth)}end`
	end
	local rowTypeLines: { string } = {}
	local rowItemTypes: { [string]: string } = {}
	local function rowBase(template: Node): string
		local rootName = string.gsub(template.name, "[^%w_]", "")
		if not string.match(rootName, "^%u") then
			return "Row" .. rootName
		end
		return if string.match(rootName, "Row$") then rootName else rootName .. "Row"
	end
	local function unique(rootName: string): string
		local name = rootName
		local suffix = 1
		while rowNames[name] do
			suffix += 1
			name = rootName .. tostring(suffix)
		end
		rowNames[name] = true
		return name
	end
	local scopes: { Fields } = {}
	local function scoped<T>(fields: Fields?, write: () -> T): T
		local opened: Fields = fields or {}
		table.insert(scopes, opened)
		local written = write()
		table.remove(scopes)
		return written
	end
	local function fieldsOf(from: string): Fields?
		local declared = Document.input(value, from)
		if declared ~= nil then
			return declared.fields
		end
		local selected = string.match(from, "^[%w]+%.([%w_]+)$") or from
		for _, field in scopes[#scopes] or {} do
			if field.id == selected then
				return field.fields
			end
		end
		return nil
	end
	local function sourceOf(from: string, depth: number): string
		if Document.input(value, from) ~= nil then
			return `props.{from}`
		end
		local qualifier, selected = string.match(from, "^([%w]+)%.([%w_]+)$")
		return returning("use", if qualifier then `use(row_{qualifier}).{selected}` else `use(current).{from}`, depth)
	end
	local function itemType(template: Node, from: string?, provided: Fields?): string?
		local known = rowItemTypes[template.id] or (if from then listItemTypes[from] else nil)
		if known ~= nil then
			rowItemTypes[template.id] = known
			return known
		end
		local found = provided or (if from then fieldsOf(from) else nil)
		if found == nil or #found == 0 then
			return nil
		end
		local name = unique(if provided then "RepeatedItem" else rowBase(template) .. "Item")
		rowItemTypes[template.id] = name
		if from then
			listItemTypes[from] = name
		end
		local lead = `type {name} = `
		rowTypeLines[#rowTypeLines + 1] = lead .. rowType(library, found, 0, #lead)
		return name
	end
	local function rowParameter(template: Node, from: string?, provided: Fields?): string
		local typed = itemType(template, from, provided)
		return if typed then `current: {library.rowReadable or library.readable}<{typed}>` else "current"
	end
	local function keyTypeOf(from: string, key: string, fallback: string): string
		for _, field in fieldsOf(from) or {} do
			if field.id == key then
				return scalar(library, field.type)
			end
		end
		return fallback
	end
	local function keyFunction(template: Node, bind: Types.Bind, depth: number): string
		local typed = itemType(template, bind.from)
		if typed == nil then
			return returning("row", "row." .. bind.key, depth)
		end
		return returning(`row: {typed}`, "row." .. bind.key, depth, keyTypeOf(bind.from, bind.key, "string"))
	end
	local function rowFunction(template: Node, depth: number, from: string?, provided: Fields?): string
		local parameter = rowParameter(template, from, provided)
		local rowVariant = template.rowVariant
		local cases = if rowVariant then rowVariant.cases else {}
		local function rowBody(level: number): string
			local inner = tabs(level + 1)
			local body = emit(template, level + 1)
			local branches = ""
			for _, case in cases do
				local wrapper = Tree.caseNode(template, case.kind, case.props, case.children)
				local test = `current:peek().{assert(rowVariant).item} == {literal(case.value)}`
				branches ..= `{inner}if {test} then\n{inner}\treturn {emit(wrapper, level + 2)}\n{inner}end\n`
			end
			local alias = if from then "row_" .. (string.match(from, "%.([%w_]+)$") or from) else nil
			local aliased = alias ~= nil and string.find(body, `use({alias})`, 1, true) ~= nil
			local declaration = if aliased then `{inner}local {alias} = current\n` else ""
			return `{declaration}{branches}{inner}return {body}`
		end
		local returns = ""
		for _, case in cases do
			if case.kind ~= template.kind then
				returns = `: {library.returnType}`
			end
		end
		return scoped(provided or (if from then fieldsOf(from) else nil), function(): string
			if not settings.rowFunctions then
				return `function({parameter}){returns}\n{rowBody(depth)}\n{tabs(depth)}end`
			end
			local name = unique(rowBase(template))
			table.insert(rowDefinitions, `\tlocal function {name}({parameter}){returns}\n{rowBody(1)}\n\tend`)
			return name
		end)
	end
	local cellOwner: Node? = nil
	local function layout(current: Literal, depth: number, used: number): string
		if type(current) ~= "table" then
			return literal(current)
		end
		local output, input, template = current["$output"], current["$input"], current["$template"]
		if type(input) == "string" then
			return `props.{input}`
		elseif type(output) == "string" then
			return callback(output, if current["$row"] == true then "current:peek()" else "...", depth)
		elseif type(template) == "string" then
			local owner = assert(cellOwner, "A cell template needs its node")
			local cell = assert(Document.find(owner, template), "A cell template names a child")
			return if owner.bind == nil
				then returning("", emit(cell, depth + 1), depth)
				else rowFunction(cell, depth, owner.bind.from)
		elseif next(current) == nil then
			return "{}"
		end
		local fields: { string } = {}
		for index, key in keysOf(current) do
			local label = prefix(key, index)
			fields[index] = label .. layout(current[key], depth + 1, (depth + 1) * 4 + #label + 1)
		end
		local single = "{ " .. table.concat(fields, ", ") .. " }"
		local fits = used + #single <= WIDTH and not string.find(single, "\n", 1, true)
		return if fits then single else block(fields, depth)
	end
	local hoisted: { string } = {}
	local lateHoisted: { string } = {}
	local function carriesRow(current: Literal): boolean
		if type(current) ~= "table" then
			return false
		elseif current["$row"] ~= nil then
			return true
		end
		for _, item in current do
			if carriesRow(item) then
				return true
			end
		end
		return false
	end
	local function hoist(node: Node, key: string, luauType: string, current: Literal): string
		local rootName = string.gsub(node.name, "[^%w_]", "")
		rootName = string.lower(string.sub(rootName, 1, 1)) .. string.sub(rootName, 2)
		if not string.match(rootName, "^%a") then
			rootName = "value"
		end
		local name = unique(rootName .. string.upper(string.sub(key, 1, 1)) .. string.sub(key, 2))
		local typed = luauType
		if node.bind ~= nil then
			local itemName = itemType(node, node.bind.from) or "unknown"
			typed = (string.gsub(typed, "%$Item", itemName))
			typed = (string.gsub(typed, "%$Key", keyTypeOf(node.bind.from, node.bind.key, "unknown")))
		end
		local lead = `\tlocal {name}: {typed} = `
		local target = if next(Tree.cellsOf(current, {})) ~= nil then lateHoisted else hoisted
		table.insert(target, lead .. layout(current, 1, #lead + 3))
		return name
	end
	local function outputCall(property: Value, output: string, depth: number): string
		local reads: { string } = {}
		local arguments = property.arguments
		if arguments then
			local signature: { Types.InputType } = {}
			for _, declared in contract.outputs do
				if declared.id == output then
					signature = assert(declared.args)
				end
			end
			local parameters: { string } = {}
			for index, argument in arguments do
				if argument.item then
					reads[index] = `current:peek().{argument.item}`
				else
					parameters[argument.event] = `event{argument.event}: {scalar(library, signature[index])}`
					reads[index] = `event{argument.event}`
				end
			end
			return callback(output, table.concat(reads, ", "), depth, table.concat(parameters, ", "))
		elseif property.args == nil and property.fields == nil then
			return callback(output, "...", depth)
		end
		for _, argument in property.args or {} do
			table.insert(reads, literal(argument))
		end
		for _, name in property.fields or {} do
			table.insert(reads, `current:peek().{name}`)
		end
		return callback(output, table.concat(reads, ", "), depth)
	end
	local function expression(property: Value, depth: number, used: number, field: Types.Field?): string
		local inner = tabs(depth + 1)
		local role, target, refSource = property.motion, property.node, property.nodeFrom
		if role ~= nil then
			local motion = assert(library.motion, `{library.name} has no motion roles`)
			local still = table.clone(property)
			still.motion = nil
			return `{motion.call}({expression(still, depth, used, field)}, {literal(role)})`
		elseif target ~= nil then
			local message = '"Node reference is not captured"'
			if not (field and field.reference == "native") then
				return returning("use", `assert(use(refs.{target}), {message})`, depth)
			end
			local captured = `assert(refs.{target}:peek(), {message})`
			return if used + #captured <= WIDTH
				then captured
				else `assert(\n{inner}refs.{target}:peek(),\n{inner}{message}\n{tabs(depth)})`
		elseif property.state ~= nil then
			return `state.{property.state}`
		elseif property.play ~= nil then
			return `sequences.{property.play}.play`
		elseif refSource ~= nil then
			local read = if Document.stateOf(value, refSource) ~= nil
				then `use(state.{refSource})`
				elseif assert(Document.input(value, refSource)).kind == "value" then `props.{refSource}`
				else `use(props.{refSource})`
			return `function(use)\n{inner}local chosen = named[{read}]\n`
				.. `{inner}return assert(if chosen then use(chosen) else nil, "Node reference is not captured")\n`
				.. `{tabs(depth)}end`
		elseif property.literal ~= nil then
			return layout(property.literal, depth, used)
		elseif property.input then
			return `props.{property.input}` .. (if property.path then "." .. table.concat(property.path, ".") else "")
		elseif property.item then
			return returning("use", `use(current).{property.item}`, depth)
		elseif property.output then
			return outputCall(property, property.output, depth)
		end
		return tokenExpression(library, assert(property.token))
	end
	local function tagged(node: Node, depth: number): string
		local tagging = library.tags
		if (node.tags == nil and node.tagBinding == nil) or tagging == nil then
			return emitNode(node, depth)
		end
		local inner = tabs(depth + 1)
		local quoted: { string } = {}
		for index, tag in node.tags or {} do
			quoted[index] = string.format("%q", tag)
		end
		local list = if node.tagBinding
			then expression(node.tagBinding, depth + 1, (depth + 1) * 4)
			else "{ " .. table.concat(quoted, ", ") .. " }"
		local body = emitNode(node, depth + 1)
		if node.tagBinding and not string.find(body, "\n", 1, true) then
			local bound = expression(node.tagBinding, depth, depth * 4 + #tagging.call + #body + 3)
			if string.sub(bound, 1, 8) == "function" then
				return `{tagging.call}({body}, {bound})`
			end
		end
		local single = `{tagging.call}({body}, {list})`
		if not string.find(single, "\n", 1, true) and depth * 4 + #single <= WIDTH then
			return single
		end
		return `{tagging.call}(\n{inner}{body},\n{inner}{list}\n{tabs(depth)})`
	end
	emit = function(node: Node, depth: number): string
		if node.slot then
			local call = `props.{node.slot}()`
			return if assert(Document.input(value, node.slot)).required
				then call
				else `if props.{node.slot} then {call} else nil`
		elseif node == sharedContent then
			return "rootContent()"
		elseif not referenced[node.id] then
			return tagged(node, depth)
		end
		local inner = tabs(depth + 1)
		local body = tagged(node, depth + 1)
		local single = `capture("{node.id}", {body})`
		if not string.find(body, "\n", 1, true) and depth * 4 + #single <= WIDTH then
			return single
		end
		return `capture(\n{inner}"{node.id}",\n{inner}{body}\n{tabs(depth)})`
	end
	local function nodeName(node: Node, imported: boolean): string
		local nameField, nameInput = node.nameField, node.nameInput
		local input = if nameInput then Document.input(value, nameInput) else nil
		local name = literal(node.name)
		if nameField ~= nil then
			name = `tostring(current:peek().{nameField})`
		elseif input then
			name = `props.{nameInput}` .. (if input.required then "" else ` or {name}`)
		end
		return if imported or (nameField == nil and nameInput == nil) then name else `({name})`
	end
	local function written(node: Node, kind: Types.Kind, key: string, depth: number): string
		local property = node.props[key]
		local current, bound, field = property.literal, node.bind, kind.fields[key]
		local luauType = if field then field.luauType else nil
		if field and field.type == "string" and property.item ~= nil then
			for _, entry in scopes[#scopes] or {} do
				if entry.id == property.item and entry.type ~= "string" then
					return returning("use", `tostring(use(current).{property.item})`, depth)
				end
			end
		end
		if current ~= nil and field then
			local template = if type(current) == "table" then current["$template"] else nil
			if field.type == "value" and not field.perRow and type(template) == "string" then
				local child = Document.find(node, template)
				return emit(assert(child), depth)
			elseif field.perRow and bound ~= nil then
				local parameter = rowParameter(node, bound.from)
				return scoped(fieldsOf(bound.from), function(): string
					return returning(parameter, layout(current, depth + 1, 0), depth, luauType)
				end)
			elseif field.datatype then
				return datatypeLiteral(value, library, field.datatype, current, depth)
			elseif type(current) == "table" and luauType and not carriesRow(current) then
				return hoist(node, key, luauType, current)
			end
		end
		return expression(property, depth, depth * 4 + #key + 4, field)
	end
	local function condition(child: Node, reads: string, depth: number): string
		local input, options = Document.input(value, reads), child.whenIs
		local read = if input then `props.{reads}` else `use(current).{reads}`
		local parameter = if input then "" else "use"
		if options ~= nil then
			local tests: { string } = {}
			for index, option in options do
				tests[index] = `{read} == {literal(option)}`
			end
			return returning(parameter, table.concat(tests, " or "), depth)
		elseif Document.stateOf(value, reads) ~= nil then
			return `state.{reads}`
		end
		return if input and input.kind ~= "value" then read else returning(parameter, read .. " == true", depth)
	end
	local function boundRow(child: Node, bind: Types.Bind, depth: number): string
		local input = Document.input(value, bind.from)
		local from = sourceOf(bind.from, depth + 1)
		if input and input.kind == "value" then
			from = returning("", from, depth + 1)
		end
		local fields = { "from = " .. from, "key = " .. keyFunction(child, bind, depth + 1) }
		table.insert(fields, "render = " .. rowFunction(child, depth + 1, bind.from))
		return `{assert(library.keyed)} {block(fields, depth)}`
	end
	emitNode = function(node: Node, depth: number): string
		local kind = assert(library.kinds[node.kind])
		local imported, bind = kind.design, node.bind
		local inner = depth + 1
		local body: { string } = {}
		local opening = `{kind.call} {nodeName(node, false)} `
		if imported then
			opening = `{kind.call}({library.parameter}, `
			body[1] = `{imported.nameInput} = {nodeName(node, true)}`
		elseif node.nameField ~= nil or node.nameInput ~= nil then
			opening = `{kind.call}{nodeName(node, false)} `
		end
		local keys: { string } = {}
		local boundTemplate = kind.children == "template" and bind ~= nil
		local slot = if kind.children == "slot" then kind.slot else nil
		for key, property in node.props do
			local current = property.literal
			local declared = kind.fields[key]
			local default = if declared then declared.default else nil
			if
				not (boundTemplate and (key == kind.source or key == kind.key))
				and (key ~= slot or current == nil)
				and not (current ~= nil and default ~= nil and literal(current) == literal(default))
			then
				keys[#keys + 1] = key
			end
		end
		table.sort(keys)
		local cells: { [string]: true } = {}
		local outerOwner = cellOwner
		cellOwner = node
		for _, key in keys do
			local current = node.props[key].literal
			if current ~= nil then
				Tree.cellsOf(current, cells)
			end
			table.insert(body, `{key} = {written(node, kind, key, inner)}`)
		end
		cellOwner = outerOwner
		local content: { Node } = {}
		for _, child in node.children do
			if not cells[child.id] then
				content[#content + 1] = child
			end
		end
		local template = content[1]
		local rowId = if bind then bind.row or (if template then template.id else nil) else nil
		if kind.children == "slot" then
			if template then
				table.insert(body, `{assert(kind.slot)} = {returning("", emit(template, inner + 1), inner)}`)
			end
		elseif kind.children == "template" then
			if bind then
				table.insert(body, `{assert(kind.source)} = {sourceOf(bind.from, inner)}`)
				local field = if kind.key then kind.fields[kind.key] else nil
				if kind.key and (if field then field.default else nil) ~= bind.key then
					table.insert(body, `{kind.key} = {literal(bind.key)}`)
				end
			end
			local templateProp = kind.template
			local rowNode: Node? = nil
			if templateProp ~= nil and kind.iteration and template and bind == nil then
				table.insert(body, `{templateProp} = {rowFunction(template, inner, nil, kind.iteration.fields)}`)
			elseif templateProp ~= nil and bind and template then
				local row = template
				for _, child in content do
					if child.id == rowId then
						row = child
					end
				end
				rowNode = row
				table.insert(body, `{templateProp} = {rowFunction(row, inner, bind.from)}`)
			end
			for _, child in content do
				if templateProp == nil or (rowNode and child ~= rowNode) then
					table.insert(body, emit(child, inner))
				end
			end
		else
			for _, child in content do
				local when = child.when
				if bind and child.id == rowId then
					table.insert(body, boundRow(child, bind, inner))
				elseif when == nil then
					table.insert(body, emit(child, inner))
				else
					local test, shown = condition(child, when, inner), returning("", emit(child, inner + 1), inner)
					table.insert(body, `{assert(library.show)}({test}, {shown})`)
				end
			end
		end
		return opening .. (if #body == 0 then "{}" else block(body, depth)) .. (if imported then ")" else "")
	end
	local parameters = if controls ~= nil then "" else `{library.parameter}: {library.parameterType}, `
	local signature = `({parameters}props: {propsType or "Props"}): {library.returnType}`
	add(if exported then `local function {exported}{signature}` else `return function{signature}`)
	if controls ~= nil and settings.localControls then
		add("\t" .. controls)
	end
	local contentSource: string? = nil
	if variant and variant.children == nil then
		local content = assert(sharedContent, "Root variants share one content node")
		sharedContent = nil
		contentSource = emit(content, 2)
		sharedContent = content
	end
	local rootSource = emit(base, 1)
	local alternativeSource = if alternative then emit(alternative, 2) else nil
	for index, line in rowTypeLines do
		table.insert(lines, rowTypesAt + 2 * index - 2, line)
		table.insert(lines, rowTypesAt + 2 * index - 1, "")
	end
	appendAll(lines, hoisted)
	local readsState = false
	for _, group in { { rootSource, contentSource or "", alternativeSource or "" }, lateHoisted, rowDefinitions } do
		for _, definition in group do
			readsState = readsState or string.find(definition, "state.", 1, true) ~= nil
		end
	end
	if #referencedIds > 0 then
		local newCell = assert(library.newCell, `{library.name} cannot reference nodes; it names no cell constructor`)
		local cells: { string } = {}
		for index, id in referencedIds do
			cells[index] = `{id} = {newCell}<<{library.returnType}?>>(nil)`
		end
		local lead = `\tlocal refs: \{ [string]: {library.cell}<{library.returnType}?> } = `
		local single = lead .. "{ " .. table.concat(cells, ", ") .. " }"
		add(if #single + 3 <= WIDTH then single else lead .. block(cells, 1))
		add(`\tlocal function capture(id: string, node: {library.returnType}): {library.returnType}`)
		appendAll(lines, { "\t\trefs[id]:set(node)", "\t\treturn node", "\tend" })
		local entries: { string } = {}
		for name, id in chosenNames do
			table.insert(entries, `{name} = refs.{id}`)
		end
		table.sort(entries)
		if #entries > 0 then
			local named = `\tlocal named: \{ [string]: {library.readable}<{library.returnType}?> } = `
			add(named .. "{ " .. table.concat(entries, ", ") .. " }")
		end
	end
	local function stepSource(sequencing: Types.Sequencing, step: Types.SequenceStep): string
		local parts: { string } = {}
		for _, pair in { { "delay", step.delay }, { "duration", step.duration }, { "easing", step.easing } } do
			local tok = pair[2]
			if tok ~= nil then
				parts[#parts + 1] = `{pair[1]} = {literal(tok)}`
			end
		end
		local target, to = step.state, step.to
		local sets = target ~= nil and to ~= nil and type(to) ~= "number"
		if target ~= nil and to ~= nil then
			parts[#parts + 1] = if sets
				then `onStart = function()\n{tabs(6)}state.{target}:set({literal(to)})\n{tabs(5)}end`
				else `sample = {sequencing.toward}(state.{target}, {literal(to)})`
			readsState = true
		end
		if step.output ~= nil then
			parts[#parts + 1] = `onEnd = props.{step.output}`
		end
		local single = "{ " .. table.concat(parts, ", ") .. " }"
		return if sets or #single + 17 > WIDTH then block(parts, 4) else single
	end
	local sequenceLines: { string } = {}
	if #sequences > 0 then
		local sequencing = assert(library.sequence, `{library.name} cannot play sequences`)
		local entries: { string } = {}
		local autoplay: { string } = {}
		for index, sequence in sequences do
			local steps: { string } = {}
			for at, step in sequence.steps do
				steps[at] = stepSource(sequencing, step)
			end
			entries[index] = `{sequence.id} = {sequencing.call} {block({ "steps = " .. block(steps, 3) }, 2)}`
			if sequence.autoplay then
				table.insert(autoplay, `\tsequences.{sequence.id}.play()`)
			end
		end
		table.insert(sequenceLines, "\tlocal sequences = " .. block(entries, 1))
		appendAll(sequenceLines, autoplay)
	end
	if #state > 0 and readsState then
		local newCell = assert(library.newCell, `{library.name} cannot hold state; it names no cell constructor`)
		local cells: { string } = {}
		for index, entry in state do
			local initial = entry.initial
			local bare = type(initial) == "string" or type(initial) == "table"
			cells[index] = `{entry.id} = {newCell}`
				.. (if bare then " " .. literal(initial) else `({literal(initial)})`)
		end
		add("\tlocal state = { " .. table.concat(cells, ", ") .. " }")
	end
	appendAll(lines, sequenceLines)
	appendAll(lines, rowDefinitions)
	appendAll(lines, lateHoisted)
	if variant and alternativeSource then
		if contentSource then
			add(`\tlocal function rootContent(): {library.returnType}\n\t\treturn {contentSource}\n\tend`)
		end
		add(`\tif props.{variant.input} == {literal(variant.value)} then\n\t\treturn {alternativeSource}\n\tend`)
	end
	appendAll(lines, { `\treturn {rootSource}`, "end" })
	if exported then
		appendAll(lines, { "", `return {exported}` })
	end
	add ""
	return table.concat(lines, "\n")
end

return source
