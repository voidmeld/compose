--!strict
--!native

local Evaluation = require "./evaluation"
local Tracking = require "./tracking"
local Watch = require "./watch"
local Dynamic = Evaluation.dynamic
local release = Tracking.release
local trim = Tracking.trim
local graphUse = Tracking.use
local drop = Watch.drop
local moved = Watch.moved
local rerun = Watch.rerun
local runEffect = Watch.runEffect
local Nodes = Evaluation.nodes
local stats = Evaluation.stats
local statsOn = stats.state
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local runningThread = coroutine.running

type Node = Evaluation.Node
type Reactor = Evaluation.Reactor

local CLEAN = 0
local CHECK = 1
local DIRTY = 2
local RELEASED = 4

local TERMINAL = {}
TERMINAL.__index = TERMINAL
Nodes.adopt(TERMINAL)
TERMINAL.state = CLEAN
TERMINAL.group = true
TERMINAL.kind = 4
TERMINAL.groupReactor = false
TERMINAL.drop = drop
TERMINAL.queued = false

local resume: Node? = nil

local function sweep(leader: Node, _producer: Node, from: Node?)
	local reactor = leader.reactor
	local frame, previousConsumer, previousOrder, previousReads = Evaluation.enterFrame(leader)
	local edge = from
	while edge ~= nil do
		local following = edge[4]
		resume = following
		local consumer = edge[2]
		if
			consumer ~= nil
			and consumer ~= leader
			and consumer.ver1 >= -2
			and consumer.state == DIRTY
			and consumer.reactor == reactor
			and not consumer.queued
			and consumer.group
		then
			local runIn = consumer.runIn
			if runIn ~= nil then
				runIn(consumer, frame)
			end
		end
		edge = following
	end
	Evaluation.leaveFrame(frame, previousConsumer, previousOrder, previousReads)
end

function TERMINAL.run(leader: Node, frame: Evaluation.Evaluation?)
	local producer = leader.source
	if producer ~= nil then
		leader.source = nil
	end
	if leader.state ~= RELEASED then
		if leader.state ~= CHECK or (moved(leader) and leader.state ~= RELEASED) then
			rerun(leader, frame)
		end
	end
	if producer == nil then
		return
	end
	local first = producer.first
	if first == nil or first.kind ~= nil or first[4] == nil then
		return
	end
	local consumer, at, reads = Evaluation.snapshot()
	local from = producer.first
	local failures: { string }? = nil
	while from ~= nil do
		local previous = resume
		resume = nil
		local ok, err: unknown = pcall(sweep, leader, producer, from)
		local following = resume
		resume = previous
		if ok then
			break
		end
		Evaluation.leave(consumer, at, reads)
		local collected = failures or {}
		failures = collected
		table.insert(collected, tostring(err))
		from = following
	end
	if failures ~= nil then
		if #failures == 1 then
			error(failures[1], 0)
		end
		error(("Compose: %d fused bindings failed:\n  %s"):format(#failures, table.concat(failures, "\n  ")), 0)
	end
end

function TERMINAL.runIn(node: Node, frame: Evaluation.Evaluation)
	if node.source ~= nil or node.state == CHECK then
		TERMINAL.run(node, frame)
		return
	end
	if node.state == RELEASED then
		return
	end
	if statsOn.enabled then
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(node)
	end
	if node.state ~= CLEAN then
		node.state = CLEAN
	end
	runEffect(node, frame)
end

type WriteFn = Evaluation.PropWrite
type ReadFn = Evaluation.PropRead

local propEffectClassFor = Nodes.propClassCached(function(reactor, write, liveRead, unwritten)
	local class = {}
	class.__index = class
	Nodes.adopt(class)
	class.reactor = reactor
	class.state = CLEAN
	class.group = true
	class.kind = 4
	class.groupReactor = false
	class.drop = drop
	class.queued = false
	class.run = TERMINAL.run
	class.runIn = function(node: Node, frame: Evaluation.Evaluation)
		if node.state ~= DIRTY or statsOn.enabled or validationState.validating then
			TERMINAL.run(node, frame)
			return
		end
		node.state = CLEAN
		local subject, key = node.subject, node.fastKey
		local previousConsumer = frame.consumer
		local previousReads = frame.reads
		frame.consumer = node
		frame.reads = 0
		local current = node.body(graphUse)
		local reads = frame.reads
		frame.consumer = previousConsumer
		frame.reads = previousReads
		if evaluationCache.frame ~= frame then
			evaluationCache.thread = runningThread()
			evaluationCache.frame = frame
		end
		local ver1 = node.ver1
		if reads == 0 or (reads > 0 and -1 - ver1 > reads) then
			trim(node, reads)
		end
		if current == node.written and Nodes.propUnchanged(current, unwritten, liveRead, subject, key) then
			return
		end
		node.written = current
		write(subject, key, current)
	end
	class.effect = function(use: Evaluation.Use, node: Node?)
		if node == nil then
			return
		end
		local subject, key = node.subject, node.fastKey
		local current = node.body(use)
		if current == node.written and Nodes.propUnchanged(current, unwritten, liveRead, subject, key) then
			return
		end
		node.written = current
		write(subject, key, current)
	end
	class.liveRead = liveRead
	class.unwritten = unwritten
	return class
end)

local function propEffectNode(
	reactor: Reactor,
	source: (use: Evaluation.NodeUse) -> ...unknown,
	write: WriteFn,
	liveRead: ReadFn?,
	subject: {},
	key: string,
	unwritten: unknown
): Node?
	local node = Nodes.classify({
		nil,
		nil,
		body = source,
		subject = subject,
		fastKey = key,
		written = unwritten,
		ver1 = -1,
	}, propEffectClassFor(reactor, write, liveRead, unwritten))
	if statsOn.enabled then
		statsOn.recorder.born(node, nil)
	end
	local consumer, at, reads = Evaluation.snapshot()
	local ok, err: unknown = pcall(rerun, node, nil)
	if not ok then
		Evaluation.leave(consumer, at, reads)
		release(node)
		error(err, 0)
	end
	if node.ver1 == -1 and not node.queued then
		return nil
	end
	return node
end

return {
	TERMINAL = TERMINAL,
	propEffectNode = Dynamic.propEffect(propEffectNode),
}
