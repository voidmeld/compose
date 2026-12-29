--!strict
local Support = require "../support"
local Test = require "../harness"
local Types = require "../../src/core"
local Work = require "../support/work"
local describe, it, expect = Test.describe, Test.it, Test.expect

type Costs = { [string]: Work.Cost }

local RECORDED: Costs = {
	["animate-many"] = { steps = 19297, created = 3 },
	["rows-create"] = { steps = 15165, created = 1070 },
	["rows-swap"] = { steps = 744, created = 0 },
	["start-up"] = { steps = 65, created = 455 },
	["teardown"] = { steps = 8686, created = 8 },
	["value-per-frame"] = { steps = 35162, created = 0 },
}
local ROWS = 100
local FRAMES = 10

local function keyOf(value: number): number
	return value
end

local function measure(): Costs
	local work, costs: Costs = Work.create("src", { "test-scene" }), {}
	costs["start-up"] = work.count(function()
		work.load "src/core"
		work.load "src/roblox"
	end)
	local loadCompose: (string) -> typeof(Types) = work.load
	local loadTestScene: (string) -> typeof(require "../../test-scene") = work.load
	local Compose = loadCompose "src/core"
	local host = loadTestScene("test-scene").create()
	local runtime, order: { number } = Compose.createRuntime(host.adapter), {}
	local Frame = runtime.create "Frame"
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
					key = keyOf,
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
				key = keyOf,
				render = function()
					return Frame { Value = runtime.spring(Support.readOf(target)) }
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

local function rowsOf(costs: Costs): { string }
	local lines: { string } = {}
	for name, cost in costs do
		table.insert(lines, ("\t[%q] = { steps = %d, created = %d },"):format(name, cost.steps, cost.created))
	end
	table.sort(lines)
	return lines
end

describe("work of the core workloads", function()
	it("matches the recorded counts", function()
		local measured, recorded = rowsOf(measure()), rowsOf(RECORDED)
		if table.concat(measured, "\n") ~= table.concat(recorded, "\n") then
			error(
				"Recorded:\n"
					.. table.concat(recorded, "\n")
					.. "\nWhen the change is intended, replace the rows of RECORDED in tests/runtime/work.lute.verify.luau with these rows and give the reason in the pull request:\n"
					.. table.concat(measured, "\n"),
				0
			)
		end
		expect(measured):toEqual(recorded)
	end)
end)

return nil
