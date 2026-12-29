--!strict

local Core = require "../core"
local Datatype = require "./datatype"
local Document = require "./document"
local Types = require "./types"

type ReadOnlyValue<T> = Core.ReadOnlyValue<T>
type Use = Core.Use
type Literal = Types.Literal
type Row = Types.Row
type Resolved = Types.Resolved
type Build = (node: Types.Node, item: ReadOnlyValue<Row>?) -> unknown

export type Scope = {
	read bindings: { [string]: Resolved },
	read inputs: { [string]: Literal },
	read outputs: { [string]: (args: { Literal }) -> () },
	read slots: { [string]: () -> unknown },
	read states: { [string]: Core.Value<Literal?> },
	read players: { [string]: Types.Player },
	read references: { [string]: Core.Value<unknown> },
	read names: { [string]: string },
	read token: ((name: string) -> Literal)?,
	read resolveToken: ((name: string) -> Resolved)?,
}
export type Resolve = (
	property: Types.Value,
	item: ReadOnlyValue<Row>?,
	owner: Types.Node,
	definition: Types.Field?
) -> Resolved

local function itemField(current: ReadOnlyValue<Row>, field: string): ReadOnlyValue<Literal?>
	return Core.formula(function(use: Use): Literal?
		return use(current)[field]
	end)
end

local function readCell<T>(cell: ReadOnlyValue<T>, use: Use?): T
	return if use then use(cell) else cell:peek()
end

local function carriesOutput(current: Literal): boolean
	if type(current) ~= "table" then
		return false
	end
	if current["$output"] ~= nil or current["$template"] ~= nil or current["$input"] ~= nil then
		return true
	end
	for _, item in current do
		if carriesOutput(item) then
			return true
		end
	end
	return false
end

local function inputValue(scope: Scope, id: string, use: Use?): Literal?
	local binding = scope.bindings[id]
	if binding ~= nil then
		return if binding.readable ~= nil then readCell(binding.readable, use) else binding.literal
	end
	return scope.inputs[id]
end

local function call(scope: Scope, output: string, args: { Literal })
	local handler = scope.outputs[output]
	if handler then
		handler(args)
	end
end

local function create(scope: Scope, build: Build): Resolve
	local bindings, inputs, outputs, slots = scope.bindings, scope.inputs, scope.outputs, scope.slots
	local states, players, references, names = scope.states, scope.players, scope.references, scope.names
	local token, resolveToken = scope.token, scope.resolveToken
	local function withCallbacks(current: Literal, row: ReadOnlyValue<Row>?, owner: Types.Node): unknown
		if type(current) ~= "table" then
			return current
		end
		local input = current["$input"]
		if type(input) == "string" then
			local binding = bindings[input]
			if binding and binding.value ~= nil then
				return binding.value
			end
			return if binding and binding.readable ~= nil then binding.readable else inputValue(scope, input, nil)
		end
		local template = current["$template"]
		if type(template) == "string" then
			local found = Document.find(owner, template)
			local cell = assert(found, `{owner.name} renders unknown cell {template}`)
			local repeated = owner.bind ~= nil
			return function(each: ReadOnlyValue<Row>?): unknown
				return build(cell, if repeated then each else row)
			end
		end
		local output = current["$output"]
		if type(output) == "string" then
			local passesRow = current["$row"] == true
			return function(...: Literal)
				local handler = outputs[output]
				if handler then
					handler(if passesRow then { assert(row, "Row outputs need a row"):peek() } else { ... })
				end
			end
		end
		local copied: { [string | number]: unknown } = {}
		for key, item in current do
			copied[key] = withCallbacks(item, row, owner)
		end
		return copied
	end
	local function tokenResolved(name: string): Resolved
		if resolveToken then
			return table.clone(resolveToken(name))
		end
		return { literal = assert(token, "This design reads theme tokens; supply a token resolver")(name) }
	end
	local function resolve(
		property: Types.Value,
		item: ReadOnlyValue<Row>?,
		owner: Types.Node,
		definition: Types.Field?
	): Resolved
		local current, input, field, output, name =
			property.literal, property.input, property.item, property.output, property.token
		local target = property.node
		if target ~= nil then
			return {
				node = Core.formula(function(use: Use): unknown
					local captured = use(references[target])
					assert(captured ~= nil, "Node reference is not captured")
					return captured
				end),
			}
		end
		local source = property.nodeFrom
		if source ~= nil then
			local byName: { [string]: Core.Value<unknown> } = {}
			for _, candidate in property.nodes or {} do
				byName[names[candidate]] = references[candidate]
			end
			local held = states[source]
			return {
				node = Core.formula(function(use: Use): unknown
					local chosen = if held ~= nil then use(held) else inputValue(scope, source, use)
					local cell = if type(chosen) == "string" then byName[chosen] else nil
					local captured = if cell then use(cell) else nil
					assert(captured ~= nil, "Node reference is not captured")
					return captured
				end),
			}
		end
		local stateId = property.state
		if stateId ~= nil then
			return { readable = states[stateId] }
		end
		local played = property.play
		if played ~= nil then
			return {
				callback = function()
					local player = players[played]
					if player then
						player.play()
					end
				end,
			}
		end
		if current ~= nil then
			local kind = if definition then definition.type else nil
			local template = if type(current) == "table" then current["$template"] else nil
			local direct = kind == "content" or (kind == "value" and definition and not definition.perRow)
			if direct and type(template) == "string" then
				local child = Document.find(owner, template)
				local function content(): unknown
					return build(assert(child), item)
				end
				return if kind == "content"
					then { value = content, slot = content, literal = current }
					else { value = content() }
			end
			if definition ~= nil and definition.type == "datatype" and type(current) == "table" then
				local components: { [number]: Resolved } = {}
				local reactive = false
				for index, component in current do
					local tokenName, inputName = Datatype.token(component), Datatype.input(component)
					if (tokenName ~= nil or inputName ~= nil) and type(index) == "number" then
						local resolved: Resolved = if inputName
							then bindings[inputName] or { literal = inputs[inputName] }
							else tokenResolved(assert(tokenName))
						components[index] = resolved
						reactive = reactive or resolved.readable ~= nil
					end
				end
				if next(components) ~= nil then
					local function numeric(use: Use?): Literal
						local result: { [string | number]: Literal } = table.clone(current)
						for index, resolved in components do
							local number = if resolved.readable
								then readCell(resolved.readable, use)
								elseif resolved.value ~= nil then resolved.value
								else resolved.literal
							assert(
								type(number) == "number",
								`Datatype component {index} needs a numeric token or input`
							)
							result[index] = number
						end
						return result
					end
					return if reactive
						then {
							readable = Core.formula(function(use: Use): Literal?
								return numeric(use)
							end),
						}
						else { literal = numeric(nil) }
				end
			end
			if definition ~= nil and definition.perRow then
				local literal = current
				return {
					literal = current,
					value = function(each: ReadOnlyValue<Row>): unknown
						return withCallbacks(literal, each, owner)
					end,
				}
			end
			if carriesOutput(current) then
				return { literal = current, value = withCallbacks(current, item, owner) }
			end
			return { literal = current }
		elseif input then
			local binding = bindings[input]
			local path = property.path
			if path ~= nil then
				if binding ~= nil and binding.value ~= nil then
					local selected = binding.value
					for _, segment in path do
						assert(type(selected) == "table", `Input {input} path crosses a non-record value`)
						local found: unknown = nil
						for key, value in selected do
							if key == segment then
								found = value
								break
							end
						end
						selected = found
					end
					return { value = selected }
				end
				assert(binding == nil or binding.readable == nil, `Input {input} path needs a value record binding`)
				local selected = if binding then binding.literal else inputs[input]
				for _, segment in path do
					assert(type(selected) == "table", `Input {input} path crosses a non-record literal`)
					selected = selected[segment]
				end
				return { literal = selected }
			end
			if binding ~= nil then
				return table.clone(binding)
			end
			local slot = slots[input]
			if slot then
				return { slot = slot }
			end
			return { literal = inputs[input] }
		elseif field then
			local row = assert(item, "Item bindings need a template")
			if definition ~= nil and definition.type == "string" then
				return {
					readable = Core.formula(function(use: Use): Literal?
						local current = use(row)[field]
						return if current == nil or type(current) == "string" then current else tostring(current)
					end),
				}
			end
			return { readable = itemField(row, field) }
		elseif output then
			local arguments = property.arguments
			if arguments then
				return {
					callback = function(...: Literal)
						local handler = outputs[output]
						if handler then
							local event = table.pack(...)
							local args: { Literal } = {}
							for index, argument in arguments do
								local current: Literal? = if argument.item
									then assert(item, "Item arguments need a template"):peek()[argument.item]
									else event[argument.event]
								assert(current ~= nil, `Missing action argument {index} for {output}`)
								args[index] = current
							end
							handler(args)
						end
					end,
				}
			end
			local passed, fixed = property.fields, property.args
			if passed then
				local row = assert(item, "Item fields need a template")
				return {
					callback = function()
						local handler = outputs[output]
						if handler then
							local args: { Literal } = if fixed then table.clone(fixed) else {}
							local current = row:peek()
							for _, name in passed do
								local fieldValue = current[name]
								if fieldValue ~= nil then
									table.insert(args, fieldValue)
								end
							end
							handler(args)
						end
					end,
				}
			end
			return {
				callback = function(...: Literal)
					call(scope, output, fixed or { ... })
				end,
			}
		elseif name then
			return tokenResolved(name)
		end
		return {}
	end
	return resolve
end

return { create = create, call = call, readCell = readCell, inputValue = inputValue }
