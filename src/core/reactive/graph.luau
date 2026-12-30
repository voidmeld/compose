--!strict
--!native

local Evaluation = require "./evaluation"
local Reactor = require "./reactor"
local Dynamic = Evaluation.dynamic
local enqueue = Reactor.enqueue
local touched = Reactor.touched
local statsOn = Evaluation.stats.state

type Node = Evaluation.Node
type Reactor = Evaluation.Reactor

local WEAK_KEYS = table.freeze { __mode = "ks" }
local UNKNOWN = 0.5
local CLEAN = 0
local CHECK = 1
local DIRTY = 2
local RETRY = 3
local RELEASED = 4
local LEADER = 5
local COALESCED = 6

local record: (Node, Node) -> Node = Dynamic.record(function(producer: Node, consumer: Node)
	return { producer, consumer, nil, nil }
end)

local clock = { now = 0 }

local function nextVersion(): number
	local version = clock.now + 1
	clock.now = version
	return version
end

local observations: { [Node]: (boolean) -> () } = {}
setmetatable(observations, WEAK_KEYS)
local observing = 0

local function observe(producer: Node, callback: ((boolean) -> ())?)
	local existing = observations[producer]
	if callback ~= nil then
		if existing == nil then
			observing += 1
		end
		observations[producer] = callback
	elseif existing ~= nil then
		observing -= 1
		observations[producer] = nil
	end
end

local function notifyObserved(producer: Node, observed: boolean)
	local callback = observations[producer]
	if callback then
		callback(observed)
	end
end

local coalesced: { [Node]: boolean } = {}
setmetatable(coalesced, WEAK_KEYS)

local function resumeSet(producer: Node)
	if not producer.coalescing then
		return
	end
	local first = producer.first
	if first ~= nil then
		local consumer = if first.kind ~= nil then first else first[2]
		if consumer ~= nil then
			consumer.coalesced = nil
			if consumer.state == COALESCED then
				consumer.state = DIRTY
			end
		else
			local version = first.version
			if version < 0 then
				first.version = -version - 1
			end
			if first[4] == nil and first.cellWrite == false then
				first.cellWrite = nil
			end
		end
	end
	producer.coalescing = nil
	Dynamic.write(producer, "set", nil)
	coalesced[producer] = nil
end

statsOn.resume = function()
	for producer in coalesced do
		resumeSet(producer)
	end
end

local function coalesce(producer: Node, consumer: Node, set: (Node, unknown) -> ())
	if producer.coalescing then
		return
	end
	producer.coalescing = 1
	Dynamic.write(producer, "set", set)
	if consumer.state == nil then
		consumer.version = -consumer.version - 1
		if consumer.cellWrite then
			consumer.cellWrite = false
		end
	else
		consumer.coalesced = producer
		consumer.state = COALESCED
	end
	coalesced[producer] = true
end

local function link(producer: Node, first: Node, edge: Node)
	if producer.coalescing ~= nil then
		resumeSet(producer)
	end
	if first.kind ~= nil then
		local direct = first
		first = record(producer, direct)
		producer.first = first
		if direct[1] == producer and direct.ver1 >= 0 then
			direct[2] = first
		end
	elseif first.listenerGroup and (edge[2] ~= nil or edge.reactor ~= first.reactor) then
		first.listenerGroup = false
		first.groupReactor = false
	end
	if first.cellWrite then
		first.cellWrite = false
	end
	local last = first[3] or first
	last[4] = edge
	edge[3] = last
	first[3] = edge
end

local function append(producer: Node, edge: Node)
	local first = producer.first
	if first == nil then
		producer.first = edge
		if observing > 0 then
			notifyObserved(producer, true)
		end
		return
	end
	link(producer, first, edge)
	if edge.cellWrite then
		edge.cellWrite = false
	end
end

local function subscribe(producer: Node, consumer: Node): Node
	local first = producer.first
	if first ~= nil then
		local edge = record(producer, consumer)
		link(producer, first, edge)
		return edge
	end
	local edge = if consumer.kind ~= nil then consumer else record(producer, consumer)
	producer.first = edge
	if observing > 0 then
		notifyObserved(producer, true)
	end
	return edge
end

local function detach(edge: Node)
	local producer = edge[1]
	if producer == nil then
		return
	end
	if producer.coalescing then
		resumeSet(producer)
	end
	local first = producer.first
	local following = edge[4]
	if edge == first and following == nil then
		producer.first = nil
		if observing > 0 then
			notifyObserved(producer, false)
		end
		return
	end
	local previous = edge[3]
	if edge == first then
		producer.first = following
		if following ~= nil then
			following[3] = if following == previous then nil else previous
			if following[2] == nil then
				local grouped = edge.listenerGroup == true
				if following.listenerGroup ~= grouped then
					following.listenerGroup = grouped
				end
				if not grouped then
					following.groupReactor = false
				end
			end
		end
	else
		if previous ~= nil then
			previous[4] = following
		end
		if following ~= nil then
			following[3] = previous
		elseif first ~= nil then
			first[3] = if first == previous then nil else previous
		end
	end
	if previous ~= nil then
		edge[3] = nil
	end
	if following ~= nil then
		edge[4] = nil
	end
end

local function unsubscribe(producer: Node, consumer: Node, edge: Node?)
	if producer.first == consumer then
		if producer.coalescing then
			resumeSet(producer)
		end
		producer.first = nil
		if observing > 0 then
			notifyObserved(producer, false)
		end
		return
	end
	if edge ~= nil and edge ~= consumer then
		detach(edge)
		return
	end
	local current = producer.first
	while current ~= nil do
		if current[2] == consumer then
			detach(current)
			return
		end
		current = current[4]
	end
end

local function trim(consumer: Node, from: number)
	local ver1 = consumer.ver1
	if ver1 >= 0 then
		if from == 0 then
			unsubscribe(consumer[1], consumer, consumer[2])
			consumer[2] = nil
			consumer[1] = nil
			consumer.ver1 = -1
		end
		return
	end
	if -1 - ver1 <= from then
		return
	end
	local vers, links = consumer.vers, consumer.links
	for slot = -1 - ver1, from + 1, -1 do
		unsubscribe(consumer[slot], consumer, if links ~= nil then links[slot] else nil)
		consumer[slot] = nil
		if links ~= nil then
			links[slot] = nil
		end
		vers[slot] = nil
	end
	consumer.ver1 = -1 - from
end

local function depend(consumer: Node, from: number, producer: Node)
	trim(consumer, from)
	local slot = from + 1
	local vers = consumer.vers
	if vers == nil then
		if slot == 1 then
			consumer[1] = producer
			consumer.ver1 = UNKNOWN
			local edge = subscribe(producer, consumer)
			if edge ~= consumer then
				consumer[2] = edge
			end
			return
		end
		local edge = consumer[2]
		vers = { consumer.ver1 }
		consumer.vers = vers
		consumer.links = if edge ~= nil then { edge } else nil
	end
	consumer[slot] = producer
	vers[slot] = UNKNOWN
	consumer.ver1 = -1 - slot
	local edge = subscribe(producer, consumer)
	local links = consumer.links
	if links ~= nil then
		links[slot] = edge
	elseif edge ~= consumer then
		local made: { Node } = {}
		for index = 1, from do
			made[index] = consumer
		end
		made[slot] = edge
		consumer.links = made
	end
end

local invalidated: { Node } = {}
local spare: { Node }? = nil

local function markStale(producer: Node, state: number)
	local from = producer
	while true do
		local first = from.first
		if first == nil then
			return
		end
		if statsOn.enabled then
			Evaluation.recordEdges(from, first)
		end
		local directKind = first.kind
		if directKind ~= nil then
			local current = first.state
			if current == CLEAN or current == RETRY then
				first.state = state
				if directKind > 2 then
					enqueue(first)
					return
				end
				local version = first.version
				if version >= 0 then
					first.version = -1 - version
				end
				if directKind == 1 then
					from = first
					state = CHECK
					continue
				end
				local cutoff = first.cutoff
				if cutoff ~= nil then
					cutoff(first)
				end
			elseif current < state then
				first.state = state
			end
			return
		end

		local source: Node? = nil
		local scheduled: Reactor? = nil
		local grouped: Reactor? = nil
		local edge = first
		repeat
			local consumer = edge[2]
			local following = edge[4]
			if consumer == nil then
				local reactor = edge.reactor
				if reactor ~= scheduled then
					scheduled = reactor
					enqueue(edge)
				end
			else
				local current = consumer.state
				if current == CLEAN or current == RETRY then
					local kind = consumer.kind
					consumer.state = state
					if kind == nil then
						local onStale = consumer.onStale
						if onStale ~= nil then
							onStale()
						end
						table.insert(invalidated, consumer)
					elseif kind <= 2 then
						local version = consumer.version
						if version >= 0 then
							consumer.version = -1 - version
						end
						local cutoff = if kind == 2 then consumer.cutoff else nil
						if cutoff ~= nil then
							cutoff(consumer)
						elseif following == nil then
							source = consumer
						else
							markStale(consumer, CHECK)
						end
					elseif kind == 4 and state == DIRTY and consumer.ver1 >= -2 then
						local reactor = consumer.reactor
						if reactor ~= grouped then
							grouped = reactor
							consumer.source = from
							consumer.state = LEADER
							enqueue(consumer)
						end
					else
						enqueue(consumer)
					end
				elseif current < state then
					consumer.state = state
				end
			end
			edge = following
		until edge == nil
		if source == nil then
			return
		end
		from = source
		state = CHECK
	end
end

local function settleInvalidated()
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

local function settleTouched()
	if invalidated[1] ~= nil then
		settleInvalidated()
	elseif touched.count > 0 then
		Reactor.settleTouched()
	end
end

return {
	reactor = Reactor,
	clock = clock,
	nextVersion = nextVersion,
	observe = observe,
	coalesce = coalesce,
	resumeSet = resumeSet,
	append = append,
	detach = detach,
	trim = trim,
	depend = depend,
	markStale = markStale,
	settleTouched = settleTouched,
	UNKNOWN = UNKNOWN,
}
