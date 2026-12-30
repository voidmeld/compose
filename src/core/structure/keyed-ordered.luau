--!strict
--!native

local State = require "./keyed-state"
local longestIncreasingSubsequence = require "./lis"
local mountRow = State.mountRow
local noteFailure = State.noteFailure
local reindex = State.reindex
local sync = State.sync

type Entry<V, K, S> = State.Entry<V, K, S>
type Rows<V, K, S> = State.Rows<V, K, S>

local function compactRemoved<V, K, S>(rows: Rows<V, K, S>, prefix: number)
	local order = rows.order
	local live = prefix
	local was = #order
	for index = prefix + 1, was do
		local existing = order[index]
		if existing.position ~= 0 then
			live += 1
			order[live] = existing
			existing.position = live
		end
	end
	for index = was, live + 1, -1 do
		order[index] = nil
	end
end

local function swapEnds<V, K, S>(rows: Rows<V, K, S>, prefix: number, newEnd: number): boolean
	local order, matched = rows.order, rows.matched
	local first, last = order[prefix + 1], order[newEnd]
	if matched[prefix + 1] ~= last or matched[newEnd] ~= first then
		return false
	end
	for index = prefix + 2, newEnd - 1 do
		if matched[index] ~= order[index] then
			return false
		end
	end
	order[prefix + 1], order[newEnd] = last, first
	last.position, first.position = prefix + 1, newEnd
	rows.mountPoint.moveTo(last.node, prefix + 1)
	if newEnd - prefix > 2 then
		rows.mountPoint.moveTo(first.node, newEnd)
	end
	return true
end

local function placeForward<V, K, S>(
	rows: Rows<V, K, S>,
	list: { V },
	wantedKeys: { K },
	prefix: number,
	newEnd: number,
	complete: boolean
): (boolean, { string }?)
	local order, matched, pass = rows.order, rows.matched, rows.passes
	local failures: { string }? = nil
	local live = prefix
	for index = prefix + 1, newEnd do
		local entry = matched[index]
		live += 1
		if entry == nil then
			local ok, made = pcall(mountRow, rows, index, wantedKeys[index], live, list[index])
			if rows.passes ~= pass then
				return false, nil
			end
			if ok then
				table.insert(order, live, assert(made))
				reindex(rows, live, #order)
			else
				failures = noteFailure(failures, made)
				live -= 1
			end
		elseif not complete and order[live] ~= entry then
			local from = entry.position
			table.remove(order, from)
			table.insert(order, live, entry)
			reindex(rows, math.min(from, live), math.max(from, live))
		else
			order[live] = entry
			entry.position = live
		end
	end
	for index = #order, live + #list - newEnd + 1, -1 do
		order[index] = nil
	end
	return true, failures
end

local function placeBackward<V, K, S>(
	rows: Rows<V, K, S>,
	list: { V },
	wantedKeys: { K },
	prefix: number,
	newEnd: number,
	stays: { number }
): (boolean, { string }?)
	local order, matched, pass = rows.order, rows.matched, rows.passes
	local retainedTargets, mountPoint = rows.retainedTargets, rows.mountPoint
	local failures: { string }? = nil
	local anchor: Entry<V, K, S>? = if newEnd < #list then matched[newEnd + 1] else nil
	local staying = 1
	for index = newEnd, prefix + 1, -1 do
		local entry = matched[index]
		local anchorLive = if anchor ~= nil then anchor.position else #order + 1
		if entry == nil then
			local ok, made = pcall(mountRow, rows, index, wantedKeys[index], anchorLive, list[index])
			if rows.passes ~= pass then
				return false, nil
			end
			if not ok then
				failures = noteFailure(failures, made)
				continue
			end
			local mounted = assert(made)
			table.insert(order, anchorLive, mounted)
			reindex(rows, anchorLive, #order)
			entry = mounted
		elseif index ~= retainedTargets[stays[staying]] then
			local from = entry.position
			table.remove(order, from)
			local destination = if from < anchorLive then anchorLive - 1 else anchorLive
			table.insert(order, destination, entry)
			reindex(rows, math.min(from, destination), math.max(from, destination))
			mountPoint.moveTo(entry.node, destination)
		else
			staying += 1
		end
		anchor = entry
	end
	return true, failures
end

return function<V, K, S>(
	rows: Rows<V, K, S>,
	list: { V },
	wantedKeys: { K },
	prefix: number,
	newEnd: number,
	previousCount: number,
	removedAny: boolean
)
	if removedAny then
		compactRemoved(rows, prefix)
	end
	local matched, wanted = rows.matched, #list
	local retainedPositions, retainedTargets = rows.retainedPositions, rows.retainedTargets
	local retained, previousPosition, ordered = 0, 0, true
	for index = prefix + 1, newEnd do
		local entry = matched[index]
		if entry ~= nil then
			sync(rows, entry, list[index], index)
			local at = entry.position
			retained += 1
			if at < previousPosition then
				ordered = false
			end
			previousPosition = at
			retainedPositions[retained] = at
			retainedTargets[retained] = index
		end
	end
	local complete = retained == newEnd - prefix
	if complete and previousCount == wanted then
		if ordered then
			if not removedAny then
				return
			end
		elseif swapEnds(rows, prefix, newEnd) then
			return
		end
	end
	local settled: boolean, failures: { string }?
	if ordered then
		settled, failures = placeForward(rows, list, wantedKeys, prefix, newEnd, complete)
	else
		local stays = longestIncreasingSubsequence(retainedPositions, retained)
		settled, failures = placeBackward(rows, list, wantedKeys, prefix, newEnd, stays)
	end
	if settled then
		rows.count = #rows.order
		State.raiseFailures(rows, failures)
	end
end
