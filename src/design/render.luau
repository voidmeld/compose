--!strict

local Core = require "../core"
local Document = require "./document"
local Resolve = require "./render-resolve"
local Tree = require "./tree"
local Types = require "./types"

local importsModule: typeof(require "./imports")? = nil

type ReadOnlyValue<T> = Core.ReadOnlyValue<T>
type Use = Core.Use
type Literal = Types.Literal
type Row = Types.Row
type Resolved = Types.Resolved

export type Context = Types.RenderContext

local function rowsOf(value: Literal?): { Row }
	local rows: { Row } = {}
	if type(value) == "table" then
		for _, item in value do
			if type(item) == "table" then
				table.insert(rows, item)
			end
		end
	end
	return rows
end

local render: (Types.Document, Types.Library, Context?) -> unknown
render = function(value: Types.Document, library: Types.Library, context: Context?): unknown
	local options: Context = context or {}
	local supplied: { [string]: Literal } = options.inputs or {}
	local scope: Resolve.Scope = {
		bindings = options.bindings or {},
		inputs = {},
		outputs = options.outputs or {},
		slots = options.slots or {},
		states = {},
		players = {},
		references = {},
		names = {},
		token = options.token,
		resolveToken = options.resolveToken,
	}
	local bindings, inputs, states = scope.bindings, scope.inputs, scope.states
	local players, references = scope.players, scope.references
	local variant = value.rootVariant
	if variant then
		local declared = assert(Document.input(value, variant.input))
		local binding = bindings[variant.input]
		assert(binding == nil or binding.readable == nil, "A root variant needs a static enum binding")
		local selected = if binding
			then binding.value or binding.literal
			else supplied[variant.input] or declared.preview
		assert(
			type(selected) == "string" and table.find(assert(declared.options), selected) ~= nil,
			"A root variant needs an enum option"
		)
		local chosen = selected == variant.value
		value = table.clone(value)
		value.root = table.clone(value.root)
		if variant.children == nil then
			local primary, alternate = Tree.cellsIn(value.root.props), Tree.cellsIn(variant.props)
			value.root.children = Tree.content(
				value.root.children,
				if chosen then alternate else primary,
				if chosen then primary else alternate
			)
		end
		if chosen then
			value.root.kind, value.root.props, value.root.children =
				variant.kind, variant.props, variant.children or value.root.children
		end
	end
	local live = options.bindings ~= nil
	for _, input in value.contract.inputs do
		local override = supplied[input.id]
		inputs[input.id] = if override ~= nil then override else input.preview
	end
	for _, entry in value.state or {} do
		states[entry.id] = Core.cell<<Literal?>>(entry.initial)
	end
	local sequences, sequencing = value.sequences, library.sequence
	local playing = if sequencing then sequencing.build else nil
	if sequences ~= nil and playing ~= nil then
		local called: { [string]: () -> () } = {}
		for _, output in value.contract.outputs do
			called[output.id] = function()
				Resolve.call(scope, output.id, {})
			end
		end
		for _, sequence in sequences do
			players[sequence.id] = playing(sequence, states, called)
		end
	end
	if options.players then
		options.players(players)
	end
	local function conditionValue(id: string, item: ReadOnlyValue<Row>?, use: Use?): Literal?
		local row = if item then Resolve.readCell(item, use) else nil
		if Document.input(value, id) == nil and row ~= nil and row[id] ~= nil then
			return row[id]
		end
		local held = states[id]
		return if held ~= nil then Resolve.readCell(held, use) else Resolve.inputValue(scope, id, use)
	end
	local function truthy(node: Types.Node, id: string, item: ReadOnlyValue<Row>?, use: Use?): boolean
		local current = conditionValue(id, item, use)
		local chosen = node.whenIs
		if chosen ~= nil then
			return type(current) == "string" and table.find(chosen, current) ~= nil
		end
		return current == true
	end
	local function listFrom(from: string, item: ReadOnlyValue<Row>?, use: Use?): { Row }
		local binding = bindings[from]
		local rows = if binding then binding.rows else nil
		if rows ~= nil then
			return Resolve.readCell(rows, use)
		end
		if Document.input(value, from) == nil and item ~= nil then
			local selected = string.match(from, "^[%w]+%.([%w_]+)$") or from
			return rowsOf(Resolve.readCell(item, use)[selected])
		end
		return rowsOf(Resolve.inputValue(scope, from, use))
	end
	local function ensureRef(id: string)
		if references[id] == nil then
			references[id] = Core.cell<<unknown>>(nil)
		end
	end
	Tree.references(value.root, ensureRef, scope.names)
	local build: (node: Types.Node, item: ReadOnlyValue<Row>?) -> unknown
	local resolve = Resolve.create(scope, function(node: Types.Node, item: ReadOnlyValue<Row>?): unknown
		return build(node, item)
	end)
	local function structuralBuild(node: Types.Node, item: ReadOnlyValue<Row>?): Core.Node
		local built = build(node, item)
		assert(type(built) == "table" or type(built) == "userdata", `Design kind {node.kind} did not build a node`)
		return built
	end
	build = function(node: Types.Node, item: ReadOnlyValue<Row>?): unknown
		if options.exclude and options.exclude(node) then
			return nil
		end
		if node.slot then
			local binding = bindings[node.slot]
			local factory = if binding then binding.slot else scope.slots[node.slot]
			assert(
				factory ~= nil or not assert(Document.input(value, node.slot)).required,
				"A required slot child needs a factory"
			)
			return if factory then factory() else nil
		end
		if node.rowVariant then
			local selected = assert(item, "Row variants need an item"):peek()[node.rowVariant.item]
			for _, case in node.rowVariant.cases do
				if selected == case.value then
					node = table.clone(node)
					node.kind, node.props, node.children = case.kind, case.props, case.children
					break
				end
			end
		end
		local kind = assert(library.kinds[node.kind], `Unknown {library.name} kind {node.kind}`)
		local props: { [string]: Resolved } = {}
		local cells: { [string]: true } = {}
		for key, property in node.props do
			local resolved = resolve(property, item, node, kind.fields[key])
			local role, readable = property.motion, resolved.readable
			local animate = if library.motion then library.motion.animate else nil
			if role ~= nil and readable ~= nil and animate ~= nil then
				resolved.readable = animate(readable, role)
			end
			props[key] = resolved
			local literal = property.literal
			if literal ~= nil then
				Document.cellsOf(literal, cells)
			end
		end
		local content: { Types.Node } = {}
		for _, child in node.children do
			if not cells[child.id] then
				table.insert(content, child)
			end
		end
		local children: { unknown } = {}
		local function append(child: Types.Node)
			local condition = child.when
			if condition ~= nil and live then
				table.insert(
					children,
					Core.show(function(use: Use): boolean
						return truthy(child, condition, item, use)
					end, function(): Core.Node
						return structuralBuild(child, item)
					end)
				)
			elseif condition == nil or truthy(child, condition, item, nil) then
				table.insert(children, build(child, item))
			end
		end
		local bind, template = node.bind, content[1]
		if kind.children == "slot" then
			if template then
				props[assert(kind.slot, `{node.kind} names no content property`)] = {
					slot = function(): unknown
						return build(template, item)
					end,
				}
			end
		elseif kind.children == "template" then
			if bind then
				local rows: ReadOnlyValue<{ Row }> = if live
					then Core.formula(function(use: Use): { Row }
						return listFrom(bind.from, item, use)
					end)
					else Core.cell(listFrom(bind.from, item, nil))
				props[assert(kind.source, `{node.kind} names no list property`)] = { rows = rows, key = bind.key }
			end
			if kind.template == nil then
				for _, child in content do
					append(child)
				end
			elseif template and (bind or kind.iteration) then
				local rowId = if bind then bind.row or template.id else template.id
				local rowNode = template
				for _, child in content do
					if child.id == rowId then
						rowNode = child
					elseif bind then
						append(child)
					end
				end
				props[assert(kind.template)] = {
					template = function(row: ReadOnlyValue<Row>): unknown
						return build(rowNode, row)
					end,
				}
			end
		elseif bind and template then
			local rowId = bind.row or template.id
			for _, child in content do
				if child.id == rowId then
					if live then
						table.insert(
							children,
							Core.keyed {
								from = function(use: Use): { Row }
									return listFrom(bind.from, item, use)
								end,
								key = function(row: Row): Literal
									local key = row[bind.key]
									assert(key ~= nil, `A row needs key {bind.key}`)
									return key
								end,
								render = function(row: ReadOnlyValue<Row>): Core.Node
									return structuralBuild(child, row)
								end,
							}
						)
					else
						for _, row in listFrom(bind.from, item, nil) do
							table.insert(children, build(child, Core.cell(row)))
						end
					end
				else
					append(child)
				end
			end
		else
			for _, child in content do
				append(child)
			end
		end
		local named = node.name
		local nameInput = node.nameInput
		if nameInput ~= nil then
			local supplied = Resolve.inputValue(scope, nameInput, nil)
			if type(supplied) == "string" and supplied ~= "" then
				named = supplied
			end
		end
		local nameField = node.nameField
		if nameField ~= nil and item ~= nil then
			local field = item:peek()[nameField]
			if field ~= nil then
				named = tostring(field)
			end
		end
		local built: unknown
		if kind.design then
			local imported = kind.design
			local Imports = importsModule or require "./imports"
			importsModule = Imports
			local nested = Imports.read(imported, options.use)
			local called: { [string]: (args: { Literal }) -> () } = {}
			for _, output in nested.contract.outputs do
				local binding = props[output.id]
				local callback = if binding then binding.callback else nil
				if callback then
					called[output.id] = function(args: { Literal })
						callback(table.unpack(args))
					end
				end
			end
			props[imported.nameInput] = { literal = named }
			local nestedContext: Context = {
				use = options.use,
				bindings = props,
				outputs = called,
				token = options.token,
				resolveToken = options.resolveToken,
				exclude = options.exclude,
			}
			built = render(nested, imported.library, nestedContext)
		else
			built = kind.build(props, children, named)
		end
		local tags, tagging = node.tags, library.tags
		if tags ~= nil and tagging ~= nil then
			tagging.apply(built, tags)
		end
		if node.tagBinding and tagging then
			local resolved = resolve(node.tagBinding, item, node, nil)
			local function apply(current: unknown)
				local tags: { string } = {}
				if type(current) == "string" then
					table.insert(tags, current)
				elseif type(current) == "table" then
					for _, tag in current do
						assert(type(tag) == "string", "Bound tags contain text")
						table.insert(tags, tag)
					end
				end
				tagging.apply(built, tags)
			end
			local readable = resolved.readable
			if readable and live then
				Core.watch(function(use: Use)
					apply(use(readable))
				end)
			else
				apply(
					if readable
						then readable:peek()
						elseif resolved.value ~= nil then resolved.value
						else resolved.literal
				)
			end
		end
		local captured = references[node.id]
		if captured ~= nil then
			captured:set(built)
		end
		if options.decorate then
			options.decorate(node, built)
		end
		return built
	end
	local root = build(value.root, nil)
	for _, sequence in sequences or {} do
		local player = players[sequence.id]
		if sequence.autoplay and player then
			player.play()
		end
	end
	return root
end

return render
