--!strict

local Compose = require "../../src/core"
local Environment = require "../cost-model"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type State = Helpers.WorkloadState
type Badge = { id: number }

local HANDLERS = 200
local ANIMATED = 200
local PANEL_ROWS = 40
local CYCLES = 30
local CYCLE_NODES = 60
local SETTLE_FRAMES = 300

local BADGE_POOL: { Badge } = {}
for index = 1, PANEL_ROWS + 1 do
	BADGE_POOL[index] = { id = index }
end

local function composeButtons(
	context: ComposeContext,
	count: number,
	prefix: string,
	activated: (...unknown) -> ()
): (() -> (), { Compose.Node })
	local Host = context.runtime.constructors
	local children = table.create<<Compose.Node>>(count)
	local dispose = context.runtime.mount(function()
		for index = 1, count do
			children[index] = Host.TextButton {
				Text = prefix .. tostring(index),
				[Compose.event "Activated"] = activated,
			}
		end
		return Host.Frame(children)
	end, context.container)
	if context.observe then
		context.observe()
	end
	return dispose, children
end

local function plainButtons(
	context: Context,
	count: number,
	prefix: string,
	activated: (...unknown) -> ()
): (() -> (), { Helpers.Instance })
	local env = context.env
	local frame = env.Instance.new "Frame"
	local buttons = table.create<<Helpers.Instance>>(count)
	local connections = table.create<<Environment.Connection>>(count)
	for index = 1, count do
		local button = env.Instance.new "TextButton"
		button.Text = prefix .. tostring(index)
		connections[index] = env.signal(button, "Activated"):Connect(activated)
		button.Parent = frame
		buttons[index] = button
	end
	frame.Parent = context.container
	if context.observe then
		context.observe()
	end
	return function()
		for index = #connections, 1, -1 do
			connections[index]:Disconnect()
		end
		Helpers.destroyList(buttons)
		frame:Destroy()
	end,
		buttons
end

local events: Helpers.Workload = {
	id = "events",
	title = "Event connection, dispatch, and release",
	what = ("Connects a handler to each of %d buttons, fires every one, and releases them. The connection "):format(
		HANDLERS
	) .. "counters prove nothing is left attached.",
	samples = 20,
	iterations = 5,
	warmup = 3,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local env = context.env
			local fired = 0
			return {
				run = function()
					local dispose, buttons = composeButtons(context, HANDLERS, "b", function()
						fired += 1
					end)
					for _, button in buttons do
						env.fire(env.instance(button), "Activated")
					end
					dispose()
				end,
			}
		end),
		plain = function(context: Context): State
			local env = context.env
			local fired = 0
			return {
				run = function()
					local dispose, buttons = plainButtons(context, HANDLERS, "b", function()
						fired += 1
					end)
					for _, button in buttons do
						env.fire(button, "Activated")
					end
					dispose()
				end,
			}
		end,
	},
}

local mountCycles: Helpers.Workload = {
	id = "mount-cycles",
	title = "Repeated mount and unmount cycles",
	what = ("Builds and tears down a 60-node tree %d times. `leakedInstances` and `leakedConnections` in "):format(
		CYCLES
	) .. "the raw samples are the point: both must be zero.",
	samples = 12,
	iterations = 1,
	warmup = 3,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			return {
				run = function()
					for _ = 1, CYCLES do
						local dispose = composeButtons(context, CYCLE_NODES, "n", function() end)
						dispose()
					end
				end,
			}
		end),
		plain = function(context: Context): State
			return {
				run = function()
					for _ = 1, CYCLES do
						local dispose = plainButtons(context, CYCLE_NODES, "n", function() end)
						dispose()
					end
				end,
			}
		end,
	},
}

local function stepFrames(context: ComposeContext | Context, count: number)
	for _ = 1, count do
		context.env.step(1 / 60)
	end
end

local animateMany: Helpers.Workload = {
	id = "animate-many",
	title = "Hundreds of simultaneous animated values",
	what = ("Retargets %d springs and steps 30 frames. Measures per-frame animation cost, and the property "):format(
		ANIMATED
	) .. "counters show how much of it reaches the host.",
	samples = 12,
	iterations = 1,
	warmup = 3,
	keys = { "LayoutOrder" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local target = Compose.cell(0)
			local dispose = Helpers.mountList(context, ANIMATED, function(index: number): Compose.Node
				local moved = runtime.spring(function(use: Helpers.Use): number
					return use(target) + index
				end, { period = 0.3, damping = 1 })
				return runtime.constructors.Frame {
					LayoutOrder = function(use)
						return math.round(use(moved))
					end,
				}
			end)
			return {
				run = function()
					target:set(100)
					runtime:settle()
					stepFrames(context, 30)
				end,
				settle = function()
					stepFrames(context, SETTLE_FRAMES)
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local frame = Instance.new "Frame"
			local nodes = table.create<<Helpers.Instance>>(ANIMATED)
			local position, velocity = table.create(ANIMATED, 0), table.create(ANIMATED, 0)
			local target = table.create(ANIMATED, 0)
			for index = 1, ANIMATED do
				local node = Instance.new "Frame"
				node.LayoutOrder = index
				node.Parent = frame
				nodes[index] = node
				position[index] = index
			end
			frame.Parent = context.container
			return {
				run = function()
					for index, node in nodes do
						local order = node.LayoutOrder
						assert(type(order) == "number")
						target[index] = 100 + order
					end
					for _ = 1, 30 do
						Helpers.stepSprings(position, velocity, target)
						for index, node in nodes do
							node.LayoutOrder = math.round(position[index])
						end
						context.env.step(1 / 60)
					end
				end,
				settle = function()
					stepFrames(context, SETTLE_FRAMES)
				end,
				release = function()
					Helpers.destroyList(nodes)
					frame:Destroy()
				end,
			}
		end,
	},
}

local panel: Helpers.Workload = {
	id = "status-panel",
	title = "Status panel with rapidly changing values",
	what = ("A level bar, a reserve bar, and %d badge rows, updated together each frame the way a live dashboard "):format(
		PANEL_ROWS
	) .. "updates them. The composite case: collections, bindings, and batching at once.",
	samples = 20,
	iterations = 20,
	warmup = 5,
	keys = { "Text", "LayoutOrder" },
	sortBy = "LayoutOrder",
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local level, reserve = Compose.cell(100), Compose.cell(50)
			local badges: Helpers.Cell<{ Badge }> = Compose.cell {}
			local tick = 0
			local dispose = runtime.mount(function()
				return Host.Frame {
					Host.Frame {
						Text = function(use)
							return "hp " .. tostring(use(level))
						end,
					},
					Host.Frame {
						Text = function(use)
							return "mp " .. tostring(use(reserve))
						end,
					},
					Compose.keyed {
						from = function(use)
							return use(badges)
						end,
						render = function(value: Helpers.Readable<Badge>, index)
							return Host.TextLabel {
								Text = tostring(Compose.sample(value).id),
								LayoutOrder = function(use)
									return use(index)
								end,
							}
						end,
						key = function(item)
							return item.id
						end,
					},
				}
			end, context.container)
			return {
				run = function()
					tick += 1
					local count = (tick % PANEL_ROWS) + 1
					local list = table.move(BADGE_POOL, 1, count, 1, table.create<<Badge>>(count))
					runtime:batch(function()
						level:set(100 - (tick % 100))
						reserve:set((tick * 3) % 100)
						badges:set(list)
					end)
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local frame = Instance.new "Frame"
			local level = Instance.new "Frame"
			level.Text = "hp 100"
			level.Parent = frame
			local reserve = Instance.new "Frame"
			reserve.Text = "mp 50"
			reserve.Parent = frame
			frame.Parent = context.container
			local rows: { Helpers.Instance } = {}
			local tick = 0
			return {
				run = function()
					tick += 1
					local wanted = (tick % PANEL_ROWS) + 1
					level.Text = "hp " .. tostring(100 - (tick % 100))
					reserve.Text = "mp " .. tostring((tick * 3) % 100)
					for index = #rows + 1, wanted do
						local row = Instance.new "TextLabel"
						row.Text = tostring(index)
						row.LayoutOrder = index
						row.Parent = frame
						rows[index] = row
					end
					for index = #rows, wanted + 1, -1 do
						rows[index]:Destroy()
						rows[index] = nil
					end
				end,
				release = function()
					Helpers.destroyList(rows)
					frame:Destroy()
				end,
			}
		end,
	},
}

return { events, animateMany, panel, mountCycles }
