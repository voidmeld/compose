--!strict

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

local function layoutHeader(header: Literal): string
	local function lay(current: Literal, depth: number, used: number): string
		if type(current) ~= "table" then
			return literal(current)
		end
		local single = literal(current)
		if single == "{}" or used + #single <= WIDTH then
			return single
		end
		local lines = { "{" }
		for index, key in keysOf(current) do
			local lead = prefix(key, index)
			lines[#lines + 1] = string.rep("\t", depth + 1)
				.. lead
				.. lay(current[key], depth + 1, (depth + 1) * 4 + #lead + 1)
				.. ","
		end
		lines[#lines + 1] = string.rep("\t", depth) .. "}"
		return table.concat(lines, "\n")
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
		return if reactive
			then `function(use)\n{string.rep("\t", depth + 1)}return {expression}\n{string.rep("\t", depth)}end`
			else expression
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
			for _, constant in { "zero", "one" } do
				local same = true
				for _, component in value do
					same = same and component == (if constant == "zero" then 0 else 1)
				end
				if same then
					return `{datatype}.{constant}`
				end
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

local function sequencesLiteral(sequences: { Types.Sequence }): Literal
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

local function rowType(library: Library, fields: { Types.ItemField }, depth: number?, used: number?): string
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
	local lines = { "{" }
	for _, field in fields do
		lines[#lines + 1] = `{string.rep("\t", depth + 1)}{field.id}: {shapeOf(field, depth)},`
	end
	lines[#lines + 1] = string.rep("\t", depth) .. "}"
	return table.concat(lines, "\n")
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
	local at = 1
	while at <= #lines do
		local first = Read.importGroup(lines[at])
		if first == nil then
			at += 1
			continue
		end
		local run: { Import } = { { name = first.name, line = lines[at], position = at } }
		local following = if lines[at + #run] then Read.importGroup(lines[at + #run]) else nil
		while following and following.kind == first.kind do
			run[#run + 1] = { name = following.name, line = lines[at + #run], position = at + #run }
			following = if lines[at + #run] then Read.importGroup(lines[at + #run]) else nil
		end
		table.sort(run, function(a: Import, b: Import): boolean
			return if a.name ~= b.name then a.name < b.name else a.position < b.position
		end)
		for offset, entry in run do
			lines[at + offset - 1] = entry.line
		end
		at += #run
	end
end

local function appendAll(dst: { string }, src: { string }?)
	for _, line in src or {} do
		dst[#dst + 1] = line
	end
end

local function cellsIn(props: { [string]: Value }): { [string]: true }
	local found: { [string]: true } = {}
	for _, property in props do
		if property.literal ~= nil then
			Document.cellsOf(property.literal, found)
		end
	end
	return found
end

local function caseWrapper(base: Node, kind: string?, props: { [string]: Value }, children: { Node }): Node
	local wrapper = table.clone(base)
	wrapper.rowVariant = nil
	if kind then
		wrapper.kind = kind
	end
	wrapper.props, wrapper.children = props, children
	return wrapper
end

function source.emit(value: Types.Document, library: Library, options: EmitOptions?): string
	local exported = if options then options.name else nil
	if exported ~= nil then
		assert(string.match(exported, "^[%a_][%w_]*$") ~= nil, "A component name is a Luau identifier")
	end
	Document.validate(value, library)
	local controls = if options then options.controls else nil
	local propsType = if options then options.propsType else nil
	local lines: { string } = { "--!strict", "" }
	appendAll(lines, library.prelude)
	appendAll(lines, if options then options.prelude else nil)
	appendAll(lines, Read.typeImports(table.concat(value.typeImports or {}, "\n"), table.concat(lines, "\n")))
	local localControls = options ~= nil and options.localControls == true
	if controls ~= nil and not localControls then
		lines[#lines + 1] = controls
	end
	orderImports(lines)
	if #lines > 2 then
		lines[#lines + 1] = ""
	end
	if propsType == nil and #value.contract.inputs == 0 and #value.contract.outputs == 0 then
		lines[#lines + 1] = "export type Props = {}"
		lines[#lines + 1] = ""
	elseif propsType == nil then
		for _, input in value.contract.inputs do
			local fields = input.fields
			if input.type == "list" and fields and #fields > 0 then
				local lead = `export type {listItemName(input)} = `
				lines[#lines + 1] = lead .. rowType(library, fields, 0, #lead)
				lines[#lines + 1] = ""
			end
		end
		lines[#lines + 1] = "export type Props = {"
		for _, input in value.contract.inputs do
			local optional = if input.required then "" else "?"
			lines[#lines + 1] = `\t{input.id}: {fieldType(library, input)}{optional},`
		end
		for _, output in value.contract.outputs do
			lines[#lines + 1] = `\t{output.id}: ({outputType(library, output, value.contract)})?,`
		end
		lines[#lines + 1] = "}"
		lines[#lines + 1] = ""
	end
	local rowTypesAt = #lines + 1
	local header: Record = { name = value.name, contract = contractLiteral(value.contract) }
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
	Read.editorNodes(value.root, "root", recordEditor)
	if value.rootVariant and value.rootVariant.children then
		Read.editorNodes(
			caseWrapper(value.root, nil, value.rootVariant.props, value.rootVariant.children),
			"alternative",
			recordEditor
		)
	end
	if next(editor) ~= nil then
		header.editor = editor
	end
	local state = value.state
	if state and #state > 0 then
		header.state = stateLiteral(state)
	end
	local sequences = value.sequences
	if sequences and #sequences > 0 then
		header.sequences = sequencesLiteral(sequences)
	end
	lines[#lines + 1] = "local _design = " .. layoutHeader(header)
	lines[#lines + 1] = ""
	local referenced: { [string]: boolean } = {}
	local referencedIds: { string } = {}
	local chosenNames: { [string]: string } = {}
	local nodeNames: { [string]: string } = {}
	local function nameNodes(node: Node)
		nodeNames[node.id] = node.name
		for _, child in node.children do
			nameNodes(child)
		end
		if node.rowVariant then
			for _, case in node.rowVariant.cases do
				for _, child in case.children do
					nameNodes(child)
				end
			end
		end
	end
	nameNodes(value.root)
	local function markRef(id: string)
		if not referenced[id] then
			referenced[id] = true
			referencedIds[#referencedIds + 1] = id
		end
	end
	local function collect(node: Node)
		for _, property in node.props do
			if property.node ~= nil then
				markRef(property.node)
			end
			for _, candidate in property.nodes or {} do
				chosenNames[nodeNames[candidate]] = candidate
				markRef(candidate)
			end
		end
		for _, child in node.children do
			collect(child)
		end
		if node.rowVariant then
			for _, case in node.rowVariant.cases do
				collect(caseWrapper(node, nil, case.props, case.children))
			end
		end
	end
	collect(value.root)
	local variant = value.rootVariant
	local alternative: Node? = nil
	local base = value.root
	local shared: Node? = nil
	if variant then
		local made = caseWrapper(value.root, variant.kind, variant.props, variant.children or value.root.children)
		if variant.children == nil then
			local rootCells, variantCells = cellsIn(value.root.props), cellsIn(variant.props)
			local function keep(own: { [string]: true }, other: { [string]: true }): { Node }
				local list: { Node } = {}
				for _, child in value.root.children do
					if own[child.id] or not other[child.id] then
						list[#list + 1] = child
					end
					if not own[child.id] and not other[child.id] then
						shared = child
					end
				end
				return list
			end
			base = table.clone(value.root)
			base.children = keep(rootCells, variantCells)
			made.children = keep(variantCells, rootCells)
		end
		alternative = made
		nameNodes(made)
		collect(made)
	end
	table.sort(referencedIds)
	local rowFunctions = options ~= nil and options.rowFunctions == true
	local rowDefinitions: { string } = {}
	local rowNames: { [string]: boolean } =
		{ props = true, state = true, refs = true, capture = true, rootContent = true }
	rowNames[library.parameter] = true
	for _, kind in library.kinds do
		local lead = string.match(kind.call, "^([%w_]+)")
		if lead then
			rowNames[lead] = true
		end
	end
	local emitNode: (node: Node, depth: number) -> string
	local emit: (node: Node, depth: number) -> string
	local function tabs(depth: number): string
		return string.rep("\t", depth)
	end
	local function callback(output: string, list: string, depth: number, parameters: string?): string
		return `function({parameters or "..."})\n{tabs(depth + 1)}if props.{output} then\n{tabs(depth + 2)}props.{output}({list})\n`
			.. `{tabs(depth + 1)}end\n{tabs(depth)}end`
	end
	local function returning(params: string, body: string, depth: number, returnType: string?): string
		local annotated = if returnType then `: {returnType}` else ""
		return `function({params}){annotated}\n{tabs(depth + 1)}return {body}\n{tabs(depth)}end`
	end
	local rowTypeLines: { string } = {}
	local rowItemTypes: { [string]: string } = {}
	local function rowBase(template: Node): string
		local rootName = string.gsub(template.name, "[^%w_]", "")
		if not string.match(rootName, "^%u") then
			return "Row" .. rootName
		elseif not string.match(rootName, "Row$") then
			return rootName .. "Row"
		end
		return rootName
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
	local scopes: { { fields: { Types.ItemField }? } } = {}
	local function fieldsOf(from: string): { Types.ItemField }?
		local declared = Document.input(value, from)
		if declared ~= nil then
			return declared.fields
		end
		local enclosing = scopes[#scopes]
		local selected = string.match(from, "^[%w]+%.([%w_]+)$") or from
		for _, field in (if enclosing and enclosing.fields then enclosing.fields else {}) do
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
		return if qualifier
			then returning("use", `use(row_{qualifier}).{selected}`, depth)
			else returning("use", `use(current).{from}`, depth)
	end
	local listItemTypes: { [string]: string } = {}
	if propsType == nil then
		for _, input in value.contract.inputs do
			if input.type == "list" and input.fields and #input.fields > 0 then
				local name = listItemName(input)
				listItemTypes[input.id] = name
				rowNames[name] = true
			end
		end
	end
	local function itemType(template: Node, from: string?, provided: { Types.ItemField }?): string?
		local known = rowItemTypes[template.id] or (if from then listItemTypes[from] else nil)
		if known ~= nil then
			rowItemTypes[template.id] = known
			return known
		end
		local found: { Types.ItemField }? = if provided ~= nil
			then provided
			elseif from ~= nil then fieldsOf(from)
			else nil
		if found == nil then
			return nil
		end
		if #found == 0 then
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
	local function rowFunction(template: Node, depth: number, from: string?, provided: { Types.ItemField }?): string
		local typed = itemType(template, from, provided)
		local parameter = if typed then `current: {library.rowReadable or library.readable}<{typed}>` else "current"
		table.insert(scopes, { fields = provided or (if from then fieldsOf(from) else nil) })
		local function rowBody(level: number): string
			local body = emit(template, level + 1)
			local branches: { string } = {}
			if template.rowVariant then
				for _, case in template.rowVariant.cases do
					local wrapper = caseWrapper(template, case.kind, case.props, case.children)
					branches[#branches + 1] =
						`{tabs(level + 1)}if current:peek().{template.rowVariant.item} == {literal(case.value)} then\n{tabs(
							level + 2
						)}return {emit(wrapper, level + 2)}\n{tabs(level + 1)}end\n`
				end
			end
			local src = if from then string.match(from, "%.([%w_]+)$") or from else nil
			local alias = if src then `row_{src}` else nil
			local declaration = if alias and string.find(body, `use({alias})`, 1, true)
				then `{tabs(level + 1)}local {alias} = current\n`
				else ""
			return declaration .. table.concat(branches, "") .. `{tabs(level + 1)}return {body}`
		end
		local returns = ""
		if template.rowVariant then
			for _, case in template.rowVariant.cases do
				if case.kind ~= template.kind then
					returns = `: {library.returnType}`
				end
			end
		end
		local written: string
		if not rowFunctions then
			written = `function({parameter}){returns}\n{rowBody(depth)}\n{tabs(depth)}end`
		else
			local name = unique(rowBase(template))
			table.insert(rowDefinitions, `\tlocal function {name}({parameter}){returns}\n{rowBody(1)}\n\tend`)
			written = name
		end
		table.remove(scopes)
		return written
	end
	local cellOwner: Node? = nil
	local function layout(current: Literal, depth: number, used: number): string
		if type(current) ~= "table" then
			return literal(current)
		end
		local output, input = current["$output"], current["$input"]
		if type(input) == "string" then
			return `props.{input}`
		end
		if type(output) == "string" then
			return callback(output, if current["$row"] == true then "current:peek()" else "...", depth)
		end
		local template = current["$template"]
		if type(template) == "string" then
			local owner = assert(cellOwner, "A cell template needs its node")
			local cell = assert(Document.find(owner, template), "A cell template names a child")
			return if owner.bind == nil
				then returning("", emit(cell, depth + 1), depth)
				else rowFunction(cell, depth, owner.bind.from)
		end
		local keys = keysOf(current)
		if #keys == 0 then
			return "{}"
		end
		local fields: { string } = {}
		local indent = tabs(depth + 1)
		local fits = true
		for index, key in keys do
			local label = prefix(key, index)
			fields[index] = label .. layout(current[key], depth + 1, (depth + 1) * 4 + #label + 1)
			if string.find(fields[index], "\n", 1, true) then
				fits = false
			end
		end
		if fits then
			local single = "{ " .. table.concat(fields, ", ") .. " }"
			if used + #single <= WIDTH then
				return single
			end
		end
		local out = { "{" }
		for _, field in fields do
			out[#out + 1] = indent .. field .. ","
		end
		out[#out + 1] = tabs(depth) .. "}"
		return table.concat(out, "\n")
	end
	local hoisted: { string } = {}
	local lateHoisted: { string } = {}
	local function carriesRow(current: Literal): boolean
		if type(current) ~= "table" then
			return false
		end
		if current["$row"] ~= nil then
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
		local target = if next(Document.cellsOf(current, {})) ~= nil then lateHoisted else hoisted
		table.insert(target, lead .. layout(current, 1, #lead + 3))
		return name
	end
	local function expression(property: Value, depth: number, used: number, field: Types.Field?): string
		local role = property.motion
		if role ~= nil then
			local motion = assert(library.motion, `{library.name} has no motion roles`)
			local still = table.clone(property)
			still.motion = nil
			return `{motion.call}({expression(still, depth, used, field)}, {literal(role)})`
		end
		local target = property.node
		if target ~= nil then
			if field and field.reference == "native" then
				local captured = `assert(refs.{target}:peek(), "Node reference is not captured")`
				if used + #captured <= WIDTH then
					return captured
				end
				return `assert(\n{tabs(depth + 1)}refs.{target}:peek(),\n{tabs(depth + 1)}"Node reference is not captured"\n{tabs(
					depth
				)})`
			end
			return returning("use", `assert(use(refs.{target}), "Node reference is not captured")`, depth)
		end
		if property.state ~= nil then
			return `state.{property.state}`
		end
		if property.play ~= nil then
			return `sequences.{property.play}.play`
		end
		local refSource = property.nodeFrom
		if refSource ~= nil then
			local read = if Document.stateOf(value, refSource) ~= nil
				then `use(state.{refSource})`
				elseif assert(Document.input(value, refSource)).kind == "value" then `props.{refSource}`
				else `use(props.{refSource})`
			return `function(use)\n{tabs(depth + 1)}local chosen = named[{read}]\n`
				.. `{tabs(depth + 1)}return assert(if chosen then use(chosen) else nil, "Node reference is not captured")\n{tabs(
					depth
				)}end`
		end
		local current, input, item, output, token =
			property.literal, property.input, property.item, property.output, property.token
		if current ~= nil then
			return layout(current, depth, used)
		elseif input then
			return `props.{input}` .. (if property.path then "." .. table.concat(property.path, ".") else "")
		elseif item then
			return returning("use", `use(current).{item}`, depth)
		elseif output then
			local arguments = property.arguments
			if arguments then
				local signature: { Types.InputType } = {}
				for _, declared in value.contract.outputs do
					if declared.id == output then
						signature = assert(declared.args)
					end
				end
				local parameters: { string } = {}
				local reads: { string } = {}
				for index, argument in arguments do
					if argument.item then
						reads[#reads + 1] = `current:peek().{argument.item}`
					else
						parameters[argument.event] = `event{argument.event}: {scalar(library, signature[index])}`
						reads[#reads + 1] = `event{argument.event}`
					end
				end
				return callback(output, table.concat(reads, ", "), depth, table.concat(parameters, ", "))
			end
			local args, passed = property.args, property.fields
			local packed: Record = {}
			for index, argument in args or {} do
				packed[index] = argument
			end
			local list = if args then string.sub(literal(packed), 3, -3) elseif passed then "" else "..."
			if passed then
				local reads: { string } = {}
				for index, name in passed do
					reads[index] = `current:peek().{name}`
				end
				list = if list == "" then table.concat(reads, ", ") else `{list}, {table.concat(reads, ", ")}`
			end
			return callback(output, list, depth)
		end
		return tokenExpression(library, assert(token))
	end
	local function tagged(node: Node, depth: number): string
		local tags, tagging = node.tags, library.tags
		if (tags == nil and node.tagBinding == nil) or tagging == nil then
			return emitNode(node, depth)
		end
		local inner = tabs(depth + 1)
		local quoted: { string } = {}
		for index, tag in tags or {} do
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
	local sharedContent: Node? = nil
	emit = function(node: Node, depth: number): string
		if node.slot then
			local call = `props.{node.slot}()`
			return if assert(Document.input(value, node.slot)).required
				then call
				else `if props.{node.slot} then {call} else nil`
		end
		if node == sharedContent then
			return "rootContent()"
		end
		if referenced[node.id] then
			local inner = tabs(depth + 1)
			local body = tagged(node, depth + 1)
			local single = `capture("{node.id}", {body})`
			if not string.find(body, "\n", 1, true) and depth * 4 + #single <= WIDTH then
				return single
			end
			return `capture(\n{inner}"{node.id}",\n{inner}{body}\n{tabs(depth)})`
		end
		return tagged(node, depth)
	end
	emitNode = function(node: Node, depth: number): string
		local kind = assert(library.kinds[node.kind])
		local inner = tabs(depth + 1)
		local nameField, nameInput = node.nameField, node.nameInput
		local opening: string
		local body: { string } = {}
		local imported = kind.design
		if imported then
			local input = if nameInput then Document.input(value, nameInput) else nil
			local named = if nameField
				then `tostring(current:peek().{nameField})`
				elseif input then `props.{nameInput}` .. (if input.required then "" else ` or {literal(node.name)}`)
				else literal(node.name)
			opening = `{kind.call}({library.parameter}, `
			body[#body + 1] = `{inner}{imported.nameInput} = {named},`
		elseif nameField ~= nil then
			opening = `{kind.call}(tostring(current:peek().{nameField})) `
		elseif nameInput ~= nil then
			local input = assert(Document.input(value, nameInput))
			opening = `{kind.call}(props.{nameInput}{if input.required then "" else ` or {literal(node.name)}`}) `
		else
			opening = `{kind.call} {literal(node.name)} `
		end
		local keys: { string } = {}
		local boundTemplate = kind.children == "template" and node.bind ~= nil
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
			local property = node.props[key]
			local field = kind.fields[key]
			local current = property.literal
			if current ~= nil then
				Document.cellsOf(current, cells)
			end
			local datatype = if field then field.datatype else nil
			local luauType = if field then field.luauType else nil
			local bound = node.bind
			local written: string
			if
				type(current) == "table"
				and field
				and field.type == "value"
				and not field.perRow
				and type(current["$template"]) == "string"
			then
				local child = Document.find(node, current["$template"])
				written = emit(assert(child), depth + 1)
			elseif current ~= nil and field ~= nil and field.perRow and bound ~= nil then
				local typed = itemType(node, bound.from)
				local parameter = if typed
					then `current: {library.rowReadable or library.readable}<{typed}>`
					else "current"
				table.insert(scopes, { fields = fieldsOf(bound.from) })
				written = returning(parameter, layout(current, depth + 2, 0), depth + 1, luauType)
				table.remove(scopes)
			elseif current ~= nil and datatype ~= nil then
				written = datatypeLiteral(value, library, datatype, current, depth + 1)
			elseif current ~= nil and type(current) == "table" and luauType and not carriesRow(current) then
				written = hoist(node, key, luauType, current)
			else
				written = expression(property, depth + 1, (depth + 1) * 4 + #key + 4, field)
			end
			local itemName = property.item
			if itemName ~= nil and field ~= nil and field.type == "string" then
				local enclosing = scopes[#scopes]
				for _, entry in (if enclosing and enclosing.fields then enclosing.fields else {}) do
					if entry.id == itemName and entry.type ~= "string" then
						written = returning("use", `tostring(use(current).{itemName})`, depth + 1)
						break
					end
				end
			end
			body[#body + 1] = `{inner}{key} = {written},`
		end
		cellOwner = outerOwner
		local content: { Node } = {}
		for _, child in node.children do
			if not cells[child.id] then
				content[#content + 1] = child
			end
		end
		local bind, template = node.bind, content[1]
		if kind.children == "slot" then
			if template then
				body[#body + 1] = `{inner}{assert(kind.slot)} = {returning("", emit(template, depth + 2), depth + 1)},`
			end
		elseif kind.children == "template" then
			if bind then
				body[#body + 1] = `{inner}{assert(kind.source)} = {sourceOf(bind.from, depth + 1)},`
				local keyProp = kind.key
				if keyProp then
					local field = kind.fields[keyProp]
					if (if field then field.default else nil) ~= bind.key then
						body[#body + 1] = `{inner}{keyProp} = {literal(bind.key)},`
					end
				end
			end
			local templateProp = kind.template
			if templateProp == nil then
				for _, child in content do
					body[#body + 1] = `{inner}{emit(child, depth + 1)},`
				end
			elseif kind.iteration and template and bind == nil then
				body[#body + 1] =
					`{inner}{templateProp} = {rowFunction(template, depth + 1, nil, kind.iteration.fields)},`
			elseif bind and template then
				local rowId = bind.row or template.id
				local rowNode = template
				for _, child in content do
					if child.id == rowId then
						rowNode = child
					end
				end
				body[#body + 1] = `{inner}{templateProp} = {rowFunction(rowNode, depth + 1, bind.from)},`
				for _, child in content do
					if child ~= rowNode then
						body[#body + 1] = `{inner}{emit(child, depth + 1)},`
					end
				end
			end
		else
			local rowId = if bind then bind.row or (if template then template.id else nil) else nil
			for _, child in content do
				local condition = child.when
				if bind and child.id == rowId then
					local field = tabs(depth + 2)
					local input = Document.input(value, bind.from)
					local src = sourceOf(bind.from, depth + 2)
					if input and input.kind == "value" then
						src = returning("", src, depth + 2)
					end
					body[#body + 1] = `{inner}{assert(library.keyed)} ` .. "{"
					body[#body + 1] = `{field}from = {src},`
					body[#body + 1] = `{field}key = {keyFunction(child, bind, depth + 2)},`
					body[#body + 1] = `{field}render = {rowFunction(child, depth + 2, bind.from)},`
					body[#body + 1] = `{inner}},`
				elseif condition == nil then
					body[#body + 1] = `{inner}{emit(child, depth + 1)},`
				else
					local src: string
					local options = child.whenIs
					if options ~= nil then
						local reads = Document.input(value, condition) == nil
						local read = if reads then `use(current).{condition}` else `props.{condition}`
						local tests: { string } = {}
						for index, option in options do
							tests[index] = `{read} == {literal(option)}`
						end
						src = returning(if reads then "use" else "", table.concat(tests, " or "), depth + 1)
					elseif Document.stateOf(value, condition) ~= nil then
						src = `state.{condition}`
					elseif Document.input(value, condition) == nil then
						src = returning("use", `use(current).{condition} == true`, depth + 1)
					elseif assert(Document.input(value, condition)).kind == "value" then
						src = returning("", `props.{condition} == true`, depth + 1)
					else
						src = `props.{condition}`
					end
					body[#body + 1] =
						`{inner}{assert(library.show)}({src}, {returning("", emit(child, depth + 2), depth + 1)}),`
				end
			end
		end
		if #body == 0 then
			return opening .. "{}"
		end
		return `{opening}\{\n{table.concat(body, "\n")}\n{tabs(depth)}}{if imported then ")" else ""}`
	end
	local propsName = propsType or "Props"
	local signature = if controls ~= nil
		then `(props: {propsName}): {library.returnType}`
		else `({library.parameter}: {library.parameterType}, props: {propsName}): {library.returnType}`
	lines[#lines + 1] = if exported then `local function {exported}{signature}` else `return function{signature}`
	if controls ~= nil and localControls then
		lines[#lines + 1] = "\t" .. controls
	end
	local contentSource: string? = nil
	if variant and variant.children == nil then
		local content = assert(shared, "Root variants share one content node")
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
	local readsState = string.find(rootSource .. (contentSource or "") .. (alternativeSource or ""), "state.", 1, true)
		~= nil
	for _, group in { lateHoisted, rowDefinitions } do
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
		if #single + 3 <= WIDTH then
			lines[#lines + 1] = single
		else
			lines[#lines + 1] = lead .. "{"
			for _, cell in cells do
				lines[#lines + 1] = "\t\t" .. cell .. ","
			end
			lines[#lines + 1] = "\t}"
		end
		lines[#lines + 1] = `\tlocal function capture(id: string, node: {library.returnType}): {library.returnType}`
		lines[#lines + 1] = "\t\trefs[id]:set(node)"
		lines[#lines + 1] = "\t\treturn node"
		lines[#lines + 1] = "\tend"
		local chosen: { string } = {}
		for name in chosenNames do
			chosen[#chosen + 1] = name
		end
		table.sort(chosen)
		if #chosen > 0 then
			local entries: { string } = {}
			for index, name in chosen do
				entries[index] = `{name} = refs.{chosenNames[name]}`
			end
			lines[#lines + 1] =
				`\tlocal named: \{ [string]: {library.readable}<{library.returnType}?> } = \{ {table.concat(
					entries,
					", "
				)} }`
		end
	end
	local sequenceLines: { string } = {}
	if sequences and #sequences > 0 then
		local sequencing = assert(library.sequence, `{library.name} cannot play sequences`)
		sequenceLines[#sequenceLines + 1] = "\tlocal sequences = {"
		for _, sequence in sequences do
			sequenceLines[#sequenceLines + 1] = `\t\t{sequence.id} = {sequencing.call} \{`
			sequenceLines[#sequenceLines + 1] = "\t\t\tsteps = {"
			for _, step in sequence.steps do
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
					parts[#parts + 1] = if type(to) == "number"
						then `sample = {sequencing.toward}(state.{target}, {literal(to)})`
						else `onStart = function()\n{tabs(6)}state.{target}:set({literal(to)})\n{tabs(5)}end`
					readsState = true
				end
				if step.output ~= nil then
					parts[#parts + 1] = `onEnd = props.{step.output}`
				end
				local single = tabs(4) .. "{ " .. table.concat(parts, ", ") .. " },"
				if sets or #single + 12 > WIDTH then
					sequenceLines[#sequenceLines + 1] = tabs(4) .. "{"
					for _, part in parts do
						sequenceLines[#sequenceLines + 1] = tabs(5) .. part .. ","
					end
					sequenceLines[#sequenceLines + 1] = tabs(4) .. "},"
				else
					sequenceLines[#sequenceLines + 1] = single
				end
			end
			sequenceLines[#sequenceLines + 1] = "\t\t\t},"
			sequenceLines[#sequenceLines + 1] = "\t\t},"
		end
		sequenceLines[#sequenceLines + 1] = "\t}"
		for _, sequence in sequences do
			if sequence.autoplay then
				sequenceLines[#sequenceLines + 1] = `\tsequences.{sequence.id}.play()`
			end
		end
	end
	if state and #state > 0 and readsState then
		local newCell = assert(library.newCell, `{library.name} cannot hold state; it names no cell constructor`)
		local cells: { string } = {}
		for index, entry in state do
			local initial = entry.initial
			local argument = literal(initial)
			cells[index] = if type(initial) == "string" or type(initial) == "table"
				then `{entry.id} = {newCell} {argument}`
				else `{entry.id} = {newCell}({argument})`
		end
		lines[#lines + 1] = "\tlocal state = { " .. table.concat(cells, ", ") .. " }"
	end
	appendAll(lines, sequenceLines)
	appendAll(lines, rowDefinitions)
	appendAll(lines, lateHoisted)
	if variant and alternativeSource then
		if contentSource then
			lines[#lines + 1] =
				`\tlocal function rootContent(): {library.returnType}\n\t\treturn {contentSource}\n\tend`
		end
		lines[#lines + 1] =
			`\tif props.{variant.input} == {literal(variant.value)} then\n\t\treturn {alternativeSource}\n\tend`
	end
	lines[#lines + 1] = `\treturn {rootSource}`
	lines[#lines + 1] = "end"
	if exported then
		lines[#lines + 1] = ""
		lines[#lines + 1] = `return {exported}`
	end
	lines[#lines + 1] = ""
	return table.concat(lines, "\n")
end

return source
