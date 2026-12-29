--!strict

local Compose = require "../../src/core"
local Environment = require "../cost-model"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type State = Helpers.WorkloadState

local PROPS = 150
local TREE_WIDTH = 120
local FAIL_AT = 60

local scene3d: Helpers.Workload = {
	id = "scene-3d",
	title = "3D scene with reactive transforms and visibility",
	what = ("%d world props whose position, rotation-free transform, and visibility all follow one "):format(PROPS)
		.. "advancing world value. Measures datatype property churn rather than text, and confirms a "
		.. "hidden prop costs nothing to keep hidden.",
	samples = 20,
	iterations = 20,
	warmup = 5,
	keys = { "Name", "Position", "Transparency" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local tide = Compose.cell(0)
			local daylight = Compose.cell(true)
			local tick = 0
			local dispose = runtime.mount(function()
				local children = table.create<<Compose.Node>>(PROPS)
				for index = 1, PROPS do
					children[index] = Host.Part {
						Name = "prop" .. tostring(index),
						Position = function(use)
							return Environment.vector3(index, use(tide), 0)
						end,
						Transparency = function(use)
							return if use(daylight) then 0 else 0.5
						end,
					}
				end
				return Host.Model(children)
			end, context.container)
			return {
				run = function()
					tick += 1
					runtime:batch(function()
						tide:set(tick)
						daylight:set(tick % 2 == 0)
					end)
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local model = Instance.new "Model"
			local parts = table.create<<Helpers.Instance>>(PROPS)
			for index = 1, PROPS do
				local part = Instance.new "Part"
				part.Name = "prop" .. tostring(index)
				part.Position = Environment.vector3(index, 0, 0)
				part.Transparency = 0
				part.Parent = model
				parts[index] = part
			end
			model.Parent = context.container
			local tick = 0
			return {
				run = function()
					tick += 1
					local transparency = if tick % 2 == 0 then 0 else 0.5
					for index, part in parts do
						part.Position = Environment.vector3(index, tick, 0)
						part.Transparency = transparency
					end
				end,
				release = function()
					Helpers.destroyList(parts)
					model:Destroy()
				end,
			}
		end,
	},
}

local function expectFailure(ok: boolean)
	if ok then
		error "the workload did not fail, so it measured nothing"
	end
end

local unwind: Helpers.Workload = {
	id = "unwind",
	title = "Failure and unwind from a partially constructed tree",
	what = ("Builds %d nodes, raises at node %d, and contains the failure. The timing is the cost of "):format(
		TREE_WIDTH,
		FAIL_AT
	) .. "unwinding; the retention counters in the raw samples are the actual result, and must be zero.",
	samples = 20,
	iterations = 10,
	warmup = 5,
	keys = { "Name" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			return {
				run = function()
					local ok = pcall(function()
						runtime.mount(function(): Compose.Node
							local children = table.create<<Compose.Node>>(TREE_WIDTH)
							for index = 1, TREE_WIDTH do
								if index == FAIL_AT then
									error("construction failed at " .. tostring(index))
								end
								children[index] = Host.Part { Name = "p" .. tostring(index) }
							end
							return Host.Model(children)
						end, context.container)
					end)
					expectFailure(ok)
				end,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			return {
				run = function()
					local made: { Helpers.Instance } = {}
					local ok = pcall(function()
						local parts = table.create<<Helpers.Instance>>(TREE_WIDTH)
						for index = 1, TREE_WIDTH do
							if index == FAIL_AT then
								error("construction failed at " .. tostring(index))
							end
							local part = Instance.new "Part"
							part.Name = "p" .. tostring(index)
							table.insert(made, part)
							parts[index] = part
						end
						local model = Instance.new "Model"
						table.insert(made, model)
						for _, part in parts do
							part.Parent = model
						end
						model.Parent = context.container
					end)
					Helpers.destroyList(made)
					expectFailure(ok)
				end,
			}
		end,
	},
}

return { scene3d, unwind }
