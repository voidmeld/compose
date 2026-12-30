--!strict
--!native

local Evaluation = require "./evaluation"
local Reactor = require "./reactor"
local Types = require "./types"
local stats = Evaluation.stats
local statsOn = stats.state

type Node = Types.Node

local CLEAN = 0
local CHECK = 1
local DIRTY = 2
local RETRY = 3
local RELEASED = 4
local LEADER = 5

local invalidated: { Node } = {}
local spare: { Node }? = nil

local function kindOf(producer: Node): string
	return if producer.state ~= nil and producer.refresh ~= nil then "formula" else "cell"
end

local function markStale(producer: Node, state: number)
	local source: Node? = producer
	local statsDisabled = not statsOn.enabled
	while source ~= nil do
		local from = source
		source = nil
		local edge = from.first
		if edge == nil then
			break
		end
		local directKind = edge.kind
		if directKind ~= nil then
			if not statsDisabled then
				statsOn.recorder.edge(from, kindOf(from), edge)
			end
			local current = edge.state
			if current == CLEAN then
				edge.state = state
				if directKind == 1 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
					source = edge
					state = CHECK
					continue
				elseif directKind == 2 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
					local cutoff = edge.cutoff
					if cutoff ~= nil then
						cutoff(edge)
					end
				else
					Reactor.enqueue(edge)
				end
			elseif current == nil or current < state or current == RETRY then
				local wasRetry = current == nil or current == RETRY
				edge.state = state
				if directKind == 1 or directKind == 2 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
				end
				if wasRetry then
					if directKind == 1 then
						source = edge
					elseif directKind == 2 then
						local cutoff = edge.cutoff
						if cutoff ~= nil then
							cutoff(edge)
						end
					else
						Reactor.enqueue(edge)
					end
				end
			end
			state = CHECK
			continue
		end
		if not statsDisabled then
			local kind = kindOf(from)
			local recorded: Node? = edge
			while recorded ~= nil do
				statsOn.recorder.edge(from, kind, recorded[2] or recorded)
				recorded = recorded[4]
			end
		end

		local scheduled: Types.Reactor? = nil
		local grouped: Types.Reactor? = nil
		while edge ~= nil do
			local consumer = edge[2]
			local following = edge[4]
			if consumer == nil then
				local reactor = edge.reactor
				if reactor ~= scheduled then
					scheduled = reactor
					Reactor.enqueue(edge)
				end
			else
				local current = consumer.state or CLEAN
				local kind = consumer.kind
				local retry = current == RETRY
				if current < state or retry then
					consumer.state = state
					if kind == 1 or kind == 2 then
						local version = consumer.version
						if version ~= nil and version >= 0 then
							consumer.version = -1 - version
						end
					end
					if current == CLEAN or retry then
						if kind == 1 then
							local listener = consumer.first
							if following == nil then
								source = consumer
							elseif
								statsDisabled
								and listener ~= nil
								and listener[4] == nil
								and listener.kind == nil
								and listener[2] == nil
							then
								Reactor.enqueue(listener)
							elseif listener ~= nil then
								markStale(consumer, CHECK)
							end
						elseif kind == 2 then
							local cutoff = consumer.cutoff
							if cutoff ~= nil then
								cutoff(consumer)
							end
						elseif kind == nil then
							local onStale = consumer.onStale
							if onStale ~= nil then
								onStale()
							end
							table.insert(invalidated, consumer)
						elseif state == DIRTY and kind == 4 then
							local reactor = consumer.reactor
							if (consumer.ver1 or 0) < -3 then
								Reactor.enqueue(consumer)
							elseif reactor ~= grouped then
								grouped = reactor
								consumer.source = from
								consumer.state = LEADER
								Reactor.enqueue(consumer)
							end
						else
							Reactor.enqueue(consumer)
						end
					end
				end
			end
			edge = following
		end
		state = CHECK
	end
end

local function settleTouched()
	if #invalidated == 0 then
		Reactor.settleTouched()
		return
	end
	local failures: { string }? = nil
	while #invalidated > 0 do
		local pending = invalidated
		invalidated = spare or {}
		spare = nil
		for _, node in pending do
			local invalidate = node.invalidate
			if invalidate ~= nil and node.state ~= RELEASED then
				local ok, failure: unknown = pcall(invalidate, node)
				if not ok then
					failures = failures or {}
					table.insert(failures, tostring(failure))
				end
			end
		end
		table.clear(pending)
		spare = pending
	end
	if failures == nil then
		Reactor.settleTouched()
		return
	end
	local ok, failure: unknown = pcall(Reactor.settleTouched)
	if not ok then
		table.insert(failures, tostring(failure))
	end
	error(table.concat(failures, "\n"), 0)
end

local function subscriberCount(producer: Node): number
	local first = producer.first
	if first == nil then
		return 0
	end
	if first.kind ~= nil then
		return 1
	end
	local total = 0
	local edge: Node? = first
	while edge ~= nil do
		total += 1
		edge = edge[4]
	end
	return total
end

local function countNotification(producer: Node)
	if statsOn.enabled then
		local count = subscriberCount(producer)
		stats.bump("notifications", count)
		statsOn.recorder.wake(producer, kindOf(producer), count)
	end
end

return {
	markStale = markStale,
	settleTouched = settleTouched,
	countNotification = countNotification,
}
