--!strict

local Helpers = require "../helpers"
local Items = require "./items"
local Scene = require "./scene"
local Trace = require "./trace"

type Instance = Helpers.Instance
type Nodes = { [number]: Instance }

local function plainCase(context: Helpers.Context, scale: Helpers.Scale): Helpers.ScenarioState
	local Instance = context.env.Instance
	local made: { Instance } = {}
	local new = Helpers.plainNodes(context.env, made)
	local items = Items.copy(scale.size)
	local root = new("Frame", context.container, { Name = "Entities" })

	local function group(
		kind: string,
		name: string,
		count: number,
		class: string,
		build: (index: number) -> { [string]: unknown }
	): { Instance }
		local parent = new(kind, root, { Name = name })
		local nodes = table.create<<Instance>>(count)
		for index = 1, count do
			nodes[index] = new(class, parent, build(index))
		end
		return nodes
	end

	local summaryCount = math.min(Scene.SUMMARY_ROWS, #items)
	local summaryNodes = group("Frame", "Summary", summaryCount, "Frame", function(index)
		local item = items[index]
		return {
			Text = Items.summaryText(item.name, item.level, item.maximum, item.state),
			LayoutOrder = item.group * 100 + index,
		}
	end)

	local sceneRoot = Instance.new "Model"
	sceneRoot.Name = "EngineScene"
	sceneRoot.Parent = root

	local anchorNodes: Nodes, labelNodes: Nodes, meshNodes: Nodes, highlightNodes: Nodes = {}, {}, {}, {}
	local modelNodes = group("Folder", "Items", #items, "Model", function(index)
		local item = items[index]
		return {
			Name = ("Item%d"):format(item.id),
			LayoutOrder = item.id,
			Transparency = Scene.transparencyFor(Trace.tierOf(item.distance)),
		}
	end)
	for index, item in items do
		local tier = Trace.tierOf(item.distance)
		local model = modelNodes[index]
		local anchor = new("Attachment", model, { Name = "Anchor", Position = item.distance })
		anchorNodes[item.id] = anchor
		if item.visible then
			labelNodes[item.id] = new("BillboardGui", anchor, {
				Name = ("Label%d"):format(item.id),
				Text = Items.labelText(item.name, item.level, item.maximum, item.status, tier),
				Tier = tier,
			})
		end
		if Scene.drawsMesh(tier) then
			meshNodes[item.id] = new("MeshPart", model, {
				Name = "Body",
				Position = item.distance,
				Transparency = Scene.transparencyFor(tier),
			})
		end
	end

	local effectNodes = group("Folder", "Effects", Scene.EFFECT_SLOTS, "ParticleEmitter", function(index)
		return { Name = ("Effect%d"):format(index), LayoutOrder = index, Enabled = false, Rate = 0 }
	end)

	local asset = Scene.authored(Instance, "AuthoredBanner")
	asset.Parent = root

	local blipNodes = group("Frame", "Minimap", #items, "Frame", function(index)
		local item = items[index]
		return { Position = item.distance, Category = item.category, LayoutOrder = item.id }
	end)

	local function panel(name: string, item: Trace.Entity): Instance
		return new("Frame", root, {
			Name = name,
			Text = Items.summaryText(item.name, item.level, item.maximum, item.state),
			Status = Trace.effectsOf(item.status),
		})
	end
	local primaryNode = panel("Primary", items[1])
	local secondaryNode = panel("Secondary", items[2])
	local tertiaryNode = panel("Tertiary", items[3])

	local meterNodes = group("Frame", "Meters", Scene.METERS, "Frame", function(index)
		return { Name = ("Meter%d"):format(index), Size = 0 }
	end)
	local scoreNode = new("Frame", root, { Name = "Score", Value = 0 })
	local textNodes = group("Frame", "FloatingText", Scene.FLOATING_TEXT_SLOTS, "TextLabel", function(index)
		return { Name = ("Text%d"):format(index), Text = "", Visible = false }
	end)
	local logParent = new("Frame", root, { Name = "Log" })
	local logNodes: Nodes = {}
	local lines: { Scene.LogEntry } = {}

	local function slideLog()
		local first = math.max(1, #lines - Scene.LOG_WINDOW + 1)
		local wanted: { [number]: number } = {}
		for absolute = first, #lines do
			wanted[lines[absolute].id] = absolute
		end
		for id, node in logNodes do
			if wanted[id] == nil then
				node:Destroy()
				logNodes[id] = nil
			end
		end
		for absolute = first, #lines do
			local entry = lines[absolute]
			local node = logNodes[entry.id]
			if node == nil then
				node = Instance.new "TextLabel"
				node.Text = entry.text
				node.Parent = logParent
				logNodes[entry.id] = node
			end
			node.LayoutOrder = absolute
		end
	end

	local function applyChanges(tick: Trace.Tick)
		for _, change in tick.changes do
			local item = items[change.index]
			item.level = change.level
			item.state = change.state
			item.status = change.status
			local summary = summaryNodes[item.id]
			if summary ~= nil then
				summary.Text = Items.summaryText(item.name, item.level, item.maximum, item.state)
			end
			local label = labelNodes[item.id]
			if label ~= nil then
				label.Text =
					Items.labelText(item.name, item.level, item.maximum, item.status, Trace.tierOf(item.distance))
			end
		end

		for _, change in tick.visibility do
			local item = items[change.index]
			item.visible = change.visible
			item.distance = change.distance
			local id = item.id
			local tier = Trace.tierOf(item.distance)
			local transparency = Scene.transparencyFor(tier)
			local model, anchor = modelNodes[id], anchorNodes[id]
			blipNodes[id].Position = item.distance
			model.Transparency = transparency
			anchor.Position = item.distance

			local mesh = meshNodes[id]
			if Scene.drawsMesh(tier) then
				if mesh == nil then
					mesh = Instance.new "MeshPart"
					mesh.Name = "Body"
					mesh.Parent = model
					meshNodes[id] = mesh
				end
				mesh.Position = item.distance
				mesh.Transparency = transparency
			elseif mesh ~= nil then
				mesh:Destroy()
				meshNodes[id] = nil
			end

			local label = labelNodes[id]
			if item.visible then
				if label == nil then
					label = Instance.new "BillboardGui"
					label.Name = ("Label%d"):format(id)
					label.Parent = anchor
					labelNodes[id] = label
				end
				label.Text = Items.labelText(item.name, item.level, item.maximum, item.status, tier)
				label.Tier = tier
			elseif label ~= nil then
				label:Destroy()
				labelNodes[id] = nil
			end
		end
	end

	local function repanel(node: Instance, item: Trace.Entity)
		node.Text = Items.summaryText(item.name, item.level, item.maximum, item.state)
		node.Status = Trace.effectsOf(item.status)
	end

	local function reselect(tick: Trace.Tick)
		local wanted: { [number]: true } = {}
		for _, index in { tick.primary, tick.secondary, tick.tertiary } do
			wanted[items[index].id] = true
		end
		for id, node in highlightNodes do
			if not wanted[id] then
				node:Destroy()
				highlightNodes[id] = nil
			end
		end
		for id in wanted do
			if highlightNodes[id] == nil then
				local node = Instance.new "Highlight"
				node.Name = "Selected"
				node.FillTransparency = 0.5
				node.Parent = modelNodes[id]
				highlightNodes[id] = node
			end
		end
	end

	local function applyTick(tick: Trace.Tick)
		applyChanges(tick)
		repanel(primaryNode, items[tick.primary])
		repanel(secondaryNode, items[tick.secondary])
		repanel(tertiaryNode, items[tick.tertiary])
		reselect(tick)
		local lit = math.min(Scene.EFFECT_SLOTS, tick.floatingText)
		for index = 1, Scene.EFFECT_SLOTS do
			local on = index <= lit
			effectNodes[index].Enabled = on
			effectNodes[index].Rate = if on then (tick.snapshot * 3 + index) % 40 else 0
		end
	end

	return {
		steady = function(frame)
			local tick = Trace.steady(#items, frame)
			applyTick(tick)
			for index = 1, Scene.FLOATING_TEXT_SLOTS do
				local shown = index <= tick.floatingText
				textNodes[index].Text = if shown then ("%d"):format((tick.snapshot * 7 + index) % 999) else ""
				textNodes[index].Visible = shown
			end
			if #tick.changes > 0 then
				table.insert(lines, Scene.logLine(#lines + 1, frame, tick.primary, #tick.changes))
				slideLog()
				for index = 1, Scene.METERS do
					meterNodes[index].Size = ((frame + index) % 100) / 100
				end
				scoreNode.Value = #lines
			end
		end,
		burst = function(round)
			local tick = Trace.burst(#items, round)
			applyTick(tick)
			for index = 1, Scene.FLOATING_TEXT_SLOTS do
				textNodes[index].Text = ("%d"):format((round * 13 + index) % 999)
				textNodes[index].Visible = true
			end
			for index = 1, Scene.BURST_LOG_LINES do
				table.insert(lines, Scene.logLine(#lines + 1, round, index, #tick.changes))
			end
			slideLog()
			scoreNode.Value = #lines
		end,
		teardown = function()
			Helpers.destroyMap(logNodes)
			Helpers.destroyMap(labelNodes)
			Helpers.destroyMap(meshNodes)
			Helpers.destroyMap(highlightNodes)
			asset:Destroy()
			sceneRoot:Destroy()
			Helpers.destroyList(made)
		end,
	}
end

return plainCase
