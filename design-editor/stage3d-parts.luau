--!strict

local Compose = require "../src/core"
local Math = require "../src/design/math"
local UI = require "./ui"

return function(ui: UI.UI)
	local vec3, cframe, enum = ui.values.vector3, ui.values.cframe, ui.values.enum
	local set = require "./chrome"(ui).set
	local UNIT = { X = 1, Y = 1, Z = 1 }

	local function vector3(value: UI.Vector): unknown
		return vec3(value.X, value.Y, value.Z)
	end

	local function helper(
		name: string,
		size: UI.Vector,
		color: unknown,
		transparency: number,
		parent: Compose.Node?
	): Compose.Node
		return set(ui.new "Part", {
			Name = name,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
			Material = enum("Material", "SmoothPlastic"),
			Size = vector3(size),
			Color = color,
			Transparency = transparency,
			Parent = parent,
		})
	end

	local function boundsOf(instance: Compose.Node): (unknown, UI.Vector)
		if ui.isA(instance, "Model") then
			local frame, extent = ui.call(instance, "GetBoundingBox")
			return frame, ui.vector(extent)
		elseif ui.isA(instance, "BasePart") then
			return ui.get(instance, "CFrame"), ui.xyz(instance, "Size")
		end
		return ui.call(instance, "GetPivot"), UNIT
	end

	local function pivotOf(instance: Compose.Node): UI.Vector
		return ui.xyz(ui.call(instance, "GetPivot"), "Position")
	end

	local function eachCorner(instance: Compose.Node, visit: (UI.Vector) -> ())
		local frame, extent = boundsOf(instance)
		local components, origin = ui.components(frame), ui.xyz(frame, "Position")
		for _, x in { -0.5, 0.5 } do
			for _, y in { -0.5, 0.5 } do
				for _, z in { -0.5, 0.5 } do
					visit(
						Math.vadd(
							origin,
							Math.transform(components, { X = extent.X * x, Y = extent.Y * y, Z = extent.Z * z })
						)
					)
				end
			end
		end
	end

	local function translate(instance: Compose.Node, destination: UI.Vector)
		local delta = Math.vsub(destination, pivotOf(instance))
		local targets: { Compose.Node } = if ui.isA(instance, "BasePart")
			then { instance }
			else ui.descendants(instance)
		local changes: { { node: Compose.Node, property: string, frame: { number } } } = {}
		for _, node in targets do
			local part = ui.isA(node, "BasePart")
			if part or ui.isA(node, "Model") then
				local frame = ui.components(if part then ui.get(node, "CFrame") else ui.call(node, "GetPivot"))
				frame[1] += delta.X
				frame[2] += delta.Y
				frame[3] += delta.Z
				changes[#changes + 1] =
					{ node = node, property = if part then "CFrame" else "WorldPivot", frame = frame }
			end
		end
		if ui.isA(instance, "Model") then
			local pivot = ui.components(ui.call(instance, "GetPivot"))
			pivot[1], pivot[2], pivot[3] = destination.X, destination.Y, destination.Z
			changes[#changes + 1] = { node = instance, property = "WorldPivot", frame = pivot }
		end
		for _, change in changes do
			ui.set(change.node, change.property, cframe(change.frame))
		end
	end

	return {
		unit = UNIT,
		vector3 = vector3,
		helper = helper,
		boundsOf = boundsOf,
		pivotOf = pivotOf,
		eachCorner = eachCorner,
		translate = translate,
	}
end
