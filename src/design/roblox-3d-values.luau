--!strict

local Design = require "./types"
local Fields = require "./roblox-3d-fields"
local Math = require "./math"
local Compose = require "../core"
local UI = require "./ui"
local apply = require "./apply-property"

type Props = { [string]: Design.Resolved }
export type Sequences = {
	numberSequence: ({ { number } }) -> unknown,
	colorSequence: ({ { number } }) -> unknown,
	numberRange: (low: number, high: number) -> unknown,
}
local ZERO: UI.Vector = { X = 0, Y = 0, Z = 0 }

local function vector(value: Design.Literal?, fallback: UI.Vector?): UI.Vector
	if type(value) == "table" then
		local x, y, z = value[1], value[2], value[3]
		if type(x) == "number" and type(y) == "number" and type(z) == "number" then
			return { X = x, Y = y, Z = z }
		end
	end
	return fallback or ZERO
end

local function numbers(value: Design.Literal?, count: number, message: string): { number }
	assert(type(value) == "table" and #value == count, message)
	local result: { number } = {}
	for index = 1, count do
		local component = value[index]
		assert(type(component) == "number", message)
		result[index] = component
	end
	return result
end

local function frameOf(position: UI.Vector, rotation: UI.Vector): { number }
	return Math.multiply(
		Math.frame(position),
		Math.rotation(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z))
	)
end

local function text(value: Design.Literal?): string?
	return if type(value) == "string" then value else nil
end

local function rgb(value: Design.Literal?): { number }?
	if type(value) == "string" and string.match(value, "^#%x%x%x%x%x%x$") then
		return {
			(tonumber(string.sub(value, 2, 3), 16) or 0) / 255,
			(tonumber(string.sub(value, 4, 5), 16) or 0) / 255,
			(tonumber(string.sub(value, 6, 7), 16) or 0) / 255,
		}
	end
	return nil
end

local function pair(value: Design.Literal?): (number?, number?)
	if type(value) ~= "table" then
		return nil, nil
	end
	local low, high = value[1], value[2]
	if type(low) == "number" and type(high) == "number" then
		return low, high
	end
	return nil, nil
end

local function sequence(value: Design.Literal?, color: boolean): { { number } }?
	if type(value) == "string" and color then
		local c = rgb(value)
		return if c then { { 0, c[1], c[2], c[3] }, { 1, c[1], c[2], c[3] } } else nil
	end
	if type(value) == "number" and not color then
		return { { 0, value }, { 1, value } }
	end
	if type(value) ~= "table" then
		return nil
	end
	local points: { { number } } = {}
	for _, point in value do
		if type(point) ~= "table" then
			return nil
		end
		local time, entry = point[1], point[2]
		if type(time) ~= "number" then
			return nil
		end
		if color then
			local c = rgb(entry)
			if c == nil then
				return nil
			end
			points[#points + 1] = { time, c[1], c[2], c[3] }
		elseif type(entry) == "number" then
			points[#points + 1] = { time, entry }
		else
			return nil
		end
	end
	return if #points > 0 then points else nil
end

local function clamped(low: number, high: number): (Design.Literal?) -> unknown
	return function(value: Design.Literal?): unknown
		return if type(value) == "number" then math.clamp(value, low, high) else nil
	end
end

local function create(ui: UI.UI, sequences: Sequences?)
	local function setMany(target: Compose.Node, entries: { [string]: unknown })
		for key, value in entries do
			ui.set(target, key, value)
		end
	end
	local function place(props: Props, set: ({ number }) -> ())
		local position, rotation, transform = ZERO, ZERO, Math.frame(ZERO)
		local function update()
			set(Math.multiply(transform, frameOf(position, rotation)))
		end
		apply(props.position, function(value: Design.Literal?)
			position = vector(value)
			update()
		end)
		apply(props.rotation, function(value: Design.Literal?)
			rotation = vector(value)
			update()
		end)
		apply(props.transform, function(value: Design.Literal?)
			transform = Math.frame(ZERO)
			if type(value) == "table" then
				local rows = if type(value[1]) == "table" then value else { value }
				for _, row in rows do
					assert(type(row) == "table", "A transform needs an operation or twelve numeric CFrame components")
					local pos, angles = row.position, row.angles
					if pos ~= nil or angles ~= nil then
						assert(
							(pos ~= nil) ~= (angles ~= nil) and #row == 0,
							"A transform operation has one position or angles"
						)
						for key in row do
							assert(
								key == (if pos ~= nil then "position" else "angles"),
								"A transform operation has one operand"
							)
						end
						local values =
							numbers(if pos ~= nil then pos else angles, 3, "A transform operation needs three numbers")
						local x, y, z = values[1], values[2], values[3]
						local components = if pos ~= nil
							then Math.frame { X = x, Y = y, Z = z }
							else Math.multiply(
								Math.multiply(Math.rotation(x, 0, 0), Math.rotation(0, y, 0)),
								Math.rotation(0, 0, z)
							)
						transform = Math.multiply(transform, components)
						continue
					end
					transform =
						Math.multiply(transform, numbers(row, 12, "A transform has twelve numeric CFrame components"))
				end
			end
			update()
		end)
		update()
	end
	local function follow(node: Compose.Node, property: string, props: Props)
		place(props, function(frame: { number })
			ui.set(node, property, ui.values.cframe(frame))
		end)
	end
	local function hexColor(value: Design.Literal?): unknown
		if type(value) == "string" and string.match(value, "^#%x%x%x%x%x%x$") then
			return ui.hex(value)
		end
		if type(value) == "table" then
			local rgb = numbers(value, 3, "A color has three RGB channels")
			for key in value do
				assert(key == 1 or key == 2 or key == 3, "A color has three RGB channels")
			end
			return ui.values.color(rgb[1], rgb[2], rgb[3])
		end
		return nil
	end
	local function extent(value: Design.Literal?, fallback: UI.Vector): unknown
		local size = vector(value, fallback)
		return ui.values.vector3(size.X, size.Y, size.Z)
	end
	local converters: { [string]: (value: Design.Literal?) -> unknown } = {
		n = clamped(-math.huge, math.huge),
		positive = clamped(0, math.huge),
		unit = clamped(0, 1),
		reach = clamped(0, 60),
		angle = clamped(0, 180),
		tile = clamped(0.01, math.huge),
		b = function(value: Design.Literal?): unknown
			return value == true
		end,
		s = text,
		text = function(value: Design.Literal?): unknown
			return text(value) or ""
		end,
		alpha = function(value: Design.Literal?): unknown
			return if type(value) == "number" then math.clamp(value, 0, 1) else 0
		end,
		c = hexColor,
		v3 = function(value: Design.Literal?): unknown
			return extent(value, ZERO)
		end,
		extent = function(value: Design.Literal?): unknown
			return extent(value, { X = 4, Y = 1, Z = 4 })
		end,
		v2 = function(value: Design.Literal?): unknown
			local x, y = pair(value)
			return if x and y then ui.values.vector2(x, y) else nil
		end,
		nr = function(value: Design.Literal?): unknown
			local low, high = pair(value)
			return if low and high and sequences then sequences.numberRange(low, high) else nil
		end,
		ns = function(value: Design.Literal?): unknown
			local points = sequence(value, false)
			return if points and sequences then sequences.numberSequence(points) else nil
		end,
		cs = function(value: Design.Literal?): unknown
			local points = sequence(value, true)
			return if points and sequences then sequences.colorSequence(points) else nil
		end,
	}
	local function choice(enum: string, convert: string, value: Design.Literal?): unknown
		local options, name = Fields.choices[enum], text(value)
		if (name == nil and convert ~= "s") or (name and convert == "listed" and not table.find(options, name)) then
			name = options[1]
		end
		return if name then ui.values.enum(enum, name) else nil
	end
	local function bind(node: Compose.Node, props: Props, value: Fields.Spec)
		for key, binding in value.bindings do
			local resolved = props[key]
			if binding.convert == "d" then
				local reference = if resolved then resolved.node else nil
				if reference then
					ui.runtime.scheduler().after(0, function()
						ui.runtime.decorate(node, { [binding.property] = reference })
					end)
				end
				continue
			end
			local enum, name = binding.enum, binding.convert
			apply(resolved, function(literal: Design.Literal?)
				local made = if enum
					then choice(enum, name, literal)
					else assert(converters[name], `{key} has no converter`)(literal)
				if made ~= nil then
					ui.set(node, binding.property, made)
				end
			end)
		end
	end
	local function holding(className: string, children: { unknown }): Compose.Node
		local list: { unknown } = {}
		for _, child in children do
			if child ~= nil then
				list[#list + 1] = child
			end
		end
		return ui.runtime.constructors[className](list)
	end
	local function describe(node: Compose.Node, props: Props)
		apply(props.attributes, function(value: Design.Literal?)
			if type(value) ~= "table" then
				return
			end
			local entries: { [string]: Design.Literal } = {}
			for key, item in value do
				if type(key) == "string" and type(item) ~= "table" then
					entries[key] = item
				end
			end
			ui.runtime.decorate(node, { Attributes = entries })
		end)
	end
	local function body(part: Compose.Node, props: Props)
		ui.set(part, "Anchored", true)
		bind(part, props, Fields.finish)
		bind(part, props, Fields.physics)
		describe(part, props)
		follow(part, "CFrame", props)
	end
	return {
		text = text,
		setMany = setMany,
		place = place,
		follow = follow,
		bind = bind,
		holding = holding,
		describe = describe,
		body = body,
	}
end

export type Values = typeof(create(...))

return { create = create, ZERO = ZERO }
