--!strict
--!native

local Edges = require "./edges"
local Evaluation = require "./evaluation"
local Tracking = require "./tracking"
local Types = require "./types"
local evaluationCache = Evaluation.cache
local validationState = Evaluation.validation
local runningThread = coroutine.running
local dependencySpan = Edges.dependencySpan
local resumeSet = Edges.resumeSet
local trim = Edges.trim
local use = Tracking.use

type Node = Types.Node

local RELEASED = 4
local RETRY = 3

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
	if dependencySpan(consumer) > reads then
		trim(consumer, reads)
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
	if dependencySpan(consumer) > reads then
		trim(consumer, reads)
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
	if evaluationCache.frame ~= frame then
		evaluationCache.thread = runningThread()
		evaluationCache.frame = frame
	end
	if dependencySpan(consumer) > reads then
		trim(consumer, reads)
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
	consumer.body = nil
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

return {
	evaluate = evaluate,
	runEffect = runEffect,
	runEffectIn = runEffectIn,
	release = release,
	untracked = untracked,
}
