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
type Badge = { id: number, name: string }
type Line = { id: number, text: string }

local PARITY_KEYS = { "Name", "Size", "Visible", "Text", "LayoutOrder" }

local function composeDashboard(context: Helpers.ComposeContext, scale: Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors

	local level, reserve, charge = Compose.cell(100), Compose.cell(100), Compose.cell(100)
	local casting = Compose.cell(0)
	local timers = Helpers.cellArray(scale.timers, 0)
	local badges: Cell<{ Badge }> = Compose.cell {}
	local texts: Cell<{ Line }> = Compose.cell {}
	local levelPercent = Compose.formula(function(use)
		return use(level) / 100
	end)

	local function progress(name: string, cell: Cell<number>)
		return Host.Frame {
			Name = name,
			Size = cell,
			Visible = function(use)
				return use(cell) > 0
			end,
		}
	end

	local dispose = runtime.mount(function()
		local slots = table.create<<unknown>>(scale.timers)
		for index = 1, scale.timers do
			slots[index] = progress(("Timer%d"):format(index), timers[index])
		end
		return Host.Frame {
			Host.Frame {
				Host.Frame { Name = "Level", Size = levelPercent },
				Host.Frame { Name = "Reserve", Size = reserve },
				Host.Frame { Name = "Charge", Size = charge },
			},
			Host.Frame(slots),
			progress("Progress", casting),
			Compose.keyed {
				from = function(use)
					return use(badges)
				end,
				render = function(value: Readable<Badge>, index)
					return Host.Frame {
						Name = function(use)
							return use(value).name
						end,
						LayoutOrder = index,
					}
				end,
				key = function(badge)
					return badge.id
				end,
			},
			Compose.keyed {
				from = function(use)
					return use(texts)
				end,
				render = function(value: Readable<Line>, index)
					return Host.TextLabel {
						Text = function(use)
							return use(value).text
						end,
						LayoutOrder = index,
					}
				end,
				key = function(line)
					return line.id
				end,
			},
		}
	end, context.container)

	return {
		steady = function(tick)
			runtime:batch(function()
				level:set(60 + (tick % 40))
				reserve:set(50 + (tick % 50))
				casting:set((tick % 20) / 20)
				timers[(tick % scale.timers) + 1]:set(1 - (tick % 10) / 10)
			end)
		end,
		burst = function(round)
			runtime:batch(function()
				level:set(1 + (round % 5))
				reserve:set(2 + (round % 7))
				charge:set(3 + (round % 11))
				for index = 1, scale.timers do
					timers[index]:set(1)
				end
				local nextBadges = table.create<<Badge>>(scale.badges)
				for index = 1, scale.badges do
					nextBadges[index] = { id = (round * 1000) + index, name = ("badge-%d-%d"):format(round, index) }
				end
				badges:set(nextBadges)
				local nextTexts = table.create<<Line>>(scale.texts)
				for index = 1, scale.texts do
					nextTexts[index] = { id = (round * 2000) + index, text = ("%d"):format(round * index) }
				end
				texts:set(nextTexts)
			end)
		end,
		teardown = dispose,
	}
end

local function plainDashboard(context: Helpers.Context, scale: Scale): State
	local Instance = context.env.Instance
	local made: { Instance } = {}
	local new = Helpers.plainNodes(context.env, made)
	local root = Instance.new "Frame"
	local barFrame = new("Frame", root, {})
	local level = new("Frame", barFrame, { Name = "Level", Size = 1 })
	local reserve = new("Frame", barFrame, { Name = "Reserve", Size = 1 })
	local charge = new("Frame", barFrame, { Name = "Charge", Size = 1 })
	local slotFrame = new("Frame", root, {})
	local slots = table.create<<Instance>>(scale.timers)
	for index = 1, scale.timers do
		local slot = Instance.new "Frame"
		slot.Name = ("Timer%d"):format(index)
		slot.Size = 0
		slot.Visible = false
		slot.Parent = slotFrame
		slots[index] = slot
	end
	local progress = new("Frame", root, { Name = "Progress", Size = 0, Visible = false })
	root.Parent = context.container
	local badgeNodes: { Instance } = {}
	local textNodes: { Instance } = {}

	return {
		steady = function(tick)
			level.Size = (60 + (tick % 40)) / 100
			reserve.Size = 50 + (tick % 50)
			local casting = (tick % 20) / 20
			progress.Size = casting
			progress.Visible = casting > 0
			local slot = slots[(tick % scale.timers) + 1]
			local value = 1 - (tick % 10) / 10
			slot.Size = value
			slot.Visible = value > 0
		end,
		burst = function(round)
			level.Size = (1 + (round % 5)) / 100
			reserve.Size = 2 + (round % 7)
			charge.Size = 3 + (round % 11)
			for index = 1, scale.timers do
				slots[index].Size = 1
				slots[index].Visible = true
			end
			Helpers.destroyList(badgeNodes)
			for index = 1, scale.badges do
				local node = Instance.new "Frame"
				node.Name = ("badge-%d-%d"):format(round, index)
				node.LayoutOrder = index
				node.Parent = root
				badgeNodes[index] = node
			end
			Helpers.destroyList(textNodes)
			for index = 1, scale.texts do
				local node = Instance.new "TextLabel"
				node.Text = ("%d"):format(round * index)
				node.LayoutOrder = index
				node.Parent = root
				textNodes[index] = node
			end
		end,
		teardown = function()
			Helpers.destroyList(badgeNodes)
			Helpers.destroyList(textNodes)
			Helpers.destroyList(slots)
			Helpers.destroyList(made)
			root:Destroy()
		end,
	}
end

local dashboard: Helpers.Scenario = {
	id = "dense-dashboard",
	title = "Dense dashboard under routine and burst load",
	what = "Resource bars, timers, a progress bar, a badge tray and floating text. The steady "
		.. "frame updates the fraction that a real frame updates; the burst updates all of it.",
	lane = "scene",
	steadyBudgetSeconds = 0.0008,
	scales = {
		{ name = "medium", size = 12, timers = 8, badges = 12, texts = 8 },
		{ name = "large", size = 30, timers = 16, badges = 30, texts = 20 },
		{ name = "extreme", size = 60, timers = 32, badges = 60, texts = 40 },
	},
	steadyFrames = 120,
	burstRounds = 8,
	warmup = 2,
	keys = PARITY_KEYS,
	cases = { compose = Helpers.compose(composeDashboard), plain = plainDashboard },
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
	keys = PARITY_KEYS,
	cases = { compose = Helpers.compose(composeEntities), plain = plainEntities },
}

local entityLabelsSparse = table.clone(entityLabels)
entityLabelsSparse.id = "entity-labels-sparse"
entityLabelsSparse.title = "Summary rows and labels, updated per item"
entityLabelsSparse.what = "The same screen as `entity-labels`, with a stable list identity and one cell per "
	.. "item. Both implementations touch only the items that changed."
entityLabelsSparse.cases = { compose = Helpers.compose(composeSparse), plain = plainEntities }

return { dashboard = dashboard, entityLabels = entityLabels, entityLabelsSparse = entityLabelsSparse }
