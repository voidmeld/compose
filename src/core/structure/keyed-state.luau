--!strict
--!native

local Block = require("../runtime/children").block
local Children = require "../runtime/children"
local Dynamic = require "../dynamic"
local Host = require "../host"
local Owners = require "../ownership/owner"
local Types = require "../reactive/types"
local cellModule = require "../reactive/cell"

export type Render<V, K, S> = (value: Types.ReadOnlyValue<V>, second: Types.ReadOnlyValue<S>, key: K) -> Host.Node

export type Collect<V, K, S> = (list: { V }, wanted: number, keys: { K }, seconds: { S }) -> ({ S }, { K }?)

export type Entry<V, K, S> = {
	owner: Owners.Owner,
	node: Host.Node,
	value: Types.Value<V>,
	second: Types.Node & Types.Value<S>,
	key: K,
	item: V,
	position: number,
	mark: number,
}

export type Rows<V, K, S> = {
	mountPoint: Children.MountPoint,
	owner: Owners.Owner,
	render: Render<V, K, S>,
	collect: Collect<V, K, S>,
	shared: (Types.Node & Types.Value<S>)?,
	equals: Types.Equals<S>?,
	keyOf: ((V, number) -> K)?,
	tracks: boolean,
	tracksIndex: boolean,
	ordersChildren: boolean,
	entries: { [K]: Entry<V, K, S> },
	order: { Entry<V, K, S> },
	matched: { [number]: Entry<V, K, S>? },
	keys: { K },
	scratch: { S },
	seconds: { S },
	stale: { number },
	diffIndices: { number },
	diffKeys: { K },
	retainedPositions: { number },
	retainedTargets: { number },
	base: number,
	count: number,
	epoch: number,
	passes: number,
	failed: boolean,
	aliased: boolean,
}

local function secondValue<V, K, S>(rows: Rows<V, K, S>, index: number): S
	if rows.tracksIndex then
		return Dynamic.secondIndex(index)
	end
	return rows.seconds[index]
end

local function current<S>(cell: Types.Value<S>): S
	return cell:peek()
end

local function setSecond<V, K, S>(rows: Rows<V, K, S>, entry: Entry<V, K, S>, index: number)
	local cell = entry.second
	local wanted: S = if rows.tracksIndex then Dynamic.secondIndex(index) else rows.seconds[index]
	if cell.value ~= wanted then
		local equals = rows.equals
		if equals == nil or not equals(current(cell), wanted) then
			cell:set(wanted)
		end
	end
end

local function sync<V, K, S>(rows: Rows<V, K, S>, entry: Entry<V, K, S>, item: V, index: number)
	if entry.item ~= item then
		entry.item = item
		entry.value:set(item)
	end
	if rows.tracks then
		local wanted: S = if rows.tracksIndex then Dynamic.secondIndex(index) else rows.seconds[index]
		if entry.second.value ~= wanted then
			setSecond(rows, entry, index)
		end
	end
end

local function refreshStale<V, K, S>(rows: Rows<V, K, S>, list: { V }, staleCount: number)
	local order, stale = rows.order, rows.stale
	for at = 1, staleCount do
		local index = stale[at]
		local entry = order[rows.base + index]
		local item = list[index]
		entry.item = item
		entry.value:set(item)
	end
end

local function reindex<V, K, S>(rows: Rows<V, K, S>, from: number, to: number)
	local order = rows.order
	for index = from, to do
		order[index].position = index
	end
end

local function normalize<V, K, S>(rows: Rows<V, K, S>)
	local base, count, order = rows.base, rows.count, rows.order
	if base == 0 then
		return
	end
	table.move(order, base + 1, base + count, 1)
	for index = count + 1, base + count do
		order[index] = nil
	end
	reindex(rows, 1, count)
	rows.base = 0
end

local function truncate<V, K, S>(rows: Rows<V, K, S>, count: number)
	local order = rows.order
	for index = #order, count + 1, -1 do
		order[index] = nil
	end
	rows.count = count
end

local function clear<V, K, S>(rows: Rows<V, K, S>)
	table.clear(rows.entries)
	table.clear(rows.matched)
	table.clear(rows.keys)
	table.clear(rows.scratch)
	table.clear(rows.diffKeys)
end

local function mountRow<V, K, S>(rows: Rows<V, K, S>, index: number, itemKey: K, at: number, item: V): Entry<V, K, S>?
	local pass = rows.passes
	local mountPoint = rows.mountPoint
	local value = cellModule.cell(item)
	local second = rows.shared or cellModule.nodeCell(secondValue(rows, index))
	local node, rowOwner = Block.mountRow(mountPoint, rows.owner, rows.render, value, second, itemKey, "keyed row", at)
	if rows.passes ~= pass then
		Block.releaseNode(mountPoint, node)
		Owners.dispose(rowOwner)
		return nil
	end
	local entry: Entry<V, K, S> = {
		owner = rowOwner,
		node = node,
		value = value,
		second = second,
		key = itemKey,
		item = item,
		position = 0,
		mark = 0,
	}
	rows.entries[itemKey] = entry
	return entry
end

local function release<V, K, S>(rows: Rows<V, K, S>, entry: Entry<V, K, S>)
	Block.releaseNode(rows.mountPoint, entry.node)
	Owners.dispose(entry.owner)
	rows.entries[entry.key] = nil
	entry.position = 0
end

local function noteFailure(failures: { string }?, failure: unknown): { string }
	local collected: { string } = failures or {}
	table.insert(collected, tostring(failure))
	return collected
end

local function raiseFailures<V, K, S>(rows: Rows<V, K, S>, failures: { string }?)
	rows.failed = failures ~= nil
	if failures == nil then
		return
	end
	if #failures == 1 then
		error(failures[1], 0)
	end
	error(("Compose: %d keyed row factories failed:\n  %s"):format(#failures, table.concat(failures, "\n  ")), 0)
end

return {
	setSecond = setSecond,
	sync = sync,
	refreshStale = refreshStale,
	reindex = reindex,
	normalize = normalize,
	truncate = truncate,
	clear = clear,
	mountRow = mountRow,
	release = release,
	noteFailure = noteFailure,
	raiseFailures = raiseFailures,
}
