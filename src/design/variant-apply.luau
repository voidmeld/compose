--!strict

local Copies = require "./document-copy"
local Document = require "./document"
local Matrix = require "./matrix"
local Paths = require "./variant-paths"
local Tree = require "./tree"
local Types = require "./types"

type Node = Types.Node
type Library = Types.Library
type Variant = Types.Variant
type VariantFields = Types.VariantFields
type Rewrite = Paths.Rewrite

local open, plain, sortedKeys = Paths.open, Paths.plain, Matrix.sortedKeys
local DOCUMENT_FIELDS = { "state", "sequences", "targets", "typeImports", "rootVariant" }

local function setFields(node: Node, fields: VariantFields, rewrite: Rewrite, identify: Rewrite?)
	local target, source = open(node), open(fields)
	for _, field in Paths.NODE_KEYS do
		if source[field] ~= nil then
			target[field] = source[field]
		end
	end
	local bind = fields.bind
	node.whenIs = if fields.whenIs then table.clone(fields.whenIs) else node.whenIs
	node.tags = if fields.tags then table.clone(fields.tags) else node.tags
	if bind ~= nil then
		node.bind = { from = bind.from, key = bind.key, row = if bind.row then rewrite(bind.row) else nil }
	end
	if fields.tagBinding ~= nil then
		node.tagBinding = Paths.rewriteValue(fields.tagBinding, rewrite)
	end
	if fields.rowVariant ~= nil then
		node.rowVariant = Paths.rewriteRowVariant(fields.rowVariant, rewrite, identify)
	end
end

local function isPath(reference: string): boolean
	local lead = string.sub(reference, 1, 1)
	return lead == "/" or lead == "?"
end

local function anchored(parent: Node, anchor: string): number?
	local occurrences: { [string]: number } = {}
	for at, child in parent.children do
		if string.sub(Paths.below("/", child, occurrences), 2) == anchor then
			return at
		end
	end
	return nil
end

return function(base: Types.Document, variant: Variant, library: Library): Types.Document
	assert(variant.schema == Paths.SCHEMA, "Unsupported design variant format")
	local result = Copies.document(base)
	local targets = Paths.index(result.root, result.rootVariant)
	local expected = variant.expect or {}
	for _, path in sortedKeys(expected) do
		local node = assert(targets.every[path], `A variant expects a node at {path}, which the base no longer has`)
		local found = Paths.signature(node, targets.siblings[path])
		assert(
			found == expected[path],
			`A variant expects {expected[path]} at {path}, but the base has {found}; record the variant from the current base`
		)
	end
	local nextId = result.nextId
	local function fresh(_id: string): string
		local id = `n{nextId}`
		nextId += 1
		return id
	end
	local function keep(id: string): string
		return id
	end
	local function target(path: string, action: string): Node
		return assert(targets.nodes[path], `A variant {action} unknown node {path}`)
	end
	local pending: { (resolve: Rewrite) -> () } = {}

	for _, path in variant.remove or {} do
		local node = target(path, "removes")
		local parent = assert(targets.parents[path], "A variant cannot remove the root")
		table.remove(parent.children, assert(table.find(parent.children, node), `A variant removes {path} twice`))
	end

	local changes = variant.change or {}
	for _, path in sortedKeys(changes) do
		local change = changes[path]
		local node = target(path, "changes")
		if change.kind ~= nil then
			node.kind = change.kind
		end
		if change.name ~= nil then
			node.name = change.name
		end
		for _, key in change.unset or {} do
			node.props[key] = nil
		end
		for _, field in change.clear or {} do
			assert(table.find(Paths.NODE_KEYS, field) ~= nil, `Unknown node field {field}`)
			open(node)[field] = nil
		end
		local fields = change.node
		if fields ~= nil then
			setFields(node, fields, keep, fresh)
		end
		local props = change.props
		if props ~= nil then
			for key, value in props do
				node.props[key] = Copies.value(value)
			end
		end
		if fields ~= nil or props ~= nil then
			table.insert(pending, function(resolve: Rewrite)
				for key in props or {} do
					Tree.rewriteValue(node.props[key], resolve)
				end
				if fields == nil then
					return
				end
				local bind, tagBinding, rowVariant = node.bind, node.tagBinding, node.rowVariant
				if fields.bind ~= nil and bind ~= nil and bind.row ~= nil then
					bind.row = resolve(bind.row)
				end
				if fields.tagBinding ~= nil and tagBinding ~= nil then
					Tree.rewriteValue(tagBinding, resolve)
				end
				if fields.rowVariant ~= nil and rowVariant ~= nil then
					Tree.rewriteCases(rowVariant, resolve)
				end
			end)
		end
	end

	for _, insertion in variant.insert or {} do
		local parent = target(insertion.into, "inserts into")
		local node = Paths.rewriteNode(insertion.node, keep, fresh)
		local anchor = insertion.after
		local record = plain(insertion)
		assert(
			type(record) ~= "table" or record.at == nil,
			`A variant inserts {node.name} at an index; name the sibling it follows with after, or set first`
		)
		assert(
			anchor == nil or insertion.first ~= true,
			`A variant inserts {node.name} either first or after a sibling`
		)
		local at = #parent.children + 1
		if insertion.first == true then
			at = 1
		elseif anchor ~= nil then
			local found = anchored(parent, anchor)
			at = assert(found, `A variant inserts {node.name} after {anchor}, which {insertion.into} no longer holds`)
				+ 1
		end
		table.insert(parent.children, at, node)
		table.insert(pending, function(resolve: Rewrite)
			Tree.rewriteIds(node, resolve)
		end)
	end

	if variant.name ~= nil then
		result.name = variant.name
	end
	if variant.contract ~= nil then
		result.contract = Copies.contract(variant.contract)
	end
	local previews = variant.previews
	if previews ~= nil then
		for _, id in sortedKeys(previews) do
			local input = assert(Document.input(result, id), `A variant previews unknown input {id}`)
			input.preview = Copies.literal(previews[id])
		end
	end
	if variant.state ~= nil then
		result.state = Copies.state(variant.state)
	end
	if variant.targets then
		result.targets = Copies.targets(variant.targets)
	end
	if variant.sequences ~= nil then
		result.sequences = Copies.sequences(variant.sequences)
	end
	if variant.typeImports ~= nil then
		result.typeImports = table.clone(variant.typeImports)
	end
	for _, field in variant.clear or {} do
		assert(table.find(DOCUMENT_FIELDS, field) ~= nil, `A variant cannot clear {field}`)
		open(result)[field] = nil
	end
	if variant.rootVariant ~= nil then
		local alternative = Paths.rewriteRootVariant(variant.rootVariant, keep, fresh)
		result.rootVariant = alternative
		table.insert(pending, function(resolve: Rewrite)
			Tree.rewriteContent(alternative.props, alternative.children or {}, resolve)
		end)
	end

	local final = Paths.index(result.root, result.rootVariant)
	local ids: { [string]: string } = {}
	for id, path in final.paths do
		ids[path] = id
	end
	local function resolve(reference: string): string
		if isPath(reference) then
			return assert(ids[reference], `A variant references unknown node {reference}`)
		end
		return reference
	end
	for _, settle in pending do
		settle(resolve)
	end
	result.nextId = nextId
	return Document.validate(result, library)
end
