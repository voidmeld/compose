--!strict

local Compose = require "../src/core"
local Design = require "../src/design"

export type RenderPreview = (
	document: Design.Document,
	library: Design.Library,
	use: Compose.Use
) -> (Design.Document, { [string]: Design.Resolved })

export type Placeholder = (input: string) -> unknown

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
	supplied: { [string]: Design.Literal }?,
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
	local inputs, slots = supplied, factories
	for _, input in document.contract.inputs do
		local id = input.id
		if (bound == nil or bound[id] == nil) and (supplied == nil or supplied[id] == nil) then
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
					local filled = if inputs == supplied then table.clone(supplied or {}) else assert(inputs)
					filled[id] = first
					inputs = filled
				end
			end
		end
	end
	return inputs, slots
end

return { bindings = bindings, placeholders = placeholders }
