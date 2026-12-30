--!strict
--!native

local Evaluation = require "./evaluation"
local Graph = require "./graph"
local Dynamic = Evaluation.dynamic
local diagnostics = Evaluation.diagnostics
local stats = Evaluation.stats
local statsOn = stats.state
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local runningThread = coroutine.running
local clock = Graph.clock
local depend = Graph.depend
local trim = Graph.trim

type Node = Evaluation.Node

local CLEAN = 0
local CHECK = 1
local RETRY = 3
local RELEASED = 4
local UNKNOWN = Graph.UNKNOWN
local UNSET = -1
local NOBODY = Evaluation.NOBODY

local dirtyRouters = 0

local function markRouterDirty()
	dirtyRouters += 1
end

local function markRouterClean()
	dirtyRouters -= 1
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

local function noEvaluation(): never
	return diagnostics().raise("reactive/no-evaluation", "use() was called outside a reactive body", {
		contract = "use reads a cell or formula and records a dependency, which only means "
			.. "something while a formula, watch, or bound property is evaluating",
		fix = "read it with :peek() outside a reactive body, or move the read inside one",
	})
end

local function disposed(): never
	return diagnostics().raise("reactive/disposed-formula", "a disposed formula cannot be read", {
		contract = "formula disposal permanently releases its dependencies",
		fix = "keep reads within the formula lifetime, or create a new formula",
	})
end

local function useSlow(frame: Evaluation.Evaluation?, node: Node): unknown
	if type(node) ~= "table" or node.version == nil then
		return notANode("use", node)
	end
	if frame == nil or frame.consumer == NOBODY then
		return noEvaluation()
	end
	local consumer = frame.consumer
	local at = frame.reads
	local slot = 0
	if at >= 0 then
		if at > 0 and consumer[at] == node and consumer[at + 1] ~= node then
			slot = at
		else
			slot = at + 1
			frame.reads = slot
			if consumer[slot] ~= node then
				depend(consumer, at, node)
			end
		end
	end
	if node.version < 0 or dirtyRouters > 0 then
		local update = node.refresh
		if update ~= nil then
			update(node)
			if node.state == RELEASED then
				disposed()
			end
		end
	end
	if slot > 0 then
		local version = node.version
		local known = if version >= 0 then version else UNKNOWN
		if consumer.ver1 < 0 then
			consumer.vers[slot] = known
		else
			consumer.ver1 = known
		end
	end
	return node.value
end

local function useNode(node: Node): unknown
	if evaluationCache.thread ~= runningThread() then
		return useSlow(Evaluation.activeFrame(), node)
	end
	local frame = evaluationCache.frame
	local consumer = frame.consumer
	local slot = frame.reads + 1
	if consumer[slot] == node and dirtyRouters == 0 then
		local version = node.version
		if version >= 0 then
			frame.reads = slot
			if consumer.ver1 >= 0 then
				consumer.ver1 = version
			else
				consumer.vers[slot] = version
			end
			return node.value
		end
	end
	return useSlow(if consumer == NOBODY then Evaluation.activeFrame() else frame, node)
end

local use = Dynamic.use(useNode)

local refresh: (Node) -> ()

local function runFastFormula(
	body: (use: Evaluation.NodeUse) -> ...unknown,
	consumer: Node,
	vers: { number },
	current: Evaluation.Evaluation
): (unknown, number)
	local slot = 1
	local active = true
	local function fastUse(node: Node): unknown
		if active then
			local at = slot
			if consumer[at] == node and dirtyRouters == 0 then
				local version = node.version
				if version >= 0 then
					slot = at + 1
					vers[at] = version
					return node.value
				end
			end
			current.reads = at - 1
			local result = useNode(node)
			slot = current.reads + 1
			return result
		end
		return useNode(node)
	end
	local incoming: unknown = body(Dynamic.use(fastUse))
	active = false
	return incoming, slot - 1
end

local function same(current: unknown, incoming: unknown): boolean
	return current == incoming
end

local function compare(equals: unknown, current: unknown, incoming: unknown): boolean
	local result = Dynamic.invoke(equals, current, incoming)
	assert(type(result) == "boolean", "Compose equality must return a boolean")
	return result
end

local refreshIn: (producer: Node, frame: Evaluation.Evaluation?) -> ()

local function publish(self: Node, incoming: unknown)
	local prior, version = self.value, self.version
	local unchanged: boolean
	if self.kind == 2 then
		unchanged = version ~= UNSET and Evaluation.call(compare, self.equals, prior, incoming)
	else
		unchanged = Evaluation.call(same, prior, incoming)
	end
	if statsOn.enabled then
		stats.bump "formulaRecomputations"
		statsOn.recorder.recompute(self)
		if unchanged then
			stats.bump "formulaRecomputationsSuppressed"
			statsOn.recorder.suppressedRecompute(self)
		end
	end
	if unchanged and version ~= UNSET then
		if version < 0 then
			self.version = -1 - version
		end
		return
	end
	self.value = incoming
	self.version = Graph.nextVersion()
end

local function evaluateFormula(self: Node, current: Evaluation.Evaluation)
	local state = self.state
	if state == CLEAN then
		return
	elseif state == RELEASED then
		disposed()
	end
	local ver1 = self.ver1
	self.state = RETRY
	if state == CHECK and self.version ~= UNSET then
		local moved = false
		if ver1 >= 0 then
			local producer = self[1]
			if producer.version < 0 and producer.kind ~= nil then
				evaluateFormula(producer, current)
			elseif producer.version < 0 or dirtyRouters > 0 then
				refreshIn(producer, current)
			end
			moved = producer.version ~= ver1
		else
			local vers = self.vers
			for slot = 1, -1 - ver1 do
				local producer = self[slot]
				if producer.version < 0 or dirtyRouters > 0 then
					refreshIn(producer, current)
				end
				if producer.version ~= vers[slot] then
					moved = true
					break
				end
			end
		end
		if not moved then
			if self.state ~= RELEASED then
				self.state = CLEAN
				local version = self.version
				if version < 0 then
					self.version = -1 - version
				end
			end
			return
		end
	end
	local instrumented = validationState.instrumented
	local previousConsumer, previousReads = current.consumer, current.reads
	current.consumer = self
	current.reads = 0
	local incoming: unknown
	if instrumented then
		incoming = Evaluation.call(self.body, use)
	elseif ver1 <= -9 and dirtyRouters == 0 then
		incoming, current.reads = runFastFormula(self.body, self, self.vers, current)
	else
		incoming = self.body(use)
	end
	local reads = current.reads
	current.consumer = previousConsumer
	current.reads = previousReads
	if self.state == RELEASED then
		disposed()
	end
	self.state = CLEAN
	if reads == 0 or -1 - self.ver1 > reads then
		trim(self, reads)
	end
	if instrumented or self.kind ~= 1 then
		publish(self, incoming)
		return
	end
	local version = self.version
	if self.value == incoming and version ~= UNSET then
		if version < 0 then
			self.version = -1 - version
		end
		return
	end
	self.value = incoming
	version = clock.now + 1
	clock.now = version
	self.version = version
end

refreshIn = function(producer: Node, frame: Evaluation.Evaluation?)
	if producer.version < 0 or dirtyRouters > 0 then
		if frame ~= nil and producer.kind ~= nil then
			evaluateFormula(producer, frame)
			return
		end
		local update = producer.refresh
		if update ~= nil then
			update(producer)
		end
	end
end

refresh = function(self: Node)
	local state = self.state
	if state == CLEAN then
		return
	end
	if state == RELEASED then
		disposed()
	end
	local current = Evaluation.frame()
	local previousConsumer, previousOrder, previousReads = current.consumer, current.order, current.reads
	local order = evaluationCache.order + 1
	evaluationCache.order = order
	current.order = order
	if previousOrder == 0 then
		evaluationCache.active += 1
	end
	local ok, failure = pcall(evaluateFormula, self, current)
	current.order = previousOrder
	if previousOrder == 0 then
		evaluationCache.active -= 1
	end
	if evaluationCache.frame ~= current then
		evaluationCache.thread = runningThread()
		evaluationCache.frame = current
	end
	if not ok then
		current.consumer = previousConsumer
		current.reads = previousReads
		error(failure, 0)
	end
end

local function release(consumer: Node)
	if consumer.state == RELEASED then
		return
	end
	consumer.state = RELEASED
	if evaluationCache.active > 0 then
		Evaluation.clearReads(consumer)
	end
	trim(consumer, 0)
	if consumer.body ~= nil then
		consumer.body = disposed
	end
end

return {
	graph = Graph,
	use = use,
	disposed = disposed,
	notANode = notANode,
	markRouterDirty = markRouterDirty,
	markRouterClean = markRouterClean,
	refresh = refresh,
	refreshIn = refreshIn,
	release = release,
	trim = trim,
	same = same,
	compare = compare,
}
