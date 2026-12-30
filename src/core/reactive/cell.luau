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
local CLEAN = Graph.CLEAN
local same = Graph.same
local compare = Graph.compare

local function suppress(self: Node)
	if statsOn.enabled then
		stats.bump "cellWritesSuppressed"
		statsOn.recorder.write(self, true)
	end
end

local CELL = {}
CELL.__index = CELL
CELL.version = 0
CELL.state = Graph.CLEAN

local function coalesced(self: Node, incoming: unknown)
	if self.coalescing == nil then
		CELL.set(self, incoming)
	elseif type(incoming) == "number" or self.value ~= incoming then
		self.value = incoming
	end
end

local function publish(node: Node, first: Node, coalesces: boolean)
	if statsOn.enabled then
		stats.bump "cellWrites"
		Graph.countNotification(node)
		statsOn.recorder.write(node, false)
	else
		local target: Node? = nil
		if first.kind ~= nil then
			target = first
		elseif first.groupReactor or first[4] == nil then
			target = first[2] or first
		end
		local state = if target ~= nil then target.state else nil
		if target ~= nil and (state == nil or target.run ~= nil) then
			if state == CHECK then
				target.state = DIRTY
				return
			end
			local reactor = target.reactor
			if state ~= DIRTY then
				if state ~= nil then
					target.state = DIRTY
				end
				if reactor == nil or not reactor.batching then
					Reactor.runNow(target)
					return
				elseif not target.queued then
					target.queued = true
					local count = reactor.count + 1
					reactor.count = count
					reactor.queue[count] = target
					return
				end
			end
			if
				coalesces
				and target.queued
				and (state == nil or (target.group and (target.ver1 or 0) >= -3))
				and not validationState.validating
			then
				Graph.coalesce(node, target, coalesced)
			end
			return
		end
	end
	Graph.markStale(node, DIRTY)
	Graph.settleTouched()
end

local function publishIdle(node: Node)
	if statsOn.enabled then
		stats.bump "cellWrites"
		Graph.countNotification(node)
		statsOn.recorder.write(node, false)
	end
end

function CELL.peek(self: Node): unknown
	return self.value
end

function CELL.set(self: Node, incoming: unknown)
	local current = self.value
	if current == incoming and not validationState.validating then
		suppress(self)
		return
	elseif validationState.validating and Evaluation.call(same, current, incoming) then
		suppress(self)
		return
	end
	self.value = incoming
	local version = clockState.now + 1
	clockState.now = version
	self.version = version
	local first = self.first
	if first == nil then
		publishIdle(self)
		return
	end
	local reactor = first.groupReactor
	if reactor and not statsOn.enabled then
		if not reactor.batching then
			Reactor.runNow(first)
			return
		elseif not first.queued then
			first.queued = true
			local count = reactor.count + 1
			reactor.count = count
			reactor.queue[count] = first
			return
		end
	elseif (first.kind or 0) >= 3 and first.state == CLEAN and not first.queued and not statsOn.enabled then
		first.state = DIRTY
		reactor = first.reactor
		if reactor and reactor.batching then
			first.queued = true
			local count = reactor.count + 1
			reactor.count = count
			reactor.queue[count] = first
		else
			Reactor.runNow(first)
		end
		return
	end
	publish(self, first, true)
end

local EQUAL = {}
EQUAL.__index = EQUAL
EQUAL.version = 0
EQUAL.state = Graph.CLEAN

function EQUAL.set(self: Node, incoming: unknown)
	if Evaluation.call(compare, self.equals, self.value, incoming) then
		suppress(self)
		return
	end
	self.value = incoming
	local version = clockState.now + 1
	clockState.now = version
	self.version = version
	local first = self.first
	if first == nil then
		publishIdle(self)
	else
		publish(self, first, false)
	end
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
	local initial = node.initial
	if initial ~= nil then
		node.value = Evaluation.call(initial)
		node.initial = nil
	end
	node.refresh = nil
	setmetatable(node, if node.equals ~= nil then EQUAL else CELL)
end

function LAZY.peek(self: Node): unknown
	establish(self)
	return self.value
end

function LAZY.set(self: Node & Value<unknown>, incoming: unknown)
	establish(self)
	self:set(incoming)
end

Nodes.adopt(CELL)
Nodes.adopt(EQUAL)
Nodes.adopt(LAZY)

local function make(initial: unknown, equals: unknown): unknown
	if equals ~= nil then
		return setmetatable({ value = initial, version = 0, equals = equals }, EQUAL)
	end
	return setmetatable({ value = initial, version = 0 }, CELL)
end

local function makeLazy(initial: () -> unknown, equals: unknown): Node
	local node: Node = { initial = initial, refresh = establish, equals = equals }
	setmetatable(node, LAZY)
	return node
end

return {
	cell = Dynamic.cell(make),
	lazyCell = Dynamic.lazyCell(makeLazy),
	isValue = Nodes.isNode,
	asValue = Nodes.asValue,
	nodeCell = Dynamic.nodeCell(make),
	defaultEquals = same,
}
