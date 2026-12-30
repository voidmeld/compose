--!strict
--!native

local Active = require "../ownership/active"
local Children = require "./children"
local diagnostics = require "../raise"
local Dynamic = require "../dynamic"
local Host = require "../host"
local Nodes = require "../ownership/nodes"
local Owner = require "../ownership/owner"
local Props = require "./props"
local RuntimeTypes = require "./types"
local inspectModule: typeof(require "../ownership/inspect")? = nil

local function inspector(): typeof(require "../ownership/inspect")
	local loaded = inspectModule or require "../ownership/inspect"
	inspectModule = loaded
	return loaded
end
local applying = Props.applying
local custody = Nodes.custody
local inspecting = Nodes.inspecting
local tracked = Nodes.tracked

local WEAK_KEYS = table.freeze { __mode = "ks" }

type Constructor = RuntimeTypes.Constructor
type Node = Host.Node

export type Registry = {
	constructors: { [string]: Constructor },
	kinds: { [unknown]: string },
	pendingLabels: { [unknown]: string },
	destroyOwnedNode: (subject: unknown) -> (),
}

local function rollbackChildren(removeChild: (Node, Node) -> (), props: unknown, node: Node, owner: Owner.Owner)
	local entries = Dynamic.entries(props)
	local failures: { unknown } = {}
	for index = #entries, 1, -1 do
		local child = entries[index]
		if (type(child) == "table" or type(child) == "userdata") and Nodes.belongsTo(child, owner) then
			local ok, failure: unknown = pcall(removeChild, node, child)
			if not ok then
				table.insert(failures, failure)
			end
		end
	end
	Owner.raiseAll(failures)
end

return function(
	host: Host.Host,
	supplied: Host.Host,
	targets: Props.Targets,
	requireOwner: (operation: string) -> Owner.Owner
): Registry
	local render = host.render

	local function destroyOwnedNode(subject: unknown)
		if type(subject) ~= "table" and type(subject) ~= "userdata" then
			return diagnostics().raise("host/node-not-a-reference", "owned node is not a reference", {})
		end
		local node = subject
		if not Nodes.isDestructible(node) then
			Props.detach(host, node)
			return
		end
		Props.forget(node)
		if tracked.dependents == 0 then
			render.destroyNode(node)
			Nodes.forget(node)
			return
		end
		local ok, err: unknown = pcall(Nodes.releaseDependents, node)
		render.destroyNode(node)
		Nodes.forget(node)
		if not ok then
			error(err, 0)
		end
	end

	local constructorKinds: { [unknown]: string } = {}
	local pendingLabel: { [unknown]: string } = {}

	setmetatable(constructorKinds, WEAK_KEYS)
	setmetatable(pendingLabel, WEAK_KEYS)

	local function buildConstructor(kind: string)
		if type(kind) ~= "string" then
			local diag = diagnostics()
			return diag.raise("mount/kind-not-a-string", "create expects a node kind", {
				actual = diag.describe(kind),
				expected = 'a string the host understands, e.g. "Frame"',
			})
		end

		local operation = ("create(%q)"):format(kind)

		local function applyBuild(label: string?, props: unknown, node: Node, owner: Owner.Owner)
			assert(type(props) == "table")
			local entries = Dynamic.entries(props)
			if label ~= nil then
				Nodes.label(node, label)
				local naming = supplied.naming
				if naming ~= nil then
					applying.key = "<name>"
					naming.setName(node, label)
					applying.key = nil
				end
			end
			if next(props) ~= nil then
				Props.apply(supplied, targets, node, props, owner, true)
			end

			local childCount = #entries
			if childCount == 0 then
				return
			end

			applying.key = nil
			local list: Children.ChildList? = nil
			local staticSlot = 0
			local staticChildren: { Node }? = nil
			local surveyed = false
			local foreign: { [unknown]: true }? = nil
			local ownerToken = owner.nodeToken
			for index = 1, childCount do
				local child = entries[index]
				if type(child) == "table" or type(child) == "userdata" then
					local ownedDestructible: boolean?
					if ownerToken ~= nil and custody[child] == ownerToken then
						ownedDestructible = true
					else
						ownedDestructible = Nodes.isOwnedDestructible(child, ownerToken)
					end
					if ownedDestructible == nil then
						if not surveyed then
							surveyed = true
							foreign = Nodes.foreignLeaves(entries, index, owner)
						end
						ownedDestructible = foreign == nil or foreign[child] == nil
					end
					if not ownedDestructible then
						local attached = staticChildren
						if attached == nil then
							local children: { Node } = {}
							attached = children
							staticChildren = children
							Nodes.protect(node)
							Owner.adopt(owner, function()
								local failures: { unknown } = {}
								for at = #children, 1, -1 do
									local ok, failure: unknown = pcall(supplied.render.removeChild, node, children[at])
									if not ok then
										table.insert(failures, failure)
									end
								end
								Owner.raiseAll(failures)
							end)
						end
						table.insert(assert(attached), child)
					end
					if list == nil then
						supplied.render.insertChild(node, child, index)
					else
						if staticSlot == 0 then
							staticSlot = Children.addSlot(list)
						end
						Children.insertStatic(list, staticSlot, child)
					end
				elseif type(child) == "function" and constructorKinds[child] == nil then
					Nodes.protect(node)
					local current: Children.ChildList = list or Children.createList(host, node, supplied)
					if list == nil then
						if index > 1 then
							current[1] = index - 1
							current.total = index - 1
						end
						list = current
					end
					staticSlot = 0
					local slot = Children.addSlot(current)
					child(Children.mountPointFor(current, slot))
				elseif constructorKinds[child] ~= nil then
					return diagnostics().raise(
						"mount/constructor-not-applied",
						"a child is a constructor that was never given props",
						{
							kind = kind,
							index = index,
							childKind = constructorKinds[child],
							label = pendingLabel[child],
							contract = "a constructor builds a node only once it is called with props",
							fix = if pendingLabel[child] ~= nil
								then ("supply a props table with %s %q {} or %s(expression) {} for a computed name"):format(
									constructorKinds[child],
									pendingLabel[child],
									constructorKinds[child]
								)
								else ("write %s {} -- an empty table is fine"):format(constructorKinds[child]),
						}
					)
				else
					local diag = diagnostics()
					return diag.raise("mount/not-a-child", "a child is neither a node nor a directive", {
						kind = kind,
						index = index,
						actual = diag.describe(child),
						expected = "a node, or a directive such as show(...) or keyed(...)",
					})
				end
			end
		end
		local function build(label: string?, props: unknown): Node
			if type(props) ~= "table" then
				local diag = diagnostics()
				return diag.raise("props/not-a-table", ("create(%q) expects a props table"):format(kind), {
					kind = kind,
					label = label,
					actual = diag.describe(props),
					expected = "a table of properties, with children in its array part",
				})
			end

			local resolved, top = Active.resolve()
			local owner = if resolved ~= nil then resolved else requireOwner(operation)
			local mark = owner.head
			local heldMark = Owner.heldCount(owner)
			local node = render.createNode(kind)
			local token = owner.nodeToken or Nodes.ownerToken()
			owner.nodeToken = token
			local nodeType = type(node)
			if nodeType == "table" or nodeType == "userdata" then
				custody[node] = token
			else
				Nodes.markOwned(node, token)
			end
			Owner.holdSubject(owner, destroyOwnedNode, node)
			if inspecting.active then
				inspector().node(owner, node, "owned")
				Nodes.chargeToOwner(owner, node, "owned")
			end

			local savedKey = applying.key
			applying.key = nil
			local running = if top then nil else Active.push(owner)
			local ok, err: unknown = pcall(applyBuild, label, props, node, owner)
			if running ~= nil then
				Active.pop(owner, running)
			end
			if not ok then
				local released, cleanup: unknown =
					pcall(rollbackChildren, supplied.render.removeChild, props, node, owner)
				Owner.rollbackTo(owner, mark)
				Owner.rollbackHeld(owner, heldMark)
				local key = applying.key
				applying.key = savedKey
				if not released then
					Owner.raiseAll { err, cleanup }
				end
				if key ~= nil then
					error(("%s\n  while applying: %s.%s"):format(tostring(err), kind, tostring(key)), 0)
				end
				error(err, 0)
			end
			applying.key = savedKey

			return node
		end

		local function constructor(props: unknown, label: string?): Node | ((props: unknown) -> Node)
			if type(props) == "string" then
				local function labelled(properties: unknown): Node
					return build(props, properties)
				end
				constructorKinds[labelled] = kind
				pendingLabel[labelled] = props
				return labelled
			end
			return build(label, props)
		end
		constructorKinds[constructor] = kind
		return constructor
	end

	local constructors: { [string]: Constructor } = {}
	setmetatable(constructors, {
		__index = function(self, kind: string)
			local constructor = buildConstructor(kind)
			rawset(self, kind, constructor)
			return constructor
		end,
	})

	return {
		constructors = constructors,
		kinds = constructorKinds,
		pendingLabels = pendingLabel,
		destroyOwnedNode = destroyOwnedNode,
	}
end
