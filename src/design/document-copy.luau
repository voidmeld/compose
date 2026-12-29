--!strict

local Types = require "./types"
type Document = Types.Document
type Node = Types.Node
type Value = Types.Value
type Literal = Types.Literal

local function copyLiteral(value: Literal): Literal
	if type(value) ~= "table" then
		return value
	end
	local copied: { [string | number]: Literal } = {}
	for key, item in value do
		copied[key] = copyLiteral(item)
	end
	return copied
end

local function copyOptional(value: Literal?): Literal?
	return if value == nil then nil else copyLiteral(value)
end

local function flat<T>(source: T?): T?
	return if source == nil then nil else table.clone(source)
end

local function copyList<T>(source: { T }, copy: (T) -> T): { T }
	local copied: { T } = {}
	for index, item in source do
		copied[index] = copy(item)
	end
	return copied
end

local function copyValue(value: Value): Value
	local copied = table.clone(value)
	copied.literal = copyOptional(value.literal)
	copied.args = if value.args then copyList(value.args, copyLiteral) else nil
	copied.path = flat(value.path)
	copied.fields = flat(value.fields)
	copied.nodes = flat(value.nodes)
	return copied
end

local function copyProps(props: { [string]: Value }): { [string]: Value }
	local copied: { [string]: Value } = {}
	for key, value in props do
		copied[key] = copyValue(value)
	end
	return copied
end

local copyNode: (node: Node) -> Node

local function copyCase(case: Types.VariantCase): Types.VariantCase
	return {
		value = case.value,
		kind = case.kind,
		props = copyProps(case.props),
		children = copyList(case.children, copyNode),
	}
end

local function copyRowVariant(variant: Types.RowVariant): Types.RowVariant
	return { item = variant.item, cases = copyList(variant.cases, copyCase) }
end

function copyNode(node: Node): Node
	local bind = node.bind
	return {
		id = node.id,
		kind = node.kind,
		name = node.name,
		props = copyProps(node.props),
		children = copyList(node.children, copyNode),
		bind = if bind then { from = bind.from, key = bind.key, row = bind.row } else nil,
		nameField = node.nameField,
		nameInput = node.nameInput,
		when = node.when,
		whenIs = flat(node.whenIs),
		tags = flat(node.tags),
		hidden = node.hidden,
		locked = node.locked,
		rowVariant = if node.rowVariant then copyRowVariant(node.rowVariant) else nil,
		tagBinding = if node.tagBinding then copyValue(node.tagBinding) else nil,
		slot = node.slot,
	}
end

local function copyRootVariant(variant: Types.RootVariant): Types.RootVariant
	return {
		input = variant.input,
		value = variant.value,
		kind = variant.kind,
		props = copyProps(variant.props),
		children = if variant.children then copyList(variant.children, copyNode) else nil,
	}
end

local function copyField(field: Types.ItemField): Types.ItemField
	return {
		id = field.id,
		type = field.type,
		fields = if field.fields then copyList(field.fields, copyField) else nil,
		luauType = field.luauType,
		options = flat(field.options),
	}
end

local function copyInput(input: Types.Input): Types.Input
	return {
		id = input.id,
		kind = input.kind,
		type = input.type,
		preview = copyOptional(input.preview),
		fields = if input.fields then copyList(input.fields, copyField) else nil,
		required = input.required,
		luauType = input.luauType,
		options = flat(input.options),
	}
end

local function copyOutput(output: Types.Output): Types.Output
	return { id = output.id, args = flat(output.args), row = output.row }
end

local function copyContract(contract: Types.Contract): Types.Contract
	return { inputs = copyList(contract.inputs, copyInput), outputs = copyList(contract.outputs, copyOutput) }
end

local function copyState(state: { Types.State }?): { Types.State }?
	return if state == nil
		then nil
		else copyList(state, function(entry: Types.State): Types.State
			return { id = entry.id, type = entry.type, initial = copyLiteral(entry.initial) }
		end)
end

local function copyTargets(targets: { Types.Target }?): { Types.Target }?
	return if targets == nil then nil else copyList(targets, table.clone)
end

local function copyStep(step: Types.SequenceStep): Types.SequenceStep
	return {
		delay = step.delay,
		duration = step.duration,
		easing = step.easing,
		state = step.state,
		to = copyOptional(step.to),
		output = step.output,
	}
end

local function copySequences(sequences: { Types.Sequence }?): { Types.Sequence }?
	return if sequences == nil
		then nil
		else copyList(sequences, function(sequence: Types.Sequence): Types.Sequence
			return { id = sequence.id, autoplay = sequence.autoplay, steps = copyList(sequence.steps, copyStep) }
		end)
end

local function copyDocument(value: Document): Document
	return {
		schema = "compose-design/1",
		name = value.name,
		library = value.library,
		nextId = value.nextId,
		contract = copyContract(value.contract),
		typeImports = flat(value.typeImports),
		state = copyState(value.state),
		sequences = copySequences(value.sequences),
		targets = copyTargets(value.targets),
		root = copyNode(value.root),
		rootVariant = if value.rootVariant then copyRootVariant(value.rootVariant) else nil,
	}
end

return {
	literal = copyLiteral,
	value = copyValue,
	node = copyNode,
	rowVariant = copyRowVariant,
	rootVariant = copyRootVariant,
	contract = copyContract,
	state = copyState,
	sequences = copySequences,
	targets = copyTargets,
	document = copyDocument,
}
