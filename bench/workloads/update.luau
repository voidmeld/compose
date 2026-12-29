--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type State = Helpers.WorkloadState

local LEAF_TREE = 500
local FANOUT = 300
local SOURCES = 300
local REPEATS = 500

local function plainRows(context: Context, count: number, initial: string, nextText: (tick: number) -> string): State
	local frame, made = Helpers.buildList(context, count, function(): string
		return initial
	end)
	local rows = context.env.children(frame)
	local tick = 0
	return {
		run = function()
			tick += 1
			local text = nextText(tick)
			for _, row in rows do
				row.Text = text
			end
		end,
		release = function()
			Helpers.destroyList(made)
		end,
	}
end

local updateLeaf: Helpers.Workload = {
	id = "update-leaf",
	title = "Single leaf property update",
	what = ("Changes the text of one label in a tree of %d. The interesting number is how many property "):format(
		LEAF_TREE
	) .. "writes it takes: the answer should be one.",
	samples = 30,
	iterations = 50,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local text = Compose.cell "value 0"
			local tick = 0
			return {
				release = Helpers.mountList(context, LEAF_TREE, function(index: number): Compose.Node
					return runtime.constructors.TextLabel {
						Text = if index == 1 then text else "static " .. tostring(index),
					}
				end),
				run = function()
					tick += 1
					text:set("value " .. tostring(tick))
					runtime:settle()
				end,
			}
		end),
		plain = function(context: Context): State
			local frame, made = Helpers.buildList(context, LEAF_TREE, function(index: number): string
				return if index == 1 then "value 0" else "static " .. tostring(index)
			end)
			local live = context.env.children(frame)[1]
			local tick = 0
			return {
				run = function()
					tick += 1
					live.Text = "value " .. tostring(tick)
				end,
				release = function()
					Helpers.destroyList(made)
				end,
			}
		end,
	},
}

local updateFanout: Helpers.Workload = {
	id = "update-fanout",
	title = "One source driving a large fan-out",
	what = ("One value feeds a property on %d nodes at once. Measures how a framework dispatches to many "):format(
		FANOUT
	) .. "dependents, and confirms it writes exactly as many properties as changed.",
	samples = 25,
	iterations = 20,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local tint = Compose.cell "tint 0"
			local tick = 0
			return {
				release = Helpers.mountList(context, FANOUT, function(): Compose.Node
					return runtime.constructors.TextLabel { Text = tint }
				end),
				run = function()
					tick += 1
					tint:set("tint " .. tostring(tick))
					runtime:settle()
				end,
			}
		end),
		plain = function(context: Context): State
			return plainRows(context, FANOUT, "tint 0", function(tick: number): string
				return "tint " .. tostring(tick)
			end)
		end,
	},
}

local updateBatched: Helpers.Workload = {
	id = "update-batched",
	title = "Many independent updates in one batch",
	what = ("%d independent sources, each driving its own node, all updated before anything is allowed to "):format(
		SOURCES
	) .. "observe them. Measures coalescing and confirms no node is written twice.",
	samples = 25,
	iterations = 20,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local cells = table.create<<Helpers.Cell<string>>>(SOURCES)
			local tick = 0
			return {
				release = Helpers.mountList(context, SOURCES, function(index: number): Compose.Node
					cells[index] = Compose.cell "0"
					return runtime.constructors.TextLabel { Text = cells[index] }
				end),
				run = function()
					tick += 1
					local text = tostring(tick)
					runtime:batch(function()
						for _, cell in cells do
							cell:set(text)
						end
					end)
				end,
			}
		end),
		plain = function(context: Context): State
			return plainRows(context, SOURCES, "0", tostring)
		end,
	},
}

local updateRepeated: Helpers.Workload = {
	id = "update-repeated",
	title = "Repeated writes to one source",
	what = ("Writes one source %d times inside a single batch. Only the last value should ever reach the "):format(
		REPEATS
	) .. "host, so the property-write count should be one however many writes happened.",
	samples = 25,
	iterations = 10,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local value = Compose.cell(0)
			local base = 0
			return {
				release = Helpers.mountList(context, 1, function(): Compose.Node
					return runtime.constructors.TextLabel {
						Text = function(use)
							return tostring(use(value))
						end,
					}
				end),
				run = function()
					runtime:batch(function()
						for step = 1, REPEATS do
							value:set(base + step)
						end
					end)
					base += REPEATS
				end,
			}
		end),
		plain = function(context: Context): State
			local frame, made = Helpers.buildList(context, 1, function(): string
				return "0"
			end)
			local label = context.env.children(frame)[1]
			local base = 0
			return {
				run = function()
					local final = base
					for step = 1, REPEATS do
						final = base + step
					end
					label.Text = tostring(final)
					base += REPEATS
				end,
				release = function()
					Helpers.destroyList(made)
				end,
			}
		end,
	},
}

return { updateLeaf, updateFanout, updateBatched, updateRepeated }
