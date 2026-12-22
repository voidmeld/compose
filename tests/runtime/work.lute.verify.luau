--!strict

local Test = require "../harness"
local Types = require "../../src/core"
local Work = require "../support/work"

local describe, it, expect = Test.describe, Test.it, Test.expect

local RECORDED: { [string]: Work.Cost } = {
	["animate-many"] = { steps = 19297, created = 3 },
	["rows-create"] = { steps = 15166, created = 1073 },
	["rows-swap"] = { steps = 744, created = 0 },
	["start-up"] = { steps = 60, created = 444 },
	["teardown"] = { steps = 8686, created = 8 },
	["value-per-frame"] = { steps = 35162, created = 0 },
}

local ROWS = 100
local FRAMES = 10

local function measure(): { [string]: Work.Cost }
	local work = Work.create("src", { "test-scene" })
	local costs: { [string]: Work.Cost } = {}
	costs["start-up"] = work.count(function()
		work.load "src/core"
		work.load "src/roblox"
	end)
	local loadCompose: (string) -> typeof(Types) = work.load
	local loadTestScene: (string) -> typeof(require "../../test-scene") = work.load
	local Compose = loadCompose "src/core"
	local host = loadTestScene("test-scene").create()
	local runtime = Compose.createRuntime(host.adapter)
	local Frame = runtime.create "Frame"

	local order: { number } = {}
	for index = 1, ROWS do
		order[index] = index
	end
	local rows, selected, target = Compose.cell(order), Compose.cell(0), Compose.cell(0)
	local dispose: () -> () = function() end
	costs["rows-create"] = work.count(function()
		dispose = runtime.mount(function()
			return Frame {
				Compose.keyed {
					from = rows,
					key = function(value: number): number
						return value
					end,
					render = function(value)
						return Frame {
							Value = value,
							Selected = function(use: Types.Use)
								return use(selected) == use(value)
							end,
							Frame { Name = "Label" },
						}
					end,
				},
			}
		end, host.root)
	end)
	costs["rows-swap"] = work.count(function()
		local swapped = table.clone(order)
		swapped[2], swapped[ROWS - 1] = swapped[ROWS - 1], swapped[2]
		rows:set(swapped)
		runtime:settle()
	end)
	costs["value-per-frame"] = work.count(function()
		for frame = 1, FRAMES do
			selected:set(frame)
			runtime:settle()
			host.step(1 / 60)
		end
	end)
	costs["teardown"] = work.count(dispose)

	local stop = runtime.mount(function()
		return Frame {
			Compose.keyed {
				from = rows,
				key = function(value: number): number
					return value
				end,
				render = function()
					return Frame {
						Value = runtime.spring(function(use: Types.Use): number
							return use(target)
						end),
					}
				end,
			},
		}
	end, host.root)
	costs["animate-many"] = work.count(function()
		target:set(1)
		runtime:settle()
		for _ = 1, FRAMES do
			host.step(1 / 60)
		end
	end)
	stop()
	runtime:dispose()
	return costs
end

local function namesOf(costs: { [string]: Work.Cost }): { string }
	local names: { string } = {}
	for name in costs do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

local function differences(costs: { [string]: Work.Cost }): string
	local changed: { string } = {}
	local measured: { string } = {}
	for _, name in namesOf(costs) do
		local cost, recorded = costs[name], RECORDED[name]
		table.insert(measured, ("\t[%q] = { steps = %d, created = %d },"):format(name, cost.steps, cost.created))
		if recorded == nil then
			table.insert(changed, name .. " has no recorded cost")
		elseif recorded.steps ~= cost.steps or recorded.created ~= cost.created then
			table.insert(
				changed,
				("%s: %d steps, recorded %d; %d tables and functions created, recorded %d"):format(
					name,
					cost.steps,
					recorded.steps,
					cost.created,
					recorded.created
				)
			)
		end
	end
	if #changed == 0 then
		return ""
	end
	return table.concat(changed, "\n")
		.. "\nWhen the change is intended, replace the rows of RECORDED in tests/runtime/work.lute.verify.luau with these rows and give the reason in the pull request:\n"
		.. table.concat(measured, "\n")
end

describe("work of the core workloads", function()
	it("matches the recorded counts", function()
		local costs = measure()
		local problem = differences(costs)
		if problem ~= "" then
			error(problem, 0)
		end
		expect(namesOf(RECORDED)):toEqual(namesOf(costs))
	end)
end)

return nil
