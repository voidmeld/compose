--!strict

local Frameworks = require "./harness/frameworks"
local Helpers = require "./helpers"

local function lines(text: string): { string }
	local found: { string } = {}
	for line in string.gmatch(text, "[^\n]*") do
		table.insert(found, line)
	end
	return found
end

local function firstDifference(expected: string, actual: string): string
	local expectedLines, actualLines = lines(expected), lines(actual)
	for index = 1, math.max(#expectedLines, #actualLines) do
		local wanted, produced = expectedLines[index], actualLines[index]
		if wanted ~= produced then
			return ("line %d: expected %s, produced %s"):format(index, tostring(wanted), tostring(produced))
		end
	end
	return "trees differ in length"
end

local function compare<C>(
	order: { Frameworks.Framework },
	cases: { [string]: C },
	unsupported: { [string]: string }?,
	build: (Helpers.Context, C) -> string
): string?
	local snapshots: { { name: string, tree: string } } = {}
	local problems: { string } = {}
	for _, framework in order do
		local name = framework.name
		local case = cases[name]
		if case == nil then
			if unsupported == nil or unsupported[name] == nil then
				table.insert(
					problems,
					("%s has neither an implementation nor a recorded reason for not having one"):format(name)
				)
			end
			continue
		end
		local stage = "could not load"
		local ok, result: unknown = pcall(function(): string
			local context = Frameworks.open(framework)
			stage = "raised"
			return build(context, case)
		end)
		if ok then
			table.insert(snapshots, { name = name, tree = tostring(result) })
		else
			table.insert(problems, ("%s %s: %s"):format(name, stage, tostring(result)))
		end
	end
	if #problems > 0 then
		return table.concat(problems, "; ")
	end
	local reference = snapshots[1]
	for _, snapshot in snapshots do
		if snapshot.tree ~= reference.tree then
			return ("%s differs from %s (%s)"):format(
				snapshot.name,
				reference.name,
				firstDifference(reference.tree, snapshot.tree)
			)
		end
	end
	return nil
end

local function workload(subject: Helpers.Workload, order: { Frameworks.Framework }): string?
	return compare(
		order,
		subject.cases,
		subject.unsupported,
		function(context: Helpers.Context, case: Helpers.WorkloadCase): string
			local env = context.env
			local observed: { string } = {}
			local function observe()
				table.insert(observed, env.snapshot(context.container, subject.keys, subject.sortBy))
			end
			context.observe = observe
			local state = case(context)
			for _ = 1, subject.iterations do
				state.run()
			end
			env.drain()
			if state.settle then
				state.settle()
			end
			observe()
			if state.release then
				state.release()
			end
			env.drain()
			return table.concat(observed, "\n")
		end
	)
end

local function scenario(subject: Helpers.Scenario, scale: Helpers.Scale, order: { Frameworks.Framework }): string?
	return compare(order, subject.cases, nil, function(context: Helpers.Context, case: Helpers.ScenarioCase): string
		local env = context.env
		local state = case(context, scale)
		for tick = 1, 12 do
			state.steady(tick)
		end
		state.burst(1)
		state.steady(13)
		state.burst(2)
		for tick = 14, 20 do
			state.steady(tick)
		end
		env.drain()
		if state.settle then
			state.settle()
		end
		local tree = env.snapshot(context.container, subject.keys, subject.sortBy)
		state.teardown()
		env.drain()
		return tree
	end)
end

return { workload = workload, scenario = scenario }
