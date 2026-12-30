--!strict
--!native
local WEAK_KEYS = table.freeze { __mode = "ks" }

local Dynamic = require "../dynamic"
local Types = require "./types"

export type Counters = {
	cellWrites: number,
	cellWritesSuppressed: number,
	notifications: number,
	formulaRecomputations: number,
	formulaRecomputationsSuppressed: number,
	watchRuns: number,
	watchSchedules: number,
	watchSchedulesCoalesced: number,
	drains: number,
	continuationPasses: number,
}

type Record = Counters & { [string]: number }

local function zeroed(): Record
	return {
		cellWrites = 0,
		cellWritesSuppressed = 0,
		notifications = 0,
		formulaRecomputations = 0,
		formulaRecomputationsSuppressed = 0,
		watchRuns = 0,
		watchSchedules = 0,
		watchSchedulesCoalesced = 0,
		drains = 0,
		continuationPasses = 0,
	}
end

export type Recorder = {
	write: (cell: unknown, suppressed: boolean) -> (),
	wake: (producer: unknown, kind: string, count: number) -> (),
	edge: (producer: unknown, producerKind: string, consumer: Types.Node) -> (),
	recompute: (formula: unknown) -> (),
	suppressedRecompute: (formula: unknown) -> (),
	schedule: (watch: unknown, coalesced: boolean) -> (),
	enterRun: (watch: unknown) -> (),
	hostWrite: () -> (),
	drain: (runs: number, seconds: number) -> (),
	naming: (name: string?) -> (),
	born: (node: unknown, name: string?) -> (),
	nowOrNil: () -> number?,
}

local function ignore(...: unknown) end

local function never(): number?
	return nil
end

local idle: Recorder = {
	write = ignore,
	wake = ignore,
	edge = ignore,
	recompute = ignore,
	suppressedRecompute = ignore,
	schedule = ignore,
	enterRun = ignore,
	hostWrite = ignore,
	drain = ignore,
	naming = ignore,
	born = ignore,
	nowOrNil = never,
}

local validation = { validating = false, instrumented = false }
local counters: Record = zeroed()
local state: { enabled: boolean, resume: (() -> ())?, recorder: Recorder } =
	{ enabled = false, resume = nil, recorder = idle }

local function setEnabled(value: boolean)
	local resume = state.resume
	if value and resume ~= nil then
		resume()
	end
	state.enabled = value
	validation.instrumented = value or validation.validating
end

local function read(): Counters
	return table.clone(counters)
end

local function reset()
	counters = zeroed()
end

local function bump(name: string, amount: number?)
	local record = counters
	record[name] += if amount ~= nil then amount else 1
end

local stats = {
	state = state,
	setEnabled = setEnabled,
	read = read,
	reset = reset,
	bump = bump,
}

export type Node = Types.Node
export type Reactor = Types.Reactor
export type NodeUse = Types.NodeUse
export type Value<T> = Types.Value<T>
export type Release = Types.Release
export type Subject = Types.Subject
export type Host = Types.Host
export type Source<T> = Types.Source<T>
export type PropFunction = Types.PropFunction
export type PropValue = Types.PropValue
export type PropKey = Types.PropKey
export type PropTable = Types.PropTable
export type EventKey = Types.EventKey
export type PropertyKey = Types.PropertyKey
export type GroupKey = Types.GroupKey
export type StaticValue = Types.StaticValue
export type MountPoint = Types.MountPoint
export type Directive = Types.Directive
export type Dispose = Types.Dispose
export type Mapping = Types.Mapping
export type Custody = Types.Custody
export type OwnedCounts = Types.OwnedCounts
export type Owner = Types.Owner
export type Use = Types.Use
export type Body<T> = Types.Body<T>
export type HostNode = Types.HostNode
export type Child = Types.Child
export type ReadOnlyValue<T> = Types.ReadOnlyValue<T>

local runningThread = coroutine.running

export type Evaluation = Types.Frame

local UNTRACKED = -1
local NOBODY = Dynamic.node(table.freeze { version = 0, state = 0, ver1 = -1 })

local evaluations: { [thread]: Evaluation } = {}
setmetatable(evaluations, WEAK_KEYS)
export type Cache = { thread: thread?, frame: Evaluation, active: number, order: number }

local cache: Cache =
	{ thread = nil, frame = { consumer = NOBODY, order = 0, reads = UNTRACKED }, active = 0, order = 0 }

local function activeOn(running: thread): (Evaluation?, thread?)
	if cache.active == 0 then
		return nil, nil
	end
	local own = if running == cache.thread then cache.frame else evaluations[running]
	if own ~= nil and own.order > 0 then
		return own, running
	end
	local inherited: Evaluation? = nil
	local resumer: thread? = nil
	for thread, evaluation in evaluations do
		if
			evaluation.order > 0
			and coroutine.status(thread) == "normal"
			and (inherited == nil or evaluation.order > inherited.order)
		then
			inherited = evaluation
			resumer = thread
		end
	end
	return inherited, resumer
end

local function contextOn(running: thread): (Node?, number, thread?)
	local evaluation, resumer = activeOn(running)
	if evaluation == nil then
		return nil, 0, nil
	end
	return evaluation.consumer, evaluation.order, resumer
end

local function activeFrame(): Evaluation?
	return (activeOn(runningThread()))
end

local function clearReads(consumer: Node)
	local cached = cache.frame
	if cached.consumer == consumer then
		cached.reads = UNTRACKED
	end
	if cache.active > 1 then
		for _, evaluation in evaluations do
			if evaluation.consumer == consumer then
				evaluation.reads = UNTRACKED
			end
		end
	end
end

local function frame(): Evaluation
	local running = runningThread()
	local previous = cache.thread
	local current = cache.frame
	if running == previous then
		return current
	end
	local found = evaluations[running]
	if found ~= nil then
		current = found
	else
		if current.order > 0 then
			current = { consumer = NOBODY, order = 0, reads = UNTRACKED }
		elseif previous ~= nil then
			evaluations[previous] = nil
		end
		evaluations[running] = current
	end
	cache.thread = running
	cache.frame = current
	return current
end

local function enterFrame(consumer: Node?, reads: number?): (Evaluation, Node, number, number)
	local current = frame()
	local previousConsumer, previousOrder, previousReads = current.consumer, current.order, current.reads
	if previousOrder == 0 then
		cache.active += 1
	end
	local order = cache.order + 1
	cache.order = order
	current.consumer = consumer or NOBODY
	current.order = order
	current.reads = reads or UNTRACKED
	return current, previousConsumer, previousOrder, previousReads
end

local function leaveFrame(current: Evaluation, previousConsumer: Node, previousOrder: number, previousReads: number)
	current.consumer = previousConsumer
	current.order = previousOrder
	current.reads = previousReads
	if cache.frame ~= current then
		cache.thread = runningThread()
		cache.frame = current
	end
	if previousOrder == 0 then
		cache.active -= 1
	end
end

local function snapshot(): (Node, number, number)
	local current = frame()
	return current.consumer, current.order, current.reads
end

local function leave(previousConsumer: Node, previousOrder: number, previousReads: number)
	local current = frame()
	if previousOrder == 0 and current.order > 0 then
		cache.active -= 1
	end
	current.consumer = previousConsumer
	current.order = previousOrder
	current.reads = previousReads
end

local yieldCheck: typeof(require "./yield-check")? = nil

local function call<A..., R...>(fn: (A...) -> R..., ...: A...): R...
	if not validation.validating then
		return fn(...)
	end
	local loaded = yieldCheck or require "./yield-check"
	yieldCheck = loaded
	return loaded(fn, ...)
end

local function setValidating(value: boolean)
	local resume = stats.state.resume
	if value and resume ~= nil then
		resume()
	end
	validation.validating = value
	validation.instrumented = value or state.enabled
end

export type PropWrite = (subject: {}, key: string, value: unknown) -> ()
export type PropRead = (subject: {}, key: string) -> unknown

type PropClassRecord = { liveRead: PropRead?, unwritten: unknown }
type PropClassFactory = (Types.Reactor, PropWrite, PropRead?, unknown) -> PropClassRecord

local WEAK_ENTRIES = table.freeze { __mode = "kvs" }

local classes: { [unknown]: boolean } = {}
setmetatable(classes, WEAK_KEYS)

local metatableOf: (subject: unknown) -> unknown = getmetatable

local function asNode(subject: unknown): Node?
	if classes[metatableOf(subject)] ~= nil then
		return Dynamic.node(subject)
	end
	return nil
end

local function dropReactive(subject: unknown): boolean
	if classes[metatableOf(subject)] == nil then
		return false
	end
	local node = Dynamic.node(subject)
	local drop = node.drop
	if drop ~= nil then
		drop(node)
	end
	return true
end

local function releaseReactive(subject: unknown)
	dropReactive(subject)
end

local function adopt(class: {})
	classes[class] = Dynamic.read(class, "peek") ~= nil
end

local classify = Dynamic.classify(function(node: {}, class: {})
	return setmetatable(node, class)
end)

local nodeOf: <T>(value: Types.Cache<T>) -> Node = Dynamic.node

local function isNode(subject: unknown): boolean
	return classes[metatableOf(subject)] == true
end

local function asValueNode(subject: unknown): Node?
	if classes[metatableOf(subject)] == true then
		return Dynamic.valueNode(subject)
	end
	return nil
end

local function asValue(subject: unknown): Types.ReadOnlyValue<unknown>?
	if classes[metatableOf(subject)] == true then
		return Dynamic.valueNode(subject)
	end
	return nil
end

local function identityKey<V>(value: V, _index: number): V
	return value
end

local function propClassCached(make: PropClassFactory): PropClassFactory
	local cachedClasses: { [Types.Reactor]: { [PropWrite]: PropClassRecord } } = {}
	setmetatable(cachedClasses, WEAK_KEYS)
	return function(reactor, write, liveRead, unwritten)
		local writers = cachedClasses[reactor]
		if writers == nil then
			local fresh: { [PropWrite]: PropClassRecord } = {}
			setmetatable(fresh, WEAK_ENTRIES)
			cachedClasses[reactor] = fresh
			writers = fresh
		end
		local class = writers[write]
		if class == nil or class.liveRead ~= liveRead or class.unwritten ~= unwritten then
			class = make(reactor, write, liveRead, unwritten)
			class.liveRead = liveRead
			class.unwritten = unwritten
			writers[write] = class
		end
		return class
	end
end

local function propUnchanged(value: unknown, unwritten: unknown, liveRead: PropRead?, node: {}, key: string): boolean
	if value ~= unwritten and liveRead ~= nil then
		local ok, live = pcall(liveRead, node, key)
		return ok and live == value
	end
	return false
end

local nodes = {
	isNode = isNode,
	dropReactive = dropReactive,
	releaseReactive = releaseReactive,
	adopt = adopt,
	classify = classify,
	asNode = asNode,
	nodeOf = nodeOf,
	asValue = asValue,
	asValueNode = asValueNode,
	identityKey = identityKey,
	propClassCached = propClassCached,
	propUnchanged = propUnchanged,
}

local function kindOf(producer: Node): string
	return if producer.state ~= nil and producer.refresh ~= nil then "formula" else "cell"
end

local function recordEdges(producer: Node, first: Node)
	local kind = kindOf(producer)
	if first.kind ~= nil then
		state.recorder.edge(producer, kind, first)
		return
	end
	local recorded: Node? = first
	while recorded ~= nil do
		state.recorder.edge(producer, kind, recorded[2] or recorded)
		recorded = recorded[4]
	end
end

local function countNotification(producer: Node)
	if state.enabled then
		local count = 0
		local edge = producer.first
		if edge ~= nil and edge.kind ~= nil then
			count = 1
		else
			while edge ~= nil do
				count += 1
				edge = edge[4]
			end
		end
		stats.bump("notifications", count)
		state.recorder.wake(producer, kindOf(producer), count)
	end
end

return {
	NOBODY = NOBODY,
	dynamic = Dynamic,
	inspecting = { active = false },
	recordEdges = recordEdges,
	countNotification = countNotification,
	nodes = nodes,
	diagnostics = Dynamic.diagnostics,
	stats = stats,
	call = call,
	validation = validation,
	setValidating = setValidating,
	cache = cache,
	frame = frame,
	activeFrame = activeFrame,
	clearReads = clearReads,
	contextOn = contextOn,
	enterFrame = enterFrame,
	leaveFrame = leaveFrame,
	snapshot = snapshot,
	leave = leave,
}
