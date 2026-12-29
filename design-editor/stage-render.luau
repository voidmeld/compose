--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local UI = require "./ui"

export type RenderPreview = (
	document: Design.Document,
	library: Design.Library,
	use: Compose.Use
) -> (Design.Document, { [string]: Design.Resolved })

type Placeholder = (input: string) -> unknown

export type Context = {
	renderPreview: RenderPreview?,
	token: ((name: string) -> Design.Literal)?,
	resolveToken: ((name: string) -> Design.Resolved)?,
	bindings: { [string]: Design.Resolved }?,
	outputs: { [string]: (args: { Design.Literal }) -> () }?,
	slots: { [string]: () -> unknown }?,
}
export type Surface = {
	nodes: { [string]: Compose.Node },
	zoom: Compose.Value<number>,
	fit: () -> (),
	zoomTo: (scale: number, around: UI.Point?) -> (),
	pan: (offset: UI.Point) -> (),
	play: (sequence: string) -> (),
	dispose: () -> (),
}
export type Options = Context & { library: Design.Library, readOnly: boolean? }

local ATTRIBUTE = "ComposeDesignNode"

local function bindings(
	document: Design.Document,
	supplied: { [string]: Design.Resolved }?,
	use: Compose.Use
): { [string]: Design.Resolved }?
	if supplied == nil then
		return nil
	end
	local resolved = table.clone(supplied)
	for _, input in document.contract.inputs do
		local binding = supplied[input.id]
		if input.kind == "value" and binding then
			if binding.readable then
				resolved[input.id] = { literal = use(binding.readable) }
			elseif binding.rows then
				local rows: Design.Row = {}
				for index, row in use(binding.rows) do
					rows[index] = row
				end
				resolved[input.id] = { literal = rows }
			end
		end
	end
	return resolved
end

local function placeholders(
	document: Design.Document,
	bound: { [string]: Design.Resolved }?,
	factories: { [string]: () -> unknown }?,
	placeholder: Placeholder
): ({ [string]: Design.Literal }?, { [string]: () -> unknown }?)
	local names: { [string]: string } = {}
	local shown: { [string]: true } = {}
	local followed: { [string]: { string } } = {}
	local function read(props: { [string]: Design.Value })
		for _, property in props do
			local source, nodes = property.nodeFrom, property.nodes
			if source ~= nil and nodes ~= nil then
				local list = followed[source] or {}
				followed[source] = list
				for _, candidate in nodes do
					table.insert(list, candidate)
				end
			end
		end
	end
	local function visit(node: Design.Node, hidden: boolean)
		hidden = hidden or node.hidden == true
		names[node.id] = node.name
		if not hidden then
			shown[node.id] = true
		end
		read(node.props)
		for _, child in node.children do
			visit(child, hidden)
		end
		local variant = node.rowVariant
		if variant then
			for _, case in variant.cases do
				read(case.props)
				for _, child in case.children do
					visit(child, hidden)
				end
			end
		end
	end
	visit(document.root, false)
	local rootVariant = document.rootVariant
	if rootVariant then
		read(rootVariant.props)
		for _, child in rootVariant.children or {} do
			visit(child, document.root.hidden == true)
		end
	end
	local inputs: { [string]: Design.Literal }? = nil
	local slots = factories
	for _, input in document.contract.inputs do
		local id = input.id
		if bound == nil or bound[id] == nil then
			if input.type == "slot" and input.required and (factories == nil or factories[id] == nil) then
				local filled = if slots == factories then table.clone(factories or {}) else assert(slots)
				filled[id] = function(): unknown
					return placeholder(id)
				end
				slots = filled
			end
			local candidates = followed[id]
			if candidates ~= nil then
				local preview = input.preview
				local first: string? = nil
				local named = false
				for _, candidate in candidates do
					if shown[candidate] then
						first = first or names[candidate]
						named = named or names[candidate] == preview
					end
				end
				if not named and first ~= nil then
					local filled: { [string]: Design.Literal } = inputs or {}
					filled[id] = first
					inputs = filled
				end
			end
		end
	end
	return inputs, slots
end

return function(ui: UI.UI, options: Options, class: string, placeholder: Placeholder)
	local nodes: { [string]: Compose.Node } = {}
	local players: { [string]: Design.Player } = {}
	local release: (() -> ())? = nil
	local function stop()
		if release then
			release()
		end
	end
	return {
		nodes = nodes,
		stop = stop,
		clear = function()
			stop()
			table.clear(nodes)
		end,
		hold = function(stopRender: () -> ())
			release = stopRender
		end,
		attribute = ATTRIBUTE,
		play = function(sequence: string)
			assert(players[sequence], "Unknown Design sequence").play()
		end,
		render = function(value: Design.Document, use: Compose.Use): unknown
			local library = options.library
			local preview, bound = value, options.bindings
			if options.renderPreview then
				preview, bound = options.renderPreview(value, library, use)
			end
			local inputs, slots = placeholders(preview, bound, options.slots, placeholder)
			return Design.render(preview, library, {
				use = use,
				exclude = function(node: Design.Node): boolean
					return node.hidden == true
				end,
				inputs = inputs,
				bindings = bindings(preview, bound, use),
				outputs = options.outputs,
				slots = slots,
				token = options.token,
				resolveToken = options.resolveToken,
				players = function(made: { [string]: Design.Player })
					players = made
				end,
				decorate = function(node: Design.Node, subject: unknown)
					local built = ui.node(subject)
					if ui.isA(built, class) then
						ui.runtime.decorate(built, { Attributes = { [ATTRIBUTE] = node.id } })
						nodes[node.id] = built
					end
				end,
			})
		end,
	}
end
