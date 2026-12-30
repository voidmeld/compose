--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Lute = require "@verify/src/lute"
local Upstream = require "../../comparisons/scene-composition/harness/upstream"
local Frameworks = require "../../comparisons/scene-composition/harness/frameworks"
local Lifecycle = require "../../comparisons/scene-composition/lifecycle"
local Workloads = require "../../comparisons/scene-composition/workloads"
local Shards = require "../../comparisons/studio-shards"

local WEIGHTS = "comparisons/scene-composition/ci-weights.json"
local TIME_TOLERANCE = 1.10
local HEAP_TOLERANCE = 1.05
local KIB_SLACK = 16

type Measurement = { time: number, heap: number }

Upstream.setMode "like-for-like"

local lanes: { [string]: Frameworks.Framework } = {}
for _, framework in Frameworks.available() do
	if framework.name == "plain" or framework.name == "compose" then
		lanes[framework.name] = framework
	end
end
local plain, compose = assert(lanes.plain), assert(lanes.compose)

local function median(values: { number }): number
	local sorted = table.clone(values)
	table.sort(sorted)
	local middle = #sorted // 2
	return if #sorted % 2 == 1 then sorted[middle + 1] else (sorted[middle] + sorted[middle + 1]) / 2
end

local function sampleTime(workload: Workloads.Workload, framework: Frameworks.Framework): number
	local case = assert(workload.cases[framework.name])
	local cold = workload.id == "library-load"
	local opened = Frameworks.open(framework, cold)
	local environment = opened.environment
	local context = {
		env = environment,
		library = opened.loaded.library,
		extras = opened.loaded.extras,
		container = environment.container(),
	}
	local state = case.prepare(context)
	environment.drain()
	Lute.memory.settle { cycles = 2 }
	local started = os.clock()
	for _ = 1, workload.iterations do
		case.run(state, context)
	end
	local elapsed = os.clock() - started
	environment.drain()
	case.release(state, context)
	environment.drain()
	return elapsed
end

local function measure(workload: Workloads.Workload): Measurement
	local samples = if workload.id == "library-load" then 41 else math.clamp(workload.samples, 7, 15)
	local times: { [string]: { number } } = { plain = {}, compose = {} }
	for index = 1, samples + 2 do
		local order = if index % 2 == 0 then { plain, compose } else { compose, plain }
		for _, framework in order do
			local elapsed = sampleTime(workload, framework)
			if index > 2 then
				table.insert(times[framework.name], elapsed)
			end
		end
	end
	Frameworks.close(plain)
	Frameworks.close(compose)
	local heaps: { number } = {}
	for _ = 1, 3 do
		table.insert(heaps, Lifecycle.memory(workload, compose).mountedKb)
	end
	return { time = median(times.compose) / math.max(median(times.plain), 1e-7), heap = median(heaps) }
end

local function readWeights(): { [string]: number }
	local weights: { [string]: number } = {}
	for key, value in string.gmatch(fs.readFileToString(WEIGHTS), '"like%-for%-like/([^"]+)":%s*([%d%.]+)') do
		local id = string.match(key, "^timing:(.+):%d+$")
			or string.match(key, "^memory:(.+):compose$")
			or string.match(key, "^parity:(.+)$")
		if id ~= nil then
			weights[id] = (weights[id] or 0) + assert(tonumber(value))
		end
	end
	assert(next(weights) ~= nil, WEIGHTS .. " has no like-for-like weights")
	return weights
end

local function workloadsFor(shard: string?): { Workloads.Workload }
	if shard == nil then
		return Workloads.all
	end
	local first, second = string.match(shard, "^(%d+)/(%d+)$")
	local index, count = tonumber(first), tonumber(second)
	if index == nil or count == nil or index < 1 or index > count or count > #Workloads.all then
		error("--shard needs K/N with 1 <= K <= N <= " .. #Workloads.all, 0)
	end
	local groups: { Shards.Group } = {}
	for _, workload in Workloads.all do
		table.insert(groups, { workload = workload.id, ids = { workload.id } })
	end
	local wanted = Shards.plan(groups, readWeights(), count)[index]
	local chosen: { Workloads.Workload } = {}
	for _, workload in Workloads.all do
		if table.find(wanted, workload.id) ~= nil then
			table.insert(chosen, workload)
		end
	end
	return chosen
end

local function list(workloads: { Workloads.Workload }): number
	local weights, total = readWeights(), 0
	for _, workload in workloads do
		local weight = weights[workload.id] or 0
		total += weight
		print(("%-24s %.1f"):format(workload.id, weight))
	end
	print(("library-benchmarks shard: %d workloads, weight %.1f"):format(#workloads, total))
	return 0
end

local function parity(workloads: { Workloads.Workload }): number
	local failures: { string } = {}
	local checked = 0
	for _, workload in workloads do
		if workload.cases.plain == nil or workload.cases.compose == nil then
			table.insert(failures, workload.id .. ": plain or Compose has no case")
			continue
		end
		checked += 1
		local problem = Lifecycle.parity(workload, { plain, compose })
		if problem ~= nil then
			table.insert(failures, workload.id .. ": " .. problem)
		end
	end
	print(("library-benchmarks parity: %d workloads, %d failures"):format(checked, #failures))
	for _, failure in failures do
		print("  " .. failure)
	end
	return if #failures == 0 and checked > 0 then 0 else 1
end

local function record(workloads: { Workloads.Workload }, out: string): number
	local lines: { string } = {}
	for _, workload in workloads do
		local id, started = workload.id, os.clock()
		local result = measure(workload)
		table.insert(lines, ("%s %.6f %d"):format(id, result.time, result.heap))
		print(
			("%-24s compose %.3fx plain time, %d KiB heap, measured in %.1f s"):format(
				id,
				result.time,
				result.heap,
				os.clock() - started
			)
		)
	end
	fs.writeStringToFile(out, table.concat(lines, "\n") .. "\n")
	return 0
end

local function load(list: string): { [string]: { time: { number }, heap: { number } } }
	local gathered: { [string]: { time: { number }, heap: { number } } } = {}
	for _, path in string.split(list, ",") do
		for _, line in string.split(fs.readFileToString(path), "\n") do
			local id, time, heap = string.match(line, "^(%S+) (%S+) (%S+)$")
			if id ~= nil then
				local entry = gathered[id] or { time = {}, heap = {} }
				gathered[id] = entry
				table.insert(entry.time, assert(tonumber(time)))
				table.insert(entry.heap, assert(tonumber(heap)))
			end
		end
	end
	return gathered
end

local function compare(workloads: { Workloads.Workload }, baseList: string, candidateList: string): number
	local base, candidate = load(baseList), load(candidateList)
	local findings: { string } = {}
	for _, workload in workloads do
		local id = workload.id
		local before, now = base[id], candidate[id]
		if before == nil or now == nil then
			table.insert(findings, id .. ": missing measurement")
			continue
		end
		local time, beforeTime = median(now.time), median(before.time)
		local heap, beforeHeap = median(now.heap), median(before.heap)
		print(("%-24s time %.3fx -> %.3fx, heap %d -> %d KiB"):format(id, beforeTime, time, beforeHeap, heap))
		if time > beforeTime * TIME_TOLERANCE and time > math.max(table.unpack(before.time)) then
			table.insert(findings, ("%s: time per plain %.3fx -> %.3fx"):format(id, beforeTime, time))
		end
		if heap > beforeHeap * HEAP_TOLERANCE + KIB_SLACK and heap > math.max(table.unpack(before.heap)) then
			table.insert(findings, ("%s: mounted heap %d -> %d KiB"):format(id, beforeHeap, heap))
		end
	end
	print(("library-benchmarks regression: %d workloads, %d findings"):format(#workloads, #findings))
	for _, finding in findings do
		print("  " .. finding)
	end
	return if #findings == 0 then 0 else 1
end

local arguments: { string } = {}
local shard: string? = nil
local position = 2
while position <= #process.args do
	local argument = process.args[position]
	if argument == "--shard" then
		position += 1
		shard = assert(process.args[position], "--shard needs K/N")
	else
		table.insert(arguments, argument)
	end
	position += 1
end

local workloads = workloadsFor(shard)
local command = arguments[1]
local status = if command == "list"
	then list(workloads)
	elseif command == "parity" then parity(workloads)
	elseif command == "measure" then record(workloads, assert(arguments[2], "measure needs an output path"))
	elseif command == "compare" then compare(
		workloads,
		assert(arguments[2], "compare needs base results"),
		assert(arguments[3], "compare needs candidate results")
	)
	else error(
		"usage: check.luau list | parity | measure OUT | compare BASE[,...] CANDIDATE[,...] [--shard K/N]",
		0
	)
process.exit(status)
