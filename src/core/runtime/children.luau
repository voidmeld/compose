--!strict
--!native

local Active = require "../ownership/active"
local Evaluation = require "../reactive/evaluation"
local Owner = require "../ownership/owner"
local diagnostics = Evaluation.diagnostics

type Node = Evaluation.HostNode

export type ChildList = {
	host: Evaluation.Host,
	direct: Evaluation.Host,
	parent: Node,
	[number]: number,

	total: number,
}

export type MountPoint = Evaluation.MountPoint

export type Directive = Evaluation.Directive

local function createList(host: Evaluation.Host, parent: Node, direct: Evaluation.Host?): ChildList
	return { host = host, direct = direct or host, parent = parent, total = 0 }
end

local function addSlot(list: ChildList): number
	local index = #list + 1
	list[index] = 0
	return index
end

local function baseOf(list: ChildList, slot: number): number
	local base = 0
	for index = 1, slot - 1 do
		base += list[index]
	end
	return base
end

local function refuse(key: string, how: string): never
	return diagnostics().raise(
		"structure/not-a-mount-point",
		("a directive %s %q on its mount point"):format(how, key),
		{
			key = key,
			contract = "a child written as a function is a directive, and receives a mount point, "
				.. "not the parent node",
			fix = "use insert, moveTo, remove, count, parent, or host; to reach the parent node itself, "
				.. "read mountPoint.parent",
		}
	)
end

local mountPointMetatable = {
	__index = function(_: unknown, key: string): never
		return refuse(tostring(key), "read")
	end,
	__newindex = function(_: unknown, key: string, _value: unknown): never
		return refuse(tostring(key), "assigned")
	end,
}

local function mountPointFor(list: ChildList, slot: number): MountPoint
	local host = list.host
	local render = host.render

	local moveChild = render.moveChild
	local parent = list.parent

	local function count(): number
		return list[slot]
	end

	local function insert(node: Node, at: number?)
		local held = list[slot]
		local within = if at ~= nil then at else held + 1
		if within < 1 or within > held + 1 then
			return diagnostics().raise(
				"structure/position-out-of-range",
				"a directive asked for a position it cannot have",
				{
					index = within,
					expected = ("between 1 and %d"):format(held + 1),
					contract = "a slot-local position must be inside the slot, or exactly one past its end",
				}
			)
		end
		render.insertChild(parent, node, baseOf(list, slot) + within)
		list[slot] = held + 1
		list.total += 1
	end

	local function moveTo(node: Node, at: number)
		if moveChild == nil then
			return
		end
		local held = list[slot]
		if at < 1 or at > held then
			return diagnostics().raise(
				"structure/position-out-of-range",
				"a directive asked to move a node outside its slot",
				{
					index = at,
					expected = ("between 1 and %d"):format(held),
					contract = "a move must land inside the slot it started in",
				}
			)
		end
		moveChild(parent, node, baseOf(list, slot) + at)
	end

	local function remove(node: Node)
		render.removeChild(parent, node)
		list[slot] -= 1
		list.total -= 1
	end

	local mountPoint: MountPoint = {
		parent = parent,
		host = host,
		insert = insert,
		moveTo = moveTo,
		ordersChildren = moveChild ~= nil,
		remove = remove,
		count = count,
	}

	return setmetatable(mountPoint, mountPointMetatable)
end

local function insertStatic(list: ChildList, slot: number, node: Node)
	list.direct.render.insertChild(list.parent, node, list.total + 1)
	list[slot] += 1
	list.total += 1
end

local function wholeOf(host: Evaluation.Host, parent: Node): MountPoint
	local list = createList(host, parent)
	local slot = addSlot(list)
	return mountPointFor(list, slot)
end

local function builderHint(value: unknown): string?
	if type(value) == "function" then
		return 'Missing props table? Finish the named constructor with {}. Use Control "Name" {} for a literal or Control(expression) {} for a computed name.'
	end
	return nil
end

local function mountRow<A, B, C>(
	mountPoint: MountPoint,
	parentOwner: Owner.Owner,
	render: (A, B, C) -> Node,
	first: A,
	second: B,
	third: C,
	label: string,
	at: number?
): (Node, Owner.Owner)
	local owner = Owner.createChild(parentOwner)
	local running = Active.push(owner)
	local ok, produced = pcall(render, first, second, third)
	Active.pop(owner, running)
	if not ok then
		Owner.dispose(owner)
		error(produced, 0)
	end
	if type(produced) ~= "table" and type(produced) ~= "userdata" then
		Owner.dispose(owner)
		local diag = diagnostics()
		return diag.raise("mount/not-a-node", "a row returned something that is not a node", {
			component = label,
			index = 1,
			actual = diag.describe(produced),
			expected = "a node created through runtime.create, or adopted from the host",
			fix = builderHint(produced),
		})
	end
	local inserted, failure = pcall(mountPoint.insert, produced, at)
	if not inserted then
		Owner.dispose(owner)
		error(failure, 0)
	end
	return produced, owner
end

local function releaseNode(mountPoint: MountPoint, node: Node)
	mountPoint.remove(node)
end

return {
	builderHint = builderHint,
	mountRow = mountRow,
	releaseNode = releaseNode,
	createList = createList,
	addSlot = addSlot,
	mountPointFor = mountPointFor,
	insertStatic = insertStatic,
	wholeOf = wholeOf,
}
