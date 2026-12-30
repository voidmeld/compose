--!strict
--!native

local Dynamic = require "../dynamic"
local Evaluation = require "./evaluation"
local Types = require "./types"
local statsOn = Evaluation.stats.state

type Node = Types.Node

local WEAK_KEYS = table.freeze { __mode = "ks" }
local UNKNOWN = 0.5
local DIRTY = 2
local COALESCED = 6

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
	if callback ~= nil and existing == nil then
		observing += 1
	elseif callback == nil and existing ~= nil then
		observing -= 1
	end
	if callback == nil then
		observations[producer] = nil
	else
		observations[producer] = callback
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
	if producer.coalescing then
		local first = producer.first
		if first ~= nil then
			if first.kind ~= nil then
				first.coalesced = nil
				if first.state == COALESCED then
					first.state = DIRTY
				end
			else
				local consumer = first[2]
				if consumer ~= nil then
					consumer.coalesced = nil
					if consumer.state == COALESCED then
						consumer.state = DIRTY
					end
				else
					local version = first.version
					if version ~= nil and version < 0 then
						first.version = -version - 1
					end
					if first[4] == nil then
						if first.cellWrite == false then
							first.cellWrite = nil
						end
						if first.cellMappedWrite == false then
							first.cellMappedWrite = nil
						end
					end
				end
			end
		end
		producer.coalescing = nil
		Dynamic.write(producer, "set", nil)
		coalesced[producer] = nil
	end
end

statsOn.resume = function()
	for producer in coalesced do
		resumeSet(producer)
	end
end

local function coalesce(producer: Node, consumer: Node, set: (Node, unknown) -> ())
	if not producer.coalescing then
		producer.coalescing = 1
		Dynamic.write(producer, "set", set)
		if consumer.state == nil then
			consumer.version = -(consumer.version or 0) - 1
			if consumer.cellWrite then
				consumer.cellWrite = false
			end
			if consumer.cellMappedWrite then
				consumer.cellMappedWrite = false
			end
		else
			consumer.coalesced = producer
			consumer.state = COALESCED
		end
		coalesced[producer] = true
	end
end

local function promoteFirst(producer: Node, direct: Node): Node
	local promoted: Node = { producer, direct, nil, nil }
	producer.first = promoted
	if direct[1] == producer then
		direct[2] = promoted
	end
	return promoted
end

local function link(producer: Node, first: Node, edge: Node)
	if producer.coalescing ~= nil then
		resumeSet(producer)
	end
	if first.kind ~= nil then
		first = promoteFirst(producer, first)
	elseif first.listenerGroup and (edge[2] ~= nil or edge.reactor ~= first.reactor) then
		first.listenerGroup = false
		first.groupReactor = false
	end
	if first.cellWrite then
		first.cellWrite = false
	end
	if first.cellMappedWrite then
		first.cellMappedWrite = false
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
	if edge.cellMappedWrite then
		edge.cellMappedWrite = false
	end
end

local function subscribe(producer: Node, consumer: Node): Node
	local first = producer.first
	if first ~= nil then
		local edge: Node = { producer, consumer, nil, nil }
		link(producer, first, edge)
		return edge
	end
	if consumer.kind ~= nil then
		producer.first = consumer
	else
		producer.first = { producer, consumer, nil, nil }
	end
	if observing > 0 then
		notifyObserved(producer, true)
	end
	return producer.first or consumer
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
	local previous = edge[3]
	local following = edge[4]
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
	if observing > 0 and producer.first == nil then
		notifyObserved(producer, false)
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

local function dependencySpan(consumer: Node): number
	local ver1 = consumer.ver1
	if ver1 == nil then
		return 0
	end
	return if ver1 < 0 then -1 - ver1 else 2
end

local function trim(consumer: Node, from: number)
	local ver1 = consumer.ver1
	if ver1 == nil then
		return
	end
	local span = if ver1 < 0 then -1 - ver1 else 2
	if span <= from then
		return
	end
	local vers = consumer.vers
	for slot = span - 1, from + 1, -2 do
		local producer = consumer[slot]
		if producer ~= nil then
			unsubscribe(producer, consumer, consumer[slot + 1])
			consumer[slot + 1] = nil
			consumer[slot] = nil
		end
		if vers ~= nil then
			vers[slot + 1] = nil
			vers[slot] = nil
		end
	end
	consumer.ver1 = if ver1 < 0 then -1 - from else nil
end

local function depend(consumer: Node, from: number, producer: Node)
	trim(consumer, from)
	local ver1 = consumer.ver1
	local slot = from + 1
	consumer[slot] = producer
	consumer[slot + 1] = consumer
	if from == 0 and ver1 == nil then
		consumer.ver1 = UNKNOWN
	else
		local vers = consumer.vers
		if vers == nil then
			consumer.vers = { ver1, UNKNOWN, UNKNOWN, UNKNOWN }
		else
			vers[slot] = UNKNOWN
			vers[slot + 1] = UNKNOWN
		end
		consumer.ver1 = -3 - from
	end
	local edge = subscribe(producer, consumer)
	if edge ~= consumer then
		consumer[slot + 1] = edge
	end
end

return {
	clock = clock,
	nextVersion = nextVersion,
	observe = observe,
	coalesce = coalesce,
	resumeSet = resumeSet,
	append = append,
	detach = detach,
	dependencySpan = dependencySpan,
	trim = trim,
	depend = depend,
	UNKNOWN = UNKNOWN,
}
