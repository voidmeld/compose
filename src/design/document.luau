--!strict

local Contract = require "./document-contract"
local Tree = require "./tree"
local Types = require "./types"
local validate = require "./document-validate"

type Document = Types.Document
type Node = Types.Node
type Library = Types.Library
type Value = Types.Value
type Literal = Types.Literal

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
	cellsOf = Tree.cellsOf,
	input = Contract.input,
	stateOf = Contract.state,
	validate = validate,
}

local function updateDoc(value: Document, library: Library, mutate: (Document) -> ()): Document
	local copy = copies().document(value)
	mutate(copy)
	return validate(copy, library)
end

local function updateNode(value: Document, library: Library, id: string, mutate: (Node) -> ()): Document
	return updateDoc(value, library, function(copy: Document)
		mutate(assert(document.find(copy.root, id), "Choose a node"))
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

local function blank(library: Library, kind: string, id: string): Node
	local definition = assert(library.kinds[kind], `Unknown {library.name} kind {kind}`)
	local props: { [string]: Value } = {}
	for key, item in definition.defaults or {} do
		props[key] = { literal = copies().literal(item) }
	end
	return { id = id, kind = kind, name = kind, props = props, children = {} }
end

function document.new(name: string, library: Library, rootKind: string): Document
	return {
		schema = "compose-design/1",
		name = name,
		library = library.name,
		nextId = 2,
		contract = { inputs = {}, outputs = {} },
		root = blank(library, rootKind, "n1"),
	}
end

function document.find(root: Node, id: string): (Node?, Node?, number?)
	if root.id == id then
		return root, nil, nil
	end
	local function search(parent: Node): (Node?, Node?, number?)
		for index, child in parent.children do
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
	local found, parent, at = search(root)
	for _, case in if found == nil and root.rowVariant then root.rowVariant.cases else {} do
		found, parent, at = search(Tree.caseNode(root, nil, root.props, case.children))
		if found then
			break
		end
	end
	return found, parent, at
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
	return validate(copies().document(copy), library)
end

function document.setRowVariant(value: Document, library: Library, id: string, variant: Types.RowVariant?): Document
	local copy = copies().document(value)
	local node = assert(document.find(copy.root, id), "Choose a row node")
	node.rowVariant = variant
	return validate(copies().document(copy), library)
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
		local created = blank(library, seed.kind, `n{nextValue.nextId}`)
		nextValue.nextId += 1
		for key, item in seed.props or {} do
			created.props[key] = { literal = copies().literal(item) }
		end
		for _, child in seed.children or library.kinds[seed.kind].seeds or {} do
			table.insert(created.children, create(child))
		end
		return created
	end
	local node = create { kind = kindName }
	if container.children == "slot" and container.slot then
		parent.props[container.slot] = nil
	end
	insertAt(parent.children, node, at)
	return validate(nextValue, library), node.id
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
	local before = if previous and previous.literal ~= nil then Tree.cellsOf(previous.literal, {}) else {}
	if property and kind and kind.children == "slot" and key == kind.slot then
		for _, child in node.children do
			before[child.id] = true
		end
	end
	node.props[key] = if property then copies().value(property) else nil
	if next(before) ~= nil then
		local kept = Tree.cellsIn(node.props)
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
	local child = blank(library, kindName, `n{nextValue.nextId}`)
	nextValue.nextId += 1
	table.insert(node.children, child)
	local marker: Types.Row = { ["$template"] = child.id }
	changeProperty(node, kind, key, { literal = marker })
	return validate(nextValue, library), child.id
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
	return validate(copy, library), id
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
	return validate(nextValue, library), twin.id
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
	return validate(nextValue, library), twin.id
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
