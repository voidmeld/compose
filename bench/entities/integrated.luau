--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Items = require "./items"
local Plain = require "./plain"
local Scene = require "./scene"
local Trace = require "./trace"

type Item = Items.Item
type Use = Helpers.Use
type Readable<T> = Helpers.Readable<T>
type State = Helpers.ScenarioState

local function tierOf(use: Use, value: Readable<Item>): number
	return Trace.tierOf(use(use(value).distance))
end

local function itemModel(runtime: Compose.Runtime, value: Readable<Item>, chosen: Helpers.Cell<boolean>)
	local Host = runtime.constructors
	local id = value:peek().id
	local function distance(use: Use): number
		return use(use(value).distance)
	end
	local function transparency(use: Use): number
		return Scene.transparencyFor(tierOf(use, value))
	end
	return Host.Model {
		Name = ("Item%d"):format(id),
		LayoutOrder = id,
		Transparency = transparency,
		Host.Attachment {
			Name = "Anchor",
			Position = distance,
			Items.label(runtime, value),
		},
		Compose.show(function(use)
			return Scene.drawsMesh(tierOf(use, value))
		end, function()
			return Host.MeshPart { Name = "Body", Position = distance, Transparency = transparency }
		end),
		Compose.show(function(use)
			return use(chosen)
		end, function()
			return Host.Highlight { Name = "Selected", FillTransparency = 0.5 }
		end),
	}
end

local function composeCase(context: Helpers.ComposeContext, scale: Helpers.Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local Instance = context.env.Instance

	local items = Items.sparse(scale.size)
	local selected = Helpers.cellArray(#items, false)
	local effectEnabled = Helpers.cellArray(Scene.EFFECT_SLOTS, false)
	local effectRate = Helpers.cellArray(Scene.EFFECT_SLOTS, 0)
	local floatingText = Helpers.cellArray(Scene.FLOATING_TEXT_SLOTS, "")
	local meters = Helpers.cellArray(Scene.METERS, 0)
	local asset = Scene.authored(Instance, "AuthoredBanner")
	local sceneRoot = Instance.new "Model"
	sceneRoot.Name = "EngineScene"

	local order = Compose.cell(items)
	local primary, secondary, tertiary = Compose.cell(items[1]), Compose.cell(items[2]), Compose.cell(items[3])
	local lines: { Scene.LogEntry } = {}
	local logLength, logFirst = Compose.cell(0), Compose.cell(1)
	local score = Compose.cell(0)
	local written, peakPending = 0, 0

	local function panel(name: string, which: Helpers.Cell<Item>)
		return Host.Frame {
			Name = name,
			Text = function(use: Use): string
				local item = use(which)
				return Items.summaryText(item.name, use(item.level), item.maximum, use(item.state))
			end,
			Status = function(use: Use): string
				return Trace.effectsOf(use(use(which).status))
			end,
		}
	end

	local function group(kind: string, name: string, count: number, build: (index: number) -> unknown)
		local nodes = table.create<<unknown>>(count)
		for index = 1, count do
			nodes[index] = build(index)
		end
		return runtime.create(kind)(Helpers.namedGroup(name, nodes))
	end

	local layout: Compose.OrderedCollectionLayout = { itemSize = 1 }
	local dispose = runtime.mount(function()
		return Host.Frame {
			Name = "Entities",
			Host.Frame {
				Name = "Summary",
				Compose.keyed {
					from = function(use: Use): { Item }
						local all = use(order)
						local count = math.min(Scene.SUMMARY_ROWS, #all)
						return table.move(all, 1, count, 1, table.create<<Item>>(Scene.SUMMARY_ROWS))
					end,
					key = function(item)
						return item.id
					end,
					render = function(value: Readable<Item>, index)
						return Host.Frame {
							Text = function(use: Use): string
								local item = use(value)
								return Items.summaryText(item.name, use(item.level), item.maximum, use(item.state))
							end,
							LayoutOrder = function(use: Use): number
								return use(use(value).group) * 100 + use(index)
							end,
						}
					end,
				},
			},
			runtime.borrow(sceneRoot),
			Host.Folder {
				Name = "Items",
				Compose.keyed {
					from = function(use)
						return use(order)
					end,
					render = function(value: Readable<Item>)
						return itemModel(runtime, value, selected[value:peek().id])
					end,
					key = function(item)
						return item.id
					end,
				},
			},
			group("Folder", "Effects", Scene.EFFECT_SLOTS, function(index)
				return Host.ParticleEmitter {
					Name = ("Effect%d"):format(index),
					LayoutOrder = index,
					Enabled = effectEnabled[index],
					Rate = effectRate[index],
				}
			end),
			runtime.adopt(asset),
			Host.Frame {
				Name = "Minimap",
				Compose.keyed {
					from = function(use)
						return use(order)
					end,
					render = function(value: Readable<Item>)
						return Host.Frame {
							Position = function(use: Use): number
								return use(use(value).distance)
							end,
							Category = function(use: Use): number
								return use(use(value).category)
							end,
							LayoutOrder = value:peek().id,
						}
					end,
					key = function(item)
						return item.id
					end,
				},
			},
			panel("Primary", primary),
			panel("Secondary", secondary),
			panel("Tertiary", tertiary),
			group("Frame", "Meters", Scene.METERS, function(index)
				return Host.Frame { Name = ("Meter%d"):format(index), Size = meters[index] }
			end),
			Host.Frame { Name = "Score", Value = score },
			group("Frame", "FloatingText", Scene.FLOATING_TEXT_SLOTS, function(index)
				local text = floatingText[index]
				return Host.TextLabel {
					Name = ("Text%d"):format(index),
					Text = text,
					Visible = function(use)
						return use(text) ~= ""
					end,
				}
			end),
			Host.Frame {
				Name = "Log",
				Compose.OrderedCollection {
					from = function(use: Use): { Scene.LogEntry }
						use(logLength)
						return table.clone(lines)
					end,
					mode = "windowed",
					layout = layout,
					viewport = function(use: Use): Compose.OrderedCollectionViewport
						return { offset = use(logFirst) - 1, size = Scene.LOG_WINDOW }
					end,
					key = function(entry: Scene.LogEntry): number
						return entry.id
					end,
					render = function(value: Readable<Scene.LogEntry>, absolute: Readable<Compose.Placement>)
						return Host.TextLabel {
							Text = function(use)
								return use(value).text
							end,
							LayoutOrder = function(use)
								return use(absolute).index
							end,
						}
					end,
				},
			},
		}
	end, context.container)

	local function move(slot: Helpers.Cell<Item>, index: number)
		local previous, wanted = slot:peek(), items[index]
		if previous ~= wanted then
			selected[previous.id]:set(false)
			slot:set(wanted)
			selected[wanted.id]:set(true)
		end
	end

	local function applyTick(tick: Trace.Tick)
		written += Items.applySparse(items, tick)
		move(primary, tick.primary)
		move(secondary, tick.secondary)
		move(tertiary, tick.tertiary)
		local lit = math.min(Scene.EFFECT_SLOTS, tick.floatingText)
		for index = 1, Scene.EFFECT_SLOTS do
			local on = index <= lit
			effectEnabled[index]:set(on)
			effectRate[index]:set(if on then (tick.snapshot * 3 + index) % 40 else 0)
		end
	end

	local function publishLog()
		logLength:set(#lines)
		logFirst:set(math.max(1, #lines - Scene.LOG_WINDOW + 1))
		score:set(#lines)
	end

	return {
		steady = function(frame)
			local tick = Trace.steady(#items, frame)
			runtime:batch(function()
				applyTick(tick)
				for index = 1, Scene.FLOATING_TEXT_SLOTS do
					if index <= tick.floatingText then
						floatingText[index]:set(("%d"):format((tick.snapshot * 7 + index) % 999))
					else
						floatingText[index]:set ""
					end
				end
				if #tick.changes > 0 then
					table.insert(lines, Scene.logLine(#lines + 1, frame, tick.primary, #tick.changes))
					publishLog()
					for index = 1, Scene.METERS do
						meters[index]:set(((frame + index) % 100) / 100)
					end
				end
			end)
			peakPending = math.max(peakPending, runtime:pending())
		end,
		burst = function(round)
			local tick = Trace.burst(#items, round)
			runtime:batch(function()
				applyTick(tick)
				for index = 1, Scene.FLOATING_TEXT_SLOTS do
					floatingText[index]:set(("%d"):format((round * 13 + index) % 999))
				end
				for index = 1, Scene.BURST_LOG_LINES do
					table.insert(lines, Scene.logLine(#lines + 1, round, index, #tick.changes))
				end
				publishLog()
			end)
			peakPending = math.max(peakPending, runtime:pending())
		end,
		teardown = function()
			dispose()
			sceneRoot:Destroy()
		end,
		probe = function()
			return { peakPending = peakPending, pendingAtEnd = runtime:pending(), cellWritesIssued = written }
		end,
	}
end

local integrated: Helpers.Scenario = {
	id = "entities-integrated",
	title = "Integrated 200-entity frame",
	what = "Summary rows, labels at three detail tiers, primary/secondary/tertiary, meters, a "
		.. "counter, a minimap, floating text and a windowed event log, driven by a fixed trace "
		.. "at 20 Hz snapshots and 60 Hz rendering.",
	lane = "scene",
	steadyBudgetSeconds = 0.001,
	scales = {
		{ name = "medium", size = 200 },
		{ name = "large", size = 400 },
		{ name = "extreme", size = 1000 },
	},
	steadyFrames = 180,
	burstRounds = 8,
	warmup = 2,
	keys = {
		"Name",
		"Text",
		"Status",
		"Size",
		"Visible",
		"Tier",
		"Position",
		"Category",
		"Value",
		"Transparency",
		"Enabled",
		"Rate",
		"FillTransparency",
		"LayoutOrder",
	},
	sortBy = "LayoutOrder",
	cases = { compose = Helpers.compose(composeCase), plain = Plain },
}

return integrated
