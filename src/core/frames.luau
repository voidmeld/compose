--!strict

local Host = require "./host"
local Owner = require "./ownership/owner"
local Reactor = require "./reactive/reactor"

local function share(frames: Host.Frames, reactor: Reactor.Reactor): Host.Frames
	local listeners: { { live: boolean, body: (number) -> () } } = {}
	local stop: Host.Unsubscribe? = nil
	local active = 0
	local stale = 0
	local function compact()
		if active > 0 or stale == 0 then
			return
		end
		stale = 0
		local write = 0
		for _, entry in listeners do
			if entry.live then
				write += 1
				listeners[write] = entry
			end
		end
		for index = #listeners, write + 1, -1 do
			listeners[index] = nil
		end
		if write == 0 and stop then
			local release = stop
			stop = nil
			release()
		end
	end
	local pendingFailures: { unknown }? = nil
	local function dispatch(delta: number)
		local total = #listeners
		if total == 1 then
			local only = listeners[1]
			if only ~= nil and only.live then
				local ok, problem: unknown = pcall(only.body, delta)
				if not ok then
					local failures = pendingFailures or {}
					pendingFailures = failures
					table.insert(failures, problem)
				end
			end
			return
		end
		local snapshot = table.clone(listeners)
		local position = 0
		local function sweep()
			while position < #snapshot do
				position += 1
				local current = snapshot[position]
				if current.live then
					current.body(delta)
				end
			end
		end
		while true do
			local ran, problem: unknown = pcall(sweep)
			if ran then
				break
			end
			local failures = pendingFailures or {}
			pendingFailures = failures
			table.insert(failures, problem)
		end
	end
	local currentDelta = 0
	local function runDispatch()
		dispatch(currentDelta)
	end
	local function runBatched()
		Reactor.batch(reactor, runDispatch)
	end
	local phased = frames.onPhase
	return {
		now = frames.now,
		onPhase = if phased
			then function(phase: string, body: (number) -> (), priority: number?): Host.Unsubscribe
				local phaseDelta = 0
				local live = true
				local function run()
					body(phaseDelta)
				end
				local release = phased(phase, function(delta)
					if not live then
						return
					end
					phaseDelta = delta
					Reactor.batch(reactor, run)
				end, priority)
				return function()
					if live then
						live = false
						release()
					end
				end
			end
			else nil,
		onFrame = function(body: (number) -> ()): Host.Unsubscribe
			local entry = { live = true, body = body }
			table.insert(listeners, entry)
			if stop == nil then
				stop = frames.onFrame(function(delta)
					local previousDelta = currentDelta
					local previousFailures = pendingFailures
					currentDelta = delta
					pendingFailures = nil
					active += 1
					local ok, failure: unknown = pcall(runBatched)
					local failures = pendingFailures
					currentDelta = previousDelta
					pendingFailures = previousFailures
					active -= 1
					compact()
					if not ok then
						local collected = failures or {}
						failures = collected
						table.insert(collected, failure)
					end
					if failures ~= nil then
						Owner.raiseAll(failures)
					end
				end)
			end
			return function()
				if entry.live then
					entry.live = false
					stale += 1
				end
				compact()
			end
		end,
	}
end

return share
