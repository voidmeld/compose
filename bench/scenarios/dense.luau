--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Support = require "./support"

type Cell<T> = Helpers.Cell<T>
type Readable<T> = Helpers.Readable<T>
type Instance = Helpers.Instance
type Scale = Helpers.Scale
type State = Helpers.ScenarioState
type Badge = { id: number, name: string }
type Line = { id: number, text: string }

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

local scenario: Helpers.Scenario = {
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
	keys = Support.PARITY_KEYS,
	cases = { compose = Helpers.compose(composeDashboard), plain = plainDashboard },
}

return scenario
