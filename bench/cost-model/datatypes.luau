--!strict

local Engine = require "../../src/roblox/engine"

type Vector3 = { X: number, Y: number, Z: number, Magnitude: number }
type Datatype = { name: string, __eq: unknown, __tostring: unknown }

local function sameFields(left: { [string]: unknown }, right: { [string]: unknown }): boolean
	for key, value in left do
		if key ~= "__datatype" and right[key] ~= value then
			return false
		end
	end
	return true
end

local function datatype(name: string): Datatype
	return {
		name = name,
		__eq = sameFields,
		__tostring = function(): string
			return name
		end,
	}
end

local function decorate(meta: Datatype, fields: { __datatype: string? })
	fields.__datatype = meta.name
	setmetatable(fields, meta)
end

local function tagged<T>(meta: Datatype, fields: T & { __datatype: string? }): T
	decorate(meta, fields)
	return fields
end

local VECTOR2, VECTOR3, COLOR3 = datatype "Vector2", datatype "Vector3", datatype "Color3"
local UDIM, UDIM2, CFRAME = datatype "UDim", datatype "UDim2", datatype "CFrame"

local function vector2(x: number, y: number): { X: number, Y: number, Magnitude: number }
	return tagged(VECTOR2, { X = x, Y = y, Magnitude = math.sqrt(x * x + y * y) })
end

local function vector3(x: number, y: number, z: number): Vector3
	return tagged(VECTOR3, { X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) })
end

local function color3(r: number, g: number, b: number): { R: number, G: number, B: number }
	return tagged(COLOR3, { R = r, G = g, B = b })
end

local function udim(scale: number, offset: number): { Scale: number, Offset: number }
	return tagged(UDIM, { Scale = scale, Offset = offset })
end

local function udim2(xScale: number, xOffset: number, yScale: number, yOffset: number)
	return tagged(UDIM2, { X = udim(xScale, xOffset), Y = udim(yScale, yOffset) })
end

local function cframe(position: Engine.Vector3): Engine.CFrame
	local x, y, z = position.X, position.Y, position.Z
	return tagged(CFRAME, {
		Position = vector3(x, y, z),
		GetComponents = function(_self: Engine.CFrame): ...number
			return x, y, z, 1, 0, 0, 0, 1, 0, 0, 0, 1
		end,
	})
end

return {
	vector2 = vector2,
	vector3 = vector3,
	color3 = color3,
	udim = udim,
	udim2 = udim2,
	cframe = cframe,
}
