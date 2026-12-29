--!strict

local Datatype = require "./datatype"
local Document = require "./document"
local EmitTypes = require "./source-emit-types"
local Format = require "./source-format"
local Rows = require "./source-emit-rows"
local Tree = require "./tree"
local Types = require "./types"

type Node = Types.Node
type Literal = Types.Literal
type Library = Types.Library
type Value = Types.Value

export type Writer = {
	read value: Types.Document,
	read library: Library,
	read rowFunctions: boolean?,
	read rows: Rows.Rows,
	read referenced: { [string]: boolean },
	read hoisted: { string },
	read lateHoisted: { string },
	read rowDefinitions: { string },
	sharedContent: Node?,
	cellOwner: Node?,
}
type EmitNode = (node: Node, depth: number) -> string
type EmitRow = (template: Node, depth: number, from: string?, provided: { Types.ItemField }?) -> string
local WIDTH, scalar = Format.WIDTH, EmitTypes.scalar
local block, literal, prefix, returning, tabs =
	Format.block, Format.literal, Format.prefix, Format.returning, Format.tabs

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

local function create(writer: Writer, emit: EmitNode, rowFunction: EmitRow)
	local value, library, rows = writer.value, writer.library, writer.rows
	local function callback(output: string, list: string, depth: number, parameters: string?): string
		return `function({parameters or "..."})\n{tabs(depth + 1)}if props.{output} then\n{tabs(depth + 2)}props.{output}({list})\n`
			.. `{tabs(depth + 1)}end\n{tabs(depth)}end`
	end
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
			local owner = assert(writer.cellOwner, "A cell template needs its node")
			local cell = assert(Document.find(owner, template), "A cell template names a child")
			return if owner.bind == nil
				then returning("", emit(cell, depth + 1), depth)
				else rowFunction(cell, depth, owner.bind.from)
		elseif next(current) == nil then
			return "{}"
		end
		local fields: { string } = {}
		for index, key in Format.keysOf(current) do
			local label = prefix(key, index)
			fields[index] = label .. layout(current[key], depth + 1, (depth + 1) * 4 + #label + 1)
		end
		local single = "{ " .. table.concat(fields, ", ") .. " }"
		local fits = used + #single <= WIDTH and not string.find(single, "\n", 1, true)
		return if fits then single else block(fields, depth)
	end
	local function hoist(node: Node, key: string, luauType: string, current: Literal): string
		local rootName = string.gsub(node.name, "[^%w_]", "")
		rootName = string.lower(string.sub(rootName, 1, 1)) .. string.sub(rootName, 2)
		if not string.match(rootName, "^%a") then
			rootName = "value"
		end
		local name = rows.unique(rootName .. string.upper(string.sub(key, 1, 1)) .. string.sub(key, 2))
		local typed = luauType
		if node.bind ~= nil then
			local itemName = rows.itemType(node, node.bind.from) or "unknown"
			typed = (string.gsub(typed, "%$Item", itemName))
			typed = (string.gsub(typed, "%$Key", rows.keyTypeOf(node.bind.from, node.bind.key, "unknown")))
		end
		local lead = `\tlocal {name}: {typed} = `
		local target = if next(Tree.cellsOf(current, {})) ~= nil then writer.lateHoisted else writer.hoisted
		table.insert(target, lead .. layout(current, 1, #lead + 3))
		return name
	end
	local function outputCall(property: Value, output: string, depth: number): string
		local reads: { string } = {}
		local arguments = property.arguments
		if arguments then
			local signature: { Types.InputType } = {}
			for _, declared in value.contract.outputs do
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
	return { hoist = hoist, layout = layout, expression = expression }
end

return { create = create, carriesRow = carriesRow, datatypeLiteral = datatypeLiteral }
