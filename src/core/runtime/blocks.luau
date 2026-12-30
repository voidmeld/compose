--!strict

local Active = require "../ownership/active"
local Children = require "./children"
local Evaluation = require "../reactive/evaluation"
local Owner = require "../ownership/owner"
local Dynamic = Evaluation.dynamic
local diagnostics = Evaluation.diagnostics
local builderHint = Children.builderHint
local wholeOf = Children.wholeOf

type Node = Evaluation.HostNode
type MountPoint = Children.MountPoint

export type Block = {
	nodes: { Node },
	owner: Owner.Owner,
}

type Hooks = {
	refuseAfterDispose: (operation: string, label: string) -> (),
	claimTarget: (target: Node) -> (),
	releaseInOrder: (first: Evaluation.Dispose, second: Evaluation.Dispose) -> (),
	orderAgainstTarget: (target: Node, detach: Evaluation.Dispose) -> Evaluation.Dispose,
}

local function nameOf<A..., R...>(component: (A...) -> R...): string
	if type(component) ~= "function" then
		return "<not a component>"
	end
	local name = debug.info(component, "n")
	if name ~= "" then
		return name
	end
	return "<anonymous component>"
end

local function listOf(produced: unknown): { Node }?
	if type(produced) ~= "table" then
		return nil
	end
	return Dynamic.nodeList(produced)
end

local function requireNodes(produced: unknown, label: string): { Node }
	local nodes = listOf(produced)
	if nodes == nil then
		local diag = diagnostics()
		return diag.raise("mount/not-a-node-list", "a component returned something that is not a list of nodes", {
			component = label,
			actual = diag.describe(produced),
			expected = "a node, or an array of nodes",
		})
	end
	for index, node in nodes do
		if type(node) ~= "table" and type(node) ~= "userdata" then
			local diag = diagnostics()
			return diag.raise("mount/not-a-node", "a component returned something that is not a node", {
				component = label,
				index = index,
				actual = diag.describe(node),
				expected = "a node created through runtime.create, or adopted from the host",
				fix = builderHint(node),
			})
		end
	end
	return nodes
end

local function releaseNodes(mountPoint: MountPoint, nodes: { Node })
	for index = #nodes, 1, -1 do
		mountPoint.remove(nodes[index])
	end
end

local inserted = 0

local function insertAll(mountPoint: MountPoint, built: { Node }, at: number?)
	local base = if at ~= nil then at else mountPoint.count() + 1
	for index, node in built do
		mountPoint.insert(node, base + index - 1)
		inserted = index
	end
end

local function validNodes(produced: unknown): { Node }?
	local nodes = listOf(produced)
	if nodes == nil then
		return nil
	end
	for _, node in nodes do
		local kind = type(node)
		if kind ~= "table" and kind ~= "userdata" then
			return nil
		end
	end
	return nodes
end

local function place(
	mountPoint: MountPoint,
	owner: Owner.Owner,
	ok: boolean,
	produced: unknown,
	label: string,
	at: number?,
	detached: boolean?
): { Node }
	if not ok then
		Owner.dispose(owner)
		error(produced, 0)
	end
	local built = validNodes(produced)
	if built == nil then
		local _, failure = pcall(requireNodes, produced, label)
		Owner.dispose(owner)
		error(failure, 0)
	end

	local outer = inserted
	inserted = 0
	local insertOk, insertErr: unknown = pcall(insertAll, mountPoint, built, at)
	local count = inserted
	inserted = outer
	if not insertOk then
		for index = count, 1, -1 do
			pcall(mountPoint.remove, built[index])
		end
		Owner.dispose(owner)
		error(insertErr, 0)
	end

	if not detached then
		Owner.adopt(owner, function()
			releaseNodes(mountPoint, built)
		end)
	end
	return built
end

local function mountBlock(
	mountPoint: MountPoint,
	parentOwner: Owner.Owner,
	produce: () -> { read [number]: Node },
	label: string,
	at: number?,
	detached: boolean?
): Block
	local owner = Owner.createChild(parentOwner)
	local running = Active.push(owner)
	local ok, produced = pcall(produce)
	Active.pop(owner, running)
	return { nodes = place(mountPoint, owner, ok, produced, label, at, detached), owner = owner }
end

local function rowOutputs(ok: boolean, first: unknown, ...: unknown): (boolean, unknown, { unknown }?)
	if first ~= nil and select("#", ...) == 0 then
		return ok, first, nil
	end
	return ok, nil, { first, ... }
end

local function mountRows<A, B>(
	mountPoint: MountPoint,
	parentOwner: Owner.Owner,
	render: (A, B) -> Node,
	first: A,
	second: B,
	label: string
): (Node?, Owner.Owner)
	local owner = Owner.createChild(parentOwner)
	local running = Active.push(owner)
	local ok, node, nodes = rowOutputs(pcall(render, first, second))
	Active.pop(owner, running)
	if nodes ~= nil or not ok then
		place(mountPoint, owner, ok, if ok then nodes else node, label, nil, nil)
	elseif type(node) == "table" or type(node) == "userdata" then
		local inserted, failure = pcall(mountPoint.insert, node, nil)
		if not inserted then
			Owner.dispose(owner)
			error(failure, 0)
		end
		return node, owner
	else
		place(mountPoint, owner, true, { node }, label, nil, nil)
	end
	return nil, owner
end

local function finishSingle(
	host: Evaluation.Host,
	target: Node,
	owner: Owner.Owner,
	component: () -> ...unknown,
	ok: boolean,
	...: unknown
): Node
	local ran, node, nodes = rowOutputs(ok, ...)
	local built =
		place(wholeOf(host, target), owner, ran, if ran then nodes or { node } else node, nameOf(component), nil, nil)
	return built[1]
end

local function mountInto(
	host: Evaluation.Host,
	reactor: Evaluation.Reactor,
	hooks: Hooks,
	produce: () -> { Node },
	target: Node,
	label: string
): (Evaluation.Dispose, { Node })
	if type(target) ~= "table" and type(target) ~= "userdata" then
		local diag = diagnostics()
		return diag.raise("mount/target-not-a-node", "mount expects a host node to mount into", {
			component = label,
			actual = diag.describe(target),
			expected = "a node belonging to the host this runtime renders to",
		})
	end
	hooks.refuseAfterDispose("mount", label)
	hooks.claimTarget(target)

	local parent = Active.current()
	local isTopLevel = parent == nil
	local owner = parent or Owner.createOwner(reactor)

	if isTopLevel and Evaluation.inspecting.active then
		local inspect = require "../ownership/inspect"
		inspect.mount(owner)
		inspect.label(owner, label)
	end

	local mountPoint = Children.wholeOf(host, target)
	local ok, block = pcall(mountBlock, mountPoint, owner, produce, label, nil, false)
	if not ok then
		if isTopLevel then
			Owner.dispose(owner)
		end
		error(block, 0)
	end

	if not isTopLevel then
		return Owner.disposer(block.owner), block.nodes
	end

	local detach = Owner.holdRoot(function()
		hooks.releaseInOrder(Owner.disposer(block.owner), Owner.disposer(owner))
	end)
	return hooks.orderAgainstTarget(target, detach), block.nodes
end
return {
	mountBlock = mountBlock,
	mountRows = mountRows,
	finishSingle = finishSingle,
	nameOf = nameOf,
	requireNodes = requireNodes,
	mountInto = mountInto,
}
