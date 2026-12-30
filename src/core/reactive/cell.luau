--!strict
--!native

local Entries = require "../ownership/entries"
local Evaluation = require "./evaluation"
local Tracking = require "./tracking"
local Graph = Tracking.graph
local Dynamic = Evaluation.dynamic
local Nodes = Evaluation.nodes
local diagnostics = Evaluation.diagnostics
local markStale = Graph.markStale
local settleTouched = Graph.settleTouched
local runNow = Graph.reactor.runNow
local refresh = Tracking.refresh
local same = Tracking.same
local compare = Tracking.compare
local clockState = Graph.clock
local stats = Evaluation.stats
local statsOn = stats.state
local validationState = Evaluation.validation

type Node = Evaluation.Node
type Value<T> = Evaluation.Value<T>

local CLEAN = 0
local CHECK = 1
local DIRTY = 2
local RELEASED = 4

local CELL = {}
CELL.__index = CELL
CELL.version = 0
CELL.state = CLEAN

local function coalesced(self: Node, incoming: unknown)
	if self.coalescing == nil then
		CELL.set(self, incoming)
	elseif type(incoming) == "number" or self.value ~= incoming then
		self.value = incoming
	end
end

local function publish(node: Node, first: Node, coalesces: boolean)
	local kind = first.kind
	if statsOn.enabled then
		stats.bump "cellWrites"
		Evaluation.countNotification(node)
		statsOn.recorder.write(node, false)
	elseif kind ~= 1 then
		local target: Node? = nil
		if kind ~= nil then
			target = first
		elseif first.groupReactor or first[4] == nil then
			target = first[2] or first
		end
		if target ~= nil and (target.state == nil or target.run ~= nil) then
			local state = target.state
			if state == CHECK then
				target.state = DIRTY
				return
			end
			local reactor = target.reactor
			if state ~= DIRTY then
				if state ~= nil then
					target.state = DIRTY
				end
				if not reactor.batching then
					runNow(target)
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
				and (state == nil or (target.group and target.ver1 >= -2))
				and not validationState.validating
			then
				Graph.coalesce(node, target, coalesced)
			end
			return
		end
	end
	markStale(node, DIRTY)
	settleTouched()
end

local function store(self: Node, incoming: unknown, unchanged: boolean, coalesces: boolean)
	if unchanged then
		if statsOn.enabled then
			stats.bump "cellWritesSuppressed"
			statsOn.recorder.write(self, true)
		end
		return
	end
	self.value = incoming
	self.version = Graph.nextVersion()
	local first = self.first
	if first ~= nil then
		publish(self, first, coalesces)
	elseif statsOn.enabled then
		stats.bump "cellWrites"
		Evaluation.countNotification(self)
		statsOn.recorder.write(self, false)
	end
end

function CELL.peek(self: Node): unknown
	return self.value
end

function CELL.set(self: Node, incoming: unknown)
	if validationState.instrumented then
		store(self, incoming, Evaluation.call(same, self.value, incoming), true)
		return
	end
	if self.value == incoming then
		return
	end
	self.value = incoming
	local version = clockState.now + 1
	clockState.now = version
	self.version = version
	local first = self.first
	if first == nil then
		return
	end
	local reactor = first.groupReactor
	if reactor then
		if not reactor.batching then
			runNow(first)
			return
		elseif not first.queued then
			first.queued = true
			local count = reactor.count + 1
			reactor.count = count
			reactor.queue[count] = first
			return
		end
	end
	publish(self, first, true)
end

local EQUAL = {}
EQUAL.__index = EQUAL
EQUAL.version = 0
EQUAL.state = CLEAN

function EQUAL.set(self: Node, incoming: unknown)
	store(self, incoming, Evaluation.call(compare, self.equals, self.value, incoming), false)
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

local function makeLazy(initial: () -> unknown, equals: unknown): unknown
	return setmetatable({ initial = initial, refresh = establish, equals = equals }, LAZY)
end

local FORMULA = {}
FORMULA.__index = FORMULA
FORMULA.kind = 1
FORMULA.groupReactor = false
FORMULA.refresh = refresh

function FORMULA.peek(self: Node): unknown
	if self.state ~= CLEAN then
		refresh(self)
		if self.state == RELEASED then
			Tracking.disposed()
		end
	end
	return self.value
end

local function readOnly(_self: unknown): ()
	return diagnostics().raise("reactive/read-only", "a formula cannot be set", {
		contract = "a formula derives its value from what it reads",
		fix = "set a cell the formula reads, or use a cell instead",
	})
end

FORMULA.set = readOnly
FORMULA.update = readOnly

Nodes.adopt(FORMULA)

local function dispose(self: Node)
	local owner = self.owner
	if owner ~= nil then
		self.owner = nil
		Entries.unholdSubject(owner, self)
	end
	local ver = self.version
	if ver >= 0 then
		self.version = -1 - ver
	end
	Tracking.release(self)
	self.value = nil
	self.equals = nil
end

local function cutoff(self: Node)
	local node = self
	if self.state == RELEASED or self.first == nil then
		return
	end
	local ver = self.version
	local before = if ver < 0 then -1 - ver else ver
	local ok = pcall(refresh, node)
	if not ok or self.version ~= before then
		markStale(self, DIRTY)
	end
end

function FORMULA.dispose(self: Node)
	dispose(self)
end

function FORMULA.drop(self: Node)
	if self.state ~= RELEASED then
		self.owner = nil
		dispose(self)
	end
end

type Fresh = {
	[number]: Node?,
	kind: number,
	version: number,
	state: number,
	body: (use: Evaluation.NodeUse) -> unknown,
	value: unknown,
	ver1: number,
	first: Node?,
	owner: Entries.Owner?,
	equals: unknown,
	cutoff: ((Node) -> ())?,
}

local function formula(body: (use: Evaluation.NodeUse) -> unknown, equals: unknown, owner: Entries.Owner?): unknown
	local node: Fresh = {
		nil,
		nil,
		kind = 1,
		version = -1,
		state = DIRTY,
		body = body,
		value = nil,
		ver1 = -1,
		first = nil,
		owner = owner,
	}
	if equals ~= nil then
		node.equals = equals
		node.cutoff = cutoff
		node.kind = 2
	end
	setmetatable(node, FORMULA)
	if owner ~= nil then
		Entries.holdSubject(owner, Nodes.releaseReactive, node)
	end
	return node
end

local mapped: { [unknown]: Evaluation.Mapping } = {}
setmetatable(mapped, { __mode = "ks" })

local function map<T, R>(source: Evaluation.ReadOnlyValue<T>, transform: (T) -> R): Evaluation.Body<R>
	local function body(use: Evaluation.Use): R
		return transform(use(source))
	end
	mapped[body] = Dynamic.mapping {
		source = source,
		transform = transform,
	}
	return body
end

return {
	map = map,
	mapped = mapped,
	cell = Dynamic.cell(make),
	formula = Dynamic.formula(formula),
	lazyCell = Dynamic.lazyCell(makeLazy),
	isValue = Nodes.isNode,
	asValue = Nodes.asValue,
	nodeCell = Dynamic.nodeCell(make),
	defaultEquals = same,
}
