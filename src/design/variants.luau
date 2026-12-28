--!strict

local Copies = require "./document-copy"
local Document = require "./document"
local Source = require "./source"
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
local DOCUMENT_FIELDS = { "state", "sequences", "typeImports", "rootVariant" }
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
	local function visit(node: Node, path: string, main: boolean)
		found.paths[node.id] = path
		found.every[path] = node
		if main then
			found.nodes[path] = node
		end
		local occurrences: { [string]: number } = {}
		for _, child in node.children do
			local childPath = below(path, child, occurrences)
			found.siblings[childPath] = node.children
			if main then
				found.parents[childPath] = node
			end
			visit(child, childPath, main)
		end
		local variant = node.rowVariant
		if variant then
			for _, case in variant.cases do
				local casePath = `{path}?{segment(case.value)}`
				local seen: { [string]: number } = {}
				for _, child in case.children do
					local childPath = below(casePath, child, seen)
					found.siblings[childPath] = case.children
					visit(child, childPath, false)
				end
			end
		end
	end
	visit(root, "/", true)
	if alternative and alternative.children then
		local seen: { [string]: number } = {}
		for _, child in alternative.children do
			local childPath = below("?", child, seen)
			found.siblings[childPath] = alternative.children
			visit(child, childPath, false)
		end
	end
	return found
end

type Rewrite = (id: string) -> string

local function rewriteLiteral(value: Literal, rewrite: Rewrite): Literal
	if type(value) ~= "table" then
		return value
	end
	local copied: Record = {}
	for key, item in value do
		copied[key] = if key == "$template" and type(item) == "string"
			then rewrite(item)
			else rewriteLiteral(item, rewrite)
	end
	return copied
end

local function rewriteValue(value: Value, rewrite: Rewrite): Value
	local copied = Copies.value(value)
	if copied.literal ~= nil then
		copied.literal = rewriteLiteral(copied.literal, rewrite)
	end
	if copied.node ~= nil then
		copied.node = rewrite(copied.node)
	end
	local candidates = copied.nodes
	if candidates then
		for at, candidate in candidates do
			candidates[at] = rewrite(candidate)
		end
	end
	return copied
end

local function rewriteProps(props: { [string]: Value }, rewrite: Rewrite): { [string]: Value }
	local copied: { [string]: Value } = {}
	for key, value in props do
		copied[key] = rewriteValue(value, rewrite)
	end
	return copied
end

local rewriteNode: (node: Node, rewrite: Rewrite, identify: Rewrite?) -> Node

local function rewriteChildren(children: { Node }, rewrite: Rewrite, identify: Rewrite?): { Node }
	local copied: { Node } = {}
	for at, child in children do
		copied[at] = rewriteNode(child, rewrite, identify)
	end
	return copied
end

local function rewriteRowVariant(variant: Types.RowVariant, rewrite: Rewrite, identify: Rewrite?): Types.RowVariant
	local cases: { Types.VariantCase } = {}
	for at, case in variant.cases do
		cases[at] = {
			value = case.value,
			kind = case.kind,
			props = rewriteProps(case.props, rewrite),
			children = rewriteChildren(case.children, rewrite, identify),
		}
	end
	return { item = variant.item, cases = cases }
end

rewriteNode = function(node: Node, rewrite: Rewrite, identify: Rewrite?): Node
	local copied = Copies.node(node)
	copied.id = if identify then identify(node.id) else node.id
	copied.props = rewriteProps(node.props, rewrite)
	copied.children = rewriteChildren(node.children, rewrite, identify)
	local bind = copied.bind
	if bind and bind.row then
		bind.row = rewrite(bind.row)
	end
	if node.rowVariant then
		copied.rowVariant = rewriteRowVariant(node.rowVariant, rewrite, identify)
	end
	return copied
end

local function rewriteRootVariant(variant: Types.RootVariant, rewrite: Rewrite, identify: Rewrite?): Types.RootVariant
	local children = variant.children
	return {
		input = variant.input,
		value = variant.value,
		kind = variant.kind,
		props = rewriteProps(variant.props, rewrite),
		children = if children then rewriteChildren(children, rewrite, identify) else nil,
	}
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

local function sameLiteral(a: Literal?, b: Literal?): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if not sameLiteral(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

local function same(a: unknown, b: unknown): boolean
	return sameLiteral(plain(a), plain(b))
end

local function fieldOf(node: Node, field: string): unknown
	if field == "when" then
		return node.when
	elseif field == "whenIs" then
		return node.whenIs
	elseif field == "tags" then
		return node.tags
	elseif field == "bind" then
		return node.bind
	elseif field == "nameField" then
		return node.nameField
	elseif field == "nameInput" then
		return node.nameInput
	elseif field == "hidden" then
		return node.hidden
	elseif field == "locked" then
		return node.locked
	elseif field == "tagBinding" then
		return node.tagBinding
	elseif field == "rowVariant" then
		return node.rowVariant
	elseif field == "slot" then
		return node.slot
	end
	return error(`Unknown node field {field}`, 0)
end

local function setFields(node: Node, fields: VariantFields, rewrite: Rewrite, identify: Rewrite?)
	if fields.when ~= nil then
		node.when = fields.when
	end
	if fields.whenIs ~= nil then
		node.whenIs = table.clone(fields.whenIs)
	end
	if fields.tags ~= nil then
		node.tags = table.clone(fields.tags)
	end
	local bind = fields.bind
	if bind ~= nil then
		node.bind = { from = bind.from, key = bind.key, row = if bind.row then rewrite(bind.row) else nil }
	end
	if fields.nameField ~= nil then
		node.nameField = fields.nameField
	end
	if fields.nameInput ~= nil then
		node.nameInput = fields.nameInput
	end
	if fields.hidden ~= nil then
		node.hidden = fields.hidden
	end
	if fields.locked ~= nil then
		node.locked = fields.locked
	end
	if fields.tagBinding ~= nil then
		node.tagBinding = rewriteValue(fields.tagBinding, rewrite)
	end
	if fields.rowVariant ~= nil then
		node.rowVariant = rewriteRowVariant(fields.rowVariant, rewrite, identify)
	end
	if fields.slot ~= nil then
		node.slot = fields.slot
	end
end

local function clearField(node: Node, field: string)
	fieldOf(node, field)
	if field == "when" then
		node.when = nil
	elseif field == "whenIs" then
		node.whenIs = nil
	elseif field == "tags" then
		node.tags = nil
	elseif field == "bind" then
		node.bind = nil
	elseif field == "nameField" then
		node.nameField = nil
	elseif field == "nameInput" then
		node.nameInput = nil
	elseif field == "hidden" then
		node.hidden = nil
	elseif field == "locked" then
		node.locked = nil
	elseif field == "tagBinding" then
		node.tagBinding = nil
	elseif field == "rowVariant" then
		node.rowVariant = nil
	else
		node.slot = nil
	end
end

local function isPath(reference: string): boolean
	local lead = string.sub(reference, 1, 1)
	return lead == "/" or lead == "?"
end

local function sortedKeys<V>(map: { [string]: V }): { string }
	local keys: { string } = {}
	for key in map do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end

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
			clearField(node, field)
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
				if props ~= nil then
					for key in props do
						node.props[key] = rewriteValue(node.props[key], resolve)
					end
				end
				if fields ~= nil then
					local bind, tagBinding, rowVariant = node.bind, node.tagBinding, node.rowVariant
					if fields.bind ~= nil and bind ~= nil and bind.row ~= nil then
						bind.row = resolve(bind.row)
					end
					if fields.tagBinding ~= nil and tagBinding ~= nil then
						node.tagBinding = rewriteValue(tagBinding, resolve)
					end
					if fields.rowVariant ~= nil and rowVariant ~= nil then
						node.rowVariant = rewriteRowVariant(rowVariant, resolve, nil)
					end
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
			local resolved = rewriteNode(node, resolve, nil)
			node.props, node.children, node.bind, node.rowVariant =
				resolved.props, resolved.children, resolved.bind, resolved.rowVariant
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
	if variant.sequences ~= nil then
		result.sequences = Copies.sequences(variant.sequences)
	end
	if variant.typeImports ~= nil then
		result.typeImports = table.clone(variant.typeImports)
	end
	for _, field in variant.clear or {} do
		assert(table.find(DOCUMENT_FIELDS, field) ~= nil, `A variant cannot clear {field}`)
		if field == "state" then
			result.state = nil
		elseif field == "sequences" then
			result.sequences = nil
		elseif field == "typeImports" then
			result.typeImports = nil
		else
			result.rootVariant = nil
		end
	end
	if variant.rootVariant ~= nil then
		result.rootVariant = rewriteRootVariant(variant.rootVariant, keep, fresh)
		table.insert(pending, function(resolve: Rewrite)
			result.rootVariant = rewriteRootVariant(assert(result.rootVariant), resolve, nil)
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
	local inserted: { { into: string, after: string?, node: Node } } = {}
	local touched: { [string]: true } = {}
	local function match(before: Node, after: Node)
		counterpart[from.paths[before.id]] = to.paths[after.id]
		table.insert(matches, { before = before, after = after })
		local paired = common(before.children, after.children)
		local taken: { [number]: true } = {}
		for row, child in before.children do
			local column = paired[row]
			if column == nil then
				table.insert(removed, from.paths[child.id])
				touched[from.paths[child.id]] = true
			else
				taken[column] = true
			end
		end
		local unpaired: { [number]: number } = {}
		for row, column in paired do
			unpaired[column] = row
		end
		local occurrences: { [string]: number } = {}
		local previous: string? = nil
		local previousRow: number? = nil
		for column, child in after.children do
			if not taken[column] then
				table.insert(inserted, { into = from.paths[before.id], after = previous, node = child })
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

	local function fromBase(id: string): string
		local path = from.paths[id]
		if path == nil then
			return id
		end
		local owner, suffix = string.match(path, "^([^?]*)(%?.*)$")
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
		local owner, suffix = string.match(path, "^([^?]*)(%?.*)$")
		if owner == nil then
			local source = origin[path]
			if source ~= nil then
				touched[source] = true
			end
		elseif owner == "" then
			if from.every[path] ~= nil then
				touched[path] = true
			end
		else
			local source = origin[owner]
			if source ~= nil then
				local inside = source .. assert(suffix)
				touched[if from.every[inside] ~= nil then inside else source] = true
			end
		end
		return path
	end

	local variant: Variant = { schema = SCHEMA }
	local changes: { [string]: VariantChange } = {}
	for _, pair in matches do
		local before, after = pair.before, pair.after
		local change: VariantChange = {}
		local changed = false
		if before.name ~= after.name then
			change.name = after.name
			changed = true
		end
		if before.kind ~= after.kind then
			change.kind = after.kind
			changed = true
		end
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
			changed = true
		end
		if #unset > 0 then
			change.unset = unset
			changed = true
		end
		local earlier = rewriteNode(before, fromBase, fromBase)
		local later = rewriteNode(after, fromEdited, fromEdited)
		local fields: VariantFields = {}
		local cleared: { string } = {}
		local replaced = false
		local function differs(field: string): boolean
			if same(fieldOf(earlier, field), fieldOf(later, field)) then
				return false
			end
			changed = true
			if fieldOf(later, field) == nil then
				table.insert(cleared, field)
				return false
			end
			replaced = true
			local bind, tagBinding, rowVariant = after.bind, after.tagBinding, after.rowVariant
			if field == "bind" and bind ~= nil and bind.row ~= nil then
				noting(bind.row)
			elseif field == "tagBinding" and tagBinding ~= nil then
				rewriteValue(tagBinding, noting)
			elseif field == "rowVariant" and rowVariant ~= nil then
				rewriteRowVariant(rowVariant, noting, nil)
			end
			return true
		end
		fields.when = if differs "when" then later.when else nil
		fields.whenIs = if differs "whenIs" then later.whenIs else nil
		fields.tags = if differs "tags" then later.tags else nil
		fields.bind = if differs "bind" then later.bind else nil
		fields.nameField = if differs "nameField" then later.nameField else nil
		fields.nameInput = if differs "nameInput" then later.nameInput else nil
		fields.hidden = if differs "hidden" then later.hidden else nil
		fields.locked = if differs "locked" then later.locked else nil
		fields.tagBinding = if differs "tagBinding" then later.tagBinding else nil
		fields.rowVariant = if differs "rowVariant" then later.rowVariant else nil
		fields.slot = if differs "slot" then later.slot else nil
		if replaced then
			change.node = fields
		end
		if #cleared > 0 then
			change.clear = cleared
		end
		if changed then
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
		local insertions: { Types.VariantInsert } = {}
		for _, entry in inserted do
			table.insert(insertions, {
				into = entry.into,
				after = entry.after,
				first = if entry.after == nil then true else nil,
				node = rewriteNode(entry.node, noting, fromEdited),
			})
		end
		variant.insert = insertions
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
	if not same(base.state, edited.state) then
		variant.state = Copies.state(edited.state)
		if edited.state == nil then
			table.insert(cleared, "state")
		end
	end
	if not same(base.sequences, edited.sequences) then
		variant.sequences = Copies.sequences(edited.sequences)
		if edited.sequences == nil then
			table.insert(cleared, "sequences")
		end
	end
	if not same(base.typeImports, edited.typeImports) then
		variant.typeImports = if edited.typeImports then table.clone(edited.typeImports) else nil
		if edited.typeImports == nil then
			table.insert(cleared, "typeImports")
		end
	end
	local earlier = if base.rootVariant then rewriteRootVariant(base.rootVariant, fromBase, fromBase) else nil
	local later = if edited.rootVariant then rewriteRootVariant(edited.rootVariant, fromEdited, fromEdited) else nil
	if not same(earlier, later) then
		variant.rootVariant = later
		local replacement = edited.rootVariant
		if replacement == nil then
			table.insert(cleared, "rootVariant")
		else
			rewriteRootVariant(replacement, noting, nil)
		end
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
	schemaMap "schema:string,expect:table,name:string,previews:table,contract:table,state:table,sequences:table,typeImports:table,rootVariant:table,clear:table,remove:table,change:table,insert:table"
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
	return checked(data)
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

local function matrix<T>(axes: { [string]: { string } }, build: ({ [string]: string }) -> T): { T }
	local keys = sortedKeys(axes)
	local count = 1
	for _, key in keys do
		local choices = axes[key]
		count *= #choices
		assert(count > 0 and count <= 500, "A matrix has 1 to 500 samples")
		local seen: { [string]: boolean } = {}
		for _, choice in choices do
			assert(not seen[choice], "Duplicate matrix choice")
			seen[choice] = true
		end
	end
	local samples: { T } = {}
	for index = 0, count - 1 do
		local selection: { [string]: string } = {}
		local cursor = index
		for i = #keys, 1, -1 do
			local key = keys[i]
			local choices = axes[key]
			selection[key] = choices[cursor % #choices + 1]
			cursor = math.floor(cursor / #choices)
		end
		table.insert(samples, build(selection))
	end
	return samples
end

return {
	matrix = matrix,
	apply = apply,
	diff = diff,
	emit = emit,
	parse = parse,
	store = store,
}
