--!strict
--!native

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
	local node, rowOwner =
		Children.mountRow(mountPoint, rows.owner, rows.render, value, second, itemKey, "keyed row", at)
	if rows.passes ~= pass then
		Children.releaseNode(mountPoint, node)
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
	Children.releaseNode(rows.mountPoint, entry.node)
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

local function permuteItems<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number): boolean
	local _, returnedKeys = rows.collect(list, wanted, rows.keys, rows.scratch)
	local wantedKeys = returnedKeys or rows.keys
	local order, byKey, picked = rows.order, rows.entries, rows.matched
	local diffIndices = rows.diffIndices
	local mark = rows.epoch + 1
	rows.epoch = mark
	local moves = 0
	for index = 1, wanted do
		local entry = byKey[wantedKeys[index]]
		if entry == nil or entry.mark == mark then
			return false
		end
		entry.mark = mark
		if entry.position ~= index then
			moves += 1
			diffIndices[moves] = index
			picked[moves] = entry
		end
	end
	local tracks = rows.tracks
	for at = 1, moves do
		local index = diffIndices[at]
		local entry = assert(picked[at])
		order[index] = entry
		entry.position = index
		if tracks then
			setSecond(rows, entry, index)
		end
	end
	return true
end

local function permuteKeys<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number, keyOf: (V, number) -> K): boolean
	local order, byKey, picked = rows.order, rows.entries, rows.matched
	local stale, diffIndices, diffKeys = rows.stale, rows.diffIndices, rows.diffKeys
	local staleCount, diffCount = 0, 0
	for index = 1, wanted do
		local entry = order[index]
		local item = list[index]
		local itemKey = keyOf(item, index)
		local existingKey = entry.key
		if rawequal(existingKey, itemKey) or (existingKey == itemKey and type(existingKey) ~= "table") then
			if entry.item ~= item then
				staleCount += 1
				stale[staleCount] = index
			end
		else
			diffCount += 1
			diffIndices[diffCount] = index
			diffKeys[diffCount] = itemKey
		end
	end
	if diffCount == 0 then
		refreshStale(rows, list, staleCount)
		return true
	end
	if diffCount == 2 then
		local firstIndex, secondIndex = diffIndices[1], diffIndices[2]
		local first, second = order[firstIndex], order[secondIndex]
		if rawequal(first.key, diffKeys[2]) and rawequal(second.key, diffKeys[1]) then
			if staleCount > 0 then
				refreshStale(rows, list, staleCount)
			end
			order[firstIndex] = second
			order[secondIndex] = first
			second.position = firstIndex
			first.position = secondIndex
			local firstItem, secondItem = list[firstIndex], list[secondIndex]
			if second.item ~= firstItem then
				second.item = firstItem
				second.value:set(firstItem)
			end
			if first.item ~= secondItem then
				first.item = secondItem
				first.value:set(secondItem)
			end
			if rows.tracks then
				setSecond(rows, second, firstIndex)
				setSecond(rows, first, secondIndex)
			end
			return true
		end
	end
	local mark = rows.epoch + 1
	rows.epoch = mark + diffCount + 1
	for at = 1, diffCount do
		order[diffIndices[at]].mark = mark
	end
	for at = 1, diffCount do
		local target = byKey[diffKeys[at]]
		if target == nil or target.mark ~= mark then
			return false
		end
		target.mark = mark + 1
		picked[at] = target
	end
	refreshStale(rows, list, staleCount)
	local tracks = rows.tracks
	for at = 1, diffCount do
		local index = diffIndices[at]
		local entry = assert(picked[at])
		order[index] = entry
		entry.position = index
		local item = list[index]
		if entry.item ~= item then
			entry.item = item
			entry.value:set(item)
		end
		if tracks then
			setSecond(rows, entry, index)
		end
	end
	return true
end

local function matchedUntil<V, K, S>(
	rows: Rows<V, K, S>,
	list: { V },
	wanted: number,
	from: number,
	shift: number
): (number, number)
	local order, stale, keyOf = rows.order, rows.stale, rows.keyOf
	local staleCount = 0
	if keyOf == nil then
		for index = from, wanted do
			if not rawequal(order[index + shift].key, list[index]) then
				return index, 0
			end
		end
		return wanted + 1, 0
	end
	for index = from, wanted do
		local entry = order[index + shift]
		local item = list[index]
		local itemKey = keyOf(item, index)
		local existingKey = entry.key
		if not rawequal(existingKey, itemKey) and (existingKey ~= itemKey or type(existingKey) == "table") then
			return index, staleCount
		end
		if shift == 0 and entry.item ~= item then
			staleCount += 1
			stale[staleCount] = index
		end
	end
	return wanted + 1, staleCount
end

local function removeOne<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number): boolean
	local order, previousCount = rows.order, wanted + 1
	local removed, staleCount = matchedUntil(rows, list, wanted, 1, 0)
	if removed <= wanted then
		if matchedUntil(rows, list, wanted, removed, 1) <= wanted then
			return false
		end
	end
	table.clear(rows.matched)
	table.clear(rows.keys)
	table.clear(rows.diffKeys)
	refreshStale(rows, list, staleCount)
	release(rows, order[removed])
	if removed <= wanted then
		table.move(order, removed + 1, previousCount, removed)
		for index = removed, wanted do
			local entry = order[index]
			entry.position = index
			sync(rows, entry, list[index], index)
		end
	end
	order[previousCount] = nil
	rows.count = wanted
	return true
end

local function reconcileSteady<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number): boolean
	if rows.ordersChildren or rows.failed or not rows.tracksIndex then
		return false
	end
	if wanted ~= rows.count and wanted ~= rows.count - 1 then
		return false
	end
	if rows.base ~= 0 then
		normalize(rows)
	end
	if wanted == rows.count then
		local keyOf = rows.keyOf
		if keyOf ~= nil then
			return permuteKeys(rows, list, wanted, keyOf)
		end
		return permuteItems(rows, list, wanted)
	end
	return removeOne(rows, list, wanted)
end

return {
	reconcileSteady = reconcileSteady,
	sync = sync,
	reindex = reindex,
	normalize = normalize,
	truncate = truncate,
	clear = clear,
	mountRow = mountRow,
	release = release,
	noteFailure = noteFailure,
	raiseFailures = raiseFailures,
}
