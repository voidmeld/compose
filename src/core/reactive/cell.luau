--!strict
--!native

local Dynamic = require "../dynamic"
local Evaluation = require "./evaluation"
local Graph = require "./graph"
local Nodes = Graph.nodes
local Reactor = require "./reactor"
local Types = require "./types"
local clockState = Graph.clock
local stats = Evaluation.stats
local statsOn = stats.state
local validationState = Evaluation.validation

type Node = Types.Node
type Value<T> = Types.Value<T>
type Equals<T> = Types.Equals<T>

local DIRTY = Graph.DIRTY
local CHECK = Graph.CHECK

local function suppress(self: Node)
	if statsOn.enabled then
		stats.bump "cellWritesSuppressed"
		statsOn.recorder.write(self, true)
	end
end

local function write(self: Node)
	local version = clockState.now + 1
	clockState.now = version
	self.version = version
	local first = self.first
	if statsOn.enabled then
		stats.bump "cellWrites"
		Graph.countNotification(self)
		statsOn.recorder.write(self, false)
	elseif first == nil then
		return
	else
		local direct = first.kind ~= nil
		local consumer: Node? = if direct then first else first[2]
		if consumer == nil then
			if rawget(first, 4) == nil or first.listenerGroup then
				local reactor = first.reactor
				if reactor ~= nil and reactor.batching then
					if not first.queued then
						first.queued = true
						local count = reactor.count + 1
						reactor.count = count
						reactor.queue[count] = first
					end
				else
					Reactor.runNow(first)
				end
				return
			end
		elseif direct or rawget(first, 4) == nil then
			local state = consumer.state
			if state == DIRTY then
				return
			elseif state == CHECK then
				consumer.state = DIRTY
				return
			elseif consumer.run ~= nil then
				consumer.state = DIRTY
				local reactor = consumer.reactor
				if reactor ~= nil and reactor.batching then
					if not consumer.queued then
						consumer.queued = true
						local count = reactor.count + 1
						reactor.count = count
						reactor.queue[count] = consumer
					end
				else
					Reactor.enqueue(consumer)
					Graph.settleTouched()
				end
				return
			end
		end
	end
	if first == nil then
		return
	end
	Graph.markStale(self, DIRTY)
	Graph.settleTouched()
end

local function same(current: unknown, incoming: unknown): boolean
	return current == incoming
end

local function compare(equals: unknown, current: unknown, incoming: unknown): boolean
	local result = Dynamic.invoke(equals, current, incoming)
	assert(type(result) == "boolean", "Compose equality must return a boolean")
	return result
end

local CELL = {}
CELL.__index = CELL
CELL.version = 0
CELL.state = Graph.CLEAN

function CELL.peek<T>(self: Types.Cache<T>): T
	local cached = self.cache
	if cached == nil then
		return Nodes.readCached(self)
	end
	return cached.value
end

local function coalesced(self: Node, incoming: unknown)
	if self.coalescing == nil then
		CELL.set(self, incoming)
	elseif type(incoming) == "number" or self.value ~= incoming then
		self.value = incoming
	end
end

function CELL.set(self: Node, incoming: unknown)
	local node = self
	local current = node.value
	if validationState.validating then
		if Evaluation.call(same, current, incoming) then
			if statsOn.enabled then
				suppress(node)
			end
			return
		end
	elseif current == incoming then
		if statsOn.enabled then
			suppress(node)
		end
		return
	end
	node.value = incoming
	local first = node.first
	if first == nil then
		local version = clockState.now + 1
		clockState.now = version
		node.version = version
		if statsOn.enabled then
			stats.bump "cellWrites"
			Graph.countNotification(node)
			statsOn.recorder.write(node, false)
		end
		return
	end
	if not statsOn.enabled then
		local groupReactor = first.groupReactor
		if groupReactor then
			local version = clockState.now + 1
			clockState.now = version
			node.version = version
			if groupReactor.batching then
				if not first.queued then
					first.queued = true
					local count = groupReactor.count + 1
					groupReactor.count = count
					groupReactor.queue[count] = first
				elseif not validationState.validating then
					Graph.coalesce(node, first, coalesced)
				end
			else
				Reactor.runNow(first)
			end
			return
		end
		local directKind = first.kind
		if directKind == 4 then
			local state = first.state
			if state == DIRTY then
				if (first.deps == nil or (first.depCount or 0) <= 1) and first.queued then
					Graph.coalesce(node, first, coalesced)
				end
				return
			end
			local version = clockState.now + 1
			clockState.now = version
			node.version = version
			if state == CHECK then
				first.state = DIRTY
				return
			end
			first.state = DIRTY
			local reactor = first.reactor
			if reactor ~= nil and reactor.batching then
				if not first.queued then
					first.queued = true
					local count = reactor.count + 1
					reactor.count = count
					reactor.queue[count] = first
				end
			else
				Reactor.runNow(first)
			end
			return
		end
		local direct = directKind ~= nil
		local consumer: Node? = if direct then first else first[2]
		if consumer == nil then
			if first[4] == nil then
				local version = clockState.now + 1
				clockState.now = version
				node.version = version
				local reactor = first.reactor
				if reactor ~= nil and reactor.batching then
					if not first.queued then
						first.queued = true
						local count = reactor.count + 1
						reactor.count = count
						reactor.queue[count] = first
					elseif not validationState.validating then
						Graph.coalesce(node, first, coalesced)
					end
				else
					Reactor.runNow(first)
				end
				return
			end
		elseif direct or first[4] == nil then
			local state = consumer.state
			if state == DIRTY then
				if consumer.group and (consumer.deps == nil or (consumer.depCount or 0) <= 1) and consumer.queued then
					Graph.coalesce(node, consumer, coalesced)
				elseif not consumer.group then
					local version = clockState.now + 1
					clockState.now = version
					node.version = version
				end
				return
			end
			local version = clockState.now + 1
			clockState.now = version
			node.version = version
			if state == CHECK then
				consumer.state = DIRTY
				return
			elseif consumer.run ~= nil then
				consumer.state = DIRTY
				local reactor = consumer.reactor
				if reactor ~= nil and reactor.batching then
					if not consumer.queued then
						consumer.queued = true
						local count = reactor.count + 1
						reactor.count = count
						reactor.queue[count] = consumer
					end
				else
					Reactor.runNow(consumer)
				end
				return
			end
			Graph.markStale(node, DIRTY)
			Graph.settleTouched()
			return
		end
	end
	local version = clockState.now + 1
	clockState.now = version
	node.version = version
	if statsOn.enabled then
		stats.bump "cellWrites"
		Graph.countNotification(node)
		statsOn.recorder.write(node, false)
	end
	Graph.markStale(node, DIRTY)
	Graph.settleTouched()
end

local EQUAL = {}
EQUAL.__index = EQUAL
EQUAL.version = 0
EQUAL.state = Graph.CLEAN

function EQUAL.set(self: Node, incoming: unknown)
	local node = self
	if Evaluation.call(compare, node.equals, node.value, incoming) then
		if statsOn.enabled then
			suppress(node)
		end
		return
	end
	node.value = incoming
	if node.first == nil and not statsOn.enabled then
		local version = clockState.now + 1
		clockState.now = version
		node.version = version
		return
	end
	write(node)
end

function CELL.update<T>(self: Value<T>, change: (previous: T) -> T)
	self:set(Evaluation.call(change, self:peek()))
end

function CELL.dispose<T>(_self: Value<T>) end

EQUAL.peek = CELL.peek
EQUAL.update = CELL.update
EQUAL.dispose = CELL.dispose

local LAZY = {}
LAZY.__index = LAZY
LAZY.version = -1
LAZY.update = CELL.update
LAZY.dispose = CELL.dispose

local function establish(node: Node)
	if node.cache == nil then
		Dynamic.cache(node, Evaluation.call(assert(node.initial)))
		node.initial = nil
	end
	node.refresh = nil
	setmetatable(node, if node.equals ~= nil then EQUAL else CELL)
end

function LAZY.peek(self: Node): unknown
	establish(self)
	return Nodes.readCached(self)
end

function LAZY.set(self: Node, incoming: unknown)
	establish(self)
	local set = if self.equals ~= nil then EQUAL.set else CELL.set
	set(self, incoming)
end

Nodes.adopt(CELL)
Nodes.adopt(EQUAL)
Nodes.adopt(LAZY)

local cellClass = Dynamic.class(CELL)
local equalClass = Dynamic.class(EQUAL)
local lazyClass = Dynamic.class(LAZY)

type CellData<T> = { value: T, cache: { read value: T }?, equals: Equals<T>? }
type LazyData<T> = { initial: () -> T, refresh: (Node) -> (), equals: Equals<T>?, cache: { read value: T }? }

local function cell<T>(initial: T, equals: Equals<T>?): Value<T>
	local node: CellData<T> = { value = initial, cache = nil }
	node.cache = node
	if equals ~= nil then
		node.equals = equals
		return setmetatable(node, equalClass)
	end
	return setmetatable(node, cellClass)
end

local function lazyCell<T>(initial: () -> T, equals: Equals<T>?): Value<T>
	local node: LazyData<T> = { initial = initial, refresh = establish, equals = equals }
	return setmetatable(node, lazyClass)
end

return {
	cell = cell,
	lazyCell = lazyCell,
	isValue = Nodes.isNode,
	asValue = Nodes.asValue,
	nodeCell = Dynamic.nodeCell(cell),
	defaultEquals = same,
	compare = compare,
}
