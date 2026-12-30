--!strict
--!native

local Entries = require "../ownership/entries"
local Evaluation = require "./evaluation"
local Listeners = require "./listeners"
local Tracking = require "./tracking"
local Dynamic = Evaluation.dynamic
local Scheduler = Tracking.graph.reactor
local resumeSet = Tracking.graph.resumeSet
local refreshIn = Tracking.refreshIn
local release = Tracking.release
local trim = Tracking.trim
local use = Tracking.use
local Nodes = Evaluation.nodes
local stats = Evaluation.stats
local statsOn = stats.state
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local runningThread = coroutine.running

type Body = (use: Evaluation.Use) -> ()
type Node = Evaluation.Node
type Reactor = Evaluation.Reactor
type Dispose = Evaluation.Dispose
type Fresh = {
	[number]: Node?,
	reactor: Reactor,
	effect: Body,
	inherited: Evaluation.Owner?,
	ver1: number,
	state: number,
}

local CLEAN = 0
local CHECK = 1
local RETRY = 3
local RELEASED = 4

local function producerMoved(producer: Node, known: number): boolean
	refreshIn(producer)
	return producer.version ~= known
end

local function dependenciesMoved(consumer: Node): boolean
	local ver1 = consumer.ver1
	if ver1 >= 0 then
		return producerMoved(consumer[1], ver1)
	end
	local vers = consumer.vers
	for slot = 1, -1 - ver1 do
		if producerMoved(consumer[slot], vers[slot]) then
			return true
		end
	end
	return false
end

local function evaluate<A, T>(consumer: Node, body: (A) -> T, argument: A): T
	local current, previousConsumer, previousOrder, previousReads = Evaluation.enterFrame(consumer, 0)
	local ok, result = pcall(Evaluation.call, body, argument)
	local reads = current.reads
	Evaluation.leaveFrame(current, previousConsumer, previousOrder, previousReads)
	if not ok then
		if consumer.run == nil then
			consumer.state = RETRY
		end
		error(result, 0)
	end
	if reads >= 0 then
		trim(consumer, reads)
	end
	return result
end

local function runEffect(consumer: Node, within: Evaluation.Evaluation?)
	local producer = consumer.coalesced
	if producer ~= nil then
		resumeSet(producer)
	end
	if within == nil then
		local entered, enteredConsumer, enteredOrder, enteredReads = Evaluation.enterFrame(consumer, 0)
		runEffect(consumer, entered)
		Evaluation.leaveFrame(entered, enteredConsumer, enteredOrder, enteredReads)
		return
	end
	local frame = within
	local previousConsumer = frame.consumer
	local previousReads = frame.reads
	frame.consumer = consumer
	frame.reads = 0
	local effect = consumer.effect
	if effect then
		if validationState.validating then
			Evaluation.call(effect, use, consumer)
		else
			effect(use, consumer)
		end
	end
	local reads = frame.reads
	frame.consumer = previousConsumer
	frame.reads = previousReads
	if evaluationCache.frame ~= frame then
		evaluationCache.thread = runningThread()
		evaluationCache.frame = frame
	end
	if reads >= 0 then
		trim(consumer, reads)
	end
end

local function untracked<T>(body: () -> T): T
	local frame, previousConsumer, previousOrder, previousReads = Evaluation.enterFrame(nil)
	local ok, result = pcall(body)
	Evaluation.leaveFrame(frame, previousConsumer, previousOrder, previousReads)
	if not ok then
		error(result, 0)
	end
	return result
end

local function releaseScope(node: Node)
	local child = node.child
	if child ~= nil then
		node.child = nil
		Entries.dispose(child)
	end
end

local function rerun(node: Node, frame: Evaluation.Evaluation?)
	if statsOn.enabled then
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(node)
	end
	if node.state ~= CLEAN then
		node.state = CLEAN
	end
	if node.inherited ~= nil then
		releaseScope(node)
	end
	runEffect(node, frame)
end

local function moved(node: Node): boolean
	node.state = RETRY
	local result = dependenciesMoved(node)
	if not result and node.state == RETRY then
		node.state = CLEAN
	end
	return result
end

local function guardedMoved(node: Node): boolean
	node.state = RETRY
	local checked, result = pcall(dependenciesMoved, node)
	if checked and not result then
		if node.state == RETRY then
			node.state = CLEAN
		end
		return false
	end
	return true
end

local function drop(node: Node)
	if node.state ~= RELEASED then
		release(node)
		if node.queued then
			node.queued = false
		end
	end
end

local WATCH = {}
WATCH.__index = WATCH
Nodes.adopt(WATCH)
WATCH.state = CLEAN
WATCH.kind = 3
WATCH.groupReactor = false
WATCH.drop = drop
WATCH.queued = false

function WATCH.run(node: Node, frame: Evaluation.Evaluation?)
	if node.state == RELEASED then
		return
	end
	if node.state == CHECK and (not moved(node) or node.state == RELEASED) then
		return
	end
	rerun(node, frame)
end

WATCH.runIn = WATCH.run

local GUARDED = {}
GUARDED.__index = GUARDED
Nodes.adopt(GUARDED)
GUARDED.state = CLEAN
GUARDED.kind = 3
GUARDED.groupReactor = false
GUARDED.drop = drop
GUARDED.queued = false

function GUARDED.run(node: Node, frame: Evaluation.Evaluation?)
	if node.state == RELEASED then
		return
	end
	if node.state == CHECK and (not guardedMoved(node) or node.state == RELEASED) then
		return
	end
	rerun(node, frame)
end

GUARDED.runIn = GUARDED.run

local function runHeld(node: Node)
	if statsOn.enabled then
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(node)
	end
	node.state = CHECK
	runEffect(node)
	if node.state ~= RELEASED and (node.state ~= CHECK or moved(node)) then
		Scheduler.enqueue(node)
		Scheduler.settleTouched()
	end
end

local function begin(
	reactor: Reactor,
	body: Body,
	class: {},
	label: string?,
	scope: Evaluation.Owner?,
	hold: boolean?
): Node
	local fresh: Fresh = {
		nil,
		nil,
		reactor = reactor,
		effect = body,
		inherited = scope,
		ver1 = -1,
		state = CLEAN,
	}
	local node = Nodes.classify(fresh, class)
	if statsOn.enabled then
		statsOn.recorder.born(node, label)
	end
	local consumer, at, reads = Evaluation.snapshot()
	local ok, err: unknown
	if hold then
		ok, err = pcall(runHeld, node)
	else
		ok, err = pcall(rerun, node, nil)
	end
	if not ok then
		Evaluation.leave(consumer, at, reads)
		release(node)
		if node.child ~= nil then
			releaseScope(node)
		end
		error(err, 0)
	end
	if node.ver1 == -1 and not node.queued then
		node.effect = nil
	end
	return node
end

local function start(
	reactor: Reactor,
	body: Body,
	class: {},
	label: string?,
	scope: Evaluation.Owner?,
	hold: boolean?
): Dispose
	local node = begin(reactor, body, class, label, scope, hold)
	return function()
		if node.state == RELEASED then
			return
		end
		release(node)
		node.queued = false
		if node.child ~= nil then
			releaseScope(node)
		end
	end
end

local function watchStatic<T>(reactor: Reactor, value: Evaluation.ReadOnlyValue<T>, body: (value: T) -> ()): Dispose
	return Listeners.listen(reactor, Nodes.nodeOf(value), Dynamic.listener(body))
end

return {
	WATCH = WATCH,
	GUARDED = GUARDED,
	moved = moved,
	drop = drop,
	rerun = rerun,
	runEffect = runEffect,
	begin = begin,
	start = start,
	evaluate = evaluate,
	sample = untracked,
	watchStatic = watchStatic,
}
