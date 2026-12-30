--!strict
--!native

local diagnostics = require "../raise"
local Dynamic = require "../dynamic"
local Edges = require "./edges"
local Evaluation = require "./evaluation"
local Types = require "./types"
local stats = Evaluation.stats
local statsOn = stats.state
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local runningThread = coroutine.running
local clock = Edges.clock
local depend = Edges.depend
local trim = Edges.trim

type Node = Types.Node

local CLEAN = 0
local CHECK = 1
local RETRY = 3
local RELEASED = 4
local UNKNOWN = Edges.UNKNOWN
local UNSET = -1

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
	local consumer = if frame ~= nil then frame.consumer else nil
	if type(node) ~= "table" or node.version == nil then
		return notANode("use", node)
	end
	if frame == nil or consumer == nil then
		return noEvaluation()
	end
	local at = frame.reads
	local slot = 0
	if at ~= nil then
		if at > 0 and consumer[at - 1] == node and consumer[at + 1] ~= node then
			slot = at - 1
		else
			slot = at + 1
			frame.reads = at + 2
			if consumer[slot] ~= node then
				depend(consumer, at, node)
			end
		end
	end
	local version = node.version
	if (version ~= nil and version < 0) or dirtyRouters > 0 then
		local update = node.refresh
		if update ~= nil then
			update(node)
			version = node.version
			if node.state == RELEASED then
				disposed()
			end
		end
	end
	if slot > 0 then
		local known = if version ~= nil and version >= 0 then version else UNKNOWN
		local ver1 = consumer.ver1
		if ver1 ~= nil and ver1 < 0 then
			local vers = consumer.vers
			if vers ~= nil then
				vers[slot] = known
			end
		else
			consumer.ver1 = known
		end
	end
	return node.value
end

local function useNode(node: Node): unknown
	local frame = evaluationCache.frame
	if frame ~= nil and evaluationCache.thread == runningThread() then
		local consumer = frame.consumer
		if consumer ~= nil then
			local at = frame.reads
			if at ~= nil and dirtyRouters == 0 then
				local slot = at + 1
				local known = consumer[slot]
				if known ~= nil and known == node then
					local version = known.version
					if version ~= nil and version >= 0 then
						frame.reads = at + 2
						local ver1 = consumer.ver1
						if ver1 ~= nil and ver1 < 0 then
							local vers = consumer.vers
							if vers ~= nil then
								vers[slot] = version
							end
						else
							consumer.ver1 = version
						end
						return known.value
					end
				end
			end
			return useSlow(frame, node)
		end
	end
	return useSlow(Evaluation.activeFrame(), node)
end

local use = Dynamic.use(useNode)

local function producerMoved(producer: Node, known: number?): boolean
	local version = producer.version
	if (version ~= nil and version < 0) or dirtyRouters > 0 then
		local update = producer.refresh
		if update ~= nil then
			update(producer)
		end
	end
	return producer.version ~= known
end

local function dependenciesMoved(consumer: Node): boolean
	local ver1 = consumer.ver1
	if ver1 == nil then
		return false
	end
	if ver1 >= 0 then
		local producer = consumer[1]
		return producer ~= nil and producerMoved(producer, ver1)
	end
	local vers = consumer.vers
	if vers ~= nil then
		for slot = 1, -2 - ver1, 2 do
			local producer = consumer[slot]
			if producer ~= nil and producerMoved(producer, vers[slot]) then
				return true
			end
		end
	end
	return false
end

local function runFastFormula(
	body: (use: Types.NodeUse) -> ...unknown,
	consumer: Node,
	vers: { number? },
	current: Evaluation.Evaluation
): (unknown, number)
	local slot = 1
	local active = true
	local function fastUse(node: Node): unknown
		if active then
			local at = slot
			local known = consumer[at]
			if known ~= nil and known == node then
				local version = known.version
				if version ~= nil and version >= 0 and dirtyRouters == 0 then
					slot = at + 2
					vers[at] = version
					return known.value
				end
			end
			current.reads = at - 1
			local result = useNode(node)
			slot = (current.reads or 0) + 1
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

local refresh: (Node) -> ()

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
		if ver1 ~= nil then
			local vers = if ver1 < 0 then self.vers else nil
			local slot = 1
			repeat
				local producer = self[slot]
				if producer ~= nil then
					local version = producer.version
					if (version ~= nil and version < 0) or dirtyRouters > 0 then
						local update = producer.refresh
						if update == refresh then
							evaluateFormula(producer, current)
						elseif update ~= nil then
							update(producer)
						end
						version = producer.version
					end
					if vers == nil then
						moved = version ~= ver1
						break
					elseif version ~= vers[slot] then
						moved = true
						break
					end
				end
				slot += 2
			until slot > -2 - ver1
		end
		if not moved then
			if self.state ~= RELEASED then
				self.state = CLEAN
				local version = self.version
				if version ~= nil and version < 0 then
					self.version = -1 - version
				end
			end
			return
		end
	end
	local body = self.body
	local previousConsumer, previousReads = current.consumer, current.reads
	current.consumer = self
	current.reads = 0
	local incoming: unknown = nil
	local validating = validationState.validating
	if body ~= nil then
		if validating then
			incoming = Evaluation.call(body, use)
		elseif ver1 ~= nil and ver1 <= -17 and dirtyRouters == 0 then
			incoming, current.reads = runFastFormula(body, self, self.vers or {}, current)
		else
			incoming = body(use)
		end
	end
	local reads = current.reads or 0
	current.consumer = previousConsumer
	current.reads = previousReads
	ver1 = self.ver1
	if ver1 ~= nil and (reads == 0 or -1 - ver1 > reads) then
		trim(self, reads)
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
	local equals = self.equals
	local version = self.version or UNSET
	local unchanged: boolean
	if equals ~= nil then
		unchanged = version ~= UNSET and Evaluation.call(compare, equals, prior, incoming)
	elseif validating then
		unchanged = Evaluation.call(same, prior, incoming)
	else
		unchanged = prior == incoming
	end
	if unchanged then
		if version == UNSET then
			self.version = Edges.nextVersion()
		elseif version < 0 then
			self.version = -1 - version
		end
		if statsOn.enabled then
			stats.bump "formulaRecomputationsSuppressed"
			statsOn.recorder.suppressedRecompute(self)
		end
		return
	end
	self.value = incoming
	version = clock.now + 1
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
		evaluationCache.thread = running
		evaluationCache.frame = current
	end
	if not ok then
		current.consumer = previousConsumer
		current.reads = previousReads
		error(failure, 0)
	end
end

local function refreshIn(producer: Node, frame: Evaluation.Evaluation?)
	local version = producer.version
	if (version ~= nil and version < 0) or dirtyRouters > 0 then
		local update = producer.refresh
		if update == refresh and frame ~= nil then
			evaluateFormula(producer, frame)
		elseif update ~= nil then
			update(producer)
		end
	end
end

return {
	use = use,
	disposed = disposed,
	notANode = notANode,
	dependenciesMoved = dependenciesMoved,
	markRouterDirty = markRouterDirty,
	markRouterClean = markRouterClean,
	refresh = refresh,
	refreshIn = refreshIn,
	same = same,
	compare = compare,
}
