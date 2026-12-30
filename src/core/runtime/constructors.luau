--!strict
--!native

local Active = require "../ownership/active"
local Children = require "./children"
local CoreTypes = require "../types"
local Evaluation = require "../reactive/evaluation"
local Nodes = require "../ownership/nodes"
local Owner = require "../ownership/owner"
local Props = require "./props"
local Dynamic = Evaluation.dynamic
local diagnostics = Evaluation.diagnostics
local inspectModule: typeof(require "../ownership/inspect")? = nil

local blocksModule: typeof(require "./blocks")? = nil

local function loadBlocks(): typeof(require "./blocks")
	local loaded = blocksModule or require "./blocks"
	blocksModule = loaded
	return loaded
end

local function inspector(): typeof(require "../ownership/inspect")
	local loaded = inspectModule or require "../ownership/inspect"
	inspectModule = loaded
	return loaded
end
local applying = Props.applying
local custody = Nodes.custody
local inspecting = Evaluation.inspecting
local tracked = Nodes.tracked

local WEAK_KEYS = table.freeze { __mode = "ks" }

export type Targets = Props.Targets
type Constructor = CoreTypes.Constructor
type Node = Evaluation.HostNode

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

local function createConstructors(
	host: Evaluation.Host,
	supplied: Evaluation.Host,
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
			local heldMark = if mark == nil then #owner else Owner.heldCount(owner)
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

type Component = CoreTypes.Component
type Dispose = Evaluation.Dispose

local function releaseInOrder(first: Dispose, second: Dispose)
	local firstOk, firstErr: unknown = pcall(first)
	local secondOk, secondErr: unknown = pcall(second)
	if not firstOk then
		error(firstErr, 0)
	end
	if not secondOk then
		error(secondErr, 0)
	end
end

local function claimTarget(target: Node)
	if not Nodes.isDestructible(target) then
		Nodes.markBorrowed(target)
	end
end

local function orderAgainstTarget(target: Node, detach: Dispose): Dispose
	if not Nodes.isDestructible(target) then
		return detach
	end
	local unlink = Nodes.attachDependent(target, detach)
	return function()
		unlink()
		detach()
	end
end

local function createMounting(host: Evaluation.Host, reactor: Evaluation.Reactor)
	local render = host.render
	local state = { disposed = false }

	local function refuseAfterDispose(operation: string, label: string)
		if state.disposed then
			return diagnostics().raise("runtime/disposed", ("%s ran after runtime:dispose()"):format(operation), {
				component = label,
				contract = "a disposed runtime starts no new work",
				fix = "create a new runtime, or mount before disposing this one",
			})
		end
	end

	local mounting = {
		state = state,
		refuseAfterDispose = refuseAfterDispose,
		claimTarget = claimTarget,
		releaseInOrder = releaseInOrder,
		orderAgainstTarget = orderAgainstTarget,
	}

	local function mount(component: Component, target: Node): (Dispose, Node)
		local parent = Active.current()
		if
			not state.disposed
			and not inspecting.active
			and type(component) == "function"
			and (type(target) == "table" or type(target) == "userdata")
		then
			claimTarget(target)
			local owner = if parent ~= nil then Owner.createChild(parent) else Owner.createOwner(reactor)
			local running = Active.push(owner)
			local body: () -> ...unknown = component
			local ok, node, extra = pcall(body)
			Active.pop(owner, running)
			if ok and extra == nil and (type(node) == "table" or type(node) == "userdata") then
				local inserted, failure = pcall(render.insertChild, target, node, 1)
				if not inserted then
					Owner.dispose(owner)
					error(failure, 0)
				end
				Owner.adopt(owner, function()
					render.removeChild(target, node)
				end)
				if parent ~= nil then
					return Owner.disposer(owner), node
				end
				local detach = Owner.holdRoot(Owner.disposer(owner))
				return orderAgainstTarget(target, detach), node
			end
			if not ok then
				Owner.dispose(owner)
				error(node, 0)
			end
			local finished = loadBlocks().finishSingle(host, target, owner, component, ok, node, extra)
			if parent ~= nil then
				return Owner.disposer(owner), finished
			end
			local detach = Owner.holdRoot(Owner.disposer(owner))
			return orderAgainstTarget(target, detach), finished
		end
		local Blocks = loadBlocks()
		local dispose, nodes = Blocks.mountInto(host, reactor, mounting, function(): { Node }
			return { component() }
		end, target, Blocks.nameOf(component))
		return dispose, nodes[1]
	end

	return mount, mounting
end

return {
	inspector = inspector,
	createConstructors = createConstructors,
	createMounting = createMounting,
}
