--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

local function labelText(index: number): string
	return "row " .. tostring(index)
end

local function mountLabels(context: Helpers.ComposeContext, count: number): () -> ()
	local Host = context.runtime.constructors
	local dispose = context.runtime.mount(function()
		local children = table.create<<Compose.Node>>(count)
		for index = 1, count do
			children[index] = Host.TextLabel { Text = labelText(index) }
		end
		return Host.Frame(children)
	end, context.container)
	return dispose
end

local function coldMount(count: number): Helpers.Workload
	return {
		id = ("cold-mount-%d"):format(count),
		title = ("Cold construction of %d nodes"):format(count),
		what = ("Builds a frame containing %d text labels from nothing. Measures per-node construction cost."):format(
			count
		),
		samples = if count >= 10000 then 8 else 20,
		iterations = 1,
		warmup = 3,
		keys = { "Text" },
		cases = {
			compose = Helpers.compose(function(context: Helpers.ComposeContext): Helpers.WorkloadState
				local disposers: { () -> () } = {}
				return {
					run = function()
						table.insert(disposers, mountLabels(context, count))
					end,
					release = function()
						for index = #disposers, 1, -1 do
							disposers[index]()
						end
					end,
				}
			end),
			plain = function(context: Helpers.Context): Helpers.WorkloadState
				local built: { { Helpers.Instance } } = {}
				return {
					run = function()
						local _frame, made = Helpers.buildList(context, count, labelText)
						table.insert(built, made)
					end,
					release = function()
						for index = #built, 1, -1 do
							Helpers.destroyList(built[index])
							built[index] = nil
						end
					end,
				}
			end,
		},
	}
end

local mountDispose: Helpers.Workload = {
	id = "mount-dispose",
	title = "Warm mount and complete disposal",
	what = "Builds a 200-node tree and tears it down again, in one timed operation. Measures the round trip, "
		.. "and the release counters prove the teardown was complete.",
	samples = 20,
	iterations = 5,
	warmup = 3,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: Helpers.ComposeContext): Helpers.WorkloadState
			return {
				run = function()
					local dispose = mountLabels(context, 200)
					if context.observe then
						context.observe()
					end
					dispose()
				end,
			}
		end),
		plain = function(context: Helpers.Context): Helpers.WorkloadState
			return {
				run = function()
					local _frame, made = Helpers.buildList(context, 200, labelText)
					if context.observe then
						context.observe()
					end
					Helpers.destroyList(made)
				end,
			}
		end,
	},
}

return { coldMount(100), coldMount(1000), coldMount(10000), mountDispose }
