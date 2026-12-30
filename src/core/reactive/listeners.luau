--!strict
--!native

local Edges = require "./edges"
local Evaluation = require "./evaluation"
local Nodes = require "./node"
local Tracking = require "./tracking"
local Types = require "./types"
local stats = Evaluation.stats
local statsOn = stats.state
local append = Edges.append
local detach = Edges.detach
local resumeSet = Edges.resumeSet
local refreshIn = Tracking.refreshIn
local propUnchanged = Nodes.propUnchanged

type Node = Types.Node

local RELEASED = 4
type Dispose = Types.Dispose

local function unlisten(edge: Node)
	if edge[1] ~= nil then
		detach(edge)
		edge[1] = nil
	end
end

local LISTENER = {}
LISTENER.__index = LISTENER
LISTENER.listenerGroup = true
LISTENER.queued = false
LISTENER.drop = unlisten
Nodes.adopt(LISTENER)

local resume: Node? = nil

local function sweep(producer: Node, reactor: Types.Reactor?, version: number?, from: Node?)
	local edge = from
	local value = producer.value
	if not statsOn.enabled then
		while edge ~= nil do
			local following = edge[4]
			resume = following
			if edge[1] ~= nil and edge[2] == nil and edge.reactor == reactor then
				if edge.version ~= version then
					local write = edge.write
					if write ~= nil then
						edge.version = version
						local subject = edge.subject
						local key = edge.fastKey
						if subject ~= nil and key ~= nil then
							write(subject, key, value)
						end
					else
						local listener = edge.listener
						if listener ~= nil then
							edge.version = version
							if edge.subject ~= nil then
								listener(value, edge)
							else
								listener(value)
							end
						end
					end
				end
			end
			edge = following
		end
		return
	end
	while edge ~= nil do
		local following = edge[4]
		resume = following
		if edge[1] ~= nil and edge[2] == nil and edge.reactor == reactor then
			local listener = edge.listener
			if listener ~= nil and edge.version ~= version then
				edge.version = version
				stats.bump "watchRuns"
				statsOn.recorder.enterRun(edge)
				if edge.subject ~= nil then
					listener(value, edge)
				else
					listener(value)
				end
			end
		end
		edge = following
	end
end

local function runListeners(leader: Node, producer: Node)
	local version = producer.version
	local from = producer.first
	if from == leader and leader[4] == nil then
		local listener = leader.listener
		if listener ~= nil and leader.version ~= version then
			leader.version = version
			if statsOn.enabled then
				stats.bump "watchRuns"
				statsOn.recorder.enterRun(leader)
			end
			if leader.subject ~= nil then
				listener(producer.value, leader)
			else
				listener(producer.value)
			end
		end
		return
	end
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

local function deliver(leader: Node, producer: Node)
	if leader[4] ~= nil or producer.first ~= leader or statsOn.enabled then
		runListeners(leader, producer)
		return
	end
	local version = producer.version
	if leader.version == version then
		return
	end
	local subject = leader.subject
	local write = leader.write
	if write ~= nil then
		leader.version = version
		local key = leader.fastKey
		if subject ~= nil and key ~= nil then
			write(subject, key, producer.value)
		end
		return
	end
	local listener = leader.listener
	if listener ~= nil then
		leader.version = version
		if subject ~= nil then
			listener(producer.value, leader)
		else
			listener(producer.value)
		end
	end
end

function LISTENER.run(leader: Node, frame: Evaluation.Evaluation?)
	local producer = leader[1]
	if producer == nil or producer.state == RELEASED then
		return
	end
	if (leader.version or 0) < 0 then
		resumeSet(producer)
	end
	refreshIn(producer, frame)
	deliver(leader, producer)
end

LISTENER.runIn = LISTENER.run

local CELL_LISTENER = {}
CELL_LISTENER.__index = CELL_LISTENER
CELL_LISTENER.listenerGroup = true
CELL_LISTENER.queued = false
CELL_LISTENER.drop = unlisten
Nodes.adopt(CELL_LISTENER)

function CELL_LISTENER.run(leader: Node)
	local producer = leader[1]
	if producer == nil then
		return
	end
	if (leader.version or 0) < 0 then
		resumeSet(producer)
	end
	deliver(leader, producer)
end

type WriteFn = Nodes.PropWrite
type ReadFn = Nodes.PropRead

local function propFactory(run: (Node, ...Evaluation.Evaluation) -> (), direct: boolean, mapped: boolean)
	return Nodes.propClassCached(function(reactor, write, liveRead, unwritten)
		local function listener(value: unknown, edge: Node?)
			if edge == nil then
				return
			end
			local subject, key = edge.subject, edge.fastKey
			if subject == nil or key == nil then
				return
			end
			if mapped then
				local transform = edge.transform
				if transform == nil then
					return
				end
				value = transform(value)
				local written = edge.written
				if
					value == written
					and liveRead ~= nil
					and propUnchanged(written, value, unwritten, liveRead, subject, key)
				then
					return
				end
				edge.written = value
			end
			write(subject, key, value)
		end
		local class = {
			reactor = reactor,
			listenerGroup = true,
			groupReactor = reactor,
			queued = false,
			drop = unlisten,
			cellWrite = if direct and not mapped then write else false,
			cellMappedWrite = if direct and mapped then write else false,
			listener = listener,
			run = run,
			runIn = if direct then nil else run,
			write = if mapped then nil else write,
			liveRead = liveRead,
			unwritten = unwritten,
		}
		class.__index = class
		Nodes.adopt(class)
		return class
	end)
end

local cellProp = propFactory(CELL_LISTENER.run, true, false)
local formulaProp = propFactory(LISTENER.run, false, false)
local cellMapped = propFactory(CELL_LISTENER.run, true, true)
local formulaMapped = propFactory(LISTENER.run, false, true)

local function makeListener(reactor: Types.Reactor, producer: Node): Node
	local update = producer.refresh
	if update then
		update(producer)
	end
	local class = if update ~= nil and producer.refresh ~= nil then LISTENER else CELL_LISTENER
	local edge: Node =
		{ producer, nil, nil, nil, version = producer.version, reactor = reactor, groupReactor = reactor }
	Nodes.classify(edge, class)
	return edge
end

local function startListener(edge: Node)
	local producer, listener = edge[1], edge.listener
	if producer == nil or listener == nil then
		return
	end
	if statsOn.enabled then
		statsOn.recorder.born(edge)
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(edge)
	end
	if edge.subject ~= nil then
		listener(producer.value, edge)
	else
		listener(producer.value)
	end
	append(producer, edge)
end

local function listenProp(reactor: Types.Reactor, producer: Node, write: WriteFn, subject: {}, key: string): Node
	local update = producer.refresh
	if update then
		update(producer)
	end
	local isFormula = update ~= nil and producer.refresh ~= nil
	local version = producer.version
	local edge: Node = if producer.first == nil
		then { producer, version = version, subject = subject, fastKey = key }
		else { producer, nil, nil, nil, nil, version = version, subject = subject, fastKey = key }
	Nodes.classify(edge, (if isFormula then formulaProp else cellProp)(reactor, write, nil, nil))
	if statsOn.enabled then
		statsOn.recorder.born(edge)
		stats.bump "watchRuns"
		statsOn.recorder.enterRun(edge)
	end
	write(subject, key, producer.value)
	append(producer, edge)
	return edge
end

local function listenMapped(
	reactor: Types.Reactor,
	producer: Node,
	write: WriteFn,
	liveRead: ReadFn?,
	subject: {},
	key: string,
	transform: (unknown) -> unknown,
	unwritten: unknown
): Node
	local update = producer.refresh
	if update then
		update(producer)
	end
	local isFormula = update ~= nil and producer.refresh ~= nil
	local edge: Node = {
		producer,
		version = producer.version,
		subject = subject,
		fastKey = key,
		transform = transform,
		written = unwritten,
	}
	Nodes.classify(edge, (if isFormula then formulaMapped else cellMapped)(reactor, write, liveRead, unwritten))
	startListener(edge)
	return edge
end

local function listen(reactor: Types.Reactor, producer: Node, listener: (unknown, ...Node) -> ()): Dispose
	local edge = makeListener(reactor, producer)
	edge.listener = listener
	startListener(edge)
	return function()
		unlisten(edge)
	end
end
return {
	listen = listen,
	listenProp = listenProp,
	listenMapped = listenMapped,
}
