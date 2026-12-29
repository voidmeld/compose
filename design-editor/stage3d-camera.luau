--!strict

local Compose = require "../src/core"
local Marquee = require "./marquee"
local Math = require "../src/design/math"
local UI = require "./ui"

local MAX_DISTANCE = 5000

export type Preset = "fit" | "eye-height" | "approach-20" | "close-up" | "top-down"
export type Target = { world: Compose.Node, camera: Compose.Node, eyeHeight: number? }
export type CameraState = {
	preset: string,
	yaw: number,
	pitch: number,
	distance: number,
	focus: UI.Vector,
	frame: { number },
	fieldOfView: number,
}
local PRESETS: { Preset } = { "fit", "eye-height", "approach-20", "close-up", "top-down" }

local function asPreset(name: string): Preset?
	for _, preset in PRESETS do
		if preset == name then
			return preset
		end
	end
	return nil
end

local function create(
	ui: UI.UI,
	viewport: Compose.Node,
	camera: Compose.Node,
	target: Target?,
	rootNode: () -> Compose.Node?
)
	local Chrome, parts = require "./chrome"(ui), require "./stage3d-parts"(ui)
	local set, cframe = Chrome.set, ui.values.cframe
	local yaw, pitch, distance, focus = math.rad(35), math.rad(-28), 28, { X = 0, Y = 1, Z = 0 }
	local zoom = Compose.cell(1)
	local preset = Compose.cell "fit"
	local function dimensions(): (UI.Point, UI.Point)
		return if target then ui.xy(camera, "ViewportSize") else ui.xy(viewport, "AbsoluteSize"),
			if target then { X = 0, Y = 0 } else ui.xy(viewport, "AbsolutePosition")
	end
	local function halfTangent(): number
		return math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
	end
	local function aim()
		local frame = Math.multiply(
			Math.multiply(Math.frame(focus), Math.rotation(pitch, yaw, 0)),
			Math.frame { X = 0, Y = 0, Z = distance }
		)
		if target then
			local size = dimensions()
			local center =
				Math.add(ui.xy(viewport, "AbsolutePosition"), Math.scale(ui.xy(viewport, "AbsoluteSize"), 0.5))
			local tangent, tall = halfTangent(), math.max(size.Y, 1)
			frame = Math.multiply(
				frame,
				Math.frame {
					X = (1 - center.X * 2 / math.max(size.X, 1)) * distance * tangent * size.X / tall,
					Y = (center.Y * 2 / tall - 1) * distance * tangent,
					Z = 0,
				}
			)
		end
		set(camera, { CFrame = cframe(frame), Focus = cframe(Math.frame(focus)) })
		zoom:set(28 / distance)
	end
	local function setCamera(chosen: Preset)
		assert(
			asPreset(chosen) ~= nil,
			"Unknown Camera preset; choose fit, eye-height, approach-20, close-up or top-down"
		)
		local instance = rootNode()
		if instance then
			local frame, size = parts.boundsOf(instance)
			focus = ui.xyz(frame, "Position")
			local viewportSize, fullSize = ui.xy(viewport, "AbsoluteSize"), dimensions()
			local tangent = halfTangent()
			local vertical = math.atan(tangent * viewportSize.Y / math.max(1, fullSize.Y))
			local horizontal = math.atan(tangent * viewportSize.X / math.max(1, fullSize.Y))
			distance =
				math.clamp(Math.magnitude(size) * 0.575 / math.sin(math.min(vertical, horizontal)), 6, MAX_DISTANCE)
			yaw, pitch = math.rad(35), math.rad(-28)
			if chosen == "eye-height" or chosen == "approach-20" then
				focus.Y += -size.Y / 2 + (if target then target.eyeHeight or 5.5 else 5.5)
				yaw, pitch = 0, 0
				distance = size.Z / 2 + (if chosen == "approach-20" then 20 else 8)
			elseif chosen == "close-up" then
				distance = math.max(2, distance * 0.55)
			elseif chosen == "top-down" then
				yaw, pitch = 0, math.rad(-90)
			end
		end
		preset:set(chosen)
		aim()
	end
	aim()
	return {
		zoom = zoom,
		preset = preset,
		ray = function(point: UI.Point): (UI.Vector, UI.Vector)
			local size, origin = dimensions()
			local local2 = Math.sub(point, origin)
			local ndc = { X = local2.X / math.max(size.X, 1) * 2 - 1, Y = 1 - local2.Y / math.max(size.Y, 1) * 2 }
			local tanY = halfTangent()
			local tanX = tanY * size.X / math.max(size.Y, 1)
			local camFrame = ui.get(camera, "CFrame")
			return ui.xyz(camFrame, "Position"),
				Math.unit(Math.transform(ui.components(camFrame), { X = ndc.X * tanX, Y = ndc.Y * tanY, Z = -1 }))
		end,
		projectedBounds = function(instance: Compose.Node): Marquee.Bounds?
			local size, at = dimensions()
			local tanY = halfTangent()
			local tanX = tanY * size.X / math.max(size.Y, 1)
			local camFrame = ui.get(camera, "CFrame")
			local bounds: Marquee.Bounds =
				{ left = math.huge, top = math.huge, right = -math.huge, bottom = -math.huge }
			parts.eachCorner(instance, function(corner: UI.Vector)
				local localPoint = ui.vector(ui.call(camFrame, "PointToObjectSpace", parts.vector3(corner)))
				if localPoint.Z < -0.01 then
					local px = at.X + (localPoint.X / -localPoint.Z / tanX + 1) * size.X / 2
					local py = at.Y + (1 - localPoint.Y / -localPoint.Z / tanY) * size.Y / 2
					bounds.left, bounds.top = math.min(bounds.left, px), math.min(bounds.top, py)
					bounds.right, bounds.bottom = math.max(bounds.right, px), math.max(bounds.bottom, py)
				end
			end)
			return if bounds.left < math.huge then bounds else nil
		end,
		setCamera = setCamera,
		orbit = function(yawDegrees: number, pitchDegrees: number)
			Chrome.finitePair(yawDegrees, pitchDegrees, "Orbit requires finite angles in degrees")
			yaw, pitch = math.rad(yawDegrees), math.rad(math.clamp(pitchDegrees, -89, 89))
			preset:set "orbit"
			aim()
		end,
		zoomTo = function(scale: number, _around: UI.Point?)
			assert(scale > 0 and scale < math.huge, "Zoom requires a finite positive scale")
			distance = math.clamp(28 / math.max(scale, 0.005), 2, MAX_DISTANCE)
			preset:set "custom"
			aim()
		end,
		pan = function(offset: UI.Point)
			Chrome.finitePair(offset.X, offset.Y, "Pan requires finite pixel offsets")
			preset:set "custom"
			local fullSize = dimensions()
			local scale = distance * 2 * halfTangent() / math.max(fullSize.Y, 1)
			local frame = ui.get(camera, "CFrame")
			focus = Math.vadd(
				focus,
				Math.vadd(
					Math.vscale(ui.xyz(frame, "RightVector"), -offset.X * scale),
					Math.vscale(ui.xyz(frame, "UpVector"), offset.Y * scale)
				)
			)
			aim()
		end,
		wheel = function(input: Compose.Node)
			preset:set "custom"
			distance =
				math.clamp(distance * (if ui.xyz(input, "Position").Z > 0 then 0.87 else 1 / 0.87), 2, MAX_DISTANCE)
			aim()
		end,
		drag = function(delta: UI.Point)
			preset:set "orbit"
			yaw -= delta.X * 0.008
			pitch = math.clamp(pitch - delta.Y * 0.008, math.rad(-88), math.rad(88))
			aim()
		end,
		reframe = function()
			local chosen = asPreset(preset:peek())
			if chosen then
				setCamera(chosen)
			else
				aim()
			end
		end,
		readCamera = function(): CameraState
			return {
				preset = preset:peek(),
				yaw = math.deg(yaw),
				pitch = math.deg(pitch),
				distance = distance,
				focus = table.clone(focus),
				frame = ui.components(ui.get(camera, "CFrame")),
				fieldOfView = ui.number(camera, "FieldOfView"),
			}
		end,
	}
end

return { presets = PRESETS, asPreset = asPreset, create = create }
