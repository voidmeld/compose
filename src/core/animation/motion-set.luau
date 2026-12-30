--!strict
--!native

local Dynamic = require "../dynamic"
local Host = require "../host"
local Owner = require "../ownership/owner"
local Reactor = require "../reactive/reactor"
local Types = require "../reactive/types"

export type Activity = { active: boolean, value: Types.Value<boolean>? }

export type Set<S> = {
	members: { S? },
	count: number,
	live: number,
	cursor: number,
	limit: number,
	dispatching: boolean,
	unsubscribe: Host.Unsubscribe?,
}

type Slotted = { slot: number }

local function create<S>(): Set<S>
	return {
		members = {},
		count = 0,
		live = 0,
		cursor = 0,
		limit = 0,
		dispatching = false,
		unsubscribe = nil,
	}
end

local function compact<S>(set: Set<S & Slotted>)
	local count = set.count
	if set.dispatching or count == set.live then
		return
	end
	local members = set.members
	local write = 0
	for index = 1, count do
		local member = members[index]
		if member then
			write += 1
			members[write] = member
			member.slot = write
		end
	end
	for index = count, write + 1, -1 do
		members[index] = nil
	end
	set.count = write
end

local function setActive(activity: Activity, active: boolean)
	activity.active = active
	local signal = activity.value
	if signal ~= nil then
		signal:set(active)
	end
end

local function start<S>(
	set: Set<S & Slotted>,
	member: S & Slotted,
	activity: Activity,
	frames: Host.Frames,
	onFrame: (number) -> ()
)
	compact(set)
	local slot = set.count + 1
	set.count = slot
	set.live += 1
	member.slot = slot
	set.members[slot] = member
	if set.unsubscribe == nil then
		set.unsubscribe = frames.onFrame(onFrame)
	end
	setActive(activity, true)
end

local function stop<S>(set: Set<S & Slotted>, member: S & Slotted, activity: Activity)
	local slot = member.slot
	if slot == 0 or set.members[slot] ~= member then
		return
	end
	set.members[slot] = nil
	member.slot = 0
	set.live -= 1
	if set.live == 0 then
		local release = set.unsubscribe
		if release then
			set.unsubscribe = nil
			release()
		end
		if not set.dispatching and set.count > 64 then
			set.members = {}
			set.count = 0
		end
	end
	setActive(activity, false)
end

local function releaser<S>(set: Set<S & Slotted>, halt: (S & Slotted) -> ()): (unknown) -> ()
	return function(subject: unknown)
		local slot = Dynamic.raw(subject, "slot")
		if type(slot) == "number" then
			local member = set.members[slot]
			if member ~= nil and rawequal(member, subject) then
				halt(member)
			end
		end
	end
end

local function collect(failures: { unknown }?, problem: unknown): { unknown }
	local collected = failures or {}
	table.insert(collected, problem)
	return collected
end

local function runSweep(sweep: (number) -> (), delta: number): { unknown }?
	local failures: { unknown }? = nil
	while true do
		local ok, problem: unknown = pcall(sweep, delta)
		if ok then
			break
		end
		failures = collect(failures, problem)
	end
	return failures
end

local function runBatched(reactor: Types.Reactor, sweep: (number) -> (), delta: number): { unknown }?
	local failures: { unknown }? = nil
	local ok, problem: unknown = pcall(Reactor.batch, reactor, function(): unknown
		failures = runSweep(sweep, delta)
		return nil
	end)
	return if ok then failures else collect(failures, problem)
end

local function dispatcher<S>(set: Set<S & Slotted>, reactor: Types.Reactor?, sweep: (number) -> ()): (number) -> ()
	return function(delta: number)
		local cursor, limit, dispatching = set.cursor, set.limit, set.dispatching
		set.cursor, set.limit, set.dispatching = 0, set.count, true
		local failures: { unknown }?
		if reactor == nil or reactor.batching then
			failures = runSweep(sweep, delta)
		else
			failures = runBatched(reactor, sweep, delta)
		end
		set.cursor, set.limit, set.dispatching = cursor, limit, dispatching
		compact(set)
		if failures then
			Owner.raiseAll(failures)
		end
	end
end

return {
	create = create,
	start = start,
	stop = stop,
	releaser = releaser,
	dispatcher = dispatcher,
}
