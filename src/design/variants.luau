--!strict

local Copies = require "./document-copy"
local Matrix = require "./matrix"
local Paths = require "./variant-paths"
local Source = require "./source"
local Text = require "./variant-source"
local Types = require "./types"
local apply = require "./variant-apply"

type Node = Types.Node
type Value = Types.Value
type Literal = Types.Literal
type Variant = Types.Variant
type VariantChange = Types.VariantChange
type VariantFields = Types.VariantFields
type Library = Types.Library

local open, same = Paths.open, Paths.same
local rewriteValue, rewriteNode = Paths.rewriteValue, Paths.rewriteNode
local rewriteRowVariant, rewriteRootVariant = Paths.rewriteRowVariant, Paths.rewriteRootVariant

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
	local from, to = Paths.index(base.root, base.rootVariant), Paths.index(edited.root, edited.rootVariant)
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
			previous = string.sub(Paths.below("/", child, occurrences), 2)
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

	local variant: Variant = { schema = Paths.SCHEMA }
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
		for _, field in Paths.NODE_KEYS do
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
					expect[at] = Paths.signature(node, from.siblings[at])
				end
				at = Paths.above(at)
			end
		end
		variant.expect = expect
	end
	return variant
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
			heldSource = normal(apply(Source.parse(source, library), Text.parse(current), library))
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
			local written = Text.emit(diff(parsedBase, edited))
			local ok, rebuilt = pcall(function(): string
				return normal(apply(parsedBase, Text.parse(written), library))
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
	emit = Text.emit,
	parse = Text.parse,
	store = store,
}
