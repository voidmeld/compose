--!strict

local Compose = require "../../src/core"
local Roblox = require "../../src/roblox"
local ComposeEngine = require "../harness/compose-engine"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type State = Helpers.WorkloadState

local ROWS = 500

local selection: Helpers.Workload = {
	id = "projection-selection-500",
	title = "Selection among 500 keyed projections",
	what = "Changes the selected key 400 times among 500 retained rows.",
	samples = 25,
	iterations = 400,
	warmup = 5,
	keys = { "Visible" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local selected = Compose.cell(1)
			local tick = 1
			local dispose = runtime.mount(function()
				local project = if Compose.selector then Compose.selector(selected) else nil
				local children: { Compose.Node } = {}
				for index = 1, ROWS do
					local active = if project
						then project(index)
						else Compose.formula(function(use)
							return use(selected) == index
						end)
					children[index] = Host.Frame { Visible = active }
				end
				return Host.Frame(children)
			end, context.container)
			return {
				run = function()
					tick = tick % ROWS + 1
					selected:set(tick)
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local frame = Instance.new "Frame"
			local rows: { Helpers.Instance } = {}
			for index = 1, ROWS do
				local row = Instance.new "Frame"
				row.Visible = index == 1
				row.Parent = frame
				rows[index] = row
			end
			frame.Parent = context.container
			local tick = 1
			return {
				run = function()
					rows[tick].Visible = false
					tick = tick % ROWS + 1
					rows[tick].Visible = true
				end,
				release = function()
					frame:Destroy()
				end,
			}
		end,
	},
}

local observation: Helpers.Workload = {
	id = "projection-observe-100",
	title = "100 observers of one engine property",
	what = "Publishes one property signal to 100 independent host subscribers.",
	samples = 25,
	iterations = 400,
	warmup = 5,
	keys = { "LayoutOrder" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local host = Roblox.createHost(ComposeEngine.engineFor(context.env))
			local node = host.render.createNode "Frame"
			host.render.insertChild(context.container, node)
			local observe = assert(host.observation).observeProperty
			local stops: { () -> () } = {}
			local count, tick = 0, 0
			for _ = 1, 100 do
				local stop = observe(node, "LayoutOrder", function()
					count += 1
				end)
				table.insert(stops, stop)
			end
			return {
				run = function()
					tick += 1
					host.render.setProperty(node, "LayoutOrder", tick)
					assert(count == tick * 100)
				end,
				release = function()
					for _, stop in stops do
						stop()
					end
					host.render.destroyNode(node)
				end,
			}
		end),
	},
	unsupported = { plain = "measures shared host observation dispatch" },
}

local append: Helpers.Workload = {
	id = "projection-keyed-append-500",
	title = "Single append to a 500-item keyed list",
	what = "Alternates appending and removing one item while retaining the original 500 rows.",
	samples = 25,
	iterations = 400,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local initial: { number } = {}
			for index = 1, ROWS do
				initial[index] = index
			end
			local appended = table.clone(initial)
			appended[ROWS + 1] = ROWS + 1
			local items = Compose.cell(initial)
			local flip = false
			local dispose = runtime.mount(function()
				return Host.Frame {
					Compose.keyed {
						from = items,
						render = function(value: Helpers.Readable<number>)
							return Host.TextLabel { Text = tostring(value:peek()) }
						end,
					},
				}
			end, context.container)
			return {
				run = function()
					flip = not flip
					items:set(if flip then appended else initial)
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local frame = Helpers.buildList(context, ROWS, tostring)
			local last: Helpers.Instance? = nil
			return {
				run = function()
					if last then
						last:Destroy()
						last = nil
					else
						local row = Instance.new "TextLabel"
						row.Text = "501"
						row.Parent = frame
						last = row
					end
				end,
				release = function()
					frame:Destroy()
				end,
			}
		end,
	},
}

return { selection, observation, append }
