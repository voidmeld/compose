--!strict

local Types = require "./types"
local Datatype = require "./datatype"

type Document = Types.Document
type Node = Types.Node
type Library = Types.Library
type Value = Types.Value
type Literal = Types.Literal

local MAX_NODES = 500
local MAX_DEPTH = 32
local IDENTIFIER = "^%l[%w]*$"
local OUTPUT = "^on%u[%w]*$"
local TOKEN = "^%a[%w]*$"

type Copies = typeof(require "./document-copy")
local copiesModule: Copies? = nil
local function copies(): Copies
	local loaded = copiesModule or require "./document-copy"
	copiesModule = loaded
	return loaded
end

local document = {
	copy = function(value: Document): Document
		return copies().document(value)
	end,
	copyNode = function(node: Node): Node
		return copies().node(node)
	end,
}

local function findById<T>(items: { T }?, id: string, keyOf: (T) -> string): T?
	if items then
		for _, item in items do
			if keyOf(item) == id then
				return item
			end
		end
	end
	return nil
end

local function fieldById(fields: { Types.ItemField }?, id: string): Types.ItemField?
	return findById(fields, id, function(item: Types.ItemField): string
		return item.id
	end)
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
	return findById(value.contract.inputs, id, function(item: Types.Input): string
		return item.id
	end)
end
document.input = inputOf

local function outputOf(value: Document, id: string): Types.Output?
	return findById(value.contract.outputs, id, function(item: Types.Output): string
		return item.id
	end)
end

local function stateOf(value: Document, id: string): Types.State?
	return findById(value.state, id, function(item: Types.State): string
		return item.id
	end)
end
document.stateOf = stateOf

local function sequenceOf(value: Document, id: string): Types.Sequence?
	return findById(value.sequences, id, function(item: Types.Sequence): string
		return item.id
	end)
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
	local field = fieldById(fields, selected or from)
	if field ~= nil and field.type == "list" then
		return { id = field.id, kind = "readable", type = "list", fields = field.fields }
	end
	return nil
end

local function cellsOf(current: Literal, found: { [string]: true }): { [string]: true }
	if type(current) == "table" then
		local template = current["$template"]
		if type(template) == "string" then
			found[template] = true
		else
			for _, item in current do
				cellsOf(item, found)
			end
		end
	end
	return found
end
document.cellsOf = cellsOf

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

local function checkValue(value: Document, field: Types.Field, property: Value, collection: Types.Input?, key: string)
	assert(present(property) == 1, `{key} holds exactly one literal or binding`)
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
	if property.node ~= nil then
		assert(field.type == "node", `{key} cannot reference a node`)
		return
	end
	local source = property.nodeFrom
	if source ~= nil then
		assert(field.type == "node", `{key} cannot reference a node`)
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
		if field.type == "choice" then
			assert(
				type(current) == "string" and table.find(field.options or {}, current) ~= nil,
				`{key} must be one of its options`
			)
		elseif field.type == "number" then
			assert(type(current) == "number", `{key} must be a number`)
		elseif field.type == "boolean" then
			assert(type(current) == "boolean", `{key} must be true or false`)
		elseif field.type == "string" or field.type == "color" then
			assert(type(current) == "string", `{key} must be text`)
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
				local selected = fieldById(fields, segment)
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
			assert(fieldById(list.fields, item) ~= nil, `{key} reads unknown item field {item}`)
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
					local selected = fieldById(list.fields, argument.item)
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
					assert(fieldById(list.fields, name) ~= nil, `{key} passes unknown item field {name}`)
				end
			end
		end
	else
		assert(field.tokens == true, `{key} does not take theme tokens`)
	end
end

function document.validate(value: Document, library: Library): Document
	assert(value.schema == "compose-design/1", "Unsupported design format")
	assert(value.library == library.name, `This design uses the {value.library} library`)
	assert(#value.name > 0 and #value.name <= 120, "A design needs a name")
	assert(value.nextId % 1 == 0 and value.nextId >= 1, "Invalid next node id")
	checkContract(value.contract)
	for _, entry in value.state or {} do
		assert(string.match(entry.id, IDENTIFIER) ~= nil, "State ids are lower camel case")
		assert(inputOf(value, entry.id) == nil and outputOf(value, entry.id) == nil, `Duplicate id {entry.id}`)
		assert(stateOf(value, entry.id) == entry, `Duplicate state id {entry.id}`)
		assert(entry.type ~= "slot" and entry.type ~= "node", `State {entry.id} cannot be a slot or a node`)
		assert(plain(entry.initial, 0), `State {entry.id} starts with plain data`)
	end
	local sequences = value.sequences
	if sequences then
		assert(library.sequence ~= nil, `{library.name} cannot play sequences`)
		for _, sequence in sequences do
			local id = sequence.id
			assert(string.match(id, IDENTIFIER) ~= nil, "Sequence ids are lower camel case")
			assert(
				inputOf(value, id) == nil and outputOf(value, id) == nil and stateOf(value, id) == nil,
				`Duplicate id {id}`
			)
			assert(sequenceOf(value, id) == sequence, `Duplicate sequence id {id}`)
			assert(#sequence.steps > 0 and #sequence.steps <= 32, `Sequence {id} holds 1 to 32 steps`)
			for _, step in sequence.steps do
				for _, token in { step.delay, step.duration, step.easing } do
					assert(
						type(token) == "string" and string.match(token, TOKEN) ~= nil,
						`Sequence {id} times steps with token names`
					)
				end
				local target = step.state
				assert((target == nil) == (step.to == nil), `Sequence {id} moves a state to a value`)
				assert(target == nil or stateOf(value, target) ~= nil, `Sequence {id} moves unknown state {target}`)
				local to = step.to
				assert(to == nil or plain(to, 0), `Sequence {id} moves state to plain data`)
				local output = step.output
				assert(output == nil or outputOf(value, output) ~= nil, `Sequence {id} calls unknown output {output}`)
			end
		end
	end
	local seen: { [string]: true } = {}
	local count, highest = 0, 0
	local references: { [string]: string } = {}
	local liveCandidates: { string } = {}
	local nodeNames: { [string]: string } = {}
	local function visit(node: Node, depth: number, collection: Types.Input?, alternative: boolean?, rowRoot: boolean?)
		assert(depth <= MAX_DEPTH, "Designs nest at most 32 levels")
		count += 1
		assert(count <= MAX_NODES, "A design holds at most 500 nodes")
		local number = tonumber(string.match(node.id, "^n(%d+)$"))
		assert(number ~= nil and (alternative == true or not seen[node.id]), "Node ids must be unique")
		seen[node.id] = true
		nodeNames[node.id] = node.name
		highest = math.max(highest, number)
		if node.slot then
			local input = assert(inputOf(value, node.slot), "Slot children need an input")
			assert(input.type == "slot" and input.kind == "value", "Slot children need a slot input")
			assert(node.kind == "$slot" and node.name == node.slot, "Slot children keep their input name")
			assert(
				node ~= value.root and #node.children == 0 and next(node.props) == nil,
				"A slot is an ordinary child factory"
			)
			assert(
				node.bind == nil
					and node.when == nil
					and node.whenIs == nil
					and node.rowVariant == nil
					and node.tags == nil
					and node.tagBinding == nil
					and node.nameField == nil
					and node.nameInput == nil,
				"Slot children carry only their input"
			)
			return
		end
		local kind = assert(library.kinds[node.kind], `Unknown {library.name} kind {node.kind}`)
		if kind.design then
			for _, input in kind.design.contract.inputs do
				local property = node.props[input.id]
				if property and property.input and property.path == nil then
					local supplied = assert(inputOf(value, property.input), "Imported Design input is undeclared")
					assert(
						supplied.type == input.type and supplied.luauType == input.luauType,
						`Imported Design input {input.id} needs its declared type`
					)
					assert(
						supplied.kind == input.kind or (input.kind == "readable" and supplied.kind == "cell"),
						`Imported Design input {input.id} needs its declared input kind`
					)
				elseif property and input.kind ~= "value" then
					assert(
						property.input ~= nil or property.state ~= nil,
						`Imported Design input {input.id} needs a readable or cell input`
					)
				end
			end
		end
		assert(#node.name > 0 and #node.name <= 120, "A node needs a name")
		assert(node.hidden == nil or type(node.hidden) == "boolean", "Hidden is a boolean")
		assert(node.locked == nil or type(node.locked) == "boolean", "Locked is a boolean")
		if node.tagBinding then
			assert(library.tags ~= nil and node.tags == nil, "Bound tags need library tags and replace fixed tags")
			local binding = node.tagBinding
			assert(
				present(binding) == 1
					and (binding.input ~= nil or binding.item ~= nil)
					and binding.motion == nil
					and binding.path == nil,
				"Tags bind an input or item field"
			)
			checkValue(value, { type = "value" }, binding, collection, "tags")
			local typed: string? = nil
			local luauType: string? = nil
			if binding.input then
				local input = assert(inputOf(value, binding.input))
				typed, luauType = input.type, input.luauType
			elseif binding.item then
				local field = fieldById(assert(collection).fields, binding.item)
				if field then
					typed, luauType = field.type, field.luauType
				end
			end
			assert(
				typed == "string" or (typed == "list" and luauType ~= nil),
				"Tags need text or a list with a named string list type"
			)
		end
		local nameField = node.nameField
		if nameField ~= nil then
			local list = assert(collection, `{node.name} takes its name from an item outside a collection template`)
			if list.fields then
				assert(
					fieldById(list.fields, nameField) ~= nil,
					`{node.name} takes its name from unknown item field {nameField}`
				)
			end
		end
		local nameInput = node.nameInput
		if nameInput ~= nil then
			assert(nameField == nil, `{node.name} takes its name from one source`)
			local declared =
				assert(inputOf(value, nameInput), `{node.name} takes its name from unknown input {nameInput}`)
			assert(
				declared.type == "string" and declared.kind == "value",
				`{node.name} takes its name from {nameInput}, which is not a text value`
			)
		end
		local condition = node.when
		if condition ~= nil then
			assert(library.show ~= nil, `{library.name} cannot show nodes conditionally`)
			assert(node ~= value.root, "The root is always shown")
			local declared = inputOf(value, condition)
			local held = stateOf(value, condition)
			local typed = if declared then declared.type elseif held then held.type else nil
			local options = if declared then declared.options else nil
			if typed == nil and collection then
				local field = fieldById(collection.fields, condition)
				if field then
					typed, options = field.type, field.options
				end
			end
			local chosen = node.whenIs
			if chosen == nil then
				assert(typed == "boolean", `{node.name} is shown by {condition}, which is not a true or false input`)
			else
				local choices = assert(
					if typed == "string" and held == nil then options else nil,
					`{node.name} is shown by {condition}, which is not a text enum input or item field`
				)
				assert(
					#chosen > 0 and #chosen < #choices,
					`{node.name} is shown for some enum options, not all or none`
				)
				local selected: { [string]: true } = {}
				for _, option in chosen do
					assert(
						type(option) == "string" and table.find(choices, option) ~= nil and not selected[option],
						`{node.name} is shown for distinct options of {condition}`
					)
					selected[option] = true
				end
			end
		else
			assert(node.whenIs == nil, `{node.name} names enum options without a condition`)
		end
		local ownBind = node.bind
		local own = if ownBind then listOf(value, ownBind.from, collection) else nil
		local cells: { [string]: true } = {}
		for key, property in node.props do
			local field = assert(kind.fields[key], `{node.kind} has no property {key}`)
			local literal = property.literal
			assert(not field.perRow or own ~= nil, `{key} needs the node to repeat a list`)
			checkValue(value, field, property, if literal ~= nil and own ~= nil then own else collection, key)
			local role = property.motion
			if role ~= nil then
				local motion = assert(library.motion, `{library.name} has no motion roles`)
				assert(table.find(motion.roles, role) ~= nil, `{key} moves with unknown motion role {role}`)
				assert(
					property.input ~= nil or property.state ~= nil or property.item ~= nil,
					`{key} moves only when it follows an input, state or item`
				)
				assert(field.type ~= "event" and field.type ~= "content" and field.type ~= "node", `{key} cannot move`)
			end
			if literal ~= nil then
				cellsOf(literal, cells)
			end
			if property.node ~= nil then
				references[property.node] = key
			end
			for _, candidate in property.nodes or {} do
				references[candidate] = key
				table.insert(liveCandidates, candidate)
			end
		end
		local nested = collection
		local rowCollection: Types.Input? = nil
		local rowId: string? = nil
		local ordinary = 0
		local children: { [string]: true } = {}
		for _, child in node.children do
			children[child.id] = true
			if not cells[child.id] then
				ordinary += 1
			end
		end
		local function checkBindList(bind: Types.Bind): Types.Input
			local list = assert(listOf(value, bind.from, collection), `{node.kind} binds unknown input {bind.from}`)
			assert(list.type == "list", `{node.kind} binds {bind.from}, which is not a list`)
			assert(#bind.key > 0, `{node.kind} needs an item key`)
			return list
		end
		if kind.children == "none" then
			assert(ordinary == 0 and node.bind == nil, `{node.kind} holds no children`)
		elseif kind.children == "slot" then
			assert(ordinary <= 1 and node.bind == nil, `{node.kind} holds one content node`)
			assert(kind.slot ~= nil, `{node.kind} names no content property`)
			assert(ordinary == 0 or node.props[kind.slot] == nil, `{node.kind} already binds its content`)
		elseif kind.children == "template" then
			local bind = node.bind
			assert(
				ordinary <= 1 or kind.template == nil or (bind ~= nil and bind.row ~= nil),
				`{node.kind} holds one row template`
			)
			if bind then
				local list = checkBindList(bind)
				assert(
					not kind.staticRows
						or list.kind == "value"
						or (inputOf(value, bind.from) == nil and collection ~= nil and collection.kind == "value"),
					`{node.kind} repeats value lists`
				)
				if bind.row ~= nil then
					assert(children[bind.row], `{node.kind} repeats unknown row {bind.row}`)
					rowCollection, rowId = list, bind.row
				else
					nested = list
				end
			elseif kind.iteration then
				local generated: Types.Input =
					{ id = node.id, kind = "value", type = "list", fields = kind.iteration.fields }
				nested = generated
				for _, property in node.props do
					local input = if property.input then inputOf(value, property.input) else nil
					assert(input == nil or input.kind == "value", `{node.kind} geometry inputs are values`)
				end
			else
				assert(#node.children == 0, `{node.kind} needs a list input for its template`)
			end
		elseif node.bind then
			local bind = node.bind
			assert(library.keyed ~= nil, `{library.name} cannot repeat children`)
			local list = checkBindList(bind)
			if bind.row == nil then
				assert(ordinary == 1, `{node.kind} repeats exactly one row template`)
			else
				assert(children[bind.row], `{node.kind} repeats unknown row {bind.row}`)
			end
			rowCollection = list
			local first: string? = nil
			for _, child in node.children do
				if first == nil and not cells[child.id] then
					first = child.id
				end
			end
			rowId = bind.row or first
		end
		for id in cells do
			assert(children[id], `{node.name} renders unknown cell {id}`)
		end
		for _, child in node.children do
			if cells[child.id] then
				visit(child, depth + 1, own or collection, nil, own ~= nil)
				continue
			end
			local isRow = rowCollection ~= nil and child.id == rowId
			assert(
				child.slot == nil or (kind.children == "list" and not isRow and node.bind == nil),
				"Slot factories are ordinary layout children"
			)
			assert(
				child.when == nil or (kind.children == "list" and not isRow),
				`{child.name} is shown conditionally only inside a list container, outside its row`
			)
			visit(
				child,
				depth + 1,
				if isRow then rowCollection else nested,
				nil,
				isRow
					or (
						kind.children == "template"
						and ((node.bind ~= nil and node.bind.row == nil) or kind.iteration ~= nil)
					)
			)
		end
		local variant = node.rowVariant
		if variant then
			assert(rowRoot == true, "Row variants belong to the root of a row template")
			local list = assert(collection, "Row variants need a collection item")
			local field = fieldById(list.fields, variant.item)
			local choices = assert(
				if field and field.type == "string" then field.options else nil,
				"Row variants need a declared text enum field"
			)
			assert(#variant.cases > 0 and #variant.cases < #choices, "Row variants keep a default enum option")
			local selected: { [string]: true } = {}
			for _, case in variant.cases do
				assert(
					table.find(choices, case.value) ~= nil and not selected[case.value],
					"Row variants select distinct enum options"
				)
				selected[case.value] = true
				local wrapper = table.clone(node)
				wrapper.rowVariant = nil
				wrapper.kind, wrapper.props, wrapper.children = case.kind, case.props, case.children
				visit(wrapper, depth, collection, true)
			end
		end
	end
	visit(value.root, 0, nil)
	local variant = value.rootVariant
	if variant and variant.children then
		for _, child in variant.children do
			visit(child, 1, nil)
		end
	end
	assert(value.nextId > highest, "Next node id must exceed every node id")
	for target, key in references do
		assert(seen[target], `{key} references unknown node {target}`)
	end
	local names: { [string]: string } = {}
	for _, candidate in liveCandidates do
		local name = assert(nodeNames[candidate])
		assert(string.match(name, "^[%a_][%w_]*$") ~= nil, `{name} must be a Luau name to be chosen by a reference`)
		assert(names[name] == nil or names[name] == candidate, `Two chosen nodes share the name {name}`)
		names[name] = candidate
	end
	if variant then
		local input = assert(inputOf(value, variant.input), "A root variant needs an enum input")
		assert(
			input.kind == "value" and input.type == "string" and input.required == true and input.options ~= nil,
			"A root variant needs a required static text enum"
		)
		assert(table.find(assert(input.options), variant.value) ~= nil, "A root variant value must be an enum option")
		local root = value.root
		local base = assert(library.kinds[root.kind])
		local alternative = assert(library.kinds[variant.kind], `Unknown {library.name} kind {variant.kind}`)
		assert(
			(base.children == "list" or base.children == "slot")
				and (alternative.children == "list" or alternative.children == "slot"),
			"Root variants need list or slot kinds"
		)
		assert(root.bind == nil, "Root variants cannot repeat the root")
		if variant.children == nil then
			local cells: { [string]: true } = {}
			for _, props in { root.props, variant.props } do
				for _, property in props do
					if property.literal ~= nil then
						cellsOf(property.literal, cells)
					end
				end
			end
			local shared = 0
			for _, child in root.children do
				if not cells[child.id] then
					shared += if child.when == nil then 1 else 2
				end
			end
			assert(shared == 1, "Root variants without children share one unconditional content node")
		end
		local copy = copies().document(value)
		local copied = assert(copy.rootVariant)
		copy.rootVariant = nil
		copy.root.kind, copy.root.props, copy.root.children =
			variant.kind, copied.props, copied.children or copy.root.children
		document.validate(copy, library)
	end
	return value
end

local function updateDoc(value: Document, library: Library, mutate: (Document) -> ()): Document
	local copy = copies().document(value)
	mutate(copy)
	return document.validate(copy, library)
end

local function updateNode(
	value: Document,
	library: Library,
	id: string,
	mutate: (Node, Document) -> (),
	missing: string?
): Document
	return updateDoc(value, library, function(copy: Document)
		mutate(assert(document.find(copy.root, id), missing or "Choose a node"), copy)
	end)
end

local function insertAt(list: { Node }, node: Node, at: number?)
	table.insert(list, math.clamp(at or #list + 1, 1, #list + 1), node)
end

local function renumberClone(nextValue: Document, source: Node): Node
	local twin = copies().node(source)
	for _, row in document.nodes(twin) do
		row.node.id = `n{nextValue.nextId}`
		nextValue.nextId += 1
	end
	return twin
end

local function defaults(kind: Types.Kind): { [string]: Value }
	local props: { [string]: Value } = {}
	for key, item in kind.defaults or {} do
		props[key] = { literal = copies().literal(item) }
	end
	return props
end

function document.new(name: string, library: Library, rootKind: string): Document
	local kind = assert(library.kinds[rootKind], `Unknown {library.name} kind {rootKind}`)
	return {
		schema = "compose-design/1",
		name = name,
		library = library.name,
		nextId = 2,
		contract = { inputs = {}, outputs = {} },
		root = { id = "n1", kind = rootKind, name = rootKind, props = defaults(kind), children = {} },
	}
end

function document.find(root: Node, id: string): (Node?, Node?, number?)
	if root.id == id then
		return root, nil, nil
	end
	local function search(parent: Node, children: { Node }): (Node?, Node?, number?)
		for index, child in children do
			if child.id == id then
				return child, parent, index
			end
			local found, holder, at = document.find(child, id)
			if found then
				return found, holder, at
			end
		end
		return nil, nil, nil
	end
	local found, parent, at = search(root, root.children)
	if found then
		return found, parent, at
	end
	if root.rowVariant then
		for _, case in root.rowVariant.cases do
			local wrapper = table.clone(root)
			wrapper.rowVariant = nil
			wrapper.children = case.children
			found, parent, at = search(wrapper, case.children)
			if found then
				return found, parent, at
			end
		end
	end
	return nil, nil, nil
end

export type Row = { node: Node, depth: number }

function document.nodes(root: Node): { Row }
	local rows: { Row } = {}
	local function visit(node: Node, depth: number)
		table.insert(rows, { node = node, depth = depth })
		for _, child in node.children do
			visit(child, depth + 1)
		end
		if node.rowVariant then
			for _, case in node.rowVariant.cases do
				for _, child in case.children do
					visit(child, depth + 1)
				end
			end
		end
	end
	visit(root, 0)
	return rows
end

function document.setRootVariant(value: Document, library: Library, variant: Types.RootVariant?): Document
	local copy = copies().document(value)
	copy.rootVariant = variant
	return document.validate(copies().document(copy), library)
end

function document.setRowVariant(value: Document, library: Library, id: string, variant: Types.RowVariant?): Document
	local copy = copies().document(value)
	local node = assert(document.find(copy.root, id), "Choose a row node")
	node.rowVariant = variant
	return document.validate(copies().document(copy), library)
end

function document.nameFrom(value: Document, library: Library, id: string, field: string?): Document
	return updateNode(value, library, id, function(node: Node)
		node.nameField = field
	end)
end

function document.insert(
	value: Document,
	library: Library,
	parentId: string,
	kindName: string,
	at: number?
): (Document, string)
	local nextValue = copies().document(value)
	local parent = assert(document.find(nextValue.root, parentId), "Choose a container")
	local container = assert(library.kinds[parent.kind])
	assert(
		container.children == "list"
			or ((container.children == "template" or container.children == "slot") and #parent.children == 0)
			or (container.children == "template" and container.template == nil)
			or (container.children == "template" and parent.bind ~= nil and parent.bind.row ~= nil),
		`{parent.kind} cannot take this node`
	)
	local function create(seed: Types.Seed): Node
		local kind = assert(library.kinds[seed.kind], `Unknown {library.name} kind {seed.kind}`)
		local created: Node = {
			id = `n{nextValue.nextId}`,
			kind = seed.kind,
			name = seed.kind,
			props = defaults(kind),
			children = {},
		}
		nextValue.nextId += 1
		for key, item in seed.props or {} do
			created.props[key] = { literal = copies().literal(item) }
		end
		for _, child in seed.children or kind.seeds or {} do
			table.insert(created.children, create(child))
		end
		return created
	end
	local node = create { kind = kindName }
	if container.children == "slot" and container.slot then
		parent.props[container.slot] = nil
	end
	insertAt(parent.children, node, at)
	return document.validate(nextValue, library), node.id
end

function document.applies(node: Node, kind: Types.Kind, key: string): boolean
	local field = kind.fields[key]
	local requires = if field then field.requires else nil
	if requires == nil then
		return true
	end
	for other, allowed in requires do
		local property = node.props[other]
		local sibling = kind.fields[other]
		local current: Literal? = if property
			then property.literal
			elseif kind.defaults and kind.defaults[other] ~= nil then kind.defaults[other]
			elseif sibling then sibling.default
			else nil
		if property ~= nil and current == nil then
			continue
		end
		if current == nil or (#allowed > 0 and table.find(allowed, current) == nil) then
			return false
		end
	end
	return true
end

local function changeProperty(node: Node, kind: Types.Kind?, key: string, property: Value?)
	local previous = node.props[key]
	local before = if previous and previous.literal ~= nil then cellsOf(previous.literal, {}) else {}
	if property and kind and kind.children == "slot" and key == kind.slot then
		for _, child in node.children do
			before[child.id] = true
		end
	end
	node.props[key] = if property then copies().value(property) else nil
	if next(before) ~= nil then
		local kept: { [string]: true } = {}
		for _, other in node.props do
			if other.literal ~= nil then
				cellsOf(other.literal, kept)
			end
		end
		for index = #node.children, 1, -1 do
			local childId = node.children[index].id
			if before[childId] and not kept[childId] then
				table.remove(node.children, index)
			end
		end
	end
end

function document.content(
	value: Document,
	library: Library,
	id: string,
	key: string,
	kindName: string
): (Document, string)
	local nextValue = copies().document(value)
	local node = assert(document.find(nextValue.root, id), "Choose a node")
	local kind = assert(library.kinds[node.kind])
	local field = assert(kind.fields[key], `{node.kind} has no property {key}`)
	assert(field.type == "content" or (field.type == "value" and not field.perRow), `{key} does not hold content`)
	local child = assert(library.kinds[kindName], `Unknown {library.name} kind {kindName}`)
	local childId = `n{nextValue.nextId}`
	nextValue.nextId += 1
	table.insert(
		node.children,
		{ id = childId, kind = kindName, name = kindName, props = defaults(child), children = {} }
	)
	local marker: Types.Row = { ["$template"] = childId }
	changeProperty(node, kind, key, { literal = marker })
	return document.validate(nextValue, library), childId
end

function document.change(value: Document, library: Library, id: string, key: string, property: Value?): Document
	return updateNode(value, library, id, function(node: Node)
		local kind = library.kinds[node.kind]
		changeProperty(node, kind, key, property)
		if kind then
			local requires = if kind.fields[key] then kind.fields[key].requires else nil
			if property and requires and not document.applies(node, kind, key) then
				local needs: { string } = {}
				for other, allowed in requires do
					local listed: { string } = {}
					for _, item in allowed do
						table.insert(listed, tostring(item))
					end
					table.insert(
						needs,
						if #listed > 0 then `{other} is {table.concat(listed, " or ")}` else `{other} is set`
					)
				end
				table.sort(needs)
				error(`{key} applies only when {table.concat(needs, " and ")}`, 0)
			end
			local pruned = true
			while pruned do
				pruned = false
				for other in node.props do
					if not document.applies(node, kind, other) then
						node.props[other] = nil
						pruned = true
					end
				end
			end
		end
	end)
end

function document.tag(value: Document, library: Library, id: string, tags: { string }?): Document
	assert(tags == nil or library.tags ~= nil, `{library.name} has no tags`)
	return updateNode(value, library, id, function(node: Node)
		for _, tag in tags or {} do
			assert(type(tag) == "string" and string.match(tag, "^[%w_%-]+$"), "A tag is letters, digits, - and _")
		end
		node.tags = if tags ~= nil and #tags > 0 then table.clone(tags) else nil
		node.tagBinding = nil
	end)
end

function document.bindTags(value: Document, library: Library, id: string, binding: Value?): Document
	return updateNode(value, library, id, function(node: Node)
		node.tags = nil
		node.tagBinding = if binding then copies().value(binding) else nil
	end)
end

function document.insertSlot(
	value: Document,
	library: Library,
	parentId: string,
	input: string,
	at: number?
): (Document, string)
	local copy = copies().document(value)
	local parent = assert(document.find(copy.root, parentId), "Choose a container")
	assert(assert(library.kinds[parent.kind]).children == "list", "Slot children need a list container")
	local id = `n{copy.nextId}`
	copy.nextId += 1
	insertAt(parent.children, { id = id, kind = "$slot", name = input, slot = input, props = {}, children = {} }, at)
	return document.validate(copy, library), id
end

function document.rename(value: Document, library: Library, id: string, name: string): Document
	return updateNode(value, library, id, function(node: Node)
		node.name = name
	end)
end

function document.bind(value: Document, library: Library, id: string, bind: Types.Bind?): Document
	return updateNode(value, library, id, function(node: Node)
		node.bind = if bind then { from = bind.from, key = bind.key, row = bind.row } else nil
	end)
end

function document.remove(value: Document, library: Library, id: string): Document
	return updateDoc(value, library, function(copy: Document)
		local _, parent, index = document.find(copy.root, id)
		assert(parent and index, "The root cannot be removed")
		table.remove(parent.children, index)
	end)
end

function document.move(value: Document, library: Library, id: string, destination: string, before: number?): Document
	return updateDoc(value, library, function(copy: Document)
		local node, parent, index = document.find(copy.root, id)
		assert(node and parent and index, "The root cannot move")
		assert(document.find(node, destination) == nil, "A node cannot move into itself")
		local target = assert(document.find(copy.root, destination), "Choose a container")
		table.remove(parent.children, index)
		insertAt(target.children, node, before)
	end)
end

function document.duplicate(value: Document, library: Library, id: string): (Document, string)
	local nextValue = copies().document(value)
	local node, parent, index = document.find(nextValue.root, id)
	assert(node and parent and index, "The root cannot be duplicated")
	local twin = renumberClone(nextValue, node)
	table.insert(parent.children, index + 1, twin)
	return document.validate(nextValue, library), twin.id
end

function document.paste(
	value: Document,
	library: Library,
	copied: Node,
	destination: string,
	at: number?
): (Document, string)
	local nextValue = copies().document(value)
	local target = assert(document.find(nextValue.root, destination), "Choose a container")
	local twin = renumberClone(nextValue, copied)
	insertAt(target.children, twin, at)
	return document.validate(nextValue, library), twin.id
end

function document.setContract(value: Document, library: Library, contract: Types.Contract): Document
	return updateDoc(value, library, function(copy: Document)
		copy.contract = copies().contract(contract)
	end)
end

function document.nameFromInput(value: Document, library: Library, id: string, input: string?): Document
	return updateNode(value, library, id, function(node: Node)
		node.nameInput = input
	end)
end

function document.showWhen(
	value: Document,
	library: Library,
	id: string,
	condition: string?,
	options: { string }?
): Document
	return updateNode(value, library, id, function(node: Node)
		node.when = condition
		node.whenIs = if condition ~= nil and options ~= nil then table.clone(options) else nil
	end)
end

function document.setSequences(value: Document, library: Library, sequences: { Types.Sequence }?): Document
	return updateDoc(value, library, function(copy: Document)
		copy.sequences = if sequences ~= nil and #sequences > 0 then copies().sequences(sequences) else nil
	end)
end

function document.setState(value: Document, library: Library, state: { Types.State }?): Document
	return updateDoc(value, library, function(copy: Document)
		copy.state = copies().state(state)
	end)
end

return document
