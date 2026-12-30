--!strict
--!native

local Evaluation = require "./evaluation"
local stats = Evaluation.stats
local evaluationCache = Evaluation.cache
local statsOn = stats.state
local propUnchanged = Evaluation.nodes.propUnchanged

type Node = Evaluation.Node
export type Reactor = Evaluation.Reactor

local NOBODY = Evaluation.NOBODY
local MAX_RUNS_PER_DRAIN = 1_000_000

local recoveryModule: typeof(require "./recovery")? = nil

local function recovery(): typeof(require "./recovery")
	local loaded = recoveryModule or require "./recovery"
	recoveryModule = loaded
	return loaded
end

local function raise(errors: { string }): never
	return error(recovery().describe(errors, "Compose: %d errors while running watches:"), 0)
end

local function create(): Reactor
	return { queue = {}, count = 0, cursor = 0, batching = false, errors = nil, abandoned = false }
end

local touched: { [number]: Reactor, count: number } = { count = 0 }

local function touch(reactor: Reactor)
	for index = 1, touched.count do
		if touched[index] == reactor then
			return
		end
	end
	touched.count += 1
	touched[touched.count] = reactor
end

local function enqueue(node: Node)
	local reactor = node.reactor
	if statsOn.enabled then
		stats.bump(if node.queued then "watchSchedulesCoalesced" else "watchSchedules")
		statsOn.recorder.schedule(node, node.queued == true)
	end
	if node.queued then
		return
	end
	node.queued = true
	local count = reactor.count + 1
	reactor.count = count
	reactor.queue[count] = node
	if not reactor.batching then
		touch(reactor)
	end
end

local function fail(reactor: Reactor, message: string)
	local errors = reactor.errors or {}
	reactor.errors = errors
	table.insert(errors, message)
end

local function abandon(reactor: Reactor)
	reactor.abandoned = true
	fail(
		reactor,
		(
			"Compose: watch cascade did not settle after %d runs. A watch is very likely "
			.. "writing to a cell it also reads; break the loop, or write inside a batch "
			.. "that ends."
		):format(MAX_RUNS_PER_DRAIN)
	)
end

local function writeCell(node: Node, write: Evaluation.PropWrite)
	local producer = node[1]
	if producer == nil or node.version == producer.version then
		return
	end
	node.version = producer.version
	local value = producer.value
	local transform = node.transform
	if transform ~= nil then
		value = transform(value)
		if
			value == node.written and propUnchanged(value, node.unwritten, node.liveRead, node.subject, node.fastKey)
		then
			return
		end
		node.written = value
	end
	write(node.subject, node.fastKey, value)
end

local function runQueue(reactor: Reactor)
	local queue = reactor.queue
	local statsDisabled = not statsOn.enabled
	local frame: Evaluation.Evaluation? = nil
	local previousConsumer, previousOrder, previousReads = NOBODY, 0, -1
	while reactor.cursor < reactor.count and not reactor.abandoned do
		for cursor = reactor.cursor + 1, math.min(reactor.count, MAX_RUNS_PER_DRAIN) do
			reactor.cursor = cursor
			local node = queue[cursor]
			node.queued = false
			local write = node.cellWrite
			if write and statsDisabled then
				local producer = node[1]
				if producer ~= nil then
					local version = producer.version
					if node.version ~= version then
						node.version = version
						local transform = node.transform
						if transform == nil then
							write(node.subject, node.fastKey, producer.value)
							continue
						end
						local value = transform(producer.value)
						if
							value ~= node.written
							or not propUnchanged(value, node.unwritten, node.liveRead, node.subject, node.fastKey)
						then
							node.written = value
							write(node.subject, node.fastKey, value)
						end
					end
				end
				continue
			end
			local runIn = node.runIn
			if runIn ~= nil then
				if frame ~= nil then
					runIn(node, frame)
				else
					local entered, consumer, order, reads = Evaluation.enterFrame()
					previousConsumer, previousOrder, previousReads = consumer, order, reads
					frame = entered
					runIn(node, entered)
				end
				continue
			end
			if frame ~= nil and not node.listenerGroup then
				frame.consumer = previousConsumer
			end
			local run = node.run
			if run then
				run(node)
			end
		end
		if reactor.cursor >= MAX_RUNS_PER_DRAIN then
			abandon(reactor)
		end
	end
	if frame ~= nil then
		Evaluation.leaveFrame(frame, previousConsumer, previousOrder, previousReads)
	end
end

local function drain(reactor: Reactor): { string }?
	reactor.errors = nil
	reactor.abandoned = false
	local profiled = statsOn.enabled
	if reactor.count == 0 and not profiled then
		return nil
	end
	local openedAt = if profiled then statsOn.recorder.nowOrNil() else nil
	local consumer, at, reads = NOBODY, 0, -1
	if evaluationCache.active > 0 then
		consumer, at, reads = Evaluation.snapshot()
	end
	local queue = reactor.queue
	while not reactor.abandoned and reactor.cursor < reactor.count do
		local first = queue[reactor.cursor + 1]
		local ok, failure
		local write = first.cellWrite
		if write and reactor.count == 1 and not profiled then
			reactor.cursor = 1
			first.queued = false
			ok, failure = pcall(writeCell, first, write)
		else
			ok, failure = pcall(runQueue, reactor)
		end
		if not ok then
			Evaluation.leave(consumer, at, reads)
			fail(reactor, tostring(failure))
		end
	end

	if statsOn.enabled then
		stats.bump("continuationPasses", reactor.cursor)
		if openedAt ~= nil then
			local closedAt = statsOn.recorder.nowOrNil()
			statsOn.recorder.drain(reactor.cursor, if closedAt ~= nil then closedAt - openedAt else 0)
		end
	end
	if reactor.abandoned then
		recovery().abandon(reactor, statsOn.resume)
	end
	local count = reactor.count
	if count <= 16 then
		for index = 1, count do
			queue[index] = nil
		end
	elseif count <= 2048 then
		table.clear(queue)
	else
		reactor.queue = {}
	end
	reactor.count = 0
	reactor.cursor = 0
	return reactor.errors
end

local function finishBatch<T...>(reactor: Reactor, ok: boolean, ...: T...): T...
	local errors = drain(reactor)
	reactor.batching = false
	if not ok then
		error(select(1, ...), 0)
	end
	if errors ~= nil then
		raise(errors)
	end
	return ...
end

local function batch<T...>(reactor: Reactor, body: () -> T...): T...
	if reactor.batching then
		return body()
	end
	reactor.batching = true
	if statsOn.enabled then
		stats.bump "drains"
	end
	return finishBatch(reactor, pcall(body))
end

local function batchMethod(reactor: Reactor): <T...>(self: unknown, body: () -> T...) -> T...
	return function<T...>(_self: unknown, body: () -> T...): T...
		if reactor.batching or statsOn.enabled then
			return batch(reactor, body)
		end
		reactor.batching = true
		return finishBatch(reactor, pcall(body))
	end
end

local function settle(reactor: Reactor)
	if reactor.batching or reactor.count == 0 then
		return
	end
	reactor.batching = true
	if statsOn.enabled then
		stats.bump "drains"
	end
	local errors = drain(reactor)
	reactor.batching = false
	if errors ~= nil then
		raise(errors)
	end
end

local function settleTouched()
	local count = touched.count
	touched.count = 0
	if count == 1 then
		local only = touched[1]
		touched[1] = nil
		settle(only)
	elseif count > 1 then
		local pending = table.move(touched, 1, count, 1, {})
		for index = 1, count do
			touched[index] = nil
		end
		recovery().settleAll(pending, settle)
	end
end

local function finishNow(reactor: Reactor, ok: boolean, failure: unknown)
	local errors = if reactor.count > 0 then drain(reactor) else nil
	reactor.batching = false
	if not ok then
		errors = errors or {}
		table.insert(errors, 1, tostring(failure))
	end
	if errors ~= nil then
		raise(errors)
	end
end

local function runNow(node: Node)
	local reactor = node.reactor
	if reactor.batching or reactor.count > 0 then
		if not node.queued then
			node.queued = true
			local count = reactor.count + 1
			reactor.count = count
			reactor.queue[count] = node
		end
		return
	end
	local write = node.cellWrite
	if write and not statsOn.enabled then
		reactor.batching = true
		local ok, failure = pcall(writeCell, node, write)
		if ok and reactor.count == 0 then
			reactor.batching = false
			return
		end
		finishNow(reactor, ok, failure)
		return
	end
	local run = node.run
	if run ~= nil then
		reactor.batching = true
		local consumer, at, reads = Evaluation.snapshot()
		local ok, failure: unknown = pcall(run, node)
		if ok and reactor.count == 0 then
			reactor.batching = false
			return
		elseif not ok then
			Evaluation.leave(consumer, at, reads)
		end
		finishNow(reactor, ok, failure)
	end
end

local function pending(reactor: Reactor): number
	return reactor.count - reactor.cursor
end

return {
	create = create,
	touched = touched,
	enqueue = enqueue,
	runNow = runNow,
	batch = batch,
	batchMethod = batchMethod,
	settle = settle,
	settleTouched = settleTouched,
	pending = pending,
}
