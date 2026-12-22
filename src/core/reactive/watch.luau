--!strict
--!native

local Evaluation = require "./evaluation"
local stats = Evaluation.stats
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local Dynamic = require "../dynamic"
local Graph = require "./graph"
local graphUse = Graph.use
local Nodes = Graph.nodes
local Types = require "./types"
local statsOn = stats.state
local runningThread = coroutine.running

type Body = (use: Types.Use) -> ()
type Node = Types.Node
type Reactor = Types.Reactor
type Dispose = Types.Dispose

local CLEAN = Graph.CLEAN
local CHECK = Graph.CHECK
local DIRTY = Graph.DIRTY
local RETRY = Graph.RETRY

local enterScope: (Node) -> () = function(_node: Node) end
local leaveScope: (Node) -> () = function(_node: Node) end

local function installScope(enter: (Node) -> (), leave: (Node) -> ())
	enterScope, leaveScope = enter, leave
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
		enterScope(node)
	end
	if frame ~= nil then
		Graph.runEffectIn(frame, node)
	else
		Graph.runEffect(node)
	end
end

local function moved(node: Node): boolean
	node.state = RETRY
	local result = Graph.dependenciesMoved(node)
	if not result and node.state == RETRY then
		node.state = CLEAN
	end
	return result
end

local function guardedMoved(node: Node): boolean
	node.state = RETRY
	local checked, result = pcall(Graph.dependenciesMoved, node)
	if checked and not result then
		if node.state == RETRY then
			node.state = CLEAN
		end
		return false
	end
	return true
end

local WATCH = {}
WATCH.__index = WATCH
Nodes.adopt(WATCH)
WATCH.state = CLEAN
WATCH.kind = 3
WATCH.groupReactor = false
WATCH.released = false
WATCH.queued = false

function WATCH.run(node: Node, frame: Evaluation.Evaluation?)
	if node.released then
		return
	end
	if node.state == CHECK and not moved(node) then
		return
	end
	rerun(node, frame)
end

WATCH.runIn = WATCH.run

local TERMINAL = {}
TERMINAL.__index = TERMINAL
Nodes.adopt(TERMINAL)
TERMINAL.state = CLEAN
TERMINAL.group = true
TERMINAL.kind = 4
TERMINAL.groupReactor = false
TERMINAL.released = false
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
			and (consumer.deps == nil or (consumer.depCount or 0) <= 1)
			and consumer.state == DIRTY
			and consumer.reactor == reactor
			and not consumer.queued
			and not consumer.released
			and consumer.group
		then
			if statsOn.enabled then
				stats.bump "watchRuns"
				statsOn.recorder.enterRun(consumer)
			end
			if consumer.state ~= CLEAN then
				consumer.state = CLEAN
			end
			Graph.runEffectIn(frame, consumer)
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
	if not leader.released then
		if leader.state ~= CHECK or moved(leader) then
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
	if node.released then
		return
	end
	if statsOn.enabled then
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(node)
	end
	if node.state ~= CLEAN then
		node.state = CLEAN
	end
	Graph.runEffectIn(frame, node)
end

local GUARDED = {}
GUARDED.__index = GUARDED
Nodes.adopt(GUARDED)
GUARDED.state = CLEAN
GUARDED.kind = 3
GUARDED.groupReactor = false
GUARDED.released = false
GUARDED.queued = false

function GUARDED.run(node: Node, frame: Evaluation.Evaluation?)
	if node.released then
		return
	end
	if node.state == CHECK and not guardedMoved(node) then
		return
	end
	rerun(node, frame)
end

GUARDED.runIn = GUARDED.run

local function begin(reactor: Reactor, body: Body, class: {}, label: string?, scope: Types.Owner?): Node
	local fresh: { reactor: Reactor, effect: Body, inherited: Types.Owner? } = {
		reactor = reactor,
		effect = body,
	}
	if scope ~= nil then
		fresh.inherited = scope
	end
	local node = Nodes.classify(fresh, class)
	if statsOn.enabled then
		statsOn.recorder.born(node, label)
	end
	local consumer, at, reads = Evaluation.snapshot()
	local ok, err: unknown = pcall(rerun, node, nil)
	if not ok then
		Evaluation.leave(consumer, at, reads)
		Graph.release(node)
		if node.child ~= nil then
			leaveScope(node)
		end
		error(err, 0)
	end
	if node[1] == nil and (node.depCount or 0) == 0 and not node.queued then
		node.effect = nil
	end
	return node
end

local function releaseEdge(node: Types.Node)
	if node.listener ~= nil then
		Graph.unlisten(node)
	elseif not node.released and node.state ~= nil then
		Graph.release(node)
		node.queued = false
	end
end

local function releaseHeld(subject: unknown)
	local node = Nodes.asNode(subject)
	if node ~= nil then
		releaseEdge(node)
	end
end

local function start(reactor: Reactor, body: Body, class: {}, label: string?, scope: Types.Owner?): Dispose
	local node = begin(reactor, body, class, label, scope)
	return function()
		if node.released then
			return
		end
		Graph.release(node)
		node.queued = false
		if node.child ~= nil then
			leaveScope(node)
		end
	end
end

local function watchGuarded(reactor: Reactor, body: Body, label: string?): Dispose
	return start(reactor, body, GUARDED, label)
end

local function watchScoped(reactor: Reactor, body: Body, label: string?, scope: Types.Owner, guarded: boolean): Dispose
	return start(reactor, body, if guarded then GUARDED else WATCH, label, scope)
end

local function watchTerminal(reactor: Reactor, body: Body): Dispose
	return start(reactor, body, TERMINAL, nil)
end

type WriteFn = Graph.PropWrite
type ReadFn = Graph.PropRead

local propEffectClassFor = Graph.propClassCached(function(reactor, write, liveRead, unwritten)
	local class = {}
	class.__index = class
	Nodes.adopt(class)
	class.reactor = reactor
	class.state = CLEAN
	class.group = true
	class.kind = 4
	class.groupReactor = false
	class.released = false
	class.queued = false
	class.run = TERMINAL.run
	class.runIn = function(node: Node, frame: Evaluation.Evaluation)
		if
			node.source ~= nil
			or node.state == CHECK
			or node.released
			or node.coalesced ~= nil
			or statsOn.enabled
			or validationState.validating
		then
			TERMINAL.run(node, frame)
			return
		end
		node.state = CLEAN
		local body = node.body
		local subject = node.subject
		local key = node.fastKey
		if body == nil or subject == nil or key == nil then
			return
		end
		local previousConsumer = frame.consumer
		local previousReads = frame.reads
		frame.consumer = node
		frame.reads = 0
		local current = body(graphUse)
		local reads = frame.reads or 0
		frame.consumer = previousConsumer
		frame.reads = previousReads
		if evaluationCache.frame ~= frame then
			evaluationCache.thread = runningThread()
			evaluationCache.frame = frame
		end
		if node.ver1 == -1 then
			if (node.depCount or 0) > reads then
				Graph.trim(node, reads + 1)
			end
		elseif reads == 0 and node[1] ~= nil then
			Graph.trim(node, 1)
		end
		if current == node.written and current ~= unwritten and liveRead ~= nil then
			local ok, live = pcall(liveRead, subject, key)
			if ok and live == current then
				return
			end
		end
		node.written = current
		write(subject, key, current)
	end
	class.effect = function(use: Types.Use, node: Node?)
		if node == nil then
			return
		end
		local body = node.body
		local subject = node.subject
		local key = node.fastKey
		if body == nil or subject == nil or key == nil then
			return
		end
		local current = body(use)
		if
			current == node.written
			and current ~= unwritten
			and liveRead ~= nil
			and Graph.propUnchanged(node.written, current, unwritten, liveRead, subject, key)
		then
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
	source: (use: Types.NodeUse) -> ...unknown,
	write: WriteFn,
	liveRead: ReadFn?,
	subject: {},
	key: string,
	unwritten: unknown
): Node?
	local node: Node = {
		body = source,
		subject = subject,
		fastKey = key,
		written = unwritten,
	}
	Nodes.classify(node, propEffectClassFor(reactor, write, liveRead, unwritten))
	if statsOn.enabled then
		statsOn.recorder.born(node, nil)
	end
	local consumer, at, reads = Evaluation.snapshot()
	local ok, err: unknown = pcall(rerun, node, nil)
	if not ok then
		Evaluation.leave(consumer, at, reads)
		Graph.release(node)
		error(err, 0)
	end
	if node[1] == nil and (node.depCount or 0) == 0 and not node.queued then
		return nil
	end
	return node
end

local function terminalNode(reactor: Reactor, body: Body, guarded: boolean?): Node
	return begin(reactor, body, if guarded then GUARDED else TERMINAL, nil)
end

local function watchStatic<T>(reactor: Reactor, value: Types.ReadOnlyValue<T>, body: (value: T) -> ()): Dispose
	return Graph.listen(reactor, Graph.nodeOf(value), Dynamic.listener(body))
end

local function sample<T>(body: () -> T): T
	return Graph.untracked(body)
end

return {
	watchGuarded = watchGuarded,
	watchScoped = watchScoped,
	installScope = installScope,
	watchStatic = watchStatic,
	terminalNode = terminalNode,
	propEffectNode = Dynamic.propEffect(propEffectNode),
	releaseHeld = releaseHeld,
	releaseEdge = releaseEdge,
	watchTerminal = watchTerminal,
	sample = sample,
}
