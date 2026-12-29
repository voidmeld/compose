--!strict

local Matrix = require "./matrix"
local Header = require "./source-header"
local Copies = require "./document-copy"
local Document = require "./document"
local Source = require "./source"
local Tree = require "./tree"
local Types = require "./types"

type Node = Types.Node
type Value = Types.Value
type Literal = Types.Literal
type Variant = Types.Variant
type VariantChange = Types.VariantChange
type VariantFields = Types.VariantFields
type Library = Types.Library
type Record = { [string | number]: Literal }

local SCHEMA = "compose-design-variant/1"
local NODE_KEYS: { keyof<VariantFields> } = {
	"when",
	"whenIs",
	"tags",
	"bind",
	"nameField",
	"nameInput",
	"hidden",
	"locked",
	"tagBinding",
	"rowVariant",
	"slot",
}
local DOCUMENT_FIELDS = { "state", "sequences", "targets", "typeImports", "rootVariant" }
local ESCAPES: { [string]: string } = { ["~"] = "~0", ["/"] = "~1", ["#"] = "~2", ["?"] = "~3" }

local function segment(name: string): string
	return (string.gsub(name, "[~/#?]", ESCAPES))
end

local function below(parent: string, child: Node, occurrences: { [string]: number }): string
	local key = segment(child.name)
	local count = (occurrences[key] or 0) + 1
	occurrences[key] = count
	return (if parent == "/" then "" else parent) .. "/" .. key .. (if count > 1 then `#{count}` else "")
end

type Index = {
	paths: { [string]: string },
	nodes: { [string]: Node },
	parents: { [string]: Node },
	every: { [string]: Node },
	siblings: { [string]: { Node } },
}

local function index(root: Node, alternative: Types.RootVariant?): Index
	local found: Index = { paths = {}, nodes = {}, parents = {}, every = {}, siblings = {} }
	local visit: (node: Node, path: string, main: boolean) -> ()
	local function enter(children: { Node }, path: string, parent: Node?)
		local occurrences: { [string]: number } = {}
		for _, child in children do
			local childPath = below(path, child, occurrences)
			found.siblings[childPath] = children
			found.parents[childPath] = parent
			visit(child, childPath, parent ~= nil)
		end
	end
	function visit(node: Node, path: string, main: boolean)
		found.paths[node.id] = path
		found.every[path] = node
		if main then
			found.nodes[path] = node
		end
		enter(node.children, path, if main then node else nil)
		if node.rowVariant then
			for _, case in node.rowVariant.cases do
				enter(case.children, `{path}?{segment(case.value)}`, nil)
			end
		end
	end
	visit(root, "/", true)
	if alternative and alternative.children then
		enter(alternative.children, "?", nil)
	end
	return found
end

type Rewrite = Tree.Identify

local function rewriteValue(value: Value, rewrite: Rewrite): Value
	local copied = Copies.value(value)
	Tree.rewriteValue(copied, rewrite)
	return copied
end

local function rewriteNode(node: Node, rewrite: Rewrite, identify: Rewrite?): Node
	local copied = Copies.node(node)
	Tree.rewriteIds(copied, rewrite, identify)
	return copied
end

local function rewriteRowVariant(variant: Types.RowVariant, rewrite: Rewrite, identify: Rewrite?): Types.RowVariant
	local copied = Copies.rowVariant(variant)
	Tree.rewriteCases(copied, rewrite, identify)
	return copied
end

local function rewriteRootVariant(variant: Types.RootVariant, rewrite: Rewrite, identify: Rewrite?): Types.RootVariant
	local copied = Copies.rootVariant(variant)
	Tree.rewriteContent(copied.props, copied.children or {}, rewrite, identify)
	return copied
end

local function identity<T>(value: T): T
	return value
end
local erasure: { [string]: <T>(unknown) -> T } = {}
setmetatable(erasure, {
	__index = function()
		return identity
	end,
})
local erase = erasure.value
local checked = erase<<(data: Record) -> Variant>>(identity)
local plain = erase<<(value: unknown) -> Literal?>>(identity)
local open = erase<<(value: unknown) -> { [string]: unknown }>>(identity)

local function same(a: unknown, b: unknown): boolean
	return Tree.equalLiteral(plain(a), plain(b))
end

local function setFields(node: Node, fields: VariantFields, rewrite: Rewrite, identify: Rewrite?)
	local target, source = open(node), open(fields)
	for _, field in NODE_KEYS do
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
		node.tagBinding = rewriteValue(fields.tagBinding, rewrite)
	end
	if fields.rowVariant ~= nil then
		node.rowVariant = rewriteRowVariant(fields.rowVariant, rewrite, identify)
	end
end

local function isPath(reference: string): boolean
	local lead = string.sub(reference, 1, 1)
	return lead == "/" or lead == "?"
end

local sortedKeys = Matrix.sortedKeys

local function above(path: string): string?
	local parent = string.match(path, "^(.*)/[^/]*$")
	if parent == nil or path == "/" or parent == "?" then
		return nil
	end
	local owner = string.match(parent, "^(.*)%?[^?/]*$")
	if owner ~= nil then
		return if owner == "" then nil else owner
	end
	return if parent == "" then "/" else parent
end

local function signature(node: Node, siblings: { Node }?): string
	local alike = 0
	for _, sibling in siblings or {} do
		if sibling.name == node.name then
			alike += 1
		end
	end
	return if alike > 1 then `{node.kind}*{alike}` else node.kind
end

local function anchored(parent: Node, anchor: string): number?
	local occurrences: { [string]: number } = {}
	for at, child in parent.children do
		if string.sub(below("/", child, occurrences), 2) == anchor then
			return at
		end
	end
	return nil
end

local function apply(base: Types.Document, variant: Variant, library: Library): Types.Document
	assert(variant.schema == SCHEMA, "Unsupported design variant format")
	local result = Copies.document(base)
	local targets = index(result.root, result.rootVariant)
	local expected = variant.expect or {}
	for _, path in sortedKeys(expected) do
		local node = assert(targets.every[path], `A variant expects a node at {path}, which the base no longer has`)
		local found = signature(node, targets.siblings[path])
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
			assert(table.find(NODE_KEYS, field) ~= nil, `Unknown node field {field}`)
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
		local node = rewriteNode(insertion.node, keep, fresh)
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
		local alternative = rewriteRootVariant(variant.rootVariant, keep, fresh)
		result.rootVariant = alternative
		table.insert(pending, function(resolve: Rewrite)
			Tree.rewriteContent(alternative.props, alternative.children or {}, resolve)
		end)
	end

	local final = index(result.root, result.rootVariant)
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

local function common(before: { Node }, after: { Node }): { [number]: number }
	local rows, columns = #before, #after
	local lengths: { { number } } = {}
	for row = 1, rows + 1 do
		local line: { number } = {}
		for column = 1, columns + 1 do
			line[column] = 0
		end
		lengths[row] = line
	end
	for row = rows, 1, -1 do
		for column = columns, 1, -1 do
			lengths[row][column] = if before[row].name == after[column].name
				then lengths[row + 1][column + 1] + 1
				else math.max(lengths[row + 1][column], lengths[row][column + 1])
		end
	end
	local pairs: { [number]: number } = {}
	local row, column = 1, 1
	local gapRow, gapColumn = 1, 1
	local function close(untilRow: number, untilColumn: number)
		local at = gapColumn
		for candidate = gapRow, untilRow - 1 do
			while at < untilColumn and after[at].kind ~= before[candidate].kind do
				at += 1
			end
			if at >= untilColumn then
				break
			end
			pairs[candidate] = at
			at += 1
		end
	end
	while row <= rows and column <= columns do
		if before[row].name == after[column].name then
			close(row, column)
			pairs[row] = column
			row += 1
			column += 1
			gapRow, gapColumn = row, column
		elseif lengths[row + 1][column] >= lengths[row][column + 1] then
			row += 1
		else
			column += 1
		end
	end
	close(rows + 1, columns + 1)
	return pairs
end

local function diff(base: Types.Document, edited: Types.Document): Variant
	assert(base.library == edited.library, "A variant keeps its base library")
	local from, to = index(base.root, base.rootVariant), index(edited.root, edited.rootVariant)
	local counterpart: { [string]: string } = {}
	local matches: { { before: Node, after: Node } } = {}
	local removed: { string } = {}
	local inserted: { Types.VariantInsert } = {}
	local touched: { [string]: true } = {}
	local function match(before: Node, after: Node)
		counterpart[from.paths[before.id]] = to.paths[after.id]
		table.insert(matches, { before = before, after = after })
		local paired = common(before.children, after.children)
		local unpaired: { [number]: number } = {}
		for row, child in before.children do
			local column = paired[row]
			if column == nil then
				table.insert(removed, from.paths[child.id])
				touched[from.paths[child.id]] = true
			else
				unpaired[column] = row
			end
		end
		local occurrences: { [string]: number } = {}
		local previous: string? = nil
		local previousRow: number? = nil
		for column, child in after.children do
			if unpaired[column] == nil then
				local first = if previous == nil then true else nil
				table.insert(inserted, { into = from.paths[before.id], after = previous, first = first, node = child })
				touched[from.paths[before.id]] = true
				if previousRow ~= nil then
					touched[from.paths[before.children[previousRow].id]] = true
				end
			end
			previous = string.sub(below("/", child, occurrences), 2)
			previousRow = unpaired[column]
		end
		for row, child in before.children do
			local column = paired[row]
			if column ~= nil then
				match(child, after.children[column])
			end
		end
	end
	match(base.root, edited.root)

	local function split(path: string): (string?, string?)
		return string.match(path, "^([^?]*)(%?.*)$")
	end
	local function fromBase(id: string): string
		local path = from.paths[id]
		if path == nil then
			return id
		end
		local owner, suffix = split(path)
		if owner == "" then
			return path
		end
		local moved = counterpart[owner or path]
		if moved == nil then
			return "!" .. path
		end
		return if suffix == nil then moved else moved .. suffix
	end
	local function fromEdited(id: string): string
		return to.paths[id] or id
	end
	local origin: { [string]: string } = {}
	for before, after in counterpart do
		origin[after] = before
	end
	local function noting(id: string): string
		local path = to.paths[id]
		if path == nil then
			return id
		end
		local owner, suffix = split(path)
		local source = if owner == "" then "" else origin[owner or path]
		if source ~= nil then
			local inside = source .. (suffix or "")
			if from.every[inside] ~= nil then
				touched[inside] = true
			elseif source ~= "" then
				touched[source] = true
			end
		end
		return path
	end

	local variant: Variant = { schema = SCHEMA }
	local changes: { [string]: VariantChange } = {}
	for _, pair in matches do
		local before, after = pair.before, pair.after
		local change: VariantChange = {
			name = if before.name ~= after.name then after.name else nil,
			kind = if before.kind ~= after.kind then after.kind else nil,
		}
		local props: { [string]: Value } = {}
		local unset: { string } = {}
		for key, value in after.props do
			local written = rewriteValue(value, fromEdited)
			local earlier = before.props[key]
			if earlier == nil or not same(rewriteValue(earlier, fromBase), written) then
				props[key] = rewriteValue(value, noting)
			end
		end
		for key in before.props do
			if after.props[key] == nil then
				table.insert(unset, key)
			end
		end
		table.sort(unset)
		if next(props) ~= nil then
			change.props = props
		end
		if #unset > 0 then
			change.unset = unset
		end
		local earlier = rewriteNode(before, fromBase, fromBase)
		local later = rewriteNode(after, fromEdited, fromEdited)
		local fields: VariantFields = {}
		local cleared: { string } = {}
		local replaced = false
		for _, field in NODE_KEYS do
			if same(earlier[field], later[field]) then
				continue
			end
			if later[field] == nil then
				table.insert(cleared, field)
				continue
			end
			replaced = true
			open(fields)[field] = later[field]
			local bind, tagBinding, rowVariant = after.bind, after.tagBinding, after.rowVariant
			if field == "bind" and bind ~= nil and bind.row ~= nil then
				noting(bind.row)
			elseif field == "tagBinding" and tagBinding ~= nil then
				rewriteValue(tagBinding, noting)
			elseif field == "rowVariant" and rowVariant ~= nil then
				rewriteRowVariant(rowVariant, noting, nil)
			end
		end
		if replaced then
			change.node = fields
		end
		if #cleared > 0 then
			change.clear = cleared
		end
		if next(open(change)) ~= nil then
			touched[from.paths[before.id]] = true
			changes[from.paths[before.id]] = change
		end
	end
	if next(changes) ~= nil then
		variant.change = changes
	end
	if #removed > 0 then
		variant.remove = removed
	end
	if #inserted > 0 then
		for _, insertion in inserted do
			insertion.node = rewriteNode(insertion.node, noting, fromEdited)
		end
		variant.insert = inserted
	end

	if base.name ~= edited.name then
		variant.name = edited.name
	end
	if not same(base.contract, edited.contract) then
		local bare, wanted = Copies.contract(base.contract), Copies.contract(edited.contract)
		local previews: { [string]: Literal } = {}
		local additive = #bare.inputs == #wanted.inputs
		for at, input in wanted.inputs do
			local other = bare.inputs[at]
			if other == nil then
				break
			end
			local preview = input.preview
			if not same(other.preview, preview) then
				if preview == nil then
					additive = false
				else
					previews[input.id] = preview
				end
			end
			other.preview, input.preview = nil, nil
		end
		if additive and same(bare, wanted) then
			variant.previews = previews
		else
			variant.contract = Copies.contract(edited.contract)
		end
	end
	local cleared: { string } = {}
	local function replaces(field: string, before: unknown, after: unknown): boolean
		if same(before, after) then
			return false
		elseif after == nil then
			table.insert(cleared, field)
		end
		return after ~= nil
	end
	if replaces("state", base.state, edited.state) then
		variant.state = Copies.state(edited.state)
	end
	if replaces("targets", base.targets, edited.targets) then
		variant.targets = Copies.targets(edited.targets)
	end
	if replaces("sequences", base.sequences, edited.sequences) then
		variant.sequences = Copies.sequences(edited.sequences)
	end
	local typeImports = edited.typeImports
	if replaces("typeImports", base.typeImports, typeImports) and typeImports then
		variant.typeImports = table.clone(typeImports)
	end
	local earlier = if base.rootVariant then rewriteRootVariant(base.rootVariant, fromBase, fromBase) else nil
	local later = if edited.rootVariant then rewriteRootVariant(edited.rootVariant, fromEdited, fromEdited) else nil
	local replacement = edited.rootVariant
	if replaces("rootVariant", earlier, later) and replacement then
		variant.rootVariant = later
		rewriteRootVariant(replacement, noting, nil)
	end
	if #cleared > 0 then
		variant.clear = cleared
	end
	if next(touched) ~= nil then
		local expect: { [string]: string } = {}
		for path in touched do
			local at: string? = path
			while at ~= nil do
				local node = from.every[at]
				if node ~= nil then
					expect[at] = signature(node, from.siblings[at])
				end
				at = above(at)
			end
		end
		variant.expect = expect
	end
	return variant
end

local function schemaMap(spec: string, base: { [string]: string }?): { [string]: string }
	local map: { [string]: string } = if base then table.clone(base) else {}
	for _, entry in string.split(spec, ",") do
		local colon = string.find(entry, ":", 1, true)
		assert(colon)
		map[string.sub(entry, 1, colon - 1)] = string.sub(entry, colon + 1)
	end
	return map
end

local KEYS =
	schemaMap "schema:string,expect:table,name:string,previews:table,contract:table,state:table,sequences:table,targets:table,typeImports:table,rootVariant:table,clear:table,remove:table,change:table,insert:table"
local CHANGE_FIELDS = schemaMap "name:string,kind:string,props:table,unset:table,node:table,clear:table"
local NODE_FIELDS =
	schemaMap "when:string,whenIs:table,tags:table,bind:table,nameField:string,nameInput:string,hidden:boolean,locked:boolean,tagBinding:table,rowVariant:table,slot:string"
local INSERTED_FIELDS = schemaMap("id:string,kind:string,name:string,props:table,children:table", NODE_FIELDS)

local function tableOf(value: Literal?, message: string): Record
	if value == nil then
		return {}
	end
	assert(type(value) == "table", message)
	return value
end

local function known(record: Record, fields: { [string]: string }, what: string)
	for key, value in record do
		local wanted = if type(key) == "string" then fields[key] else nil
		assert(wanted ~= nil, `{what} has no field {key}`)
		assert(type(value) == wanted, `{what} field {key} is not a {wanted}`)
	end
end

local function expandProps(props: Record)
	for key, property in props do
		if type(property) ~= "table" or property[1] ~= nil then
			props[key] = { literal = property }
		end
	end
end

local function compactProps(props: Record)
	for key, property in props do
		if type(property) == "table" then
			local held = property.literal
			local only = true
			for field in property do
				only = only and field == "literal"
			end
			if held ~= nil and only and (type(held) ~= "table" or held[1] ~= nil) then
				props[key] = held
			end
		end
	end
end

local function completeNode(current: Literal)
	local node = tableOf(current, "A design variant inserts node records")
	known(node, INSERTED_FIELDS, "An inserted node")
	assert(type(node.kind) == "string" and type(node.name) == "string", "An inserted node needs a kind and a name")
	local props = tableOf(node.props, "An inserted node holds props in a table")
	local children = tableOf(node.children, "An inserted node holds children in a list")
	if node.id == nil then
		node.id = ""
	end
	node.props, node.children = props, children
	expandProps(props)
	for _, child in children do
		completeNode(child)
	end
end

local function compactNode(current: Literal)
	local node = tableOf(current, "A design variant inserts node records")
	local props = tableOf(node.props, "An inserted node holds props in a table")
	local children = tableOf(node.children, "An inserted node holds children in a list")
	node.id = nil
	compactProps(props)
	node.props = if next(props) == nil then nil else props
	node.children = if next(children) == nil then nil else children
	for _, child in children do
		compactNode(child)
	end
end

local function entries(value: Literal?, what: string)
	for _, entry in tableOf(value, `{what} is a list`) do
		local declared = tableOf(entry, `{what} holds records`)
		assert(type(declared.id) == "string", `{what} holds records with an id`)
	end
end

local function shape(data: Record): Variant
	assert(data.schema == SCHEMA, "Unsupported design variant format")
	known(data, KEYS, "A design variant")
	for _, list in { data.remove, data.clear, data.typeImports } do
		for _, entry in tableOf(list, "A design variant lists text") do
			assert(type(entry) == "string", "A design variant lists paths and field names as text")
		end
	end
	for path, wanted in tableOf(data.expect, "A design variant expects kinds by path") do
		assert(type(path) == "string" and type(wanted) == "string", "A design variant expects kinds by path")
	end
	local contract = data.contract
	if contract ~= nil then
		local declared = tableOf(contract, "A design variant contract is a table")
		known(declared, { inputs = "table", outputs = "table" }, "A design variant contract")
		local inputs, outputs = declared.inputs, declared.outputs
		assert(inputs ~= nil and outputs ~= nil, "A design variant contract has inputs and outputs")
		entries(inputs, "A design variant contract input list")
		entries(outputs, "A design variant contract output list")
	end
	entries(data.state, "A design variant state list")
	entries(data.sequences, "A design variant sequence list")
	for path, entry in tableOf(data.change, "A design variant changes nodes by path") do
		local change = tableOf(entry, "A design variant changes nodes by path")
		assert(type(path) == "string", "A design variant changes nodes by path")
		known(change, CHANGE_FIELDS, "A design variant change")
		known(
			tableOf(change.node, "A design variant sets node fields in a table"),
			NODE_FIELDS,
			"A design variant node change"
		)
		for _, field in tableOf(change.clear, "A design variant clears node fields by name") do
			assert(
				type(field) == "string" and NODE_FIELDS[field] ~= nil,
				`A design variant cannot clear node field {field}`
			)
		end
		expandProps(tableOf(change.props, "A design variant sets properties to values"))
	end
	for _, entry in tableOf(data.insert, "A design variant inserts records") do
		local insertion = tableOf(entry, "A design variant inserts records")
		known(
			insertion,
			{ into = "string", after = "string", first = "boolean", node = "table" },
			"A design variant insertion"
		)
		local inserted = insertion.node
		assert(insertion.into ~= nil and inserted ~= nil, "A design variant inserts a node into a path")
		completeNode(inserted)
	end
	local variant = checked(data)
	variant.targets = Header.readTargets(data.targets)
	return variant
end

local function parse(code: string): Variant
	local body = string.match(code, "^%-%-!strict%s+return%s+(.-)%s*$") or string.match(code, "^%s*return%s+(.-)%s*$")
	local data = Source.parseLiteral(assert(body, "A design variant module returns one table"))
	assert(type(data) == "table", "A design variant module returns one table")
	return shape(data)
end

local function emit(variant: Variant): string
	assert(variant.schema == SCHEMA, "Unsupported design variant format")
	local data = tableOf(Copies.literal(assert(plain(variant))), "A design variant is a table")
	for _, change in tableOf(data.change, "A design variant changes nodes by path") do
		compactProps(tableOf(tableOf(change, "A design variant changes nodes by path").props, "props"))
	end
	for _, insertion in tableOf(data.insert, "A design variant inserts records") do
		local node = tableOf(insertion, "A design variant inserts records").node
		compactNode(assert(node, "A design variant inserts a node into a path"))
	end
	return "--!strict\n\nreturn " .. Source.layout(data) .. "\n"
end

local function store(
	base: () -> string,
	delta: Types.LinkStore,
	library: Library,
	options: Types.EmitOptions?
): Types.LinkStore
	local heldDelta: string? = nil
	local heldBase: string? = nil
	local heldSource = ""
	local function normal(document: Types.Document): string
		return Source.emit(Source.parse(Source.emit(document, library, options), library), library, options)
	end
	local function resolved(): string
		local current, source = delta.read(), base()
		if current ~= heldDelta or source ~= heldBase then
			heldSource = normal(apply(Source.parse(source, library), parse(current), library))
			heldDelta, heldBase = current, source
		end
		return heldSource
	end
	return {
		read = resolved,
		write = function(expected: string, generated: string): boolean
			if resolved() ~= expected then
				return false
			end
			local current, source = delta.read(), base()
			local parsedBase = Source.parse(source, library)
			local edited = Source.parse(generated, library)
			local written = emit(diff(parsedBase, edited))
			local ok, rebuilt = pcall(function(): string
				return normal(apply(parsedBase, parse(written), library))
			end)
			if not ok or rebuilt ~= normal(edited) then
				return false
			end
			if not delta.write(current, written) then
				return false
			end
			heldDelta, heldBase, heldSource = written, source, generated
			return true
		end,
		watch = delta.watch,
		defer = delta.defer,
	}
end

return {
	matrix = Matrix.matrix,
	apply = apply,
	diff = diff,
	emit = emit,
	parse = parse,
	store = store,
}
