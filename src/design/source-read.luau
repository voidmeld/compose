--!strict

local Document = require "./document"
local Header = require "./source-header"
local Imports = require "./source-imports"
local Literals = require "./source-literal"
local Syntax = require "./source-read-syntax"
local Tokens = require "./tokens"
local Tree = require "./tree"
local Types = require "./types"
local createNode = require "./source-read-node"

type Node = Types.Node

return function(code: string, library: Types.Library): Types.Document
	local reader = Syntax.reader(Tokens.cursor(code), library)
	local cursor = reader.cursor
	local peek, take, accept, seq, isKind = cursor.peek, cursor.take, cursor.accept, cursor.seq, cursor.isKind
	local name = cursor.name
	local node, syntax = createNode(reader)
	local plain = syntax.plain
	while not (peek() == "local" and (peek(1) == "design" or peek(1) == "_design")) do
		take()
	end
	take()
	take()
	take "="
	local header = plain()
	assert(type(header) == "table", "The design header is a table")
	reader.contract = Header.readContract(header)
	while not ((peek() == "return" or peek() == "local") and peek(1) == "function") do
		take()
	end
	take()
	take "function"
	local variant: Types.RootVariant? = nil
	local alternative: Node? = nil
	while not (peek() == "return" and peek(1) ~= "node") do
		local isLocal = peek() == "local"
		if peek() == "if" and peek(1) == "props" then
			seq("if", "props", ".")
			local input = name()
			seq("=", "=")
			local selected = plain()
			assert(type(selected) == "string", "A root variant selects an enum option")
			seq("then", "return")
			local other = node()
			local found: Types.RootVariant = { input = input, value = selected, kind = other.kind, props = other.props }
			alternative, variant = other, found
			take "end"
		elseif isLocal and peek(1) == "function" and peek(2) == "rootContent" then
			seq("local", "function", "rootContent", "(", ")")
			syntax.annotation "return"
			take "return"
			reader.sharedContent = node()
			take "end"
		elseif isLocal and peek(1) == "named" then
			while peek() ~= "=" do
				take()
			end
			seq("=", "{")
			while peek() ~= "}" do
				local chosenName = name()
				seq("=", "refs", ".")
				reader.namedRefs[chosenName] = name()
				accept ","
			end
			take "}"
		elseif isLocal and isKind("name", 1) and peek(1) ~= "refs" and peek(2) == ":" then
			take()
			local literalName = name()
			while peek() ~= "=" do
				take()
			end
			take "="
			local outerCells = reader.pendingCells
			reader.pendingCells = {}
			reader.typedLiterals[literalName] = plain()
			reader.typedCells[literalName] = reader.pendingCells
			reader.pendingCells = outerCells
		elseif isLocal and peek(1) == "function" and peek(2) ~= "capture" then
			seq("local", "function")
			local rowName = name()
			take "("
			reader.rows[rowName] = syntax.rowFunction()
		else
			take()
		end
	end
	take "return"
	local root = node()
	if alternative and variant then
		assert(
			(root.nameInput ~= nil or alternative.name == root.name)
				and alternative.nameInput == root.nameInput
				and alternative.nameField == root.nameField,
			"Root variants keep one direct root name"
		)
		if reader.sharedContent then
			local function sharesOnly(current: Node): boolean
				local cells = Tree.cellsIn(current.props)
				local found = 0
				for _, child in current.children do
					if not cells[child.id] then
						if child ~= reader.sharedContent then
							return false
						end
						found += 1
					end
				end
				return found == 1
			end
			assert(sharesOnly(root) and sharesOnly(alternative), "Root variants share their content")
			for _, child in alternative.children do
				if child ~= reader.sharedContent then
					table.insert(root.children, child)
				end
			end
		else
			variant.children = alternative.children
		end
	end
	take "end"
	local alternativeProps: { [string]: Types.Value } = if variant then variant.props else {}
	local alternativeChildren: { Node } = if variant and variant.children then variant.children else {}
	local alternativeRoot = Tree.caseNode(root, nil, alternativeProps, alternativeChildren)
	local function capturedId(id: string): string
		return assert(reader.captured[id], `refs.{id} names no captured node`)
	end
	for _, tree in { root, alternativeRoot } do
		Tree.visitProps(tree, function(property: Types.Value)
			if property.node ~= nil then
				property.node = capturedId(property.node)
			end
			local candidates = property.nodes or {}
			for index, candidate in candidates do
				candidates[index] = capturedId(candidate)
			end
		end)
	end
	local ids: { [string]: string } = {}
	local nextId = 1
	local function renumber(current: Node)
		local id = `n{nextId}`
		nextId += 1
		ids[current.id] = id
		current.id = id
	end
	local function numbered(id: string): string?
		return ids[id]
	end
	Tree.visit(root, renumber)
	for _, child in alternativeChildren do
		Tree.visit(child, renumber)
	end
	Tree.rewriteIds(root, numbered)
	Tree.rewriteContent(alternativeProps, alternativeChildren, numbered)
	Header.restoreEditor(header.editor, root, if variant and variant.children then alternativeRoot else nil)
	return Document.validate({
		schema = "compose-design/1",
		name = Literals.text(header, "name"),
		library = library.name,
		nextId = nextId,
		contract = reader.contract,
		typeImports = Imports.typeImports(code, table.concat(library.prelude, "\n")),
		state = Header.readState(header),
		sequences = Header.readSequences(header),
		targets = Header.readTargets(header.targets),
		root = root,
		rootVariant = variant,
	}, library)
end
