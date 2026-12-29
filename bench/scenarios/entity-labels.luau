--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Support = require "./support"

type Cell<T> = Helpers.Cell<T>
type Readable<T> = Helpers.Readable<T>
type Use = Helpers.Use
type Instance = Helpers.Instance
type Scale = Helpers.Scale
type State = Helpers.ScenarioState
type Entity = Support.Entity
type SparseEntity = {
	id: number,
	name: string,
	level: Cell<number>,
	status: Cell<string>,
	visible: Cell<boolean>,
}

local function replaceTenth<T>(items: { T }, make: (index: number) -> T): { T }
	local leaving = math.max(1, math.floor(#items / 10))
	local kept = #items - leaving
	local next = table.move(items, leaving + 1, #items, 1, table.create(#items))
	for index = 1, leaving do
		next[kept + index] = make(index)
	end
	return next
end

local function newLabel(generation: number, index: number): Entity
	return {
		id = 100000 * generation + index,
		name = ("label-new-%d-%d"):format(generation, index),
		level = (index % 100) + 1,
		maximum = 100,
		status = "none",
		visible = true,
	}
end

local function sparse(entity: Entity): SparseEntity
	return {
		id = entity.id,
		name = entity.name,
		level = Compose.cell(entity.level),
		status = Compose.cell(entity.status),
		visible = Compose.cell(entity.visible),
	}
end

local function composeEntities(context: Helpers.ComposeContext, scale: Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local summary = Compose.cell(Support.entities(scale.summary, "member"))
	local labels = Compose.cell(Support.entities(scale.size, "label"))
	local culled = Compose.cell(false)
	local generation = 0

	local function rows(source: Cell<{ Entity }>, detail: string, read: (Readable<Entity>) -> (Use) -> unknown)
		return Host.Frame {
			Compose.keyed {
				from = function(use)
					return use(source)
				end,
				render = function(value: Readable<Entity>, index)
					return Host.Frame {
						Name = function(use)
							return use(value).name
						end,
						Size = function(use)
							local item = use(value)
							return item.level / item.maximum
						end,
						[detail] = read(value),
						LayoutOrder = index,
					}
				end,
				key = function(item)
					return item.id
				end,
			},
		}
	end

	local dispose = runtime.mount(function()
		return Host.Frame {
			rows(summary, "Text", function(value)
				return function(use)
					return use(value).status
				end
			end),
			rows(labels, "Visible", function(value)
				return function(use: Use): boolean
					return use(value).visible and not use(culled)
				end
			end),
		}
	end, context.container)

	return {
		steady = function(tick)
			runtime:batch(function()
				local next = table.clone(labels:peek())
				for offset = 0, scale.churn - 1 do
					local at = ((tick * 7 + offset * 13) % #next) + 1
					local item = table.clone(next[at])
					item.level = ((tick + offset) % 100) + 1
					item.status = if (tick + offset) % 3 == 0 then "burning" else "none"
					next[at] = item
				end
				labels:set(next)
				local party = table.clone(summary:peek())
				local at = (tick % #party) + 1
				local member = table.clone(party[at])
				member.level = (tick % 100) + 1
				party[at] = member
				summary:set(party)
			end)
		end,
		burst = function(round)
			generation += 1
			runtime:batch(function()
				labels:set(replaceTenth(labels:peek(), function(index: number): Entity
					return newLabel(generation, index)
				end))
				culled:set(round % 2 == 1)
			end)
		end,
		teardown = dispose,
	}
end

local function composeSparse(context: Helpers.ComposeContext, scale: Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors

	local function entities(count: number, prefix: string): { SparseEntity }
		local held = table.create<<SparseEntity>>(count)
		for index, item in Support.entities(count, prefix) do
			held[index] = sparse(item)
		end
		return held
	end

	local summary = entities(scale.summary, "member")
	local labels = entities(scale.size, "label")
	local summaryList, labelList = Compose.cell(summary), Compose.cell(labels)
	local culled = Compose.cell(false)
	local generation = 0

	local function rows(source: Cell<{ SparseEntity }>, detail: string, read: (SparseEntity) -> unknown)
		return Host.Frame {
			Compose.keyed {
				from = function(use)
					return use(source)
				end,
				render = function(value: Readable<SparseEntity>, index)
					local item = value:peek()
					return Host.Frame {
						Name = item.name,
						Size = function(use: Use): number
							return use(item.level) / 100
						end,
						[detail] = read(item),
						LayoutOrder = index,
					}
				end,
				key = function(item)
					return item.id
				end,
			},
		}
	end

	local dispose = runtime.mount(function()
		return Host.Frame {
			rows(summaryList, "Text", function(item)
				return item.status
			end),
			rows(labelList, "Visible", function(item)
				return function(use: Use)
					return use(item.visible) and not use(culled)
				end
			end),
		}
	end, context.container)

	return {
		steady = function(tick)
			runtime:batch(function()
				for offset = 0, scale.churn - 1 do
					local item = labels[((tick * 7 + offset * 13) % #labels) + 1]
					item.level:set(((tick + offset) % 100) + 1)
					item.status:set(if (tick + offset) % 3 == 0 then "burning" else "none")
				end
				summary[(tick % #summary) + 1].level:set((tick % 100) + 1)
			end)
		end,
		burst = function(round)
			generation += 1
			runtime:batch(function()
				labels = replaceTenth(labelList:peek(), function(index: number): SparseEntity
					return sparse(newLabel(generation, index))
				end)
				labelList:set(labels)
				culled:set(round % 2 == 1)
			end)
		end,
		teardown = dispose,
	}
end

local function plainEntities(context: Helpers.Context, scale: Scale): State
	local Instance = context.env.Instance
	local root = Instance.new "Frame"
	local generation = 0

	local function rows(
		items: { Entity },
		detail: string,
		read: (Entity) -> unknown
	): (Instance, { [number]: Instance })
		local parent = Instance.new "Frame"
		parent.Parent = root
		local nodes: { [number]: Instance } = {}
		for index, item in items do
			local node = Instance.new "Frame"
			node.Name = item.name
			node.Size = item.level / item.maximum
			node[detail] = read(item)
			node.LayoutOrder = index
			node.Parent = parent
			nodes[item.id] = node
		end
		return parent, nodes
	end

	local summary = Support.entities(scale.summary, "member")
	local labels = Support.entities(scale.size, "label")
	local _, summaryNodes = rows(summary, "Text", function(item)
		return item.status
	end)
	local labelFrame, labelNodes = rows(labels, "Visible", function(item)
		return item.visible
	end)
	root.Parent = context.container

	return {
		steady = function(tick)
			for offset = 0, scale.churn - 1 do
				local item = labels[((tick * 7 + offset * 13) % #labels) + 1]
				item.level = ((tick + offset) % 100) + 1
				item.status = if (tick + offset) % 3 == 0 then "burning" else "none"
				labelNodes[item.id].Size = item.level / item.maximum
			end
			local member = summary[(tick % #summary) + 1]
			member.level = (tick % 100) + 1
			summaryNodes[member.id].Size = member.level / member.maximum
		end,
		burst = function(round)
			generation += 1
			labels = replaceTenth(labels, function(index: number): Entity
				return newLabel(generation, index)
			end)
			local wanted: { [number]: boolean } = {}
			for _, item in labels do
				wanted[item.id] = true
			end
			for id, node in labelNodes do
				if not wanted[id] then
					node:Destroy()
					labelNodes[id] = nil
				end
			end
			local culled = round % 2 == 1
			for index, item in labels do
				local node = labelNodes[item.id]
				if node == nil then
					node = Instance.new "Frame"
					node.Name = item.name
					node.Size = item.level / item.maximum
					node.Parent = labelFrame
					labelNodes[item.id] = node
				end
				node.LayoutOrder = index
				node.Visible = item.visible and not culled
			end
		end,
		teardown = function()
			Helpers.destroyMap(labelNodes)
			Helpers.destroyMap(summaryNodes)
			root:Destroy()
		end,
	}
end

local entityLabels: Helpers.Scenario = {
	id = "entity-labels",
	title = "Summary rows and world-space labels",
	what = "40 keyed summary frames plus up to 1000 keyed labels. The steady frame changes a "
		.. "handful of them; the burst reorders the entities and flips every label's visibility.",
	lane = "scene",
	steadyBudgetSeconds = 0.001,
	scales = {
		{ name = "medium", size = 200, summary = 40, churn = 4 },
		{ name = "large", size = 500, summary = 40, churn = 10 },
		{ name = "extreme", size = 1000, summary = 40, churn = 20 },
	},
	steadyFrames = 120,
	burstRounds = 6,
	warmup = 2,
	keys = Support.PARITY_KEYS,
	cases = { compose = Helpers.compose(composeEntities), plain = plainEntities },
}

local entityLabelsSparse = table.clone(entityLabels)
entityLabelsSparse.id = "entity-labels-sparse"
entityLabelsSparse.title = "Summary rows and labels, updated per item"
entityLabelsSparse.what = "The same screen as `entity-labels`, with a stable list identity and one cell per "
	.. "item. Both implementations touch only the items that changed."
entityLabelsSparse.cases = { compose = Helpers.compose(composeSparse), plain = plainEntities }

return { full = entityLabels, sparse = entityLabelsSparse }
