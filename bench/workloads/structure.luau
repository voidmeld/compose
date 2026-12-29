--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type Instance = Helpers.Instance
type State = Helpers.WorkloadState
type Row = { id: number }

local ROWS = 300

local function rows(count: number, offset: number?): { Row }
	local start = offset or 0
	local list = table.create<<Row>>(count)
	for index = 1, count do
		list[index] = { id = start + index }
	end
	return list
end

local function shuffled(list: { Row }): { Row }
	local out = table.clone(list)
	local seed = 12345
	for index = #out, 2, -1 do
		seed = (seed * 1103515245 + 12345) % 2147483648
		local pick = (seed % index) + 1
		out[index], out[pick] = out[pick], out[index]
	end
	return out
end

local function composeRows(context: ComposeContext, initial: { Row }, changed: { Row }): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local list = Compose.cell(initial)
	local flip = false
	local dispose = runtime.mount(function()
		return Host.Frame {
			Compose.keyed {
				from = list,
				render = function(value: Helpers.Readable<Row>, index)
					return Host.TextLabel {
						Text = tostring(value:peek().id),
						LayoutOrder = function(use)
							return use(index)
						end,
					}
				end,
			},
		}
	end, context.container)
	return {
		run = function()
			flip = not flip
			list:set(if flip then changed else initial)
			runtime:settle()
		end,
		release = dispose,
	}
end

local function plainRows(context: Context, initial: { Row }, changed: { Row }): State
	local Instance = context.env.Instance
	local frame = Instance.new "Frame"
	frame.Parent = context.container

	local byId: { [number]: Instance } = {}
	local order: { number } = {}
	local flip = false

	local function apply(list: { Row })
		local wanted: { [number]: number } = {}
		for index, row in list do
			wanted[row.id] = index
		end
		for index = #order, 1, -1 do
			local id = order[index]
			if wanted[id] == nil then
				byId[id]:Destroy()
				byId[id] = nil
				table.remove(order, index)
			end
		end
		for index, row in list do
			local node = byId[row.id]
			if node == nil then
				node = Instance.new "TextLabel"
				node.Text = tostring(row.id)
				node.LayoutOrder = index
				node.Parent = frame
				byId[row.id] = node
				table.insert(order, row.id)
			elseif node.LayoutOrder ~= index then
				node.LayoutOrder = index
			end
		end
	end

	apply(initial)
	return {
		run = function()
			flip = not flip
			apply(if flip then changed else initial)
		end,
		release = function()
			for _, id in order do
				byId[id]:Destroy()
			end
			frame:Destroy()
		end,
	}
end

local function keyedWorkload(
	id: string,
	title: string,
	what: string,
	transform: (initial: { Row }) -> { Row }
): Helpers.Workload
	return {
		id = id,
		title = title,
		what = what,
		samples = 25,
		iterations = 10,
		warmup = 5,
		keys = { "Text", "LayoutOrder" },
		sortBy = "LayoutOrder",
		cases = {
			compose = Helpers.compose(function(context: ComposeContext): State
				local initial = rows(ROWS)
				return composeRows(context, initial, transform(initial))
			end),
			plain = function(context: Context): State
				local initial = rows(ROWS)
				return plainRows(context, initial, transform(initial))
			end,
		},
	}
end

local keyedAppend = keyedWorkload(
	"keyed-append",
	"Keyed append",
	("Adds ten rows to the end of a keyed list of %d and takes them away again. Nothing already in the "):format(ROWS)
		.. "list should be created, destroyed, or moved.",
	function(initial)
		local out = table.clone(initial)
		for _, row in rows(10, ROWS) do
			table.insert(out, row)
		end
		return out
	end
)

local keyedPrepend = keyedWorkload(
	"keyed-prepend",
	"Keyed prepend",
	("Adds ten rows to the front of a keyed list of %d. The rows behind them must keep their identity, "):format(ROWS)
		.. "which is the difference between prepending and rebuilding.",
	function(initial)
		local out = rows(10, ROWS + 100)
		for _, row in initial do
			table.insert(out, row)
		end
		return out
	end
)

local keyedInsert = keyedWorkload(
	"keyed-insert",
	"Keyed insert into the middle",
	"Inserts ten rows into the middle of the list. Neighbours should not move.",
	function(initial)
		local out = table.clone(initial)
		local middle = math.floor(#out / 2)
		for offset, row in rows(10, ROWS + 200) do
			table.insert(out, middle + offset, row)
		end
		return out
	end
)

local keyedRemove = keyedWorkload(
	"keyed-remove",
	"Keyed removal from the middle",
	"Removes ten rows from the middle. Exactly ten nodes should be destroyed and none created.",
	function(initial)
		local out = table.clone(initial)
		local middle = math.floor(#out / 2)
		for _ = 1, 10 do
			table.remove(out, middle)
		end
		return out
	end
)

local keyedReplace = keyedWorkload(
	"keyed-replace",
	"Keyed full replacement",
	"Replaces every row with a new one. This is the case where rebuilding really is correct, and it is "
		.. "here so the other keyed numbers have something to be compared against.",
	function(): { Row }
		return rows(ROWS, ROWS + 1000)
	end
)

local keyedReverse = keyedWorkload(
	"keyed-reverse",
	"Keyed reversal",
	"Reverses the list. The worst case for reordering: no run of rows keeps its relative order, so almost "
		.. "everything has to move. Nothing should be recreated.",
	function(initial)
		local out = table.clone(initial)
		local count = #out
		for index = 1, count // 2 do
			out[index], out[count - index + 1] = out[count - index + 1], out[index]
		end
		return out
	end
)

local keyedRotate = keyedWorkload(
	"keyed-rotate",
	"Keyed rotation by one",
	"Moves the last row to the front. Every row is still in relative order except one, so a framework that "
		.. "reorders well moves one node and one that does not moves nearly all of them.",
	function(initial)
		local out = table.clone(initial)
		table.insert(out, 1, assert(table.remove(out)))
		return out
	end
)

local keyedShuffle = keyedWorkload(
	"keyed-shuffle",
	"Keyed shuffle",
	"Applies a fixed pseudorandom permutation. Fixed seed, so every framework sees the same one.",
	shuffled
)

local PANEL_LABELS = 50

local branchSwap: Helpers.Workload = {
	id = "branch-swap",
	title = "Conditional branch swap",
	what = "Toggles a 50-node subtree in and out. Measures the cost of mounting and unmounting a branch, "
		.. "and confirms the surrounding tree is untouched.",
	samples = 25,
	iterations = 20,
	warmup = 5,
	keys = { "Text" },
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local open = Compose.cell(false)
			local isOpen = false
			local dispose = runtime.mount(function()
				return Host.Frame {
					Host.TextLabel { Text = "header" },
					Compose.show(function(use)
						return use(open)
					end, function()
						local children = table.create<<Compose.Node>>(PANEL_LABELS)
						for index = 1, PANEL_LABELS do
							children[index] = Host.TextLabel { Text = "panel " .. tostring(index) }
						end
						return Host.Frame(children)
					end),
					Host.TextLabel { Text = "footer" },
				}
			end, context.container)
			return {
				run = function()
					isOpen = not isOpen
					open:set(isOpen)
					runtime:settle()
				end,
				release = dispose,
			}
		end),
		plain = function(context: Context): State
			local Instance = context.env.Instance
			local frame = Instance.new "Frame"
			for _, text in { "header", "footer" } do
				local label = Instance.new "TextLabel"
				label.Text = text
				label.Parent = frame
			end
			frame.Parent = context.container
			local panel: Instance? = nil
			return {
				run = function()
					if panel ~= nil then
						panel:Destroy()
						panel = nil
						return
					end
					local opened = Instance.new "Frame"
					for index = 1, PANEL_LABELS do
						local label = Instance.new "TextLabel"
						label.Text = "panel " .. tostring(index)
						label.Parent = opened
					end
					opened.Parent = frame
					panel = opened
				end,
				release = function()
					frame:Destroy()
				end,
			}
		end,
	},
}

local WINDOW_ROWS = 10000
local WINDOW_ITEM = 40
local WINDOW_SIZE = 800

local windowScroll: Helpers.Workload = {
	id = "ordered-window-scroll",
	title = "Scrolling a 10 000-row virtual list inside one window",
	what = "A windowed OrderedCollection over 10 000 static rows. Each timed frame nudges the viewport by a "
		.. "fraction of a row, so the retained range, the geometry and the measurements never change. "
		.. "Measures the per-tick cost of a scroll that has nothing to show for itself.",
	samples = 20,
	iterations = 50,
	warmup = 5,
	keys = { "Text", "LayoutOrder" },
	sortBy = "LayoutOrder",
	cases = {
		compose = Helpers.compose(function(context: ComposeContext): State
			local runtime = context.runtime
			local Host = runtime.constructors
			local items = Compose.cell(rows(WINDOW_ROWS))
			local start: Compose.OrderedCollectionViewport = { offset = 0, size = WINDOW_SIZE }
			local viewport = Compose.cell(start)
			local layout: Compose.OrderedCollectionLayout = { itemSize = WINDOW_ITEM }
			local tick = 0
			local dispose = runtime.mount(function()
				return Host.Frame {
					Compose.OrderedCollection {
						from = items,
						key = function(row: Row): number
							return row.id
						end,
						mode = "windowed",
						viewport = viewport,
						layout = layout,
						render = function(value: Helpers.Readable<Row>, placement: Helpers.Readable<Compose.Placement>)
							return Host.TextLabel {
								Text = tostring(value:peek().id),
								LayoutOrder = function(use)
									return use(placement).offset
								end,
							}
						end,
					},
				}
			end, context.container)
			viewport:set { offset = 1, size = WINDOW_SIZE }
			runtime:settle()
			return {
				run = function()
					tick = (tick % (WINDOW_ITEM - 2)) + 1
					viewport:set { offset = tick, size = WINDOW_SIZE }
					runtime:settle()
				end,
				release = dispose,
			}
		end),
	},
	unsupported = {
		plain = "the workload measures a Compose primitive's idle scroll cost; there is no hand-written equivalent to compare",
	},
}

return {
	branchSwap,
	windowScroll,
	keyedAppend,
	keyedPrepend,
	keyedInsert,
	keyedRemove,
	keyedReplace,
	keyedReverse,
	keyedRotate,
	keyedShuffle,
}
