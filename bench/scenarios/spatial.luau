--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

type Use = Helpers.Use
type Instance = Helpers.Instance
type State = Helpers.ScenarioState

local PANELS = 6
local EFFECTS = 12
local NEAR, MID = 1, 2

type Widget = {
	id: number,
	x: number,
	y: number,
	z: number,
	kind: string,
}

local field = Helpers.cached(function(count: number): { Widget }
	local next = Helpers.sequence(19940812)
	local made = table.create<<Widget>>(count)
	for index = 1, count do
		made[index] = {
			id = index,
			x = math.floor(next() * 2000) - 1000,
			y = math.floor(next() * 400) - 100,
			z = math.floor(next() * 2000) - 1000,
			kind = if next() < 0.5 then "marker" else "panel",
		}
	end
	return made
end)

local function poseAt(frame: number): (number, number, number)
	local yaw = (frame * 3) % 3600
	local pitch = ((frame * 7) % 400) - 200
	local roll = ((frame * 2) % 60) - 30
	return yaw, pitch, roll
end

local function inCone(widget: Widget, yaw: number): boolean
	local bearing = (widget.id * 37 + widget.x) % 3600
	local delta = math.abs(((bearing - yaw + 1800) % 3600) - 1800)
	return delta < 550
end

local function tierOf(widget: Widget, yaw: number): number
	local bearing = (widget.id * 37 + widget.x) % 3600
	local delta = math.abs(((bearing - yaw + 1800) % 3600) - 1800)
	if delta < 200 then
		return NEAR
	elseif delta < 400 then
		return MID
	end
	return 3
end

local function pointedAt(all: { Widget }, frame: number): number
	if #all == 0 then
		return 0
	end
	return all[((frame * 5) % #all) + 1].id
end

local function panelPlacement(slot: number, yaw: number, pitch: number, roll: number): number
	return ((yaw + slot * 600) % 3600) * 1000 + (pitch + 200) * 2 + (roll + 30) % 7
end

local function widgetText(widget: Widget, tier: number): string
	if tier == NEAR then
		return ("%s %d %d"):format(widget.kind, widget.id, widget.y)
	elseif tier == MID then
		return ("%s %d"):format(widget.kind, widget.id)
	end
	return ""
end

local function composeCase(context: Helpers.ComposeContext, scale: Helpers.Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local all = field(scale.size)

	local startYaw, startPitch, startRoll = poseAt(0)
	local yaw, pitch, roll = Compose.cell(startYaw), Compose.cell(startPitch), Compose.cell(startRoll)
	local tiers = table.create<<Helpers.Cell<number>>>(#all)
	local startingCone: { Widget } = {}
	for index, widget in all do
		tiers[index] = Compose.cell(tierOf(widget, startYaw))
		if inCone(widget, startYaw) then
			table.insert(startingCone, widget)
		end
	end
	local pointed = Helpers.cellArray(#all, false)
	local inView = Compose.cell(startingCone)
	local effects = Helpers.cellArray(EFFECTS, false)
	local aimedAt, peakPending = 0, 0

	local dispose = runtime.mount(function()
		local panels = table.create<<unknown>>(PANELS)
		for index = 1, PANELS do
			panels[index] = Host.Frame {
				Name = ("Panel%d"):format(index),
				LayoutOrder = index,
				Position = Compose.formula(function(use)
					return panelPlacement(index, use(yaw), use(pitch), use(roll))
				end),
			}
		end
		local effectNodes = table.create<<unknown>>(EFFECTS)
		for index = 1, EFFECTS do
			effectNodes[index] = Host.ParticleEmitter {
				Name = ("Effect%d"):format(index),
				LayoutOrder = index,
				Enabled = effects[index],
			}
		end

		return Host.Frame {
			Name = "Spatial",
			Host.Frame(Helpers.namedGroup("HeadRelative", panels)),
			Host.Folder {
				Name = "World",
				Compose.keyed {
					from = function(use)
						return use(inView)
					end,
					render = function(value: Helpers.Readable<Widget>)
						local widget = value:peek()
						local tier = tiers[widget.id]
						local aimed = pointed[widget.id]
						return Host.Model {
							Name = ("Widget%d"):format(widget.id),
							LayoutOrder = widget.id,
							Host.BillboardGui {
								Name = "Label",
								Text = function(use: Use): string
									return widgetText(use(value), use(tier))
								end,
								Tier = tier,
							},
							Compose.show(function(use)
								return use(aimed)
							end, function()
								return Host.Highlight { Name = "Aimed", FillTransparency = 0.25 }
							end),
						}
					end,
					key = function(widget)
						return widget.id
					end,
				},
			},
			Host.Folder(Helpers.namedGroup("Effects", effectNodes)),
		}
	end, context.container)

	local function show(y: number)
		local shown: { Widget } = {}
		for _, widget in all do
			if inCone(widget, y) then
				table.insert(shown, widget)
				tiers[widget.id]:set(tierOf(widget, y))
			end
		end
		inView:set(shown)
	end

	return {
		steady = function(frame)
			runtime:batch(function()
				local y, p, r = poseAt(frame)
				yaw:set(y)
				pitch:set(p)
				roll:set(r)
				show(y)

				local aimed = pointedAt(all, frame)
				if aimed ~= aimedAt then
					if aimedAt ~= 0 then
						pointed[aimedAt]:set(false)
					end
					aimedAt = aimed
					if aimed ~= 0 then
						pointed[aimed]:set(true)
					end
				end
				for index = 1, EFFECTS do
					effects[index]:set((frame + index) % 7 < 2)
				end
			end)
			peakPending = math.max(peakPending, runtime:pending())
		end,
		burst = function(round)
			runtime:batch(function()
				local y = (round * 1800) % 3600
				yaw:set(y)
				show(y)
				for index = 1, EFFECTS do
					effects[index]:set(true)
				end
			end)
		end,
		teardown = dispose,
		probe = function()
			return { peakPending = peakPending, pendingAtEnd = runtime:pending() }
		end,
	}
end

local function plainCase(context: Helpers.Context, scale: Helpers.Scale): State
	local Instance = context.env.Instance
	local made: { Instance } = {}
	local new = Helpers.plainNodes(context.env, made)
	local all = field(scale.size)
	local root = new("Frame", context.container, { Name = "Spatial" })

	local headParent = new("Frame", root, { Name = "HeadRelative" })
	local panels = table.create<<Instance>>(PANELS)
	for index = 1, PANELS do
		panels[index] = new("Frame", headParent, {
			Name = ("Panel%d"):format(index),
			LayoutOrder = index,
			Position = panelPlacement(index, 0, 0, 0),
		})
	end

	local worldParent = new("Folder", root, { Name = "World" })
	local effectParent = new("Folder", root, { Name = "Effects" })
	local effects = table.create<<Instance>>(EFFECTS)
	for index = 1, EFFECTS do
		effects[index] = new("ParticleEmitter", effectParent, {
			Name = ("Effect%d"):format(index),
			LayoutOrder = index,
			Enabled = false,
		})
	end

	local widgets: { [number]: Instance } = {}
	local labels: { [number]: Instance } = {}
	local highlights: { [number]: Instance } = {}
	local aimedAt = 0

	local function placePanels(y: number, p: number, r: number)
		for index = 1, PANELS do
			panels[index].Position = panelPlacement(index, y, p, r)
		end
	end

	local function show(y: number)
		local wanted: { [number]: number } = {}
		for _, widget in all do
			if inCone(widget, y) then
				wanted[widget.id] = tierOf(widget, y)
			end
		end
		for id, node in widgets do
			if wanted[id] == nil then
				node:Destroy()
				widgets[id] = nil
				labels[id] = nil
				highlights[id] = nil
			end
		end
		for _, widget in all do
			local tier = wanted[widget.id]
			if tier == nil then
				continue
			end
			local label = labels[widget.id]
			if label == nil then
				local model = Instance.new "Model"
				model.Name = ("Widget%d"):format(widget.id)
				model.LayoutOrder = widget.id
				model.Parent = worldParent
				widgets[widget.id] = model
				label = Instance.new "BillboardGui"
				label.Name = "Label"
				label.Parent = model
				labels[widget.id] = label
			end
			label.Text = widgetText(widget, tier)
			label.Tier = tier
		end
	end

	placePanels(poseAt(0))
	show((poseAt(0)))

	return {
		steady = function(frame)
			local y, p, r = poseAt(frame)
			placePanels(y, p, r)
			show(y)

			local aimed = pointedAt(all, frame)
			if aimed ~= aimedAt then
				local previous = highlights[aimedAt]
				if previous ~= nil then
					previous:Destroy()
					highlights[aimedAt] = nil
				end
				aimedAt = aimed
			end
			if aimed ~= 0 and widgets[aimed] ~= nil and highlights[aimed] == nil then
				local node = Instance.new "Highlight"
				node.Name = "Aimed"
				node.FillTransparency = 0.25
				node.Parent = widgets[aimed]
				highlights[aimed] = node
			end
			for index = 1, EFFECTS do
				effects[index].Enabled = (frame + index) % 7 < 2
			end
		end,
		burst = function(round)
			show((round * 1800) % 3600)
			for index = 1, EFFECTS do
				effects[index].Enabled = true
			end
		end,
		teardown = function()
			Helpers.destroyMap(highlights)
			Helpers.destroyMap(widgets)
			Helpers.destroyList(made)
		end,
	}
end

local spatial: Helpers.Scenario = {
	id = "spatial-scene",
	title = "A head-driven spatial scene at headset frame rates",
	what = "Head-relative panels replaced every frame from a moving pose, world-anchored widgets "
		.. "mounted inside a view cone at three detail tiers, continuous spatial selection, and a "
		.. "bounded effect pool. Host-side CPU only: no rendering claim of any kind.",
	lane = "spatial",
	steadyBudgetSeconds = 0.0015,
	scales = {
		{ name = "medium", size = 150 },
		{ name = "large", size = 400 },
		{ name = "extreme", size = 1200 },
	},
	steadyFrames = 180,
	burstRounds = 8,
	warmup = 2,
	keys = { "Name", "Text", "Position", "Tier", "Visible", "Enabled", "FillTransparency", "LayoutOrder" },
	sortBy = "LayoutOrder",
	cases = { compose = Helpers.compose(composeCase), plain = plainCase },
}

return spatial
