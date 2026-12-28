--!strict

local Types = require "./types"
local Document = require "./document"

type Node = Types.Node
type Value = Types.Value

local function cellsIn(props: { [string]: Value }): { [string]: true }
	local found: { [string]: true } = {}
	for _, property in props do
		if property.literal ~= nil then
			Document.cellsOf(property.literal, found)
		end
	end
	return found
end

local function content(children: { Node }, keep: { [string]: true }, exclude: { [string]: true }): ({ Node }, Node?)
	local result: { Node } = {}
	local shared: Node? = nil
	for _, child in children do
		if keep[child.id] or not exclude[child.id] then
			result[#result + 1] = child
		end
		if not keep[child.id] and not exclude[child.id] then
			shared = child
		end
	end
	return result, shared
end

local function caseWrapper(base: Node, kind: string?, props: { [string]: Value }, children: { Node }): Node
	local wrapper = table.clone(base)
	wrapper.rowVariant = nil
	if kind then
		wrapper.kind = kind
	end
	wrapper.props, wrapper.children = props, children
	return wrapper
end

local function references(node: Node, visit: (string, boolean) -> (), names: { [string]: string }?)
	if names then
		names[node.id] = node.name
	end
	for _, property in node.props do
		if property.node ~= nil then
			visit(property.node, false)
		end
		for _, candidate in property.nodes or {} do
			visit(candidate, true)
		end
	end
	for _, child in node.children do
		references(child, visit, names)
	end
	if node.rowVariant then
		for _, case in node.rowVariant.cases do
			references(caseWrapper(node, nil, case.props, case.children), visit, names)
		end
	end
end

return { cellsIn = cellsIn, content = content, caseNode = caseWrapper, references = references }
