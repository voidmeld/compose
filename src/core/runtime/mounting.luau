--!strict
--!native

local Active = require "../ownership/active"
local Children = require "./children"
local Block = Children.block
local diagnostics = require "../raise"
local Host = require "../host"
local Nodes = require "../ownership/nodes"
local Owner = require "../ownership/owner"
local Reactor = require "../reactive/reactor"
local RuntimeTypes = require "./types"
local Types = require "../reactive/types"
local inspectModule: typeof(require "../ownership/inspect")? = nil

local function inspector(): typeof(require "../ownership/inspect")
	local loaded = inspectModule or require "../ownership/inspect"
	inspectModule = loaded
	return loaded
end
local inspecting = Nodes.inspecting

type Component = RuntimeTypes.Component
type Dispose = Types.Dispose
type Node = Host.Node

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

return function(host: Host.Host, reactor: Reactor.Reactor)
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

	local function mountInto(produce: () -> { Node }, target: Node, label: string): (Dispose, { Node })
		if type(target) ~= "table" and type(target) ~= "userdata" then
			local diag = diagnostics()
			return diag.raise("mount/target-not-a-node", "mount expects a host node to mount into", {
				component = label,
				actual = diag.describe(target),
				expected = "a node belonging to the host this runtime renders to",
			})
		end
		refuseAfterDispose("mount", label)
		claimTarget(target)

		local parent = Active.current()
		local isTopLevel = parent == nil
		local owner = parent or Owner.createOwner(reactor)

		if isTopLevel and inspecting.active then
			inspector().mount(owner)
			inspector().label(owner, label)
		end

		local mountPoint = Children.wholeOf(host, target)
		local ok, block = pcall(Block.mountBlock, mountPoint, owner, produce, label, nil, false)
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
			releaseInOrder(Owner.disposer(block.owner), Owner.disposer(owner))
		end)
		return orderAgainstTarget(target, detach), block.nodes
	end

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
			local finished = Block.finishSingle(host, target, owner, component, ok, node, extra)
			if parent ~= nil then
				return Owner.disposer(owner), finished
			end
			local detach = Owner.holdRoot(Owner.disposer(owner))
			return orderAgainstTarget(target, detach), finished
		end
		local label = Block.nameOf(component)
		local dispose, nodes = mountInto(function(): { Node }
			return { component() }
		end, target, label)
		return dispose, nodes[1]
	end

	return {
		mount = mount,
		state = state,
		refuseAfterDispose = refuseAfterDispose,
		claimTarget = claimTarget,
		releaseInOrder = releaseInOrder,
		orderAgainstTarget = orderAgainstTarget,
	}
end
