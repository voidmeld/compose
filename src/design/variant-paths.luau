--!strict

local Copies = require "./document-copy"
local Tree = require "./tree"
local Types = require "./types"

type Node = Types.Node
type Value = Types.Value
type Literal = Types.Literal
type VariantFields = Types.VariantFields

export type Rewrite = Tree.Identify

local SCHEMA: "compose-design-variant/1" = "compose-design-variant/1"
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
local plain = erase<<(value: unknown) -> Literal?>>(identity)
local open = erase<<(value: unknown) -> { [string]: unknown }>>(identity)

local function same(a: unknown, b: unknown): boolean
	return Tree.equalLiteral(plain(a), plain(b))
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

return {
	SCHEMA = SCHEMA,
	NODE_KEYS = NODE_KEYS,
	below = below,
	index = index,
	rewriteValue = rewriteValue,
	rewriteNode = rewriteNode,
	rewriteRowVariant = rewriteRowVariant,
	rewriteRootVariant = rewriteRootVariant,
	erase = erase,
	identity = identity,
	plain = plain,
	open = open,
	same = same,
	above = above,
	signature = signature,
}
