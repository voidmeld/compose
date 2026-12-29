--!strict

local Capture = require "./capture"
local Contract = require "./document-contract"
local Tree = require "./tree"
local Types = require "./types"
local checkValue = require "./document-value"

type Document = Types.Document
type Node = Types.Node
type Library = Types.Library

local MAX_NODES = 500
local MAX_DEPTH = 32
local TOKEN = "^%a[%w]*$"
local findById, plain, inputOf = Contract.findById, Contract.plain, Contract.input
local outputOf, stateOf, sequenceOf = Contract.output, Contract.state, Contract.sequence

local function validate(value: Document, library: Library): Document
	assert(value.schema == "compose-design/1", "Unsupported design format")
	assert(value.library == library.name, `This design uses the {value.library} library`)
	assert(#value.name > 0 and #value.name <= 120, "A design needs a name")
	assert(value.nextId % 1 == 0 and value.nextId >= 1, "Invalid next node id")
	Contract.check(value.contract)
	Capture.validate(value, Contract.IDENTIFIER, sequenceOf)
	for _, entry in value.state or {} do
		assert(string.match(entry.id, Contract.IDENTIFIER) ~= nil, "State ids are lower camel case")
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
			assert(string.match(id, Contract.IDENTIFIER) ~= nil, "Sequence ids are lower camel case")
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
				Contract.present(binding) == 1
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
				local field = findById(assert(collection).fields, binding.item)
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
					findById(list.fields, nameField) ~= nil,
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
				local field = findById(collection.fields, condition)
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
		local own = if ownBind then Contract.listOf(value, ownBind.from, collection) else nil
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
				Tree.cellsOf(literal, cells)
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
		local first: string? = nil
		local children: { [string]: true } = {}
		for _, child in node.children do
			children[child.id] = true
			if not cells[child.id] then
				ordinary += 1
				first = first or child.id
			end
		end
		local function checkBindList(bind: Types.Bind): Types.Input
			local list =
				assert(Contract.listOf(value, bind.from, collection), `{node.kind} binds unknown input {bind.from}`)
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
			local field = findById(list.fields, variant.item)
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
				visit(Tree.caseNode(node, case.kind, case.props, case.children), depth, collection, true)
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
			local primary, alternate = Tree.cellsIn(root.props), Tree.cellsIn(variant.props)
			local shared = 0
			for _, child in root.children do
				if not primary[child.id] and not alternate[child.id] then
					shared += if child.when == nil then 1 else 2
				end
			end
			assert(shared == 1, "Root variants without children share one unconditional content node")
		end
		local copy = require("./document-copy").document(value)
		local copied = assert(copy.rootVariant)
		copy.rootVariant = nil
		copy.root.kind, copy.root.props, copy.root.children =
			variant.kind, copied.props, copied.children or copy.root.children
		validate(copy, library)
	end
	return value
end

return validate
