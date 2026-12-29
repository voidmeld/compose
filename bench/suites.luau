--!strict

local system = require "@lute/system"
local Compose = require "../src/core"

local Benchmark = require "@verify/src/benchmark"
local Lute = require "@verify/src/lute"
local measureRetained = require "./retained"
local Entities = require "./entities"
local Environment = require "./cost-model"
local Frameworks = require "./harness/frameworks"
local Helpers = require "./helpers"
local Parity = require "./parity"
local Scenarios = require "./scenarios"
local Workloads = require "./workloads"

export type Suite = "workloads" | "screens" | "entities" | "all"

export type Entry = {
	id: string,
	parity: () -> string?,
	collection: Benchmark.Collection,
	memory: (number?, boolean?) -> Lute.MemoryResult,
}

export type Filter = {
	suite: Suite,
	filter: string?,
	scale: string?,
	paired: boolean?,
}

type Framework = Frameworks.Framework

type Sample<S> = {
	env: Environment.Environment,
	context: Helpers.Context,
	state: S,
	baselineInstances: number,
	baselineConnections: number,
	liveAfterBuild: number,
}

local MICROSECONDS = 1e6
local LARGE = "large"

local clock = os.clock
local pairedRun = false

local function identity(): string
	local cpus = system.cpus()
	return ("%s-%s-%s-%dthreads"):format(
		system.os,
		system.arch,
		if #cpus > 0 then cpus[1].model else "unknown",
		system.threadCount()
	)
end

local function yardstick(paired: boolean?): Benchmark.Yardstick
	return {
		run = function()
			local total = 0
			for index = 1, 20000 do
				total += index % 7
			end
		end,
		samples = 32,
		iterations = 64,
		warmup = 16,
		maxSpread = 4,
		maxDrift = if paired then 1 else 0.25,
		driftBase = "mean",
	}
end

local function rotated<T>(values: { T }, by: number): { T }
	local count = #values
	local out = table.create(count)
	for index = 1, count do
		out[index] = values[((index - 1 + by) % count) + 1]
	end
	return out
end

local function openSample<S>(framework: Framework, prepare: (Helpers.Context) -> S): Sample<S>
	local context = Frameworks.open(framework)
	local env = context.env
	local baselineInstances, baselineConnections = env.liveInstances(), env.liveConnections()
	return {
		env = env,
		context = context,
		state = prepare(context),
		baselineInstances = baselineInstances,
		baselineConnections = baselineConnections,
		liveAfterBuild = 0,
	}
end

local function sampleTable<S>(): { [unknown]: Sample<S> }
	local samples: { [unknown]: Sample<S> } = {}
	setmetatable(samples, { __mode = "kv" })
	return samples
end

local function recordEnvironment<S>(sampler: Benchmark.Sampler, sample: Sample<S>, counters: Environment.Counters)
	for name, value in counters do
		sampler.series("counter." .. name, { value })
	end
	sampler.series("leakedInstances", { sample.env.liveInstances() - sample.baselineInstances })
	sampler.series("leakedConnections", { sample.env.liveConnections() - sample.baselineConnections })
	sampler.series("diagnostics", { #sample.env.diagnostics() })
end

local function reactiveCounts(counters: Compose.WorkCounters): { [string]: number }
	return {
		cellWrites = counters.cellWrites,
		cellWritesSuppressed = counters.cellWritesSuppressed,
		notifications = counters.notifications,
		formulaRecomputations = counters.formulaRecomputations,
		formulaRecomputationsSuppressed = counters.formulaRecomputationsSuppressed,
		watchRuns = counters.watchRuns,
		watchSchedules = counters.watchSchedules,
		watchSchedulesCoalesced = counters.watchSchedulesCoalesced,
		drains = counters.drains,
		continuationPasses = counters.continuationPasses,
	}
end

local function workloadMember(workload: Helpers.Workload, framework: Framework, observed: string): Benchmark.Spec
	local prepare = workload.cases[framework.name]
	local samples = sampleTable<<Helpers.WorkloadState>>()
	return {
		name = ("%s/%s"):format(workload.id, framework.name),
		unit = "microseconds",
		clock = clock,
		warmup = workload.warmup,
		warmupScope = "sample",
		samples = workload.samples,
		percentiles = { 75, 90 },
		environment = { observed = observed },
		beforeSample = function(): unknown
			local sample = openSample(framework, prepare)
			sample.env.drain()
			sample.env.resetCounters()
			samples[sample] = sample
			return sample
		end,
		workload = function(key: unknown)
			local run = samples[key].state.run
			for _ = 1, workload.iterations do
				run()
			end
		end,
		finalize = function(key: unknown)
			samples[key].env.drain()
		end,
		afterSample = function(key: unknown, sampler: Benchmark.Sampler)
			local sample = samples[key]
			local counters = sample.env.counters()
			local release = sample.state.release
			if release then
				release()
			end
			sample.env.drain()
			recordEnvironment(sampler, sample, counters)
		end,
	}
end

local function workloadEntry(workload: Helpers.Workload, position: number, observed: string): Entry
	local order = rotated(Frameworks.all, position - 1)
	local members: { Benchmark.Spec } = {}
	for _, framework in order do
		if workload.cases[framework.name] ~= nil then
			table.insert(members, workloadMember(workload, framework, observed))
		end
	end
	return {
		id = workload.id,
		parity = function(): string?
			return Parity.workload(workload, order)
		end,
		collection = { name = workload.id, yardstick = yardstick(pairedRun), benchmarks = members, clock = clock },
		memory = function(plantedBytes: number?, released: boolean?): Lute.MemoryResult
			local prepare = assert(workload.cases.compose)
			local context = Frameworks.open(Frameworks.compose)
			local drain = context.env.drain
			return measureRetained({
				setup = function(): Helpers.WorkloadState
					local state = prepare(context)
					drain()
					return state
				end,
				run = function(state: Helpers.WorkloadState)
					for _ = 1, workload.iterations do
						state.run()
					end
					drain()
				end,
				teardown = function(state: Helpers.WorkloadState)
					if state.release then
						state.release()
					end
					drain()
				end,
				warmup = workload.warmup,
				iterations = 1,
				rehearsals = 1,
			}, plantedBytes, released)
		end,
	}
end

local function unbuilt(_context: Helpers.Context): Helpers.ScenarioState?
	return nil
end

local function timedRounds(count: number, run: (number) -> ()): { number }
	local durations = table.create<<number>>(count)
	for index = 1, count do
		local at = clock()
		run(index)
		durations[index] = (clock() - at) * MICROSECONDS
	end
	return durations
end

local function scenarioMember(
	scenario: Helpers.Scenario,
	scale: Helpers.Scale,
	framework: Framework,
	observed: string
): Benchmark.Spec
	local build = scenario.cases[framework.name]
	local samples = sampleTable<<Helpers.ScenarioState?>>()
	local steadyBudget: Benchmark.Budget? = if scale.name == LARGE
		then { p50 = scenario.steadyBudgetSeconds * scenario.steadyFrames * MICROSECONDS }
		else nil

	local phases: { Benchmark.Phase } = {
		{
			name = "cold",
			run = function(key: unknown)
				local sample = samples[key]
				sample.state = build(sample.context, scale)
				sample.env.drain()
				sample.liveAfterBuild = sample.env.liveInstances()
			end,
		},
		{
			name = "steady",
			run = function(key: unknown, sampler: Benchmark.Sampler)
				sampler.series("frame", timedRounds(scenario.steadyFrames, assert(samples[key].state).steady))
			end,
			budget = steadyBudget,
		},
		{
			name = "burst",
			run = function(key: unknown, sampler: Benchmark.Sampler)
				sampler.series("round", timedRounds(scenario.burstRounds, assert(samples[key].state).burst))
			end,
		},
		{
			name = "settle",
			run = function(key: unknown)
				samples[key].env.drain()
			end,
		},
		{
			name = "teardown",
			run = function(key: unknown)
				assert(samples[key].state).teardown()
			end,
		},
	}

	return {
		name = ("%s.%s/%s"):format(scenario.id, scale.name, framework.name),
		unit = "microseconds",
		clock = clock,
		warmup = scenario.warmup,
		warmupScope = "sample",
		samples = 31,
		percentiles = { 75, 90 },
		tags = { scenario.lane },
		environment = { observed = observed },
		beforeSample = function(): unknown
			local sample = openSample(framework, unbuilt)
			samples[sample] = sample
			return sample
		end,
		phases = phases,
		afterSample = function(key: unknown, sampler: Benchmark.Sampler)
			local sample = samples[key]
			sample.env.drain()
			recordEnvironment(sampler, sample, sample.env.counters())
			sampler.series("liveInstancesAfterBuild", { sample.liveAfterBuild })
		end,
	}
end

local function countsMember(
	scenario: Helpers.Scenario,
	scale: Helpers.Scale,
	framework: Framework,
	observed: string
): Benchmark.Spec
	local build = scenario.cases[framework.name]
	local samples = sampleTable<<Helpers.ScenarioState?>>()
	return {
		name = ("%s.%s/%s/counts"):format(scenario.id, scale.name, framework.name),
		unit = "microseconds",
		clock = clock,
		warmup = 0,
		samples = 1,
		environment = { observed = observed },
		beforeSample = function(): unknown
			local sample = openSample(framework, unbuilt)
			Compose.setWorkCounters(true)
			Compose.resetWorkCounters()
			samples[sample] = sample
			return sample
		end,
		workload = function(key: unknown, sampler: Benchmark.Sampler)
			local sample = samples[key]
			local state = build(sample.context, scale)
			for tick = 1, scenario.steadyFrames do
				state.steady(tick)
			end
			for round = 1, scenario.burstRounds do
				state.burst(round)
			end
			sample.env.drain()
			if state.probe then
				for name, value in state.probe() do
					sampler.series("probe." .. name, { value })
				end
			end
			state.teardown()
			sample.env.drain()
		end,
		afterSample = function(key: unknown, sampler: Benchmark.Sampler)
			local sample = samples[key]
			recordEnvironment(sampler, sample, sample.env.counters())
			for name, value in reactiveCounts(Compose.readWorkCounters()) do
				sampler.series("reactive." .. name, { value })
			end
			Compose.setWorkCounters(false)
		end,
	}
end

local function scenarioEntry(
	scenario: Helpers.Scenario,
	scale: Helpers.Scale,
	position: number,
	observed: string
): Entry
	local order = rotated(Frameworks.all, position - 1)
	local members: { Benchmark.Spec } = {}
	for _, framework in order do
		if framework.workCounters then
			table.insert(members, countsMember(scenario, scale, framework, observed))
		end
		table.insert(members, scenarioMember(scenario, scale, framework, observed))
	end
	local id = ("%s.%s"):format(scenario.id, scale.name)
	return {
		id = id,
		parity = function(): string?
			return Parity.scenario(scenario, scale, order)
		end,
		collection = { name = id, yardstick = yardstick(pairedRun), benchmarks = members, clock = clock },
		memory = function(plantedBytes: number?, released: boolean?): Lute.MemoryResult
			local build = assert(scenario.cases.compose)
			local context = Frameworks.open(Frameworks.compose)
			local drain = context.env.drain
			return measureRetained({
				setup = function(): Helpers.ScenarioState
					local state = build(context, scale)
					drain()
					return state
				end,
				run = function(state: Helpers.ScenarioState)
					for tick = 1, scenario.steadyFrames do
						state.steady(tick)
					end
					for round = 1, scenario.burstRounds do
						state.burst(round)
					end
					drain()
				end,
				teardown = function(state: Helpers.ScenarioState)
					state.teardown()
					drain()
				end,
				iterations = 1,
				rehearsals = 1,
			}, plantedBytes, released)
		end,
	}
end

local function selected(id: string, filter: string?): boolean
	return filter == nil or string.find(id, filter, 1, true) ~= nil
end

local function prime(collection: Benchmark.Collection)
	for _, member in collection.benchmarks do
		local once = table.clone(member)
		once.warmup = 0
		once.samples = 1
		once.baseline = nil
		once.yardstick = nil
		local result = Benchmark.run(once)
		assert(result.failure == nil, result.failure)
	end
end

local function entries(settings: Filter): { Entry }
	pairedRun = settings.paired == true
	local observed = identity()
	local found: { Entry } = {}
	local all = settings.suite == "all"
	local position = 0
	if all or settings.suite == "workloads" then
		for _, workload in Workloads do
			if selected(workload.id, settings.filter) then
				position += 1
				table.insert(found, workloadEntry(workload, position, observed))
			end
		end
	end
	local scenarios: { Helpers.Scenario } = {}
	if all or settings.suite == "screens" then
		table.move(Scenarios, 1, #Scenarios, 1, scenarios)
	end
	if all or settings.suite == "entities" then
		table.move(Entities, 1, #Entities, #scenarios + 1, scenarios)
	end
	position = 0
	for _, scenario in scenarios do
		if not selected(scenario.id, settings.filter) then
			continue
		end
		for _, scale in scenario.scales do
			if settings.scale == nil or scale.name == settings.scale then
				position += 1
				table.insert(found, scenarioEntry(scenario, scale, position, observed))
			end
		end
	end
	return found
end

return {
	entries = entries,
	identity = identity,
	prime = prime,
}
