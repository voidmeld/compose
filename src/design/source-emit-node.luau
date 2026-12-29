--!strict

local Document = require "./document"
local Format = require "./source-format"
local Tree = require "./tree"
local Types = require "./types"
local Values = require "./source-emit-value"

type Node = Types.Node
type Fields = { Types.ItemField }

local WIDTH = Format.WIDTH
local block, literal, returning, tabs = Format.block, Format.literal, Format.returning, Format.tabs

return function(writer: Values.Writer): (node: Node, depth: number) -> string
	local value, library, rows = writer.value, writer.library, writer.rows
	local emit: (node: Node, depth: number) -> string
	local emitNode: (node: Node, depth: number) -> string
	local function rowFunction(template: Node, depth: number, from: string?, provided: Fields?): string
		local parameter = rows.rowParameter(template, from, provided)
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
		return rows.scoped(provided or (if from then rows.fieldsOf(from) else nil), function(): string
			if not writer.rowFunctions then
				return `function({parameter}){returns}\n{rowBody(depth)}\n{tabs(depth)}end`
			end
			local name = rows.unique(rows.rowBase(template))
			table.insert(writer.rowDefinitions, `\tlocal function {name}({parameter}){returns}\n{rowBody(1)}\n\tend`)
			return name
		end)
	end
	local values = Values.create(writer, function(node: Node, depth: number): string
		return emit(node, depth)
	end, rowFunction)
	local layout, expression = values.layout, values.expression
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
		elseif node == writer.sharedContent then
			return "rootContent()"
		elseif not writer.referenced[node.id] then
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
			for _, entry in rows.scope() do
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
				local parameter = rows.rowParameter(node, bound.from)
				return rows.scoped(rows.fieldsOf(bound.from), function(): string
					return returning(parameter, layout(current, depth + 1, 0), depth, luauType)
				end)
			elseif field.datatype then
				return Values.datatypeLiteral(value, library, field.datatype, current, depth)
			elseif type(current) == "table" and luauType and not Values.carriesRow(current) then
				return values.hoist(node, key, luauType, current)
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
		local from = rows.sourceOf(bind.from, depth + 1)
		if input and input.kind == "value" then
			from = returning("", from, depth + 1)
		end
		local fields = { "from = " .. from, "key = " .. rows.keyFunction(child, bind, depth + 1) }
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
		local outerOwner = writer.cellOwner
		writer.cellOwner = node
		for _, key in keys do
			local current = node.props[key].literal
			if current ~= nil then
				Tree.cellsOf(current, cells)
			end
			table.insert(body, `{key} = {written(node, kind, key, inner)}`)
		end
		writer.cellOwner = outerOwner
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
				table.insert(body, `{assert(kind.source)} = {rows.sourceOf(bind.from, inner)}`)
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
	return emit
end
