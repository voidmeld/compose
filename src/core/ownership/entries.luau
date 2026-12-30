--!strict
--!native

local Evaluation = require "../reactive/evaluation"
local Reactor = require "../reactive/reactor"
local dropReactive = Evaluation.nodes.dropReactive
local releaseReactive = Evaluation.nodes.releaseReactive

local DISPOSED = 0

type Release = Evaluation.Release
type Subject = Evaluation.Subject
type Dispose = Evaluation.Dispose

export type Owner = Evaluation.Owner
export type Entry = Owner

local function raiseAll(failures: { unknown })
	local count = #failures
	if count == 0 then
		return
	end
	if count == 1 then
		error(failures[1], 0)
	end
	local parts = { ("Compose: %d errors while disposing an owner:"):format(count) }
	for index, failure in failures do
		table.insert(parts, ("  [%d] %s"):format(index, tostring(failure)))
	end
	error(table.concat(parts, "\n"), 0)
end

local cursor = 0

local function releaseHeld(batch: Entry, keep: number)
	local index = cursor
	while index > keep do
		local from = if batch.batchRelease == nil then 1 else index
		while from > 1 and type(batch[from]) ~= "function" do
			from -= 1
		end
		local release = batch[from]
		while index > from and index > keep do
			local subject = batch[index]
			batch[index] = nil
			index -= 1
			cursor = index
			if not dropReactive(subject) and type(release) == "function" then
				release(subject)
			end
		end
		if index > keep then
			batch[index] = nil
			index -= 1
			cursor = index
		end
	end
end

local function releaseBatch(batch: Entry, keep: number, failures: { unknown }?): { unknown }?
	local outer = cursor
	cursor = #batch
	while true do
		local ok, failure: unknown = pcall(releaseHeld, batch, keep)
		if ok then
			break
		end
		local list = failures or {}
		failures = list
		table.insert(list, failure)
	end
	cursor = outer
	return failures
end

local function latestRelease(batch: Entry): Release?
	for index = #batch, 1, -1 do
		local slot = batch[index]
		if type(slot) == "function" then
			return slot
		end
	end
	return nil
end

local function isBatch(entry: Entry): boolean
	return entry.parent == nil and entry.reactor == nil and entry.release == nil
end

local function unlink(owner: Owner, entry: Entry)
	local previous = entry.previous
	local following = entry.following
	if previous ~= nil then
		previous.following = following
	else
		owner.head = following
	end
	if following ~= nil then
		following.previous = previous
	end
	entry.previous = nil
	entry.following = nil
end

local function attach(owner: Owner, entry: Entry)
	local first = owner.head
	entry.following = first
	if first ~= nil then
		first.previous = entry
	end
	owner.head = entry
end

local function link(owner: Owner, release: Dispose, after: Dispose?): Entry
	local entry: Entry = { release = release, after = after, previous = nil, following = nil }
	attach(owner, entry)
	return entry
end

local function holdIn(batch: Entry, releaseSubject: Release, subject: Subject)
	local size = #batch
	local release = batch.batchRelease or batch[1]
	if release == nil then
		batch[1] = releaseSubject
		batch[2] = subject
		return
	end
	if release ~= releaseSubject and releaseSubject ~= releaseReactive then
		if release == releaseReactive and batch.batchRelease == nil then
			batch[1] = releaseSubject
		else
			size += 1
			batch[size] = releaseSubject
			batch.batchRelease = releaseSubject
		end
	end
	batch[size + 1] = subject
end

local function holdSubject(owner: Owner, releaseSubject: Release, subject: Subject)
	if owner.nodeToken == DISPOSED then
		releaseSubject(subject)
		return
	end
	local head = owner.head
	if head == nil then
		holdIn(owner, releaseSubject, subject)
	elseif isBatch(head) then
		holdIn(head, releaseSubject, subject)
	else
		attach(owner, { releaseSubject, subject })
	end
end

local function removeFromBatch(batch: Entry, subject: Subject): boolean
	for index = #batch, 2, -1 do
		if batch[index] == subject then
			table.remove(batch, index)
			if #batch == 1 then
				batch[1] = nil
			end
			return true
		end
	end
	return false
end

local function unholdSubject(owner: Owner, subject: Subject)
	if owner.nodeToken == DISPOSED then
		return
	end
	local entry = owner.head
	while entry ~= nil do
		if isBatch(entry) then
			if removeFromBatch(entry, subject) then
				if entry[1] == nil then
					unlink(owner, entry)
				end
				return
			end
		end
		entry = entry.following
	end
	removeFromBatch(owner, subject)
end

local function heldCount(owner: Owner): number
	local head = owner.head
	if head == nil then
		return #owner
	end
	return if isBatch(head) then #head else 0
end

local function rollbackHeld(owner: Owner, keep: number)
	local head = owner.head
	local target: Entry? = owner
	if head ~= nil then
		target = if isBatch(head) then head else nil
	end
	if target == nil or #target <= keep then
		return
	end
	local failures = releaseBatch(target, keep, nil)
	target.batchRelease = if target.batchRelease ~= nil then latestRelease(target) else nil
	if target ~= owner and target[1] == nil then
		unlink(owner, target)
	end
	if failures ~= nil then
		raiseAll(failures)
	end
end

local function takeOwner(owner: Owner): Entry?
	owner.nodeToken = DISPOSED
	local parent = owner.parent
	if parent ~= nil and parent.nodeToken ~= DISPOSED and (owner.previous ~= nil or parent.head == owner) then
		unlink(parent, owner)
	end
	owner.parent = nil

	local pending = owner.head
	owner.head = nil
	return pending
end

local disposeOwner: (owner: Owner) -> ()

local function releaseEntry(entry: Entry, failures: { unknown })
	local release = entry.release
	if release == nil then
		if entry.parent == nil and entry.reactor == nil and entry[1] ~= nil then
			releaseBatch(entry, 0, failures)
			return
		end
		disposeOwner(entry)
		return
	end
	entry.release = nil
	local after = entry.after
	if after == nil then
		release()
		return
	end
	entry.after = nil
	local ok, failure: unknown = pcall(release)
	if not ok then
		table.insert(failures, failure)
	end
	local settled, later: unknown = pcall(after)
	if not settled then
		table.insert(failures, later)
	end
end

local function releaseTree(following: { Entry? }, marks: { number }, inline: { Entry? }, failures: { unknown })
	while #marks > 0 do
		local depth = #marks
		local entry = following[depth]
		if entry ~= nil then
			following[depth] = entry.following
			entry.previous = nil
			entry.following = nil
			if entry.parent ~= nil or entry.reactor ~= nil then
				if entry.nodeToken ~= DISPOSED then
					local childInline = if entry[1] ~= nil then entry else nil
					local childHead = takeOwner(entry)
					if childHead == nil then
						if childInline ~= nil then
							releaseBatch(childInline, 0, failures)
						end
					else
						marks[depth + 1] = #failures
						following[depth + 1] = childHead
						inline[depth + 1] = childInline
					end
				end
			else
				releaseEntry(entry, failures)
			end
		else
			local held = inline[depth]
			if held ~= nil then
				inline[depth] = nil
				if held[1] ~= nil then
					releaseBatch(held, 0, failures)
				end
			end
			local mark = marks[depth]
			if depth > 1 and #failures - mark > 1 then
				local nested: { unknown } = {}
				for index = mark + 1, #failures do
					table.insert(nested, failures[index])
					failures[index] = nil
				end
				local ok, failure: unknown = pcall(raiseAll, nested)
				if not ok then
					table.insert(failures, failure)
				end
			end
			marks[depth] = nil
			following[depth] = nil
		end
	end
end

disposeOwner = function(owner: Owner)
	if owner.nodeToken == DISPOSED then
		return
	end
	local hasInline = owner[1] ~= nil
	local pending = takeOwner(owner)
	if pending == nil then
		if not hasInline then
			return
		end
		local failures = releaseBatch(owner, 0, nil)
		if failures ~= nil then
			raiseAll(failures)
		end
		return
	end
	if not hasInline and pending.following == nil and isBatch(pending) then
		local failures = releaseBatch(pending, 0, nil)
		if failures ~= nil then
			raiseAll(failures)
		end
		return
	end
	local failures: { unknown } = {}
	local following: { Entry? } = { pending }
	local marks: { number } = { 0 }
	local inline: { Entry? } = { if hasInline then owner else nil }
	repeat
		local ok, failure: unknown = pcall(releaseTree, following, marks, inline, failures)
		if not ok then
			table.insert(failures, failure)
		end
	until #marks == 0
	raiseAll(failures)
end

local function noop() end

local function own(owner: Owner, dispose: Dispose, after: Dispose?): Dispose
	if owner.nodeToken == DISPOSED then
		dispose()
		if after ~= nil then
			after()
		end
		return noop
	end
	local entry = link(owner, dispose, after)
	return function()
		if owner.nodeToken == DISPOSED or entry.release == nil then
			return
		end
		unlink(owner, entry)
		if entry.after == nil then
			local target = entry.release
			entry.release = nil
			if target ~= nil then
				target()
			end
			return
		end
		local failures: { unknown } = {}
		releaseEntry(entry, failures)
		raiseAll(failures)
	end
end

local detached: Evaluation.Reactor? = nil

local function reactorOf(owner: Owner): Evaluation.Reactor
	local current: Owner? = owner
	while current ~= nil do
		local reactor = current.reactor
		if reactor ~= nil then
			return reactor
		end
		current = current.parent
	end
	local fallback = detached or Reactor.create()
	detached = fallback
	return fallback
end

local function rollbackTo(owner: Owner, token: Entry?)
	local failures: { unknown } = {}
	local pending = owner.head

	local function releaseRest()
		while true do
			local entry = pending
			if entry == nil or entry == token then
				break
			end
			pending = entry.following
			unlink(owner, entry)
			releaseEntry(entry, failures)
		end
	end

	while pending ~= nil and pending ~= token do
		local ok, failure: unknown = pcall(releaseRest)
		if not ok then
			table.insert(failures, failure)
		end
	end
	raiseAll(failures)
end

local function subjectCount(batch: Entry): number
	local total = 0
	for index = 1, #batch do
		if type(batch[index]) ~= "function" then
			total += 1
		end
	end
	return total
end

local function size(owner: Owner): number
	local total = subjectCount(owner)
	local entry = owner.head
	while entry ~= nil do
		total += if isBatch(entry) then subjectCount(entry) else 1
		entry = entry.following
	end
	return total
end

return {
	DISPOSED = DISPOSED,
	raiseAll = raiseAll,
	own = own,
	reactorOf = reactorOf,
	attach = attach,
	link = link,
	holdSubject = holdSubject,
	unholdSubject = unholdSubject,
	heldCount = heldCount,
	rollbackHeld = rollbackHeld,
	rollbackTo = rollbackTo,
	dispose = disposeOwner,
	size = size,
}
