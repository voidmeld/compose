--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Support = require "./support"

type Item = Support.Item
type State = Helpers.ScenarioState

local function project(pool: { Item }, filter: string, sort: string): { Item }
	local kept: { Item } = {}
	for _, item in pool do
		if Support.matches(item, filter) then
			table.insert(kept, item)
		end
	end
	table.sort(kept, function(left: Item, right: Item): boolean
		return Support.sortKey(left, sort) < Support.sortKey(right, sort)
	end)
	return kept
end

local function query(round: number): (string, string)
	local kinds = Support.KINDS
	return if round % 3 == 0 then "" else kinds[(round % #kinds) + 1], if round % 2 == 0 then "name" else "priority"
end

local function everySeventh(size: number): { [number]: boolean }
	local chosen: { [number]: boolean } = {}
	for index = 1, size, 7 do
		chosen[index] = true
	end
	return chosen
end

local function composeCase(context: Helpers.ComposeContext, scale: Helpers.Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors

	local pool = Support.items(scale.size)
	local quantities = table.create<<Helpers.Cell<number>>>(#pool)
	for index, item in pool do
		quantities[index] = Compose.cell(item.quantity)
	end
	local filter, sort = Compose.cell "", Compose.cell "priority"
	local first = Compose.cell(1)
	local selected: Helpers.Cell<{ [number]: boolean }> = Compose.cell {}
	local logical = Compose.formula(function(use)
		return project(pool, use(filter), use(sort))
	end)

	local layout: Compose.OrderedCollectionLayout = { itemSize = 1 }
	local dispose = runtime.mount(function()
		return Host.Frame {
			Compose.OrderedCollection {
				from = logical,
				mode = "windowed",
				layout = layout,
				viewport = function(use: Helpers.Use): Compose.OrderedCollectionViewport
					return { offset = use(first) - 1, size = scale.visible }
				end,
				key = function(item: Item)
					return item.id
				end,
				render = function(
					value: Helpers.Readable<Item>,
					absolute: Helpers.Readable<Compose.Placement>,
					key: number
				)
					return Host.Frame {
						Name = function(use)
							return use(value).name
						end,
						Text = function(use: Helpers.Use): string
							return ("%d"):format(use(quantities[use(value).id]))
						end,
						Visible = function(use)
							return use(selected)[key] == true
						end,
						LayoutOrder = function(use)
							return use(absolute).index
						end,
					}
				end,
			},
		}
	end, context.container)

	return {
		steady = function(tick)
			runtime:batch(function()
				first:set(((tick * 3) % (scale.size - scale.visible)) + 1)
				quantities[((tick * 17) % scale.size) + 1]:set((tick % 99) + 1)
			end)
		end,
		burst = function(round)
			runtime:batch(function()
				local wantedFilter, wantedSort = query(round)
				filter:set(wantedFilter)
				sort:set(wantedSort)
				selected:set(everySeventh(scale.size))
			end)
		end,
		teardown = dispose,
	}
end

local function plainCase(context: Helpers.Context, scale: Helpers.Scale): State
	local Instance = context.env.Instance
	local pool = Support.items(scale.size)
	local root = Instance.new "Frame"
	root.Parent = context.container
	local quantities = table.create(#pool, 0)
	for index, item in pool do
		quantities[index] = item.quantity
	end
	local first = 1
	local selected: { [number]: boolean } = {}
	local logical = project(pool, "", "priority")
	local nodes: { [number]: Helpers.Instance } = {}

	local function slice()
		local wanted: { [number]: boolean } = {}
		for index = first, math.min(#logical, first + scale.visible - 1) do
			local item = logical[index]
			wanted[item.id] = true
			local node = nodes[item.id]
			if node == nil then
				node = Instance.new "Frame"
				node.Parent = root
				nodes[item.id] = node
			end
			node.Name = item.name
			node.Text = ("%d"):format(quantities[item.id])
			node.Visible = selected[item.id] == true
			node.LayoutOrder = index
		end
		for id, node in nodes do
			if not wanted[id] then
				node:Destroy()
				nodes[id] = nil
			end
		end
	end
	slice()

	return {
		steady = function(tick)
			first = ((tick * 3) % (scale.size - scale.visible)) + 1
			quantities[((tick * 17) % scale.size) + 1] = (tick % 99) + 1
			slice()
		end,
		burst = function(round)
			local filter, sort = query(round)
			selected = everySeventh(scale.size)
			logical = project(pool, filter, sort)
			slice()
		end,
		teardown = function()
			Helpers.destroyMap(nodes)
			root:Destroy()
		end,
	}
end

local filteredList: Helpers.Scenario = {
	id = "virtual-filtered-list",
	title = "Virtualized filtered list over a large item pool",
	what = "10 000 logical items behind a window of 60. The steady frame scrolls one row and updates one "
		.. "cell; the burst changes the filter, the sort, and a selection spanning the whole list.",
	lane = "scene",
	steadyBudgetSeconds = 0.0015,
	scales = {
		{ name = "medium", size = 2000, visible = 40 },
		{ name = "large", size = 10000, visible = 60 },
		{ name = "extreme", size = 50000, visible = 100 },
	},
	steadyFrames = 90,
	burstRounds = 6,
	warmup = 2,
	keys = { "Name", "Text", "Visible", "LayoutOrder" },
	cases = { compose = Helpers.compose(composeCase), plain = plainCase },
}

local grid = table.clone(filteredList)
grid.id = "data-grid"
grid.title = "Virtualized data grid with sorting, filtering and multi-selection"
grid.what = "The same virtualization at editor scale: 10 000 rows behind a window of 100, sorted and "
	.. "filtered, with a selection spanning the whole grid and sparse cell updates."
grid.lane = "app"
grid.steadyBudgetSeconds = 0.002
grid.scales = {
	{ name = "medium", size = 5000, visible = 60 },
	{ name = "large", size = 10000, visible = 100 },
	{ name = "extreme", size = 50000, visible = 200 },
}

return { filteredList = filteredList, grid = grid }
