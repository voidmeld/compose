--!strict
--!native

local State = require "./keyed-state"
local refreshStale = State.refreshStale
local release = State.release
local setSecond = State.setSecond
local sync = State.sync

type Rows<V, K, S> = State.Rows<V, K, S>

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

return function<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number): boolean
	if rows.ordersChildren or rows.failed or not rows.tracksIndex then
		return false
	end
	if wanted ~= rows.count and wanted ~= rows.count - 1 then
		return false
	end
	if rows.base ~= 0 then
		State.normalize(rows)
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
