--!strict
--!native

local Evaluation = require "./evaluation"
local Tracking = require "./tracking"
local Graph = Tracking.graph
local Nodes = Evaluation.nodes
local stats = Evaluation.stats
local statsOn = stats.state
local append = Graph.append
local detach = Graph.detach
local resumeSet = Graph.resumeSet
local refreshIn = Tracking.refreshIn
local propUnchanged = Nodes.propUnchanged

type Node = Evaluation.Node
type Reactor = Evaluation.Reactor
type WriteFn = Evaluation.PropWrite
type ReadFn = Evaluation.PropRead

local RELEASED = 4

local function unlisten(edge: Node)
	if edge[1] ~= nil then
		detach(edge)
		edge[1] = nil
	end
end

local function deliver(edge: Node, value: unknown)
	local write = edge.write
	if write ~= nil then
		write(edge.subject, edge.fastKey, value)
		return
	end
	local transform, mappedWrite = edge.transform, edge.mappedWrite
	if transform ~= nil and mappedWrite ~= nil then
		value = transform(value)
		if
			value == edge.written and propUnchanged(value, edge.unwritten, edge.liveRead, edge.subject, edge.fastKey)
		then
			return
		end
		edge.written = value
		mappedWrite(edge.subject, edge.fastKey, value)
		return
	end
	local listener = edge.listener
	if listener ~= nil then
		listener(value)
	end
end

local resume: Node? = nil

local function sweep(producer: Node, reactor: Reactor?, version: number, from: Node?)
	local edge = from
	local value = producer.value
	local profiled = statsOn.enabled
	while edge ~= nil do
		local following = edge[4]
		resume = following
		if edge[1] ~= nil and edge[2] == nil and edge.reactor == reactor and edge.version ~= version then
			edge.version = version
			if profiled then
				stats.bump "watchRuns"
				statsOn.recorder.enterRun(edge)
			end
			local write = edge.write
			if write ~= nil then
				write(edge.subject, edge.fastKey, value)
			else
				deliver(edge, value)
			end
		end
		edge = following
	end
end

local function runListeners(leader: Node, producer: Node)
	local version = producer.version
	local from = producer.first
	local reactor = leader.reactor
	local failures: { string }? = nil
	while from ~= nil do
		local previous = resume
		resume = nil
		local ok, err: unknown = pcall(sweep, producer, reactor, version, from)
		local following = resume
		resume = previous
		if ok then
			break
		end
		local collected = failures or {}
		failures = collected
		table.insert(collected, tostring(err))
		from = following
	end
	if failures ~= nil then
		if #failures == 1 then
			error(failures[1], 0)
		end
		error(("Compose: %d direct bindings failed:\n  %s"):format(#failures, table.concat(failures, "\n  ")), 0)
	end
end

local function run(leader: Node, frame: Evaluation.Evaluation?)
	local producer = leader[1]
	if producer == nil or producer.state == RELEASED then
		return
	end
	if leader.version < 0 then
		resumeSet(producer)
	end
	refreshIn(producer, frame)
	local version = producer.version
	if leader[4] ~= nil or producer.first ~= leader then
		runListeners(leader, producer)
	elseif leader.version ~= version then
		leader.version = version
		if statsOn.enabled then
			stats.bump "watchRuns"
			statsOn.recorder.enterRun(leader)
		end
		deliver(leader, producer.value)
	end
end

local LISTENER = {}
LISTENER.__index = LISTENER
LISTENER.listenerGroup = true
LISTENER.queued = false
LISTENER.drop = unlisten
LISTENER.run = run
LISTENER.runIn = run
Nodes.adopt(LISTENER)

local CELL_LISTENER = {}
CELL_LISTENER.__index = CELL_LISTENER
CELL_LISTENER.listenerGroup = true
CELL_LISTENER.queued = false
CELL_LISTENER.drop = unlisten
CELL_LISTENER.run = run
Nodes.adopt(CELL_LISTENER)

local function propFactory(direct: boolean, mapped: boolean)
	return Nodes.propClassCached(function(reactor, write, liveRead, unwritten)
		local class = {
			reactor = reactor,
			listenerGroup = true,
			groupReactor = reactor,
			queued = false,
			drop = unlisten,
			cellWrite = if direct then write else false,
			run = run,
			runIn = if direct then nil else run,
			write = if mapped then nil else write,
			mappedWrite = if mapped then write else nil,
			liveRead = liveRead,
			unwritten = unwritten,
		}
		class.__index = class
		Nodes.adopt(class)
		return class
	end)
end

local cellProp = propFactory(true, false)
local formulaProp = propFactory(false, false)
local cellMapped = propFactory(true, true)
local formulaMapped = propFactory(false, true)

local function prepare(producer: Node): boolean
	local update = producer.refresh
	if update then
		update(producer)
	end
	return update ~= nil and producer.refresh ~= nil
end

local function start(producer: Node, edge: Node)
	if statsOn.enabled then
		statsOn.recorder.born(edge)
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(edge)
	end
	deliver(edge, producer.value)
	append(producer, edge)
end

local function listenProp(reactor: Reactor, producer: Node, write: WriteFn, subject: {}, key: string): Node
	local class = if prepare(producer) then formulaProp else cellProp
	local version = producer.version
	local edge = Nodes.classify(
		if producer.first == nil
			then { producer, version = version, subject = subject, fastKey = key }
			else { producer, nil, nil, nil, nil, version = version, subject = subject, fastKey = key },
		class(reactor, write, nil, nil)
	)
	start(producer, edge)
	return edge
end

local function listenMapped(
	reactor: Reactor,
	producer: Node,
	write: WriteFn,
	liveRead: ReadFn?,
	subject: {},
	key: string,
	transform: (unknown) -> unknown,
	unwritten: unknown
): Node
	local class = if prepare(producer) then formulaMapped else cellMapped
	local edge = Nodes.classify({
		producer,
		version = producer.version,
		subject = subject,
		fastKey = key,
		transform = transform,
		written = unwritten,
	}, class(reactor, write, liveRead, unwritten))
	start(producer, edge)
	return edge
end

local function listen(reactor: Reactor, producer: Node, listener: (unknown, ...Node) -> ()): Evaluation.Dispose
	local class = if prepare(producer) then LISTENER else CELL_LISTENER
	local edge = Nodes.classify({
		producer,
		nil,
		nil,
		nil,
		version = producer.version,
		reactor = reactor,
		groupReactor = reactor,
		listener = listener,
	}, class)
	start(producer, edge)
	return function()
		unlisten(edge)
	end
end

return {
	listen = listen,
	listenProp = listenProp,
	listenMapped = listenMapped,
}
