--!strict

local Helpers = require "../helpers"

export type Entity = {
	id: number,
	name: string,
	category: number,
	group: number,
	level: number,
	maximum: number,
	state: number,
	status: number,
	distance: number,
	visible: boolean,
}

export type Change = {
	index: number,
	level: number,
	state: number,
	status: number,
}

export type Visibility = {
	index: number,
	visible: boolean,
	distance: number,
}

export type Identity = {
	kind: string,
	index: number,
	value: number,
}

export type Tick = {
	snapshot: number,
	changes: { Change },
	visibility: { Visibility },
	identity: { Identity },
	floatingText: number,
	primary: number,
	secondary: number,
	tertiary: number,
}

local FIRST = {
	"Ash",
	"Bram",
	"Cael",
	"Dara",
	"Eryn",
	"Fell",
	"Gale",
	"Hale",
	"Isolde",
	"Jorn",
	"Kest",
	"Lyre",
	"Mor",
	"Nyx",
	"Orin",
	"Pell",
}
local LAST =
	{ "Barrow", "Crest", "Dune", "Ember", "Fallow", "Grove", "Harrow", "Ives", "Kiln", "Lock", "Marsh", "Nettle" }

local entities = Helpers.cached(function(count: number): { Entity }
	local next = Helpers.sequence(20260901)
	local made = table.create<<Entity>>(count)
	for index = 1, count do
		local first = FIRST[math.floor(next() * #FIRST) + 1]
		local last = LAST[math.floor(next() * #LAST) + 1]
		local maximum = 1000 + math.floor(next() * 8) * 250
		made[index] = {
			id = index,
			name = ("%s %s %d"):format(first, last, index),
			category = if index % 2 == 0 then 1 else 2,
			group = ((index - 1) // 5) + 1,
			level = maximum,
			maximum = maximum,
			state = 1,
			status = 0,
			distance = math.floor(next() * 400),
			visible = next() < 0.55,
		}
	end
	return made
end)

export type Options = {
	count: number,
	frames: number,
	snapshotHz: number,
	renderHz: number,
	churnLow: number,
	churnHigh: number,
	burstEvery: number?,
	identityEvery: number?,
	identityFraction: number?,
	sweepEvery: number?,
}

local function generate(options: Options): { Tick }
	local next = Helpers.sequence(19831107)
	local count = options.count
	local ticks = table.create<<Tick>>(options.frames)
	local burstEvery, sweepEvery = options.burstEvery or 0, options.sweepEvery or 0
	local identityEvery, identityFraction = options.identityEvery or 0, options.identityFraction or 0
	local framesPerSnapshot = math.max(1, math.floor(options.renderHz / options.snapshotHz))
	local snapshot, cursor = 0, 0

	for frame = 1, options.frames do
		local changes: { Change } = {}
		local visibility: { Visibility } = {}
		local identity: { Identity } = {}
		local floatingText = 0
		local burst = burstEvery > 0 and frame % burstEvery == 0
		local carries = frame % framesPerSnapshot == 0

		if carries then
			snapshot += 1
		end

		if burst then
			for index = 1, count do
				local roll = next()
				table.insert(changes, {
					index = index,
					level = math.floor(next() * 400),
					state = if roll < 0.12 then 0 elseif roll < 0.20 then 2 else 1,
					status = math.floor(next() * 256),
				})
			end
			floatingText = math.min(count, 240)
		elseif carries then
			local fraction = options.churnLow + next() * (options.churnHigh - options.churnLow)
			local changed = math.max(1, math.floor(count * fraction))
			for _ = 1, changed do
				cursor = (cursor % count) + 1
				local roll = next()
				table.insert(changes, {
					index = cursor,
					level = math.floor(next() * 1000),
					state = if roll < 0.02 then 0 else 1,
					status = if roll < 0.25 then math.floor(next() * 256) else 0,
				})
			end
			floatingText = math.min(changed, 48)
		end

		if sweepEvery > 0 and frame % sweepEvery == 0 then
			local band = math.max(1, count // 4)
			for offset = 1, band do
				local index = ((frame * 7 + offset) % count) + 1
				table.insert(visibility, {
					index = index,
					visible = next() < 0.5,
					distance = math.floor(next() * 400),
				})
			end
		end

		if identityEvery > 0 and frame % identityEvery == 0 then
			local edits = math.max(1, math.floor(count * identityFraction))
			for offset = 1, edits do
				local index = ((frame * 13 + offset) % count) + 1
				local roll = next()
				local value = math.floor(next() * 8) + 1
				local kind = if roll < 0.2
					then "leave"
					elseif roll < 0.4 then "join"
					elseif roll < 0.55 then "death"
					elseif roll < 0.7 then "rez"
					elseif roll < 0.85 then "category"
					else "group"
				if kind == "category" then
					value = if value % 2 == 0 then 1 else 2
				end
				table.insert(identity, { kind = kind, index = index, value = value })
			end
		end

		ticks[frame] = {
			snapshot = snapshot,
			changes = changes,
			visibility = visibility,
			identity = identity,
			floatingText = floatingText,
			primary = ((frame * 3) % count) + 1,
			secondary = ((frame * 5) % count) + 1,
			tertiary = ((frame * 11) % count) + 1,
		}
	end

	return ticks
end

local steadyTraces = Helpers.cached(function(count: number): { Tick }
	return generate {
		count = count,
		frames = 900,
		snapshotHz = 20,
		renderHz = 60,
		churnLow = 0.05,
		churnHigh = 0.20,
		sweepEvery = 30,
	}
end)

local burstTraces = Helpers.cached(function(count: number): { Tick }
	return generate {
		count = count,
		frames = 16,
		snapshotHz = 20,
		renderHz = 60,
		churnLow = 0.05,
		churnHigh = 0.20,
		burstEvery = 1,
	}
end)

local function steady(count: number, frame: number): Tick
	local trace = steadyTraces(count)
	return trace[((frame - 1) % #trace) + 1]
end

local function burst(count: number, round: number): Tick
	local trace = burstTraces(count)
	return trace[((round - 1) % #trace) + 1]
end

local EFFECTS = { "amber", "azure", "coral", "dune", "ember", "frost", "jade", "onyx" }

local function effectsOf(status: number): string
	if status == 0 then
		return ""
	end
	local parts: { string } = {}
	for bit = 1, 8 do
		if bit32.band(status, bit32.lshift(1, bit - 1)) ~= 0 then
			table.insert(parts, EFFECTS[bit])
		end
	end
	return table.concat(parts, ",")
end

local function tierOf(distance: number): number
	return if distance < 80 then 1 elseif distance < 220 then 2 else 3
end

return {
	entities = entities,
	generate = generate,
	steady = steady,
	burst = burst,
	effectsOf = effectsOf,
	tierOf = tierOf,
}
