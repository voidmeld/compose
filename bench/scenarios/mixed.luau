--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

type ComposeContext = Helpers.ComposeContext
type Context = Helpers.Context
type Instance = Helpers.Instance
type Scale = Helpers.Scale
type State = Helpers.ScenarioState

local function composeNavigation(context: ComposeContext, scale: Scale): State
	local env, runtime = context.env, context.runtime
	local Host = runtime.constructors
	local route = Compose.cell(1)
	local modal = Compose.cell(false)
	local targets = Helpers.cellArray(scale.size, 0)

	local dispose = runtime.mount(function()
		local panels = table.create<<unknown>>(scale.size)
		for index = 1, scale.size do
			local target = targets[index]
			local moved = runtime.spring(function(use: Helpers.Use): number
				return use(target)
			end, { period = 0.3, damping = 1 })
			panels[index] = Host.Frame {
				Size = function(use: Helpers.Use): number
					return math.round(use(moved) * 1000) / 1000
				end,
				LayoutOrder = index,
			}
		end
		return Host.Frame {
			Host.Frame(panels),
			Compose.show(function(use)
				return use(modal)
			end, function()
				return Host.Frame { Name = "Modal" }
			end),
			Name = function(use)
				return ("route-%d"):format(use(route))
			end,
		}
	end, context.container)

	return {
		steady = function(tick)
			runtime:batch(function()
				for offset = 0, 9 do
					local at = ((tick * 11 + offset * 7) % scale.size) + 1
					targets[at]:set(((tick + offset) % 50) / 50)
				end
			end)
			env.step(1 / 60)
		end,
		burst = function(round)
			runtime:batch(function()
				route:set(round)
				modal:set(round % 2 == 1)
				for index = 1, scale.size do
					targets[index]:set((round % 7) / 7)
				end
			end)
			env.step(1 / 60)
		end,
		settle = function()
			for _ = 1, 240 do
				env.step(1 / 60)
			end
		end,
		teardown = dispose,
	}
end

local function plainNavigation(context: Context, scale: Scale): State
	local env = context.env
	local Instance = env.Instance
	local root = Instance.new "Frame"
	root.Name = "route-1"
	local panelFrame = Instance.new "Frame"
	panelFrame.Parent = root
	local panels = table.create<<Instance>>(scale.size)
	local position, velocity = table.create(scale.size, 0), table.create(scale.size, 0)
	local target = table.create(scale.size, 0)
	for index = 1, scale.size do
		local node = Instance.new "Frame"
		node.Size = 0
		node.LayoutOrder = index
		node.Parent = panelFrame
		panels[index] = node
	end
	root.Parent = context.container
	local modal: Instance? = nil

	local function advance()
		Helpers.stepSprings(position, velocity, target)
		for index = 1, scale.size do
			panels[index].Size = math.round(position[index] * 1000) / 1000
		end
		env.step(1 / 60)
	end

	return {
		steady = function(tick)
			for offset = 0, 9 do
				local at = ((tick * 11 + offset * 7) % scale.size) + 1
				target[at] = ((tick + offset) % 50) / 50
			end
			advance()
		end,
		burst = function(round)
			root.Name = ("route-%d"):format(round)
			for index = 1, scale.size do
				target[index] = (round % 7) / 7
			end
			local wantsModal = round % 2 == 1
			if wantsModal and modal == nil then
				local node = Instance.new "Frame"
				node.Name = "Modal"
				node.Parent = root
				modal = node
			elseif not wantsModal and modal ~= nil then
				modal:Destroy()
				modal = nil
			end
			advance()
		end,
		settle = function()
			for _ = 1, 240 do
				advance()
			end
		end,
		teardown = function()
			if modal ~= nil then
				modal:Destroy()
			end
			Helpers.destroyList(panels)
			panelFrame:Destroy()
			root:Destroy()
		end,
	}
end

local animatedNavigation: Helpers.Scenario = {
	id = "animated-navigation",
	title = "Animated navigation with interrupted springs",
	what = "Route replacement and a modal stack over hundreds of concurrent springs, retargeted "
		.. "mid-flight. Measures per-frame integration and exact release on teardown.",
	lane = "scene",
	steadyBudgetSeconds = 0.004,
	scales = {
		{ name = "medium", size = 100 },
		{ name = "large", size = 300 },
		{ name = "extreme", size = 600 },
	},
	steadyFrames = 90,
	burstRounds = 6,
	warmup = 2,
	keys = { "Name", "Size", "LayoutOrder" },
	cases = { compose = Helpers.compose(composeNavigation), plain = plainNavigation },
}

local function session(steady: (tick: number) -> ()): State
	return {
		steady = steady,
		burst = function()
			for tick = 1, 4 do
				steady(tick)
			end
		end,
		teardown = function() end,
	}
end

local function composeSession(context: ComposeContext, scale: Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	return session(function(tick: number)
		local ready = Compose.cell(false)
		local dispose = runtime.mount(function()
			local rows = table.create<<unknown>>(scale.size)
			for index = 1, scale.size do
				rows[index] = Host.Frame { Name = ("row-%d"):format(index), LayoutOrder = index }
			end
			return Host.Frame {
				Host.Frame(rows),
				Compose.show(function(use)
					return use(ready)
				end, function()
					return Host.Frame { Name = "Loaded" }
				end, function()
					return Host.Frame { Name = "Loading" }
				end),
			}
		end, context.container)
		ready:set(true)

		if tick % 4 == 0 then
			pcall(function()
				runtime.mount(function()
					local partial = table.create<<unknown>>(scale.size)
					for index = 1, scale.size do
						if index == scale.size // 2 then
							error "zone asset missing"
						end
						partial[index] = Host.Frame { Name = ("partial-%d"):format(index) }
					end
					return Host.Frame(partial)
				end, context.container)
			end)
		end
		dispose()
	end)
end

local function plainSession(context: Context, scale: Scale): State
	local Instance = context.env.Instance
	return session(function(tick: number)
		local made: { Instance } = {}
		local root = Instance.new "Frame"
		table.insert(made, root)
		local rowFrame = Instance.new "Frame"
		rowFrame.Parent = root
		table.insert(made, rowFrame)
		for index = 1, scale.size do
			local node = Instance.new "Frame"
			node.Name = ("row-%d"):format(index)
			node.LayoutOrder = index
			node.Parent = rowFrame
			table.insert(made, node)
		end
		local status = Instance.new "Frame"
		status.Name = "Loading"
		status.Parent = root
		root.Parent = context.container
		status:Destroy()
		local loaded = Instance.new "Frame"
		loaded.Name = "Loaded"
		loaded.Parent = root
		table.insert(made, loaded)

		if tick % 4 == 0 then
			local partial: { Instance } = {}
			local ok = pcall(function()
				local holder = Instance.new "Frame"
				holder.Parent = context.container
				table.insert(partial, holder)
				for index = 1, scale.size do
					if index == scale.size // 2 then
						error "zone asset missing"
					end
					local node = Instance.new "Frame"
					node.Name = ("partial-%d"):format(index)
					node.Parent = holder
					table.insert(partial, node)
				end
			end)
			if not ok then
				Helpers.destroyList(partial)
			end
		end
		Helpers.destroyList(made)
	end)
end

local sessionCycle: Helpers.Scenario = {
	id = "session-cycle",
	title = "Zone and session transitions with failure unwinding",
	what = "One steady frame is a whole session: mount a screen, flip it from loading to loaded, "
		.. "and release it. Every fourth builds a subtree that fails part-way and must leave "
		.. "nothing behind. Measures mount, teardown, and the failure path when it runs.",
	lane = "scene",
	steadyBudgetSeconds = 0.02,
	scales = {
		{ name = "medium", size = 60 },
		{ name = "large", size = 200 },
		{ name = "extreme", size = 500 },
	},
	steadyFrames = 24,
	burstRounds = 4,
	warmup = 2,
	keys = { "Name", "LayoutOrder" },
	cases = { compose = Helpers.compose(composeSession), plain = plainSession },
}

local function fieldTable<T>(scale: Scale, make: (number) -> T): { { T } }
	local objects = table.create<<{ T }>>(scale.objects)
	for object = 1, scale.objects do
		local fields = table.create<<T>>(scale.size)
		for field = 1, scale.size do
			fields[field] = make((object * 1000) + field)
		end
		objects[object] = fields
	end
	return objects
end

local function composeInspector(context: ComposeContext, scale: Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local objects = fieldTable(scale, function(value: number): Helpers.Cell<number>
		return Compose.cell(value)
	end)
	local selection = Compose.cell(1)

	local dispose = runtime.mount(function()
		local controls = table.create<<unknown>>(scale.size)
		for field = 1, scale.size do
			controls[field] = Host.Frame {
				Name = ("field-%d"):format(field),
				Text = function(use: Helpers.Use): string
					local chosen = objects[use(selection)]
					return ("%d"):format(use(chosen[field]))
				end,
				LayoutOrder = field,
			}
		end
		return Host.Frame(controls)
	end, context.container)

	return {
		steady = function(tick)
			objects[selection:peek()][(tick % scale.size) + 1]:set(tick)
		end,
		burst = function(round)
			runtime:batch(function()
				selection:set((round % scale.objects) + 1)
				local chosen = objects[selection:peek()]
				for field = 1, scale.size do
					chosen[field]:set((round * 10000) + field)
				end
			end)
		end,
		teardown = dispose,
	}
end

local function plainInspector(context: Context, scale: Scale): State
	local Instance = context.env.Instance
	local root = Instance.new "Frame"
	local objects = fieldTable(scale, function(value: number): number
		return value
	end)
	local controls = table.create<<Instance>>(scale.size)
	for field = 1, scale.size do
		local node = Instance.new "Frame"
		node.Name = ("field-%d"):format(field)
		node.Text = ("%d"):format(objects[1][field])
		node.LayoutOrder = field
		node.Parent = root
		controls[field] = node
	end
	root.Parent = context.container
	local selection = 1

	return {
		steady = function(tick)
			local field = (tick % scale.size) + 1
			objects[selection][field] = tick
			controls[field].Text = ("%d"):format(tick)
		end,
		burst = function(round)
			selection = (round % scale.objects) + 1
			local chosen = objects[selection]
			for field = 1, scale.size do
				chosen[field] = (round * 10000) + field
				controls[field].Text = ("%d"):format(chosen[field])
			end
		end,
		teardown = function()
			Helpers.destroyList(controls)
			root:Destroy()
		end,
	}
end

local inspector: Helpers.Scenario = {
	id = "inspector",
	title = "Property inspector with multi-object selection",
	what = "Hundreds of controls bound to a selection. The steady frame edits one field; the "
		.. "burst changes the selection, repointing every control, and applies a batched edit.",
	lane = "app",
	steadyBudgetSeconds = 0.001,
	scales = {
		{ name = "medium", size = 150, objects = 20 },
		{ name = "large", size = 400, objects = 50 },
		{ name = "extreme", size = 800, objects = 100 },
	},
	steadyFrames = 90,
	burstRounds = 6,
	warmup = 2,
	keys = { "Name", "Text", "LayoutOrder" },
	cases = { compose = Helpers.compose(composeInspector), plain = plainInspector },
}

return { animatedNavigation = animatedNavigation, sessionCycle = sessionCycle, inspector = inspector }
