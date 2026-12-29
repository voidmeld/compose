--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Items = require "./items"
local Trace = require "./trace"

type Instance = Helpers.Instance
type Scale = Helpers.Scale
type State = Helpers.ScenarioState

local traces = Helpers.cached(function(every: number): (number) -> { Trace.Tick }
	return Helpers.cached(function(count: number): { Trace.Tick }
		return Trace.generate {
			count = count,
			frames = 600,
			snapshotHz = 30,
			renderHz = 60,
			churnLow = 0.05,
			churnHigh = 0.10,
			sweepEvery = every,
		}
	end)
end)

local function visibilityOf(count: number, visible: boolean, stride: number, range: number): { Trace.Visibility }
	local visibility = table.create<<Trace.Visibility>>(count)
	for index = 1, count do
		visibility[index] = { index = index, visible = visible, distance = (index * stride) % range }
	end
	return visibility
end

local function tickFor(every: number, saturated: boolean, count: number, frame: number): Trace.Tick
	local trace = traces(every)(count)
	local tick = trace[((frame - 1) % #trace) + 1]
	if saturated then
		tick = table.clone(tick)
		tick.visibility = visibilityOf(count, true, 7, 79)
	end
	return tick
end

local function composeCase(every: number, saturated: boolean): Helpers.ScenarioCase
	return Helpers.compose(function(context: Helpers.ComposeContext, scale: Scale): State
		local runtime = context.runtime
		local Host = runtime.constructors
		local items = Items.sparse(scale.size)
		local order = Compose.cell(items)
		local peakPending = 0

		local dispose = runtime.mount(function()
			return Host.Frame {
				Name = "Labels",
				Compose.keyed {
					from = function(use)
						return use(order)
					end,
					render = function(value: Helpers.Readable<Items.Item>)
						local id = value:peek().id
						return Host.Frame {
							Name = ("Anchor%d"):format(id),
							LayoutOrder = id,
							Items.label(runtime, value),
						}
					end,
					key = function(item)
						return item.id
					end,
				},
			}
		end, context.container)

		return {
			steady = function(frame)
				local tick = tickFor(every, saturated, #items, frame)
				runtime:batch(function()
					Items.applySparse(items, tick)
				end)
				peakPending = math.max(peakPending, runtime:pending())
			end,
			burst = function(round)
				local visible = round % 2 == 1
				runtime:batch(function()
					for _, item in items do
						item.visible:set(visible)
						item.distance:set((item.id * 11) % 400)
					end
				end)
			end,
			teardown = dispose,
			probe = function()
				return { peakPending = peakPending, pendingAtEnd = runtime:pending() }
			end,
		}
	end)
end

local function plainCase(every: number, saturated: boolean): Helpers.ScenarioCase
	return function(context: Helpers.Context, scale: Scale): State
		local Instance = context.env.Instance
		local items = Items.copy(scale.size)
		local parent = Instance.new "Frame"
		parent.Name = "Labels"
		parent.Parent = context.container
		local anchors: { [number]: Instance } = {}
		local labels: { [number]: Instance } = {}

		local function showLabel(item: Trace.Entity)
			local label = labels[item.id]
			if label == nil then
				label = Instance.new "BillboardGui"
				label.Name = ("Label%d"):format(item.id)
				label.Parent = anchors[item.id]
				labels[item.id] = label
			end
			local tier = Trace.tierOf(item.distance)
			label.Text = Items.labelText(item.name, item.level, item.maximum, item.status, tier)
			label.Tier = tier
		end

		for _, item in items do
			local anchor = Instance.new "Frame"
			anchor.Name = ("Anchor%d"):format(item.id)
			anchor.LayoutOrder = item.id
			anchor.Parent = parent
			anchors[item.id] = anchor
			if item.visible then
				showLabel(item)
			end
		end

		local function refresh(changes: { Trace.Change }, visibility: { Trace.Visibility })
			for _, change in changes do
				local item = items[change.index]
				item.level = change.level
				item.state = change.state
				item.status = change.status
				local label = labels[item.id]
				if label ~= nil then
					label.Text =
						Items.labelText(item.name, item.level, item.maximum, item.status, Trace.tierOf(item.distance))
				end
			end
			for _, change in visibility do
				local item = items[change.index]
				item.visible = change.visible
				item.distance = change.distance
				if item.visible then
					showLabel(item)
				elseif labels[item.id] ~= nil then
					labels[item.id]:Destroy()
					labels[item.id] = nil
				end
			end
		end

		return {
			steady = function(frame)
				local tick = tickFor(every, saturated, #items, frame)
				refresh(tick.changes, tick.visibility)
			end,
			burst = function(round)
				refresh({}, visibilityOf(#items, round % 2 == 1, 11, 400))
			end,
			teardown = function()
				Helpers.destroyMap(labels)
				Helpers.destroyMap(anchors)
				parent:Destroy()
			end,
		}
	end
end

local sweep: Helpers.Scenario = {
	id = "entities-relevance-sweep",
	title = "Camera sweep: labels entering and leaving relevance",
	what = "A quarter of the entities changes relevance every four frames while distances re-tier the "
		.. "labels that stay. Labels mount and unmount rather than toggling a property.",
	lane = "scene",
	steadyBudgetSeconds = 0.0006,
	scales = {
		{ name = "medium", size = 200 },
		{ name = "large", size = 400 },
		{ name = "extreme", size = 1000 },
	},
	steadyFrames = 180,
	burstRounds = 8,
	warmup = 2,
	keys = { "Name", "Text", "Tier", "LayoutOrder", "Visible" },
	sortBy = "LayoutOrder",
	cases = { compose = composeCase(4, false), plain = plainCase(4, false) },
}

local saturated = table.clone(sweep)
saturated.id = "entities-relevance-saturated"
saturated.title = "Pathological relevance: every entity visible at full detail"
saturated.what = "Every label relevant, at the nearest detail tier, re-tiered every frame. The case "
	.. "nobody designs for and everybody hits when every entity lands in one place."
saturated.steadyBudgetSeconds = 0.004
saturated.steadyFrames = 90
saturated.burstRounds = 6
saturated.cases = { compose = composeCase(1, true), plain = plainCase(1, true) }

return { sweep = sweep, saturated = saturated }
