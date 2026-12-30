--!strict
--!native

local Dynamic = require "../dynamic"
local State = require "./keyed-state"
local placeOrdered = require "./keyed-ordered"
local secondIndex: <S>(index: number) -> S = Dynamic.secondIndex
local mountRow = State.mountRow
local noteFailure = State.noteFailure
local raiseFailures = State.raiseFailures
local release = State.release
local sync = State.sync
local truncate = State.truncate
local diagnostics = require "../raise"

type Entry<V, K, S> = State.Entry<V, K, S>
type Rows<V, K, S> = State.Rows<V, K, S>

local function duplicate(index: number, earlier: number): never
	return diagnostics().raise("structure/duplicate-key", "two items in a keyed collection share a key", {
		index = index,
		detail = ("the same key is also used at index %d"):format(earlier),
		contract = "keys identify rows across updates, so they must be unique within one update",
		fix = "pass a keyOf that returns a stable unique id, e.g. function(item) return item.id end",
	})
end

local function mountAll<V, K, S>(rows: Rows<V, K, S>, list: { V }, wantedKeys: { K }, wanted: number)
	local pass, order = rows.passes, rows.order
	local seen: { [K]: number } = {}
	for index = 1, wanted do
		local itemKey = wantedKeys[index]
		local earlier = seen[itemKey]
		if earlier ~= nil then
			duplicate(index, earlier)
		end
		seen[itemKey] = index
	end
	local failures: { string }? = nil
	local live = 0
	for index = 1, wanted do
		local ok, made = pcall(mountRow, rows, index, wantedKeys[index], live + 1, list[index])
		if rows.passes ~= pass then
			return
		end
		if ok then
			live += 1
			local mounted = assert(made)
			order[live] = mounted
			mounted.position = live
		else
			failures = noteFailure(failures, made)
		end
	end
	rows.count = live
	raiseFailures(rows, failures)
end

local function trimHead<V, K, S>(rows: Rows<V, K, S>, list: { V }, wantedKeys: { K }, wanted: number, found: number): boolean
	local head = rows.entries[wantedKeys[1]]
	if rows.count == 0 or head == nil then
		return false
	end
	local order, base, first = rows.order, rows.base, head.position
	local drop = first - base - 1
	local kept = rows.count - drop
	if drop <= 0 or kept > wanted or found ~= kept then
		return false
	end
	for index = 2, kept do
		if order[first + index - 1].key ~= wantedKeys[index] then
			return false
		end
	end
	for at = base + 1, base + drop do
		release(rows, order[at])
		order[at] = nil
	end
	base += drop
	rows.base = base
	rows.count = kept
	for index = 1, kept do
		sync(rows, order[base + index], list[index], index)
	end
	local pass = rows.passes
	local failures: { string }? = nil
	for index = kept + 1, wanted do
		local ok, made = pcall(mountRow, rows, index, wantedKeys[index], rows.count + 1, list[index])
		if rows.passes ~= pass then
			return true
		end
		if not ok then
			failures = noteFailure(failures, made)
		elseif made ~= nil then
			rows.count += 1
			local at = base + rows.count
			order[at] = made
			made.position = at
		end
	end
	if base > rows.count then
		State.normalize(rows)
	end
	raiseFailures(rows, failures)
	return true
end

local function placeUnordered<V, K, S>(
	rows: Rows<V, K, S>,
	list: { V },
	wantedKeys: { K },
	prefix: number,
	oldEnd: number,
	newEnd: number,
	previousCount: number
)
	local order, entries, pass, wanted = rows.order, rows.entries, rows.passes, #list
	local shift, suffixCount = newEnd - oldEnd, wanted - newEnd
	local live = prefix
	local failures: { string }? = nil
	if shift > 0 and suffixCount > 0 then
		table.move(order, oldEnd + 1, previousCount, newEnd + 1)
	end
	for index = prefix + 1, newEnd do
		local itemKey = wantedKeys[index]
		local entry = entries[itemKey]
		if entry == nil then
			local ok, made = pcall(mountRow, rows, index, itemKey, live + 1, list[index])
			if rows.passes ~= pass then
				return
			end
			if not ok then
				failures = noteFailure(failures, made)
				continue
			end
			entry = made
		else
			sync(rows, entry, list[index], index)
		end
		live += 1
		local mounted = assert(entry)
		if mounted.position ~= live then
			order[live] = mounted
			mounted.position = live
		end
	end
	if suffixCount > 0 then
		local suffixStart = if shift > 0 then newEnd + 1 else oldEnd + 1
		if live + 1 ~= suffixStart then
			table.move(order, suffixStart, suffixStart + suffixCount - 1, live + 1)
		end
		State.reindex(rows, live + 1, live + suffixCount)
		live += suffixCount
	end
	truncate(rows, live)
	raiseFailures(rows, failures)
end

local function markRange<V, K, S>(rows: Rows<V, K, S>, mark: number, from: number, to: number, shift: number)
	local order, offset = rows.order, rows.base - shift
	for index = from, to do
		local entry = order[offset + index]
		if entry.mark < mark then
			entry.mark = mark + index
		end
	end
end

return function<V, K, S>(rows: Rows<V, K, S>, list: { V }, wanted: number)
	local previousCount = rows.count
	local keys, scratch = rows.keys, rows.scratch
	local returnedSeconds, returnedKeys = rows.collect(list, wanted, keys, scratch)
	rows.seconds = returnedSeconds
	local wantedKeys: { K } = returnedKeys or keys
	if wantedKeys == keys then
		for index = #keys, wanted + 1, -1 do
			keys[index] = nil
		end
	end
	local tracksIndex = rows.tracksIndex
	if not tracksIndex then
		for index = #scratch, wanted + 1, -1 do
			scratch[index] = nil
		end
	end
	local ordersChildren = rows.ordersChildren
	if previousCount == 0 and not ordersChildren then
		mountAll(rows, list, wantedKeys, wanted)
		return
	end

	local mark = rows.epoch + 1
	rows.epoch = mark + wanted
	local order, offset, byKey, picked, stale = rows.order, rows.base, rows.entries, rows.matched, rows.stale
	table.clear(picked)
	table.clear(rows.diffKeys)
	local seconds = rows.seconds
	local checksSecond = rows.tracks and (not tracksIndex or rows.failed)
	local prefix, staleCount, changed = 0, 0, 0
	local shared = math.min(previousCount, wanted)
	if rows.keyOf == nil and wantedKeys ~= keys and not checksSecond then
		for index = 1, shared do
			if not rawequal(order[offset + index].key, wantedKeys[index]) then
				break
			end
			prefix = index
		end
	end
	for index = prefix + 1, shared do
		local entry = order[offset + index]
		if not rawequal(entry.key, wantedKeys[index]) then
			break
		end
		prefix = index
		if
			entry.item ~= list[index]
			or (checksSecond and entry.second.value ~= (if tracksIndex then secondIndex(index) else seconds[index]))
		then
			staleCount += 1
			stale[staleCount] = index
		end
	end
	local oldEnd, newEnd = previousCount, wanted
	while oldEnd > prefix and newEnd > prefix and rawequal(order[offset + oldEnd].key, wantedKeys[newEnd]) do
		oldEnd -= 1
		newEnd -= 1
	end
	local shift = newEnd - oldEnd
	local found = prefix + wanted - newEnd
	local fresh: { [K]: number }? = nil
	local marked = false
	if ordersChildren then
		for index = newEnd + 1, wanted do
			picked[index] = order[offset + index - shift]
		end
	end
	for index = prefix + 1, newEnd do
		local itemKey = wantedKeys[index]
		local same = if index <= oldEnd then order[offset + index] else nil
		local entry = if same ~= nil and rawequal(same.key, itemKey) then same else byKey[itemKey]
		if entry == nil then
			local added = fresh or {}
			fresh = added
			local earlier = added[itemKey]
			if earlier ~= nil then
				duplicate(index, earlier)
			end
			added[itemKey] = index
			continue
		end
		if entry ~= same then
			if not marked then
				marked = true
				markRange(rows, mark, 1, prefix, 0)
				markRange(rows, mark, newEnd + 1, wanted, shift)
			end
			local other = entry.mark - mark
			if other >= 0 then
				duplicate(math.max(index, other), math.min(index, other))
			end
		elseif entry.mark >= mark then
			rows.aliased = true
		end
		entry.mark = mark + index
		found += 1
		if ordersChildren then
			picked[index] = entry
		elseif
			entry.position ~= offset + index
			or entry.item ~= list[index]
			or (checksSecond and entry.second.value ~= (if tracksIndex then secondIndex(index) else seconds[index]))
		then
			changed += 1
			picked[changed] = entry
		end
	end
	for at = 1, staleCount do
		local index = stale[at]
		sync(rows, order[rows.base + index], list[index], index)
	end
	if not ordersChildren and fresh == nil and wanted == previousCount then
		for index = newEnd + 1, wanted do
			sync(rows, order[rows.base + index], list[index], index)
		end
		for at = 1, changed do
			local entry = assert(picked[at])
			local index = entry.mark - mark
			sync(rows, entry, list[index], index)
			order[rows.base + index] = entry
			entry.position = rows.base + index
		end
		rows.failed = false
		return
	end
	if trimHead(rows, list, wantedKeys, wanted, found) then
		return
	end
	State.normalize(rows)

	for index = newEnd + 1, wanted do
		sync(rows, order[index - shift], list[index], index)
	end
	if prefix == wanted and previousCount == wanted then
		return
	end
	local removedAny = false
	if found < previousCount then
		if rows.aliased and not marked then
			markRange(rows, mark, 1, prefix, 0)
			markRange(rows, mark, newEnd + 1, wanted, shift)
		end
		for index = prefix + 1, oldEnd do
			local existing = order[index]
			if existing.mark < mark then
				release(rows, existing)
				removedAny = true
			end
		end
	end
	if ordersChildren then
		placeOrdered(rows, list, wantedKeys, prefix, newEnd, previousCount, removedAny)
	elseif fresh == nil and newEnd == prefix then
		for index = newEnd + 1, wanted do
			local entry = order[index - shift]
			order[index] = entry
			entry.position = index
		end
		truncate(rows, wanted)
	else
		placeUnordered(rows, list, wantedKeys, prefix, oldEnd, newEnd, previousCount)
	end
end
