--!strict

local Contract = require "./document-contract"
local Datatype = require "./datatype"
local Types = require "./types"

type Document = Types.Document
type Value = Types.Value
type Literal = Types.Literal

local findById, plain, inputOf = Contract.findById, Contract.plain, Contract.input
local outputOf, stateOf, sequenceOf = Contract.output, Contract.state, Contract.sequence
local SCALARS: { [string]: { type: string, label: string } } = {
	number = { type = "number", label = "a number" },
	boolean = { type = "boolean", label = "true or false" },
	string = { type = "string", label = "text" },
	color = { type = "string", label = "text" },
}

local function checkOutputs(value: Document, current: Literal, key: string, collection: Types.Input?)
	if type(current) ~= "table" then
		return
	end
	local output = current["$output"]
	if output ~= nil then
		assert(
			type(output) == "string" and outputOf(value, output) ~= nil,
			`{key} calls unknown output {tostring(output)}`
		)
		assert(current["$row"] == nil or collection ~= nil, `{key} passes a row outside a collection`)
		return
	end
	if current["$template"] ~= nil then
		return
	end
	local input = current["$input"]
	if input ~= nil then
		assert(
			type(input) == "string" and inputOf(value, input) ~= nil,
			`{key} reads unknown record input {tostring(input)}`
		)
		assert(next(current) == "$input" and next(current, "$input") == nil, "A record input marker holds only $input")
		return
	end
	for _, item in current do
		checkOutputs(value, item, key, collection)
	end
end

return function(value: Document, field: Types.Field, property: Value, collection: Types.Input?, key: string)
	assert(Contract.present(property) == 1, `{key} holds exactly one literal or binding`)
	assert(property.path == nil or property.input ~= nil, `{key} paths belong to input bindings`)
	assert(property.arguments == nil or property.output ~= nil, `{key} action arguments belong to output bindings`)
	local played = property.play
	if played ~= nil then
		assert(sequenceOf(value, played) ~= nil, `{key} plays unknown sequence {played}`)
		assert(field.type == "event", `{key} cannot play a sequence`)
		return
	end
	local stateId = property.state
	if stateId ~= nil then
		assert(stateOf(value, stateId) ~= nil, `{key} reads unknown state {stateId}`)
		assert(field.type ~= "event" and field.type ~= "content" and field.type ~= "node", `{key} cannot hold state`)
		return
	end
	local current = property.literal
	local input, item, output = property.input, property.item, property.output
	local source = property.nodeFrom
	assert((property.node == nil and source == nil) or field.type == "node", `{key} cannot reference a node`)
	if property.node ~= nil then
		return
	end
	if source ~= nil then
		assert(field.reference ~= "native", `{key} needs a direct node reference for native emission`)
		local declared = inputOf(value, source)
		local held = stateOf(value, source)
		local typed = if declared then declared.type elseif held then held.type else nil
		assert(typed == "string", `{key} follows {source}, which is not a text input or state`)
		local candidates = property.nodes
		assert(candidates ~= nil and #candidates > 0, `{key} names no candidate nodes`)
		return
	end
	if field.type == "node" then
		local declared = if input ~= nil then inputOf(value, input) else nil
		assert(declared ~= nil and declared.type == "node", `{key} references another node`)
		assert(property.path == nil, `{key} reads a whole node input`)
		assert(
			field.reference ~= "native" or declared.kind == "value",
			`{key} needs a value node input for native emission`
		)
		return
	end
	if
		current ~= nil
		and type(current) == "table"
		and type(current["$template"]) == "string"
		and field.type == "value"
		and not field.perRow
	then
		assert(
			next(current) == "$template" and next(current, "$template") == nil,
			"An authored value node marker holds only $template"
		)
		return
	end
	if current ~= nil and field.type == "content" then
		assert(
			type(current) == "table" and type(current["$template"]) == "string",
			`{key} holds a slot input or a content node`
		)
		return
	end
	if current ~= nil then
		assert(plain(current, 0), `{key} must be plain data`)
		checkOutputs(value, current, key, collection)
		local also = field.also
		if also ~= nil and table.find(also, type(current)) ~= nil then
			return
		end
		local scalar = SCALARS[field.type]
		if field.type == "choice" then
			assert(
				type(current) == "string" and table.find(field.options or {}, current) ~= nil,
				`{key} must be one of its options`
			)
		elseif scalar then
			assert(type(current) == scalar.type, `{key} must be {scalar.label}`)
		elseif field.type == "vector3" then
			assert(
				type(current) == "table"
					and #current == 3
					and type(current[1]) == "number"
					and type(current[2]) == "number"
					and type(current[3]) == "number",
				`{key} must be three numbers`
			)
		elseif field.type == "datatype" then
			local datatype = assert(field.datatype, `{key} names no datatype`)
			if string.sub(datatype, 1, 5) == "Enum." then
				assert(type(current) == "string", `{key} must name an item of {datatype}`)
			else
				local arity = Datatype.arity[datatype]
				local valid = type(current) == "table" and (arity == nil or #current == arity)
				if valid and type(current) == "table" then
					for index, component in current do
						local componentInput = Datatype.input(component)
						if componentInput then
							local declared = assert(
								inputOf(value, componentInput),
								`{key} component reads unknown input {componentInput}`
							)
							assert(
								declared.type == "number"
									and declared.required == true
									and (declared.luauType == nil or declared.luauType == "number"),
								`{key} component needs a required numeric input`
							)
						end
						valid = valid
							and type(index) == "number"
							and index % 1 == 0
							and index >= 1
							and index <= #current
							and (
								type(component) == "number"
								or (field.tokens == true and Datatype.token(component) ~= nil)
								or componentInput ~= nil
							)
					end
				end
				assert(valid, `{key} must be {arity or "some"} numeric, token or input components for {datatype}`)
			end
		else
			assert(field.type == "value", `{key} must be bound`)
		end
	elseif input then
		local declared = assert(inputOf(value, input), `{key} reads unknown input {input}`)
		assert((field.type == "content") == (declared.type == "slot"), `{key} and input {input} do not match`)
		assert(declared.type ~= "node", `{key} and input {input} do not match`)
		assert(field.type ~= "event" or declared.kind == "cell", `{key} needs an output or a cell input`)
		local path = property.path
		if path ~= nil then
			assert(
				#path > 0 and declared.kind == "value" and declared.type == "record",
				`{key} needs a value record for its input path`
			)
			local fields = declared.fields
			for index, segment in path do
				assert(string.match(segment, "^[%a_][%w_]*$") ~= nil, `{key} input path needs field identifiers`)
				local selected = findById(fields, segment)
				if fields ~= nil then
					assert(selected ~= nil, `{key} reads unknown record field {segment}`)
				end
				if index < #path and selected ~= nil then
					assert(selected.type == "record", `{key} crosses a non-record field {segment}`)
				end
				fields = if selected then selected.fields else nil
			end
		end
	elseif item then
		local list = assert(collection, `{key} reads an item outside a collection template`)
		if list.fields then
			assert(findById(list.fields, item) ~= nil, `{key} reads unknown item field {item}`)
		end
	elseif output then
		assert(field.type == "event", `{key} cannot call an output`)
		local declared = assert(outputOf(value, output), `{key} calls unknown output {output}`)
		local arguments = property.arguments
		if arguments then
			assert(
				property.args == nil and property.fields == nil,
				`{key} cannot mix action arguments with args or fields`
			)
			local signature = assert(declared.args, `{key} action arguments need typed output args`)
			assert(
				declared.row == nil and #signature == #arguments,
				`{key} action arguments must match the output arity`
			)
			local events: { [number]: Types.InputType } = {}
			local count = 0
			for index, argument in arguments do
				local expected = signature[index]
				if argument.item then
					local list = assert(collection, `{key} passes item fields outside a collection template`)
					local selected = findById(list.fields, argument.item)
					assert(
						selected and selected.type == expected,
						`{key} item argument {argument.item} must match output type {expected}`
					)
				else
					local event = argument.event
					assert(
						event >= 1 and event % 1 == 0 and event <= #arguments,
						`{key} event arguments need positive contiguous positions`
					)
					assert(
						events[event] == nil or events[event] == expected,
						`{key} event argument {event} has conflicting types`
					)
					events[event] = expected
					count = math.max(count, event)
				end
			end
			for index = 1, count do
				assert(events[index] ~= nil, `{key} event arguments need positive contiguous positions`)
			end
		end
		for _, argument in property.args or {} do
			assert(plain(argument, 0), `{key} output arguments must be plain data`)
		end
		local passed = property.fields
		if passed then
			local list = assert(collection, `{key} passes item fields outside a collection template`)
			if list.fields then
				for _, name in passed do
					assert(findById(list.fields, name) ~= nil, `{key} passes unknown item field {name}`)
				end
			end
		end
	else
		assert(field.tokens == true, `{key} does not take theme tokens`)
	end
end
