--!strict
--!native

local diagnosticsModule: typeof(require "../diagnostics")? = nil
local function diagnostics(): typeof(require "../diagnostics")
	local loaded = diagnosticsModule or require "../diagnostics"
	diagnosticsModule = loaded
	return loaded
end
local Dynamic = require "../dynamic"
local Evaluation = require "./evaluation"
local stats = Evaluation.stats
local evaluationCache = Evaluation.cache
local Reactor = require "./reactor"
local Types = require "./types"
local statsOn = stats.state
local validationState = Evaluation.validation
local runningThread = coroutine.running

type Node = Types.Node
type Dispose = Types.Dispose

local WEAK_KEYS = table.freeze { __mode = "ks" }
local WEAK_ENTRIES = table.freeze { __mode = "kvs" }

local detachers: { [Node]: () -> () } = {}
setmetatable(detachers, WEAK_KEYS)

local classes: { [unknown]: boolean } = {}
setmetatable(classes, WEAK_KEYS)

local metatableOf: (subject: unknown) -> unknown = getmetatable

local function asNode(subject: unknown): Node?
	if classes[metatableOf(subject)] ~= nil then
		return Dynamic.node(subject)
	end
	return nil
end

local function adopt(class: {})
	classes[class] = Dynamic.read(class, "peek") ~= nil
end

local classify = Dynamic.classify(function(node: {}, class: {})
	return setmetatable(node, class)
end)

local nodeOf: <T>(value: Types.Cache<T>) -> Node = Dynamic.node

local function uninitialized(): never
	return error("Compose value has not initialized", 0)
end

local function readCached<T>(value: Types.Cache<T>): T
	local cached = value.cache
	if cached == nil then
		return uninitialized()
	end
	return cached.value
end

local function readNode<T>(value: Types.ReadOnlyValue<T>): T
	return value:peek()
end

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

local Nodes = {
	detachers = detachers,
	isNode = isNode,
	adopt = adopt,
	classify = classify,
	asNode = asNode,
	nodeOf = nodeOf,
	read = readNode,
	readCached = readCached,
	asValue = asValue,
	asValueNode = asValueNode,
	identityKey = identityKey,
}

export type PropWrite = (subject: {}, key: string, value: unknown) -> ()
export type PropRead = (subject: {}, key: string) -> unknown

type PropClassRecord = { liveRead: PropRead?, unwritten: unknown }
type PropClassFactory = (Types.Reactor, PropWrite, PropRead?, unknown) -> PropClassRecord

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

local function propUnchanged(
	written: unknown,
	current: unknown,
	unwritten: unknown,
	liveRead: PropRead?,
	node: {},
	key: string
): boolean
	if written ~= unwritten and current == written and liveRead ~= nil then
		local ok, live = pcall(liveRead, node, key)
		return ok and live == current
	end
	return false
end

local clock = { now = 0 }

local function nextVersion(): number
	local version = clock.now + 1
	clock.now = version
	return version
end

local CLEAN = 0
local CHECK = 1
local DIRTY = 2
local RETRY = 3

local invalidated: { Node } = {}

local observations: { [Node]: (boolean) -> () } = {}
setmetatable(observations, WEAK_KEYS)
local observing = 0

local function observe(producer: Node, callback: ((boolean) -> ())?)
	local existing = observations[producer]
	if callback ~= nil and existing == nil then
		observing += 1
	elseif callback == nil and existing ~= nil then
		observing -= 1
	end
	if callback == nil then
		observations[producer] = nil
	else
		observations[producer] = callback
	end
end

local coalesced: { [Node]: boolean } = {}
setmetatable(coalesced, WEAK_KEYS)

local function resumeSet(producer: Node)
	if producer.coalescing then
		local first = producer.first
		if first ~= nil then
			if first.kind ~= nil then
				first.coalesced = nil
			else
				local consumer = first[2]
				if consumer ~= nil then
					consumer.coalesced = nil
				else
					local version = first.version
					if version ~= nil and version < 0 then
						first.version = -version - 1
					end
					if first.cellWrite == false then
						first.cellWrite = nil
					end
					if first.cellMappedWrite == false then
						first.cellMappedWrite = nil
					end
				end
			end
		end
		producer.coalescing = nil
		Dynamic.write(producer, "set", nil)
		coalesced[producer] = nil
	end
end

statsOn.resume = function()
	for producer in coalesced do
		resumeSet(producer)
	end
end

local function coalesce(producer: Node, consumer: Node, set: (Node, unknown) -> ())
	if not producer.coalescing then
		producer.coalescing = 1
		Dynamic.write(producer, "set", set)
		if consumer.state == nil then
			consumer.version = -(consumer.version or 0) - 1
			if consumer.cellWrite then
				consumer.cellWrite = false
			end
			if consumer.cellMappedWrite then
				consumer.cellMappedWrite = false
			end
		else
			consumer.coalesced = producer
		end
		coalesced[producer] = true
	end
end

local function kindOf(producer: Node): string
	return if producer.state ~= nil and producer.refresh ~= nil then "formula" else "cell"
end

local function promoteFirst(producer: Node, direct: Node): Node
	local promoted: Node = { producer, direct, nil, nil }
	producer.first = promoted
	return promoted
end

local function append(producer: Node, edge: Node)
	local first = producer.first
	if first == nil then
		producer.first = edge
		if observing > 0 then
			local observed = observations[producer]
			if observed then
				observed(true)
			end
		end
		return
	end
	if producer.coalescing ~= nil then
		resumeSet(producer)
	end
	if first.kind ~= nil then
		first = promoteFirst(producer, first)
	elseif first.listenerGroup and (edge[2] ~= nil or edge.reactor ~= first.reactor) then
		first.listenerGroup = false
		first.groupReactor = false
	end
	if first.cellWrite then
		first.cellWrite = false
	end
	if first.cellMappedWrite then
		first.cellMappedWrite = false
	end
	if edge.cellWrite then
		edge.cellWrite = false
	end
	if edge.cellMappedWrite then
		edge.cellMappedWrite = false
	end
	local last = first[3] or first
	last[4] = edge
	edge[3] = last
	first[3] = edge
end

local function subscribe(producer: Node, consumer: Node): Node?
	local first = producer.first
	if first == nil and consumer.kind ~= nil then
		producer.first = consumer
		if observing > 0 then
			local observed = observations[producer]
			if observed then
				observed(true)
			end
		end
		return nil
	end
	if first == nil then
		local edge: Node = { producer, consumer }
		producer.first = edge
		if observing > 0 then
			local observed = observations[producer]
			if observed then
				observed(true)
			end
		end
		return edge
	end
	if producer.coalescing ~= nil then
		resumeSet(producer)
	end
	if first.kind ~= nil then
		first = promoteFirst(producer, first)
	elseif first.listenerGroup then
		first.listenerGroup = false
		first.groupReactor = false
	end
	if first.cellWrite then
		first.cellWrite = false
	end
	if first.cellMappedWrite then
		first.cellMappedWrite = false
	end
	local edge: Node = { producer, consumer, nil, nil }
	local last = first[3] or first
	last[4] = edge
	edge[3] = last
	first[3] = edge
	return edge
end

local function detach(edge: Node)
	local producer = edge[1]
	if producer == nil then
		return
	end
	resumeSet(producer)
	local first = producer.first
	local previous = edge[3]
	local following = edge[4]
	if edge == first then
		producer.first = following
		if following ~= nil then
			following[3] = if following == previous then nil else previous
			if following[2] == nil then
				local grouped = edge.listenerGroup == true
				following.listenerGroup = grouped
				if not grouped then
					following.groupReactor = false
				end
			end
		end
	else
		if previous ~= nil then
			previous[4] = following
		end
		if following ~= nil then
			following[3] = previous
		elseif first ~= nil then
			first[3] = if first == previous then nil else previous
		end
	end
	if previous ~= nil then
		edge[3] = nil
	end
	if following ~= nil then
		edge[4] = nil
	end
	if observing > 0 and producer.first == nil then
		local observed = observations[producer]
		if observed then
			observed(false)
		end
	end
end

local function unsubscribe(producer: Node, consumer: Node, edge: Node?)
	if producer.first == consumer then
		resumeSet(producer)
		producer.first = nil
		if observing > 0 then
			local observed = observations[producer]
			if observed then
				observed(false)
			end
		end
		return
	end
	if edge ~= nil then
		detach(edge)
		return
	end
	local current = producer.first
	while current ~= nil do
		if current[2] == consumer then
			detach(current)
			return
		end
		current = current[4]
	end
end

local function trim(consumer: Node, from: number)
	local deps = consumer.deps
	local edges = consumer.edges
	if deps ~= nil then
		local count = consumer.depCount or 0
		if count < from then
			return
		end
		local vers = consumer.vers
		for index = count, from, -1 do
			local producer = deps[index]
			if producer ~= nil then
				unsubscribe(producer, consumer, if edges ~= nil then edges[index] else nil)
				deps[index] = nil
			end
			if vers ~= nil then
				vers[index] = nil
			end
			if edges ~= nil then
				edges[index] = nil
			end
		end
		if from == 1 then
			consumer[1] = nil
		end
		consumer.depCount = from - 1
	elseif from <= 1 then
		local producer = consumer[1]
		if producer ~= nil then
			unsubscribe(producer, consumer, if edges ~= nil then edges[1] else nil)
			consumer[1] = nil
			consumer.ver1 = nil
			if edges ~= nil then
				edges[1] = nil
			end
		end
	end
end

local function markStale(producer: Node, state: number)
	local source: Node? = producer
	local statsDisabled = not statsOn.enabled
	while source ~= nil do
		local from = source
		source = nil
		local edge = from.first
		if edge == nil then
			break
		end
		local directKind = edge.kind
		if directKind ~= nil then
			if not statsDisabled then
				statsOn.recorder.edge(from, kindOf(from), edge)
			end
			local current = edge.state
			if current == CLEAN then
				edge.state = state
				if directKind == 1 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
					source = edge
					state = CHECK
					continue
				elseif directKind == 2 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
					local cutoff = edge.cutoff
					if cutoff ~= nil then
						cutoff(edge)
					end
				else
					Reactor.enqueue(edge)
				end
			elseif current == nil or current < state or current == RETRY then
				local wasRetry = current == nil or current == RETRY
				edge.state = state
				if directKind == 1 or directKind == 2 then
					local version = edge.version
					if version ~= nil and version >= 0 then
						edge.version = -1 - version
					end
				end
				if wasRetry then
					if directKind == 1 then
						source = edge
					elseif directKind == 2 then
						local cutoff = edge.cutoff
						if cutoff ~= nil then
							cutoff(edge)
						end
					else
						Reactor.enqueue(edge)
					end
				end
			end
			state = CHECK
			continue
		end
		if not statsDisabled then
			local kind = kindOf(from)
			local recorded: Node? = edge
			while recorded ~= nil do
				statsOn.recorder.edge(from, kind, recorded[2] or recorded)
				recorded = recorded[4]
			end
		end

		local scheduled: Types.Reactor? = nil
		local grouped: Types.Reactor? = nil
		while edge ~= nil do
			local consumer = edge[2]
			local following = edge[4]
			if consumer == nil then
				local reactor = edge.reactor
				if reactor ~= scheduled then
					scheduled = reactor
					Reactor.enqueue(edge)
				end
			else
				local current = consumer.state or CLEAN
				local kind = consumer.kind
				local retry = current == RETRY
				if current < state or retry then
					consumer.state = state
					if kind == 1 or kind == 2 then
						local version = consumer.version
						if version ~= nil and version >= 0 then
							consumer.version = -1 - version
						end
					end
					if current == CLEAN or retry then
						if kind == 1 then
							if following == nil then
								source = consumer
							else
								markStale(consumer, CHECK)
							end
						elseif kind == 2 then
							local cutoff = consumer.cutoff
							if cutoff ~= nil then
								cutoff(consumer)
							end
						elseif kind == nil then
							local onStale = consumer.onStale
							if onStale ~= nil then
								onStale()
							end
							table.insert(invalidated, consumer)
						elseif state == DIRTY and kind == 4 then
							local reactor = consumer.reactor
							if consumer.deps ~= nil and (consumer.depCount or 0) > 1 then
								Reactor.enqueue(consumer)
							elseif reactor ~= grouped then
								grouped = reactor
								consumer.source = from
								Reactor.enqueue(consumer)
							end
						else
							Reactor.enqueue(consumer)
						end
					end
				end
			end
			edge = following
		end
		state = CHECK
	end
end

local function settleTouched()
	if #invalidated == 0 then
		Reactor.settleTouched()
		return
	end
	local failures: { string } = {}
	while #invalidated > 0 do
		local pending = invalidated
		invalidated = {}
		for _, node in pending do
			local invalidate = node.invalidate
			if invalidate ~= nil and not node.released then
				local ok, failure: unknown = pcall(invalidate, node)
				if not ok then
					table.insert(failures, tostring(failure))
				end
			end
		end
	end
	local ok, failure: unknown = pcall(Reactor.settleTouched)
	if not ok then
		table.insert(failures, tostring(failure))
	end
	if #failures > 0 then
		error(table.concat(failures, "\n"), 0)
	end
end

local function notANode(api: string, candidate: unknown): never
	local diag = diagnostics()
	local actual = diag.describe(candidate)
	return diag.raise(
		"reactive/not-a-node",
		("%s was given a %s where a cell or formula was expected"):format(api, actual),
		{
			actual = actual,
			expected = "a cell or a formula",
			contract = ("%s records a dependency on a node the graph owns, and only a cell or a formula is one"):format(
				api
			),
			fix = "a body is called, not read: write source(use) rather than use(source), or wrap it once with Compose.formula(source)",
		}
	)
end

local function noEvaluation()
	return diagnostics().raise("reactive/no-evaluation", "use() was called outside a reactive body", {
		contract = "use reads a cell or formula and records a dependency, which only means "
			.. "something while a formula, watch, or bound property is evaluating",
		fix = "read it with :peek() outside a reactive body, or move the read inside one",
	})
end

local dirtyRouters = 0

local function markRouterDirty()
	dirtyRouters += 1
end

local function markRouterClean()
	dirtyRouters -= 1
end

local function useNode<T>(value: Types.ReadOnlyValue<T> & Node): T
	local frame = evaluationCache.frame
	local consumer = if frame ~= nil then frame.consumer else nil
	if consumer ~= nil and frame ~= nil and evaluationCache.thread == runningThread() then
		local at = frame.reads
		if at ~= nil and dirtyRouters == 0 then
			local ver1 = consumer.ver1
			if ver1 ~= nil and ver1 >= 0 then
				if at == 0 and consumer[1] == value then
					local node: Node = value
					local ver = node.version
					if ver ~= nil and ver >= 0 then
						frame.reads = 1
						consumer.ver1 = ver
						local cached = value.cache
						if cached ~= nil then
							return cached.value
						end
						return Nodes.readCached(value)
					end
				end
			elseif ver1 == -1 then
				local deps = consumer.deps
				if deps ~= nil then
					local following = at + 1
					if deps[following] == value then
						local node: Node = value
						local ver = node.version
						if ver ~= nil and ver >= 0 then
							frame.reads = following
							local vers = consumer.vers
							if vers ~= nil then
								vers[following] = ver
							end
							local cached = value.cache
							if cached ~= nil then
								return cached.value
							end
							return Nodes.readCached(value)
						end
					end
				end
			end
		end
	else
		frame = Evaluation.activeFrame()
		consumer = if frame ~= nil then frame.consumer else nil
	end
	if frame == nil then
		if type(value) ~= "table" or value.version == nil then
			return notANode("use", value)
		end
		noEvaluation()
		return Nodes.readCached(value)
	end
	if consumer == nil then
		if type(value) ~= "table" or value.version == nil then
			return notANode("use", value)
		end
		noEvaluation()
		return Nodes.readCached(value)
	end
	local active: Evaluation.Evaluation = frame
	local currentConsumer: Node = consumer
	local node: Node = value
	local at = active.reads
	if at == nil then
		if type(value) ~= "table" or node.version == nil then
			return notANode("use", value)
		end
		local ver = node.version
		if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and node.refresh ~= nil) then
			local update = node.refresh
			if update then
				update(node)
			end
		end
		return Nodes.readCached(value)
	end
	local following = at + 1
	local deps = currentConsumer.deps
	local slot: number
	if deps ~= nil then
		if deps[following] == value then
			active.reads = following
			slot = following
		elseif at > 0 and deps[at] == value then
			slot = at
		else
			if type(value) ~= "table" or node.version == nil then
				return notANode("use", value)
			end
			active.reads = following
			trim(currentConsumer, following)
			deps[following] = node
			currentConsumer.depCount = following
			local edge = subscribe(node, currentConsumer)
			if edge ~= nil then
				local held = currentConsumer.edges
				local edges: { [number]: Node? } = if held ~= nil then held else {}
				if held == nil then
					currentConsumer.edges = edges
				end
				edges[following] = edge
			end
			slot = following
		end
	elseif following == 1 and currentConsumer[1] == value then
		active.reads = 1
		slot = 1
	elseif at == 1 and currentConsumer[1] == value then
		slot = 1
	else
		if type(value) ~= "table" or node.version == nil then
			return notANode("use", value)
		end
		active.reads = following
		trim(currentConsumer, following)
		if following == 1 then
			currentConsumer[1] = node
			local edge = subscribe(node, currentConsumer)
			if edge ~= nil then
				local held = currentConsumer.edges
				local edges: { [number]: Node? } = if held ~= nil then held else {}
				if held == nil then
					currentConsumer.edges = edges
				end
				edges[1] = edge
			end
		else
			local freshDeps: { Node? } = { currentConsumer[1], node }
			local freshVers: { number? } = { currentConsumer.ver1, nil }
			currentConsumer.ver1 = -1
			currentConsumer.deps = freshDeps
			currentConsumer.vers = freshVers
			deps = freshDeps
			currentConsumer.depCount = 2
			local edge = subscribe(node, currentConsumer)
			if edge ~= nil then
				local held = currentConsumer.edges
				local edges: { [number]: Node? } = if held ~= nil then held else {}
				if held == nil then
					currentConsumer.edges = edges
				end
				edges[2] = edge
			end
		end
		slot = following
	end
	local ver = node.version
	if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and node.refresh ~= nil) then
		local update = node.refresh
		if update ~= nil then
			update(node)
		end
	end
	if deps ~= nil then
		local vers = currentConsumer.vers
		if vers ~= nil then
			vers[slot] = node.version
		end
	else
		currentConsumer.ver1 = node.version
	end
	local cached = value.cache
	if cached == nil then
		return Nodes.readCached(value)
	end
	return cached.value
end

local use = Dynamic.use(useNode)

local function dependenciesMoved(consumer: Node): boolean
	local deps = consumer.deps
	if deps == nil then
		local producer = consumer[1]
		if producer ~= nil then
			local ver = producer.version
			if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and producer.refresh ~= nil) then
				local update = producer.refresh
				if update ~= nil then
					update(producer)
				end
			end
			if producer.version ~= consumer.ver1 then
				return true
			end
		end
		return false
	end
	local count = consumer.depCount or 0
	local vers = consumer.vers
	for index = 1, count do
		local producer = deps[index]
		if producer ~= nil then
			local ver = producer.version
			if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and producer.refresh ~= nil) then
				local update = producer.refresh
				if update ~= nil then
					update(producer)
				end
			end
			if producer.version ~= (if vers ~= nil then vers[index] else nil) then
				return true
			end
		end
	end
	return false
end

local function runFastFormula(
	body: (use: Types.Use) -> ...unknown,
	deps: { Node? },
	vers: { number? },
	current: Evaluation.Evaluation
): (unknown, number)
	local fastReads = 0
	local active = true
	local function fastUse<T>(value: Types.ReadOnlyValue<T>): T
		if active then
			local following = fastReads + 1
			local node = deps[following]
			if node ~= nil and node == value then
				local ver = node.version
				if ver ~= nil and ver >= 0 and dirtyRouters == 0 then
					fastReads = following
					vers[following] = ver
					local valueCache = value.cache
					if valueCache ~= nil then
						return valueCache.value
					end
					return Nodes.readCached(value)
				end
			end
		end
		current.reads = fastReads
		local result = use(value)
		fastReads = current.reads or 0
		return result
	end
	local incoming: unknown = body(fastUse)
	active = false
	return incoming, fastReads
end

local function makeFormulaRefresh(
	defaultEquals: (unknown, unknown) -> boolean,
	compare: (unknown, unknown, unknown) -> boolean,
	disposed: () -> never,
	none: (Types.Use) -> unknown
): (Node) -> ()
	local RELEASED = 4
	local refresh: (Node) -> ()
	local function refreshInner(self: Node, running: thread, current: Evaluation.Evaluation)
		local state = self.state
		if state == RELEASED then
			disposed()
		end
		if state == CLEAN then
			return
		end
		local ver1 = self.ver1
		local deps: { Node? }? = if ver1 == -1 then self.deps else nil
		if state == CHECK then
			self.state = RETRY
			local moved = false
			if deps == nil then
				local producer = self[1]
				if producer ~= nil then
					local ver = producer.version
					if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and producer.refresh ~= nil) then
						local update = producer.refresh
						if update == refresh then
							refreshInner(producer, running, current)
						elseif update ~= nil then
							update(producer)
						end
					end
					if producer.version ~= ver1 then
						moved = true
					end
				end
			else
				local count = self.depCount or 0
				local vers = self.vers
				for index = 1, count do
					local producer = deps[index]
					if producer ~= nil then
						local ver = producer.version
						if (ver ~= nil and ver < 0) or (dirtyRouters > 0 and producer.refresh ~= nil) then
							local update = producer.refresh
							if update == refresh then
								refreshInner(producer, running, current)
							elseif update ~= nil then
								update(producer)
							end
						end
						if producer.version ~= (if vers ~= nil then vers[index] else nil) then
							moved = true
							break
						end
					end
				end
			end
			if not moved then
				if self.state ~= RELEASED then
					self.state = CLEAN
					local ver = self.version
					if ver ~= nil and ver < 0 then
						self.version = -1 - ver
					end
				end
				return
			end
		elseif state ~= RELEASED then
			self.state = RETRY
		end
		local body = self.body
		local prevConsumer, prevReads = current.consumer, current.reads
		current.consumer = self
		current.reads = 0
		local incoming: unknown
		local reads: number
		if body == nil then
			incoming = none(use)
			reads = current.reads or 0
		elseif deps ~= nil then
			local vers = self.vers
			if vers ~= nil and (self.depCount or 0) >= 8 and not validationState.validating and dirtyRouters == 0 then
				incoming, reads = runFastFormula(body, deps, vers, current)
			elseif validationState.validating then
				incoming = Evaluation.call(body, use)
				reads = current.reads or 0
			else
				incoming = body(use)
				reads = current.reads or 0
			end
		elseif validationState.validating then
			incoming = Evaluation.call(body, use)
			reads = current.reads or 0
		else
			incoming = body(use)
			reads = current.reads or 0
		end
		current.consumer = prevConsumer
		current.reads = prevReads
		if deps ~= nil then
			if (self.depCount or 0) > reads then
				trim(self, reads + 1)
			end
		elseif reads == 0 and self[1] ~= nil then
			trim(self, 1)
		end
		if self.state == RELEASED then
			disposed()
		end
		self.state = CLEAN
		if statsOn.enabled then
			stats.bump "formulaRecomputations"
			statsOn.recorder.recompute(self)
		end
		local prior = self.value
		local unchanged: boolean
		if self.kind == 1 then
			unchanged = if validationState.validating
				then Evaluation.call(defaultEquals, prior, incoming)
				else prior == incoming
		else
			local equals = self.equals
			if equals == nil then
				unchanged = if validationState.validating
					then Evaluation.call(defaultEquals, prior, incoming)
					else prior == incoming
			else
				local previousCache = self.cache
				unchanged = previousCache ~= nil and Evaluation.call(compare, equals, prior, incoming)
				if previousCache == nil then
					Dynamic.cache(self, incoming)
				end
			end
		end
		if unchanged then
			local ver = self.version
			if ver ~= nil and ver < 0 then
				self.version = -1 - ver
			end
			if statsOn.enabled then
				stats.bump "formulaRecomputationsSuppressed"
				statsOn.recorder.suppressedRecompute(self)
			end
			return
		end
		self.value = incoming
		local version = clock.now + 1
		clock.now = version
		self.version = version
	end

	refresh = function(self: Node)
		local state = self.state
		if state == CLEAN then
			return
		end
		if state == RELEASED then
			disposed()
		end
		local running = runningThread()
		local cached = if running == evaluationCache.thread then evaluationCache.frame else nil
		local current: Evaluation.Evaluation = if cached ~= nil then cached else Evaluation.frame()
		local prevConsumer, prevOrder, prevReads = current.consumer, current.order, current.reads
		local order = evaluationCache.order + 1
		evaluationCache.order = order
		current.order = order
		if prevOrder == 0 then
			evaluationCache.active += 1
		end
		local ok, failure = pcall(refreshInner, self, running, current)
		current.order = prevOrder
		if prevOrder == 0 then
			evaluationCache.active -= 1
		end
		if evaluationCache.frame ~= current then
			evaluationCache.thread = running
			evaluationCache.frame = current
		end
		if not ok then
			current.consumer = prevConsumer
			current.reads = prevReads
			error(failure, 0)
		end
	end
	return refresh
end

local function evaluate<A, T>(consumer: Node, body: (A) -> T, argument: A): T
	local current, previousConsumer, previousOrder, previousReads = Evaluation.enterFrame(consumer, 0)
	local ok, result
	if validationState.validating then
		ok, result = pcall(Evaluation.call, body, argument)
	else
		ok, result = pcall(body, argument)
	end
	local reads = current.reads or 0
	Evaluation.leaveFrame(current, previousConsumer, previousOrder, previousReads)
	if not ok then
		if consumer.run == nil then
			consumer.state = RETRY
		end
		error(result, 0)
	end
	if (if consumer.deps ~= nil then (consumer.depCount or 0) elseif consumer[1] ~= nil then 1 else 0) > reads then
		trim(consumer, reads + 1)
	end
	return result
end

local function runEffect(consumer: Node)
	local producer = consumer.coalesced
	if type(producer) == "table" then
		resumeSet(producer)
	end
	local frame, previousConsumer, previousOrder, previousReads = Evaluation.enterFrame(consumer, 0)
	local effect = consumer.effect
	if effect then
		if validationState.validating then
			Evaluation.call(effect, use, consumer)
		else
			effect(use, consumer)
		end
	end
	local reads = frame.reads or 0
	Evaluation.leaveFrame(frame, previousConsumer, previousOrder, previousReads)
	if (if consumer.deps ~= nil then (consumer.depCount or 0) elseif consumer[1] ~= nil then 1 else 0) > reads then
		trim(consumer, reads + 1)
	end
end

local function runEffectIn(frame: Evaluation.Evaluation, consumer: Node)
	local producer = consumer.coalesced
	if type(producer) == "table" then
		resumeSet(producer)
	end
	local previousConsumer = frame.consumer
	local previousReads = frame.reads
	frame.consumer = consumer
	frame.reads = 0
	if evaluationCache.frame == frame then
		evaluationCache.consumer = consumer
	end
	local effect = consumer.effect
	if effect then
		if validationState.validating then
			Evaluation.call(effect, use, consumer)
		else
			effect(use, consumer)
		end
	end
	local reads = frame.reads or 0
	frame.consumer = previousConsumer
	frame.reads = previousReads
	if evaluationCache.frame == frame then
		evaluationCache.consumer = previousConsumer
	else
		evaluationCache.thread = runningThread()
		evaluationCache.frame = frame
		evaluationCache.consumer = previousConsumer
	end
	if (if consumer.deps ~= nil then (consumer.depCount or 0) elseif consumer[1] ~= nil then 1 else 0) > reads then
		trim(consumer, reads + 1)
	end
end

local function release(consumer: Node)
	if consumer.released then
		return
	end
	consumer.released = true
	if evaluationCache.active > 0 then
		Evaluation.clearReads(consumer)
	end
	trim(consumer, 1)
	consumer.state = DIRTY
end

local function subscriberCount(producer: Node): number
	local first = producer.first
	if first == nil then
		return 0
	end
	if first.kind ~= nil then
		return 1
	end
	local total = 0
	local edge: Node? = first
	while edge ~= nil do
		total += 1
		edge = edge[4]
	end
	return total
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

local function countNotification(producer: Node)
	if statsOn.enabled then
		local count = subscriberCount(producer)
		stats.bump("notifications", count)
		statsOn.recorder.wake(producer, kindOf(producer), count)
	end
end

local LISTENER = {}
LISTENER.__index = LISTENER
LISTENER.listenerGroup = true
LISTENER.queued = false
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

function LISTENER.run(leader: Node)
	local producer = leader[1]
	if producer == nil or producer.released then
		return
	end
	if (leader.version or 0) < 0 then
		resumeSet(producer)
	end
	local prodVer = producer.version
	if (prodVer ~= nil and prodVer < 0) or (dirtyRouters > 0 and producer.refresh ~= nil) then
		local update = producer.refresh
		if update then
			update(producer)
		end
	end
	if producer.first == leader and leader[4] == nil and not statsOn.enabled then
		local listener = leader.listener
		local version = producer.version
		if listener ~= nil and leader.version ~= version then
			leader.version = version
			local subject = leader.subject
			local write = leader.write
			if write ~= nil then
				local key = leader.fastKey
				if subject ~= nil and key ~= nil then
					write(subject, key, producer.value)
				end
			elseif subject ~= nil then
				listener(producer.value, leader)
			else
				listener(producer.value)
			end
		end
		return
	end
	runListeners(leader, producer)
end

LISTENER.runIn = LISTENER.run

local CELL_LISTENER = {}
CELL_LISTENER.__index = CELL_LISTENER
CELL_LISTENER.listenerGroup = true
CELL_LISTENER.queued = false
Nodes.adopt(CELL_LISTENER)

function CELL_LISTENER.run(leader: Node)
	local producer = leader[1]
	if producer == nil then
		return
	end
	local leaderVer = leader.version
	if leaderVer ~= nil and leaderVer < 0 then
		resumeSet(producer)
		leaderVer = leader.version
	end
	if producer.first == leader and leader[4] == nil and not statsOn.enabled then
		local listener = leader.listener
		local version = producer.version
		if listener ~= nil and leaderVer ~= version then
			leader.version = version
			local subject = leader.subject
			local write = leader.write
			if write ~= nil then
				local key = leader.fastKey
				if subject ~= nil and key ~= nil then
					write(subject, key, producer.value)
				end
			elseif subject ~= nil then
				listener(producer.value, leader)
			else
				listener(producer.value)
			end
		end
		return
	end
	runListeners(leader, producer)
end

type WriteFn = PropWrite
type ReadFn = PropRead

local function propFactory(run: (Node) -> (), mapped: boolean)
	return propClassCached(function(reactor, write, liveRead, unwritten)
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
			cellWrite = if not mapped and run == CELL_LISTENER.run then write else false,
			cellMappedWrite = if mapped and run == CELL_LISTENER.run then write else false,
			listener = listener,
			run = run,
			write = if mapped then nil else write,
			liveRead = liveRead,
			unwritten = unwritten,
		}
		class.__index = class
		Nodes.adopt(class)
		return class
	end)
end

local cellProp = propFactory(CELL_LISTENER.run, false)
local formulaProp = propFactory(LISTENER.run, false)
local cellMapped = propFactory(CELL_LISTENER.run, true)
local formulaMapped = propFactory(LISTENER.run, true)

local function makeListener(reactor: Types.Reactor, producer: Node): Node
	local update = producer.refresh
	if update then
		update(producer)
	end
	local class = if update ~= nil and producer.refresh ~= nil then LISTENER else CELL_LISTENER
	local edge: Node =
		{ producer, version = producer.version, reactor = reactor, groupReactor = reactor, queued = false }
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
	local edge: Node = { producer, version = producer.version, subject = subject, fastKey = key, queued = false }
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
		queued = false,
	}
	Nodes.classify(edge, (if isFormula then formulaMapped else cellMapped)(reactor, write, liveRead, unwritten))
	startListener(edge)
	return edge
end

local function listenEdge(
	reactor: Types.Reactor,
	producer: Node,
	listener: (value: unknown, edge: Node?) -> (),
	subject: {},
	key: string,
	transform: ((unknown) -> unknown)?,
	written: unknown
): Node
	local edge = makeListener(reactor, producer)
	edge.listener = listener
	edge.subject = subject
	edge.fastKey = key
	if transform ~= nil then
		edge.transform = transform
		edge.written = written
	end
	startListener(edge)
	return edge
end

local function unlisten(edge: Node)
	if edge[1] ~= nil then
		detach(edge)
		edge[1] = nil
	end
end

local function listen(reactor: Types.Reactor, producer: Node, listener: (unknown, Node?) -> ()): Dispose
	local edge = makeListener(reactor, producer)
	edge.listener = listener
	startListener(edge)
	return function()
		unlisten(edge)
	end
end

return {
	nodes = Nodes,
	propClassCached = propClassCached,
	propUnchanged = propUnchanged,
	detachers = detachers,
	nodeOf = nodeOf,
	identityKey = identityKey,
	clock = clock,
	nextVersion = nextVersion,
	CLEAN = CLEAN,
	coalesce = coalesce,
	CHECK = CHECK,
	DIRTY = DIRTY,
	RETRY = RETRY,
	observe = observe,
	trim = trim,
	markStale = markStale,
	markRouterDirty = markRouterDirty,
	markRouterClean = markRouterClean,
	settleTouched = settleTouched,
	notANode = notANode,
	use = use,
	runEffect = runEffect,
	runEffectIn = runEffectIn,
	dependenciesMoved = dependenciesMoved,
	makeFormulaRefresh = makeFormulaRefresh,
	evaluate = evaluate,
	release = release,
	untracked = untracked,
	countNotification = countNotification,
	listen = listen,
	listenEdge = listenEdge,
	listenProp = listenProp,
	listenMapped = listenMapped,
	unlisten = unlisten,
}
