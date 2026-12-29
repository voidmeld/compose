--!strict

local equalList = require "./equal-list"
local Types = require "./types"

type Node = Types.Node
type Value = Types.Value
type Literal = Types.Literal

export type Rewrite = (id: string) -> string?
export type Identify = (id: string) -> string

local function visit(node: Node, enter: (Node) -> ())
	enter(node)
	for _, child in node.children do
		visit(child, enter)
	end
	if node.rowVariant then
		for _, case in node.rowVariant.cases do
			for _, child in case.children do
				visit(child, enter)
			end
		end
	end
end

local function visitProps(node: Node, enter: (Value) -> ())
	visit(node, function(current: Node)
		for _, property in current.props do
			enter(property)
		end
		if current.rowVariant then
			for _, case in current.rowVariant.cases do
				for _, property in case.props do
					enter(property)
				end
			end
		end
	end)
end

local function cellsOf(current: Literal, found: { [string]: true }): { [string]: true }
	if type(current) == "table" then
		local template = current["$template"]
		if type(template) == "string" then
			found[template] = true
		else
			for _, item in current do
				cellsOf(item, found)
			end
		end
	end
	return found
end

local function cellsIn(props: { [string]: Value }): { [string]: true }
	local found: { [string]: true } = {}
	for _, property in props do
		if property.literal ~= nil then
			cellsOf(property.literal, found)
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

local function caseNode(base: Node, kind: string?, props: { [string]: Value }, children: { Node }): Node
	local wrapper = table.clone(base)
	wrapper.rowVariant = nil
	wrapper.kind = kind or base.kind
	wrapper.props, wrapper.children = props, children
	return wrapper
end

local function references(node: Node, enter: (string, boolean) -> (), names: { [string]: string }?)
	if names then
		visit(node, function(current: Node)
			names[current.id] = current.name
		end)
	end
	visitProps(node, function(property: Value)
		if property.node ~= nil then
			enter(property.node, false)
		end
		for _, candidate in property.nodes or {} do
			enter(candidate, true)
		end
	end)
end

local function mapLiteral(value: Literal, rewrite: Rewrite): Literal
	if type(value) ~= "table" then
		return value
	end
	local mapped: { [string | number]: Literal } = {}
	for key, item in value do
		mapped[key] = if key == "$template" and type(item) == "string" then rewrite(item) else mapLiteral(item, rewrite)
	end
	return mapped
end

local function rewriteValue(value: Value, rewrite: Rewrite)
	if value.literal ~= nil then
		value.literal = mapLiteral(value.literal, rewrite)
	end
	if value.node ~= nil then
		value.node = rewrite(value.node)
	end
	local candidates = value.nodes
	if candidates then
		for index, candidate in candidates do
			candidates[index] = rewrite(candidate) or candidate
		end
	end
end

local rewriteIds: (node: Node, rewrite: Rewrite, identify: Identify?) -> ()

local function rewriteContent(props: { [string]: Value }, children: { Node }, rewrite: Rewrite, identify: Identify?)
	for _, property in props do
		rewriteValue(property, rewrite)
	end
	for _, child in children do
		rewriteIds(child, rewrite, identify)
	end
end

local function rewriteCases(variant: Types.RowVariant, rewrite: Rewrite, identify: Identify?)
	for _, case in variant.cases do
		rewriteContent(case.props, case.children, rewrite, identify)
	end
end

rewriteIds = function(node: Node, rewrite: Rewrite, identify: Identify?)
	if identify then
		node.id = identify(node.id)
	end
	rewriteContent(node.props, node.children, rewrite, identify)
	local bind = node.bind
	if bind and bind.row then
		bind.row = rewrite(bind.row)
	end
	if node.rowVariant then
		rewriteCases(node.rowVariant, rewrite, identify)
	end
end

local function equalLiteral(left: Literal?, right: Literal?): boolean
	if left == right then
		return true
	elseif type(left) ~= "table" or type(right) ~= "table" then
		return false
	end
	for key, value in left do
		if not equalLiteral(value, right[key]) then
			return false
		end
	end
	for key in right do
		if left[key] == nil then
			return false
		end
	end
	return true
end

local function equalValue(left: Value?, right: Value?): boolean
	if left == nil or right == nil then
		return left == right
	end
	return equalLiteral(left.literal, right.literal)
		and left.input == right.input
		and left.item == right.item
		and left.output == right.output
		and left.node == right.node
		and left.nodeFrom == right.nodeFrom
		and left.token == right.token
		and left.state == right.state
		and left.motion == right.motion
		and left.play == right.play
		and equalList(left.fields, right.fields)
		and equalList(left.nodes, right.nodes)
		and equalList(left.args, right.args, equalLiteral)
end

return {
	visit = visit,
	visitProps = visitProps,
	cellsOf = cellsOf,
	cellsIn = cellsIn,
	content = content,
	caseNode = caseNode,
	references = references,
	mapLiteral = mapLiteral,
	rewriteValue = rewriteValue,
	rewriteIds = rewriteIds,
	rewriteContent = rewriteContent,
	rewriteCases = rewriteCases,
	equalLiteral = equalLiteral,
	equalValue = equalValue,
}
