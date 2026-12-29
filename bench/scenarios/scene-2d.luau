--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"

type Use = Helpers.Use
type Instance = Helpers.Instance
type State = Helpers.ScenarioState

local TILES = 96
local EFFECTS = 24
local PARTICLES = 32
local VISIBLE = 120
local WORLD = 4000

type Entity = {
	id: number,
	kind: string,
	x: number,
	y: number,
	depth: number,
	facing: number,
	level: number,
	group: number,
}

local population = Helpers.cached(function(count: number): { Entity }
	local next = Helpers.sequence(20260215)
	local made = table.create<<Entity>>(count)
	for index = 1, count do
		made[index] = {
			id = index,
			kind = if next() < 0.75 then "mover" else "fixed",
			x = math.floor(next() * WORLD),
			y = math.floor(next() * WORLD),
			depth = index % 8,
			facing = math.floor(next() * 8),
			level = math.floor(next() * 100) + 1,
			group = (index % 3) + 1,
		}
	end
	return made
end)

local function cameraAt(frame: number): (number, number)
	local angle = frame * 0.021
	return WORLD / 2 + math.cos(angle) * 1200, WORLD / 2 + math.sin(angle) * 900
end

local function within(entity: Entity, cx: number, cy: number, radius: number): boolean
	local dx, dy = entity.x - cx, entity.y - cy
	return dx * dx + dy * dy <= radius * radius
end

local function visibleAt(all: { Entity }, cx: number, cy: number): { Entity }
	local found: { Entity } = {}
	local radius = 700
	for _, entity in all do
		if within(entity, cx, cy, radius) then
			table.insert(found, entity)
			if #found >= VISIBLE then
				break
			end
		end
	end
	table.sort(found, function(left: Entity, right: Entity): boolean
		if left.depth ~= right.depth then
			return left.depth < right.depth
		end
		return left.id < right.id
	end)
	return found
end

local function spriteOf(entity: Entity, facing: number): string
	return ("%s-%d-%d"):format(entity.kind, entity.group, facing)
end

local function levelAt(entity: Entity, frame: number): number
	if (entity.id + frame) % 11 == 0 then
		return (entity.level + frame) % 100 + 1
	end
	return entity.level
end

local function facingAt(entity: Entity, order: number, frame: number): number
	if (entity.id + frame) % 29 == 0 then
		return (entity.facing + order) % 8
	end
	return entity.facing
end

local function particleAt(slot: number, frame: number): (number, number, boolean)
	local age = (frame + slot * 7) % 40
	local alive = age < 24
	return slot * 37 + age * 11, slot * 23 + age * 5, alive
end

local function composeCase(context: Helpers.ComposeContext, scale: Helpers.Scale): State
	local runtime = context.runtime
	local Host = runtime.constructors
	local all = population(scale.size)

	local positions = table.create<<Helpers.Cell<number>>>(#all)
	local levels = table.create<<Helpers.Cell<number>>>(#all)
	local facings = table.create<<Helpers.Cell<number>>>(#all)
	for index, entity in all do
		positions[index] = Compose.cell(entity.x * 8192 + entity.y)
		levels[index] = Compose.cell(entity.level)
		facings[index] = Compose.cell(entity.facing)
	end
	local visible = Compose.cell(visibleAt(all, cameraAt(0)))
	local shotPositions, shotsAlive = Helpers.cellArray(PARTICLES, 0), Helpers.cellArray(PARTICLES, false)
	local effects = Helpers.cellArray(EFFECTS, false)
	local score, wave = Compose.cell(0), Compose.cell(1)
	local peakPending = 0

	local function images(name: string, count: number, build: (index: number) -> Compose.Props)
		local nodes = table.create<<unknown>>(count)
		for index = 1, count do
			local props = build(index)
			props.LayoutOrder = index
			nodes[index] = Host.ImageLabel(props)
		end
		return Host.Frame(Helpers.namedGroup(name, nodes))
	end

	local dispose = runtime.mount(function()
		return Host.Frame {
			Name = "Scene",
			images("Terrain", TILES, function(index)
				return { Name = ("Tile%d"):format(index), Image = ("terrain-%d"):format(index % 6) }
			end),
			Host.Frame {
				Name = "Entities",
				Compose.keyed {
					from = function(use)
						return use(visible)
					end,
					render = function(value: Helpers.Readable<Entity>, index)
						local entity = value:peek()
						local facing = facings[entity.id]
						return Host.ImageLabel {
							Name = ("Sprite%d"):format(entity.id),
							Image = function(use: Use): string
								return spriteOf(use(value), use(facing))
							end,
							Position = positions[entity.id],
							Level = levels[entity.id],
							Depth = entity.depth,
							LayoutOrder = function(use)
								return use(index)
							end,
						}
					end,
					key = function(entity)
						return entity.id
					end,
				},
			},
			images("Particles", PARTICLES, function(index)
				return {
					Name = ("Shot%d"):format(index),
					Image = "shot",
					Position = shotPositions[index],
					Visible = shotsAlive[index],
				}
			end),
			images("Effects", EFFECTS, function(index)
				return { Name = ("Effect%d"):format(index), Image = "burst", Visible = effects[index] }
			end),
			Host.Frame {
				Name = "Overlay",
				Host.TextLabel {
					Name = "Score",
					Text = function(use)
						return ("%d"):format(use(score))
					end,
				},
				Host.TextLabel {
					Name = "Wave",
					Text = function(use)
						return ("wave %d"):format(use(wave))
					end,
				},
			},
		}
	end, context.container)

	return {
		steady = function(frame)
			runtime:batch(function()
				local shown = visibleAt(all, cameraAt(frame))
				for order, entity in shown do
					local moved = entity.x + frame % 17
					positions[entity.id]:set(moved * 8192 + entity.y + frame % 13)
					levels[entity.id]:set(levelAt(entity, frame))
					facings[entity.id]:set(facingAt(entity, order, frame))
				end
				visible:set(shown)
				for index = 1, PARTICLES do
					local x, y, alive = particleAt(index, frame)
					shotPositions[index]:set(x * 8192 + y)
					shotsAlive[index]:set(alive)
				end
				for index = 1, EFFECTS do
					effects[index]:set((frame + index) % 9 < 3)
				end
				score:set(frame * 7)
				wave:set((frame // 120) + 1)
			end)
			peakPending = math.max(peakPending, runtime:pending())
		end,
		burst = function(round)
			runtime:batch(function()
				local shown = visibleAt(all, cameraAt(round * 733))
				for _, entity in shown do
					positions[entity.id]:set(entity.x * 8192 + entity.y + round)
					levels[entity.id]:set(entity.level)
					facings[entity.id]:set(entity.facing)
				end
				visible:set(shown)
				for index = 1, EFFECTS do
					effects[index]:set(true)
				end
				wave:set(round + 100)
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
	local all = population(scale.size)
	local root = new("Frame", context.container, { Name = "Scene" })

	local terrain = new("Frame", root, { Name = "Terrain" })
	for index = 1, TILES do
		new("ImageLabel", terrain, {
			Name = ("Tile%d"):format(index),
			Image = ("terrain-%d"):format(index % 6),
			LayoutOrder = index,
		})
	end

	local entityParent = new("Frame", root, { Name = "Entities" })
	local shotParent = new("Frame", root, { Name = "Particles" })
	local shots = table.create<<Instance>>(PARTICLES)
	for index = 1, PARTICLES do
		local x, y, alive = particleAt(index, 0)
		shots[index] = new("ImageLabel", shotParent, {
			Name = ("Shot%d"):format(index),
			Image = "shot",
			LayoutOrder = index,
			Position = x * 8192 + y,
			Visible = alive,
		})
	end

	local effectParent = new("Frame", root, { Name = "Effects" })
	local effects = table.create<<Instance>>(EFFECTS)
	for index = 1, EFFECTS do
		effects[index] = new("ImageLabel", effectParent, {
			Name = ("Effect%d"):format(index),
			Image = "burst",
			LayoutOrder = index,
			Visible = false,
		})
	end

	local overlay = new("Frame", root, { Name = "Overlay" })
	local scoreNode = new("TextLabel", overlay, { Name = "Score", Text = "0" })
	local waveNode = new("TextLabel", overlay, { Name = "Wave", Text = "wave 1" })
	local sprites: { [number]: Instance } = {}

	local function draw(at: number, offset: number, frame: number?)
		local shown = visibleAt(all, cameraAt(at))
		local wanted: { [number]: true } = {}
		for _, entity in shown do
			wanted[entity.id] = true
		end
		for id, node in sprites do
			if wanted[id] == nil then
				node:Destroy()
				sprites[id] = nil
			end
		end
		for order, entity in shown do
			local node = sprites[entity.id]
			if node == nil then
				node = Instance.new "ImageLabel"
				node.Name = ("Sprite%d"):format(entity.id)
				node.Depth = entity.depth
				node.Parent = entityParent
				sprites[entity.id] = node
			end
			node.Image = spriteOf(entity, if frame then facingAt(entity, order, frame) else entity.facing)
			node.Position = entity.x * 8192 + entity.y + offset
			node.Level = if frame then levelAt(entity, frame) else entity.level
			node.LayoutOrder = order
		end
	end
	draw(0, 0)

	return {
		steady = function(frame)
			draw(frame, (frame % 17) * 8192 + frame % 13, frame)
			for index = 1, PARTICLES do
				local x, y, alive = particleAt(index, frame)
				shots[index].Position = x * 8192 + y
				shots[index].Visible = alive
			end
			for index = 1, EFFECTS do
				effects[index].Visible = (frame + index) % 9 < 3
			end
			scoreNode.Text = ("%d"):format(frame * 7)
			waveNode.Text = ("wave %d"):format((frame // 120) + 1)
		end,
		burst = function(round)
			draw(round * 733, round)
			for index = 1, EFFECTS do
				effects[index].Visible = true
			end
			waveNode.Text = ("wave %d"):format(round + 100)
		end,
		teardown = function()
			Helpers.destroyMap(sprites)
			Helpers.destroyList(made)
		end,
	}
end

local scene2d: Helpers.Scenario = {
	id = "scene-2d",
	title = "A complete 2D scene, culled to a moving camera",
	what = "Terrain, a large logical population culled to 120 visible sprites, particles spawning "
		.. "and despawning, a bounded effect pool and a overlay layer, driven by a fixed camera "
		.. "circuit. A whole 2D scene as one composition.",
	lane = "scene",
	steadyBudgetSeconds = 0.0012,
	scales = {
		{ name = "medium", size = 1000 },
		{ name = "large", size = 5000 },
		{ name = "extreme", size = 20000 },
	},
	steadyFrames = 180,
	burstRounds = 8,
	warmup = 2,
	keys = { "Name", "Image", "Position", "Depth", "Level", "Visible", "Text", "LayoutOrder" },
	sortBy = "LayoutOrder",
	cases = { compose = Helpers.compose(composeCase), plain = plainCase },
}

return scene2d
