--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Items = require "./items"
local Trace = require "./trace"

type Item = Items.Item
type Instance = Helpers.Instance
type Scale = Helpers.Scale
type State = Helpers.ScenarioState

local traces = Helpers.cached(function(fraction: number): (number) -> { Trace.Tick }
	return Helpers.cached(function(count: number): { Trace.Tick }
		return Trace.generate {
			count = count,
			frames = 480,
			snapshotHz = 20,
			renderHz = 60,
			churnLow = 0.05,
			churnHigh = 0.15,
			identityEvery = 6,
			identityFraction = fraction,
		}
	end)
end)

local function halve<T>(members: { T }, round: number): number
	local removing = #members // 2
	for _ = 1, removing do
		if #members > 8 then
			table.remove(members, ((round * 3) % #members) + 1)
		end
	end
	return removing // 2
end

local function composeCase(fraction: number): Helpers.ScenarioCase
	return Helpers.compose(function(context: Helpers.ComposeContext, scale: Scale): State
		local runtime = context.runtime
		local Host = runtime.constructors
		local order = Compose.cell(Items.sparse(scale.size))
		local lastId, peakPending = scale.size, 0

		local dispose = runtime.mount(function()
			return Host.Frame {
				Name = "Entities",
				Compose.keyed {
					from = function(use)
						return use(order)
					end,
					render = function(value: Helpers.Readable<Item>, index)
						return Host.Frame {
							Name = ("Row%d"):format(value:peek().id),
							Text = function(use: Helpers.Use): string
								local item = use(value)
								return Items.summaryText(item.name, use(item.level), item.maximum, use(item.state))
							end,
							Category = function(use: Helpers.Use): number
								return use(use(value).category)
							end,
							Group = function(use: Helpers.Use): number
								return use(use(value).group)
							end,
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

		local function recruit(category: number, group: number): Item
			lastId += 1
			return Items.sparseItem(Items.recruit(lastId, category, group))
		end

		local function edit(edits: { Trace.Identity })
			local current = table.clone(order:peek())
			local structural = false
			for _, change in edits do
				local count = #current
				local at = ((change.index - 1) % count) + 1
				local item = current[at]
				if change.kind == "leave" and count > 8 then
					table.remove(current, at)
					structural = true
				elseif change.kind == "join" then
					table.insert(current, at, recruit(item.category:peek(), item.group:peek()))
					structural = true
				elseif change.kind == "death" then
					item.state:set(0)
				elseif change.kind == "rez" then
					item.state:set(1)
					item.level:set(item.maximum)
				elseif change.kind == "category" then
					item.category:set(change.value)
				elseif change.kind == "group" then
					item.group:set(change.value)
				end
			end
			if structural then
				order:set(current)
			end
		end

		return {
			steady = function(frame)
				local trace = traces(fraction)(scale.size)
				local tick = trace[((frame - 1) % #trace) + 1]
				runtime:batch(function()
					for _, change in tick.changes do
						local item = order:peek()[((change.index - 1) % #order:peek()) + 1]
						item.level:set(change.level)
						item.state:set(change.state)
						item.status:set(change.status)
					end
					if #tick.identity > 0 then
						edit(tick.identity)
					end
				end)
				peakPending = math.max(peakPending, runtime:pending())
			end,
			burst = function(round)
				runtime:batch(function()
					local current = table.clone(order:peek())
					for index = 1, halve(current, round) do
						table.insert(current, recruit((index % 2) + 1, index))
					end
					order:set(current)
				end)
			end,
			teardown = dispose,
			probe = function()
				return { peakPending = peakPending, pendingAtEnd = runtime:pending() }
			end,
		}
	end)
end

local function plainCase(fraction: number): Helpers.ScenarioCase
	return function(context: Helpers.Context, scale: Scale): State
		local Instance = context.env.Instance
		local parent = Instance.new "Frame"
		parent.Name = "Entities"
		parent.Parent = context.container
		local entities = Items.copy(scale.size)
		local nodes: { [number]: Instance } = {}
		local lastId = scale.size

		local function reconcile()
			local wanted: { [number]: number } = {}
			for index, item in entities do
				wanted[item.id] = index
			end
			for id, node in nodes do
				if wanted[id] == nil then
					node:Destroy()
					nodes[id] = nil
				end
			end
			for index, item in entities do
				local node = nodes[item.id]
				if node == nil then
					node = Instance.new "Frame"
					node.Name = ("Row%d"):format(item.id)
					node.Parent = parent
					nodes[item.id] = node
				end
				node.Text = Items.summaryText(item.name, item.level, item.maximum, item.state)
				node.Category = item.category
				node.Group = item.group
				node.LayoutOrder = index
			end
		end
		reconcile()

		local function recruit(category: number, group: number): Trace.Entity
			lastId += 1
			return Items.recruit(lastId, category, group)
		end

		local function edit(edits: { Trace.Identity })
			for _, change in edits do
				local count = #entities
				local at = ((change.index - 1) % count) + 1
				local item = entities[at]
				if change.kind == "leave" and count > 8 then
					table.remove(entities, at)
				elseif change.kind == "join" then
					table.insert(entities, at, recruit(item.category, item.group))
				elseif change.kind == "death" then
					item.state = 0
				elseif change.kind == "rez" then
					item.state = 1
					item.level = item.maximum
				elseif change.kind == "category" then
					item.category = change.value
				elseif change.kind == "group" then
					item.group = change.value
				end
			end
		end

		return {
			steady = function(frame)
				local trace = traces(fraction)(scale.size)
				local tick = trace[((frame - 1) % #trace) + 1]
				for _, change in tick.changes do
					local item = entities[((change.index - 1) % #entities) + 1]
					item.level = change.level
					item.state = change.state
					item.status = change.status
					nodes[item.id].Text = Items.summaryText(item.name, item.level, item.maximum, item.state)
				end
				if #tick.identity > 0 then
					edit(tick.identity)
					reconcile()
				end
			end,
			burst = function(round)
				for index = 1, halve(entities, round) do
					table.insert(entities, recruit((index % 2) + 1, index))
				end
				reconcile()
			end,
			teardown = function()
				Helpers.destroyMap(nodes)
				parent:Destroy()
			end,
		}
	end
end

local churn: Helpers.Scenario = {
	id = "entities-identity-churn",
	title = "Identity churn: joins, leaves, state flips, category and group changes, reorders",
	what = "Every sixth frame replaces a fraction of the membership while values keep "
		.. "changing underneath. Measured for cost and audited for exact disposal.",
	lane = "scene",
	steadyBudgetSeconds = 0.0012,
	scales = {
		{ name = "medium", size = 200 },
		{ name = "large", size = 400 },
		{ name = "extreme", size = 1000 },
	},
	steadyFrames = 120,
	burstRounds = 6,
	warmup = 2,
	keys = { "Name", "Text", "Category", "Group", "LayoutOrder" },
	sortBy = "LayoutOrder",
	cases = { compose = composeCase(0.25), plain = plainCase(0.25) },
}

local function at(rate: number, id: string, budget: number): Helpers.Scenario
	local made = table.clone(churn)
	made.id = id
	made.title = ("Identity churn at %d%% replacement"):format(math.floor(rate * 100))
	made.steadyBudgetSeconds = budget
	made.cases = { compose = composeCase(rate), plain = plainCase(rate) }
	return made
end

return {
	churn = churn,
	churnLight = at(0.10, "entities-identity-churn-10", 0.0006),
	churnHeavy = at(0.50, "entities-identity-churn-50", 0.0024),
}
