--!strict

local UI = require "./ui"
local Environment = require "./environment"
local Math = require "./math"

local Compose = require "../core"
local Design = require "./types"
local Patterns = require "./patterns"

type Resolved = Design.Resolved
type Props = { [string]: Resolved }
type Convert =
	"number"
	| "boolean"
	| "string"
	| "color"
	| "vector2"
	| "vector3"
	| "range"
	| "numberSequence"
	| "colorSequence"
	| "unit"
	| "nonNegative"
	| "tile"
	| "reach"
	| "angle"
type Binding = { property: string, convert: Convert, enum: string? }
type Bindings = { [string]: Binding }
type Build = (props: Props, children: { unknown }, name: string) -> unknown
export type Sequences = {
	numberSequence: ({ { number } }) -> unknown,
	colorSequence: ({ { number } }) -> unknown,
	numberRange: (low: number, high: number) -> unknown,
}

local MATERIALS = {
	"SmoothPlastic",
	"Plastic",
	"Neon",
	"Glass",
	"Metal",
	"CorrodedMetal",
	"Wood",
	"WoodPlanks",
	"Concrete",
	"Cobblestone",
	"Rock",
	"Slate",
	"Basalt",
	"Limestone",
	"Grass",
	"Ground",
	"Mud",
	"Fabric",
	"ForceField",
	"Asphalt",
	"Brick",
	"Cardboard",
	"Carpet",
	"CeramicTiles",
	"ClayRoofTiles",
	"CrackedLava",
	"DiamondPlate",
	"Foil",
	"Glacier",
	"Granite",
	"Ice",
	"LeafyGrass",
	"Leather",
	"Marble",
	"Pavement",
	"Pebble",
	"Plaster",
	"RoofShingles",
	"Rubber",
	"Salt",
	"Sand",
	"Sandstone",
	"Snow",
}
local MATERIAL_NAMES: { [string]: boolean } = {}
for _, name in MATERIALS do
	MATERIAL_NAMES[name] = true
end
local SHAPES = { "Block", "Ball", "Cylinder", "Wedge", "CornerWedge" }
local FACES = { "Front", "Back", "Top", "Bottom", "Left", "Right" }
local STREAMING = { "Default", "Atomic", "Persistent", "PersistentPerPlayer" }
local FIDELITY = { "Default", "Box", "Hull", "PreciseConvexDecomposition" }
local RENDER_FIDELITY = { "Automatic", "Precise", "Performance" }
local EMITTER_SHAPES = { "Box", "Sphere", "Cylinder", "Disc" }
local EMITTER_STYLES = { "Volume", "Surface" }
local EMITTER_ORIENTATIONS = { "FacingCamera", "FacingCameraWorldUp", "VelocityParallel", "VelocityPerpendicular" }
local ALPHA_MODES = { "Overlay", "Transparency", "Opaque", "TintMask" }
local MAPS = {
	{ "colorMap", "ColorMap" },
	{ "normalMap", "NormalMap" },
	{ "roughnessMap", "RoughnessMap" },
	{ "metalnessMap", "MetalnessMap" },
}

local placement: { [string]: Design.Field } = {
	position = { type = "vector3", group = "Transform", order = 1 },
	rotation = { type = "vector3", group = "Transform", order = 2 },
	transform = { type = "value", group = "Transform", order = 3, advanced = true },
}

local function with(base: { [string]: Design.Field }, extra: { [string]: Design.Field }): { [string]: Design.Field }
	local fields = table.clone(base)
	for key, field in extra do
		fields[key] = field
	end
	return fields
end

local function field(kind: Design.FieldType, group: string, order: number, options: { string }?): Design.Field
	return { type = kind, group = group, order = order, options = options }
end

local physics: { [string]: Design.Field } = {
	archivable = field("boolean", "Physics", 7),
	canCollide = { type = "boolean", group = "Physics", order = 1, default = true },
	canQuery = { type = "boolean", group = "Physics", order = 2, default = true },
	canTouch = { type = "boolean", group = "Physics", order = 3, default = true },
	castShadow = { type = "boolean", group = "Physics", order = 4, default = true },
	anchored = { type = "boolean", group = "Physics", order = 5, default = true },
	massless = { type = "boolean", group = "Physics", order = 6, default = false },
}

local attributes: { [string]: Design.Field } = {
	attributes = { type = "value", group = "Attributes", order = 1, advanced = true },
}

local physicsBindings: Bindings = {
	archivable = { property = "Archivable", convert = "boolean" },
	canCollide = { property = "CanCollide", convert = "boolean" },
	canQuery = { property = "CanQuery", convert = "boolean" },
	canTouch = { property = "CanTouch", convert = "boolean" },
	castShadow = { property = "CastShadow", convert = "boolean" },
	anchored = { property = "Anchored", convert = "boolean" },
	massless = { property = "Massless", convert = "boolean" },
}

local surface: { [string]: Design.Field } = {
	reflectance = field("number", "Surface", 7),
	color = field("color", "Surface", 1),
	material = field("choice", "Surface", 2, MATERIALS),
	transparency = field("number", "Surface", 3),
	materialVariant = field("string", "Surface", 4),
	topSurface = {
		type = "choice",
		group = "Surface",
		order = 5,
		options = {
			"Smooth",
			"Glue",
			"Weld",
			"Studs",
			"Inlet",
			"Universal",
			"Hinge",
			"Motor",
			"SteppingMotor",
			"SmoothNoOutlines",
		},
		advanced = true,
	},
	bottomSurface = {
		type = "choice",
		group = "Surface",
		order = 6,
		options = {
			"Smooth",
			"Glue",
			"Weld",
			"Studs",
			"Inlet",
			"Universal",
			"Hinge",
			"Motor",
			"SteppingMotor",
			"SmoothNoOutlines",
		},
		advanced = true,
	},
}

local function light(extra: { [string]: Design.Field }): Design.Kind
	local fields = with({
		color = field("color", "Light", 1),
		brightness = field("number", "Light", 2),
		range = field("number", "Light", 3),
		shadows = field("boolean", "Light", 4),
		enabled = { type = "boolean", group = "Light", order = 7, default = true },
	}, extra)
	local defaults: { [string]: Design.Literal } = { color = "#FFE8C2", brightness = 1, range = 12 }
	return {
		fields = fields,
		defaults = defaults,
		children = "none",
		category = "Light",
		call = "",
		build = function(): unknown
			error "schema only"
		end,
	}
end

local function surfaceImage(extra: { [string]: Design.Field }): Design.Kind
	local fields = with({
		image = field("string", "Image", 1),
		face = field("choice", "Image", 2, FACES),
		color = field("color", "Image", 3),
		transparency = field("number", "Image", 4),
	}, extra)
	local defaults: { [string]: Design.Literal } = { face = "Front" }
	return {
		fields = fields,
		defaults = defaults,
		children = "none",
		category = "Surface",
		call = "",
		build = function(): unknown
			error "schema only"
		end,
	}
end

local function scalar(
	category: string,
	fields: { [string]: Design.Field },
	children: index<Design.Kind, "children">?
): Design.Kind
	return {
		fields = fields,
		children = children or "none",
		category = category,
		call = "",
		build = function(): unknown
			error "schema only"
		end,
	}
end

local partDefaults: { [string]: Design.Literal } = {
	size = { 4, 1, 4 },
	position = { 0, 0.5, 0 },
	color = "#A3A2A5",
	material = "SmoothPlastic",
}

local seatDefaults: { [string]: Design.Literal } = {
	size = { 2, 1, 2 },
	position = { 0, 0.5, 0 },
	color = "#A3A2A5",
	material = "SmoothPlastic",
}

local function kinds(): { [string]: Design.Kind }
	return {
		Pattern = {
			fields = {
				mode = field("choice", "Pattern", 1, { "linear", "grid", "radial" }),
				count = field("number", "Pattern", 2),
				columns = field("number", "Pattern", 3),
				rows = field("number", "Pattern", 4),
				radius = field("number", "Pattern", 5),
				phase = { type = "number", group = "Pattern", order = 15, advanced = true },
				extent = field("vector3", "Pattern", 6),
				spacing = field("vector3", "Pattern", 7),
				position = field("vector3", "Transform", 1),
				rotation = field("vector3", "Transform", 2),
				size = field("vector3", "Geometry", 1),
				color = field("color", "Surface", 1),
				namePattern = field("string", "Pattern", 8),
				indexOrigin = field("number", "Pattern", 9),
				variantBy = field("choice", "Pattern", 10, { "index", "sum" }),
				variants = { type = "value", group = "Pattern", order = 11, advanced = true },
				order = field("choice", "Pattern", 12, { "row", "column" }),
				fit = field("boolean", "Pattern", 13),
				gap = field("vector3", "Pattern", 14),
			},
			children = "template",
			template = "render",
			iteration = { fields = Patterns.fields },
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		Array = {
			fields = {},
			children = "template",
			template = "render",
			source = "from",
			key = "key",
			staticRows = true,
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		Model = {
			fields = with(
				placement,
				with(attributes, {
					streamingMode = field("choice", "Model", 1, STREAMING),
					primaryPart = field("node", "Model", 2),
				})
			),
			children = "list",
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		Accessory = scalar("Structure", {}, "list"),
		WorldModel = scalar("Structure", {}, "list"),
		Bone = scalar("Structure", placement, "list"),
		Atmosphere = scalar("Light", {
			color = field("color", "Atmosphere", 1),
			decay = field("color", "Atmosphere", 2),
			density = field("number", "Atmosphere", 3),
			glare = field("number", "Atmosphere", 4),
			haze = field("number", "Atmosphere", 5),
			offset = field("number", "Atmosphere", 6),
		}),
		Sky = scalar("Light", {
			celestialBodiesShown = field("boolean", "Sky", 1),
			moonAngularSize = field("number", "Sky", 2),
			moonTextureId = field("string", "Sky", 3),
			skyboxBk = field("string", "Sky", 4),
			skyboxDn = field("string", "Sky", 5),
			skyboxFt = field("string", "Sky", 6),
			skyboxLf = field("string", "Sky", 7),
			skyboxRt = field("string", "Sky", 8),
			skyboxUp = field("string", "Sky", 9),
			starCount = field("number", "Sky", 10),
			sunAngularSize = field("number", "Sky", 11),
			sunTextureId = field("string", "Sky", 12),
		}),
		Clouds = scalar("Light", {
			color = field("color", "Clouds", 1),
			cover = field("number", "Clouds", 2),
			density = field("number", "Clouds", 3),
			enabled = field("boolean", "Clouds", 4),
		}),
		ColorCorrectionEffect = scalar("Light", {
			brightness = field("number", "ColorCorrectionEffect", 1),
			contrast = field("number", "ColorCorrectionEffect", 2),
			saturation = field("number", "ColorCorrectionEffect", 3),
			tintColor = field("color", "ColorCorrectionEffect", 4),
			enabled = field("boolean", "ColorCorrectionEffect", 5),
		}),
		BloomEffect = scalar("Light", {
			intensity = field("number", "BloomEffect", 1),
			size = field("number", "BloomEffect", 2),
			threshold = field("number", "BloomEffect", 3),
			enabled = field("boolean", "BloomEffect", 4),
		}),
		SunRaysEffect = scalar("Light", {
			intensity = field("number", "SunRaysEffect", 1),
			spread = field("number", "SunRaysEffect", 2),
			enabled = field("boolean", "SunRaysEffect", 3),
		}),
		DepthOfFieldEffect = scalar("Light", {
			farIntensity = field("number", "DepthOfFieldEffect", 1),
			nearIntensity = field("number", "DepthOfFieldEffect", 2),
			focusDistance = field("number", "DepthOfFieldEffect", 3),
			inFocusRadius = field("number", "DepthOfFieldEffect", 4),
			enabled = field("boolean", "DepthOfFieldEffect", 5),
		}),
		Camera = scalar("Structure", { fieldOfView = field("number", "Camera", 1) }),
		Highlight = scalar("Effect", {
			adornee = field("node", "Highlight", 1),
			depthMode = field("choice", "Highlight", 2, { "AlwaysOnTop", "Occluded" }),
			fillColor = field("color", "Highlight", 3),
			outlineColor = field("color", "Highlight", 4),
			fillTransparency = field("number", "Highlight", 5),
			outlineTransparency = field("number", "Highlight", 6),
			enabled = field("boolean", "Highlight", 7),
		}),
		Trail = scalar("Effect", {
			attachment0 = field("node", "Trail", 1),
			attachment1 = field("node", "Trail", 2),
			color = field("value", "Trail", 3),
			brightness = field("number", "Trail", 4),
			transparency = field("value", "Trail", 5),
			lightEmission = field("number", "Trail", 6),
			lightInfluence = field("number", "Trail", 7),
			faceCamera = field("boolean", "Trail", 8),
			enabled = field("boolean", "Trail", 9),
			lifetime = field("number", "Trail", 10),
			minLength = field("number", "Trail", 11),
			maxLength = field("number", "Trail", 12),
			widthScale = field("value", "Trail", 13),
			texture = field("string", "Trail", 14),
			textureLength = field("number", "Trail", 15),
			textureMode = field("choice", "Trail", 16, { "Stretch", "Wrap", "Static" }),
		}),
		Fragment = scalar("Structure", placement, "list"),
		Folder = scalar("Structure", {}, "list"),
		SpecialMesh = scalar("Mesh", {
			meshId = field("string", "Mesh", 1),
			textureId = field("string", "Mesh", 2),
			scale = field("vector3", "Mesh", 3),
			offset = field("vector3", "Mesh", 4),
			vertexColor = field("vector3", "Mesh", 6),
			meshType = field(
				"choice",
				"Mesh",
				5,
				{ "FileMesh", "Brick", "Sphere", "Cylinder", "Head", "Wedge", "Torso" }
			),
		}, "none"),
		Part = {
			fields = with(
				with(placement, with(physics, attributes)),
				with(surface, {
					shape = field("choice", "Shape", 1, SHAPES),
					partClass = {
						type = "choice",
						group = "Shape",
						order = 3,
						options = { "Auto", "Part", "WedgePart", "CornerWedgePart" },
						advanced = true,
					},
					size = field("vector3", "Shape", 2),
					meshId = field("string", "Mesh", 1),
					textureId = field("string", "Mesh", 2),
				})
			),
			defaults = partDefaults,
			children = "list",
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		MeshPart = {
			fields = with(
				with(placement, with(physics, attributes)),
				with(surface, {
					size = field("vector3", "Shape", 2),
					meshId = field("string", "Mesh", 1),
					textureId = field("string", "Mesh", 2),
					collisionFidelity = field("choice", "Mesh", 3, FIDELITY),
					renderFidelity = field("choice", "Mesh", 4, RENDER_FIDELITY),
					fallback = { type = "boolean", group = "Mesh", order = 5, default = false },
				})
			),
			defaults = partDefaults,
			children = "list",
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		Seat = {
			fields = with(
				with(placement, with(physics, attributes)),
				with(surface, {
					shape = field("choice", "Shape", 1, SHAPES),
					size = field("vector3", "Shape", 2),
					disabled = { type = "boolean", group = "Seat", order = 1, default = false },
				})
			),
			defaults = seatDefaults,
			children = "list",
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		Attachment = {
			fields = with(
				placement,
				{ axis = field("vector3", "Attachment", 1), worldPosition = field("vector3", "Attachment", 2) }
			),
			children = "list",
			category = "Structure",
			call = "",
			build = function(): unknown
				error "schema only"
			end,
		},
		PointLight = light {},
		SpotLight = light {
			face = field("choice", "Light", 5, FACES),
			angle = field("number", "Light", 6),
		},
		SurfaceLight = light {
			face = field("choice", "Light", 5, FACES),
			angle = field("number", "Light", 6),
		},
		SurfaceAppearance = scalar("Surface", {
			colorMap = field("string", "Maps", 1),
			normalMap = field("string", "Maps", 2),
			roughnessMap = field("string", "Maps", 3),
			metalnessMap = field("string", "Maps", 4),
			color = field("color", "Appearance", 1),
			alphaMode = field("choice", "Appearance", 2, ALPHA_MODES),
		}),
		Decal = surfaceImage {},
		Texture = surfaceImage {
			tileU = field("number", "Image", 5),
			tileV = field("number", "Image", 6),
			offsetU = field("number", "Image", 7),
			offsetV = field("number", "Image", 8),
		},
		ParticleEmitter = scalar("Effect", {
			brightness = field("number", "ParticleEmitter", 1),
			zOffset = field("number", "ParticleEmitter", 2),
			squash = field("value", "ParticleEmitter", 3),
			lockedToPart = field("boolean", "ParticleEmitter", 4),
			flipbookLayout = field(
				"choice",
				"ParticleEmitter",
				5,
				{ "None", "Grid2x2", "Grid4x4", "Grid8x8", "Custom" }
			),
			flipbookMode = field("choice", "ParticleEmitter", 6, { "Loop", "OneShot", "PingPong", "Random" }),
			texture = field("string", "Appearance", 1),
			color = field("value", "Appearance", 2),
			size = field("value", "Appearance", 3),
			transparency = field("value", "Appearance", 4),
			lightEmission = field("number", "Appearance", 5),
			lightInfluence = field("number", "Appearance", 6),
			rotation = field("value", "Appearance", 7),
			rotSpeed = field("value", "Appearance", 8),
			orientation = field("choice", "Appearance", 9, EMITTER_ORIENTATIONS),
			rate = field("number", "Emission", 1),
			lifetime = field("value", "Emission", 2),
			speed = field("value", "Emission", 3),
			spreadAngle = field("value", "Emission", 4),
			acceleration = field("vector3", "Emission", 5),
			drag = field("number", "Emission", 6),
			windAffectsDrag = field("boolean", "Emission", 7),
			shape = field("choice", "Emission", 8, EMITTER_SHAPES),
			shapeStyle = field("choice", "Emission", 9, EMITTER_STYLES),
			emissionDirection = field("choice", "Emission", 10, FACES),
			enabled = { type = "boolean", group = "Emission", order = 11, default = true },
		}),
		Beam = scalar("Effect", {
			zOffset = field("number", "Appearance", 10),
			brightness = field("number", "Beam", 1),
			attachment0 = field("node", "Beam", 1),
			attachment1 = field("node", "Beam", 2),
			width0 = field("number", "Beam", 3),
			width1 = field("number", "Beam", 4),
			curveSize0 = field("number", "Beam", 5),
			curveSize1 = field("number", "Beam", 6),
			segments = field("number", "Beam", 7),
			faceCamera = field("boolean", "Beam", 8),
			color = field("value", "Appearance", 1),
			transparency = field("value", "Appearance", 2),
			lightEmission = field("number", "Appearance", 3),
			lightInfluence = field("number", "Appearance", 4),
			texture = field("string", "Appearance", 5),
			textureLength = field("number", "Appearance", 6),
			textureSpeed = field("number", "Appearance", 7),
			textureMode = field("choice", "Appearance", 8, { "Stretch", "Wrap", "Static" }),
			enabled = { type = "boolean", group = "Beam", order = 9, default = true },
		}),
		Motor6D = scalar("Structure", {
			part0 = field("node", "Joint", 1),
			part1 = field("node", "Joint", 2),
			c0Position = field("vector3", "Joint", 3),
			c0Rotation = field("vector3", "Joint", 4),
			c1Position = field("vector3", "Joint", 5),
			c1Rotation = field("vector3", "Joint", 6),
		}),
		Weld = scalar("Structure", {
			part0 = field("node", "Joint", 1),
			part1 = field("node", "Joint", 2),
			c0 = field("value", "Joint", 3),
			c1 = field("value", "Joint", 4),
			enabled = { type = "boolean", group = "Joint", order = 5, default = true },
		}),
		WeldConstraint = scalar("Structure", {
			part0 = field("node", "Joint", 1),
			part1 = field("node", "Joint", 2),
			enabled = { type = "boolean", group = "Joint", order = 3, default = true },
		}),
		AnimationController = scalar("Structure", {}),
		Fire = scalar("Effect", {
			color = field("color", "Fire", 1),
			secondaryColor = field("color", "Fire", 2),
			heat = field("number", "Fire", 3),
			size = field("number", "Fire", 4),
			enabled = { type = "boolean", group = "Fire", order = 5, default = true },
		}),
		Smoke = scalar("Effect", {
			color = field("color", "Smoke", 1),
			opacity = field("number", "Smoke", 2),
			riseVelocity = field("number", "Smoke", 3),
			size = field("number", "Smoke", 4),
			enabled = { type = "boolean", group = "Smoke", order = 5, default = true },
		}),
		Sparkles = scalar("Effect", {
			color = field("color", "Sparkles", 1),
			enabled = { type = "boolean", group = "Sparkles", order = 2, default = true },
		}),
		Sound = scalar("Audio", {
			soundId = field("string", "Sound", 1),
			volume = field("number", "Sound", 2),
			playbackSpeed = field("number", "Sound", 3),
			looped = field("boolean", "Sound", 4),
			playing = field("boolean", "Sound", 5),
			rollOffMinDistance = field("number", "Sound", 6),
			rollOffMaxDistance = field("number", "Sound", 7),
		}),
	}
end

local function categories(): { string }
	return { "Structure", "Light", "Surface", "Effect", "Audio" }
end

local lightBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	brightness = { property = "Brightness", convert = "number" },
	range = { property = "Range", convert = "reach" },
	shadows = { property = "Shadows", convert = "boolean" },
	enabled = { property = "Enabled", convert = "boolean" },
	face = { property = "Face", convert = "string", enum = "NormalId" },
	angle = { property = "Angle", convert = "angle" },
}

local imageBindings: Bindings = {
	transparency = { property = "Transparency", convert = "unit" },
	face = { property = "Face", convert = "string", enum = "NormalId" },
	tileU = { property = "StudsPerTileU", convert = "tile" },
	tileV = { property = "StudsPerTileV", convert = "tile" },
	offsetU = { property = "OffsetStudsU", convert = "number" },
	offsetV = { property = "OffsetStudsV", convert = "number" },
}

local emitterBindings: Bindings = {
	brightness = { property = "Brightness", convert = "nonNegative" },
	zOffset = { property = "ZOffset", convert = "number" },
	squash = { property = "Squash", convert = "numberSequence" },
	lockedToPart = { property = "LockedToPart", convert = "boolean" },
	flipbookLayout = { property = "FlipbookLayout", convert = "string", enum = "ParticleFlipbookLayout" },
	flipbookMode = { property = "FlipbookMode", convert = "string", enum = "ParticleFlipbookMode" },
	texture = { property = "Texture", convert = "string" },
	color = { property = "Color", convert = "colorSequence" },
	size = { property = "Size", convert = "numberSequence" },
	transparency = { property = "Transparency", convert = "numberSequence" },
	lightEmission = { property = "LightEmission", convert = "unit" },
	lightInfluence = { property = "LightInfluence", convert = "unit" },
	rotation = { property = "Rotation", convert = "range" },
	rotSpeed = { property = "RotSpeed", convert = "range" },
	orientation = { property = "Orientation", convert = "string", enum = "ParticleOrientation" },
	rate = { property = "Rate", convert = "nonNegative" },
	lifetime = { property = "Lifetime", convert = "range" },
	speed = { property = "Speed", convert = "range" },
	spreadAngle = { property = "SpreadAngle", convert = "vector2" },
	acceleration = { property = "Acceleration", convert = "vector3" },
	drag = { property = "Drag", convert = "nonNegative" },
	windAffectsDrag = { property = "WindAffectsDrag", convert = "boolean" },
	shape = { property = "Shape", convert = "string", enum = "ParticleEmitterShape" },
	shapeStyle = { property = "ShapeStyle", convert = "string", enum = "ParticleEmitterShapeStyle" },
	emissionDirection = { property = "EmissionDirection", convert = "string", enum = "NormalId" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local beamBindings: Bindings = {
	zOffset = { property = "ZOffset", convert = "number" },
	brightness = { property = "Brightness", convert = "nonNegative" },
	width0 = { property = "Width0", convert = "nonNegative" },
	width1 = { property = "Width1", convert = "nonNegative" },
	curveSize0 = { property = "CurveSize0", convert = "number" },
	curveSize1 = { property = "CurveSize1", convert = "number" },
	segments = { property = "Segments", convert = "nonNegative" },
	faceCamera = { property = "FaceCamera", convert = "boolean" },
	color = { property = "Color", convert = "colorSequence" },
	transparency = { property = "Transparency", convert = "numberSequence" },
	lightEmission = { property = "LightEmission", convert = "unit" },
	lightInfluence = { property = "LightInfluence", convert = "unit" },
	texture = { property = "Texture", convert = "string" },
	textureLength = { property = "TextureLength", convert = "tile" },
	textureSpeed = { property = "TextureSpeed", convert = "number" },
	textureMode = { property = "TextureMode", convert = "string", enum = "TextureMode" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local fireBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	secondaryColor = { property = "SecondaryColor", convert = "color" },
	heat = { property = "Heat", convert = "number" },
	size = { property = "Size", convert = "nonNegative" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local smokeBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	opacity = { property = "Opacity", convert = "unit" },
	riseVelocity = { property = "RiseVelocity", convert = "number" },
	size = { property = "Size", convert = "nonNegative" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local sparklesBindings: Bindings = {
	color = { property = "SparkleColor", convert = "color" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local soundBindings: Bindings = {
	soundId = { property = "SoundId", convert = "string" },
	volume = { property = "Volume", convert = "nonNegative" },
	playbackSpeed = { property = "PlaybackSpeed", convert = "nonNegative" },
	looped = { property = "Looped", convert = "boolean" },
	playing = { property = "Playing", convert = "boolean" },
	rollOffMinDistance = { property = "RollOffMinDistance", convert = "nonNegative" },
	rollOffMaxDistance = { property = "RollOffMaxDistance", convert = "nonNegative" },
}

local meshBindings: Bindings = {
	collisionFidelity = { property = "CollisionFidelity", convert = "string", enum = "CollisionFidelity" },
	renderFidelity = { property = "RenderFidelity", convert = "string", enum = "RenderFidelity" },
}

local weldBindings: Bindings = {
	enabled = { property = "Enabled", convert = "boolean" },
}

local appearanceBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	alphaMode = { property = "AlphaMode", convert = "string", enum = "AlphaMode" },
}

local seatBindings: Bindings = {
	disabled = { property = "Disabled", convert = "boolean" },
}

local atmosphereBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	decay = { property = "Decay", convert = "color" },
	density = { property = "Density", convert = "unit" },
	glare = { property = "Glare", convert = "number" },
	haze = { property = "Haze", convert = "number" },
	offset = { property = "Offset", convert = "number" },
}

local skyBindings: Bindings = {
	celestialBodiesShown = { property = "CelestialBodiesShown", convert = "boolean" },
	moonAngularSize = { property = "MoonAngularSize", convert = "number" },
	moonTextureId = { property = "MoonTextureId", convert = "string" },
	skyboxBk = { property = "SkyboxBk", convert = "string" },
	skyboxDn = { property = "SkyboxDn", convert = "string" },
	skyboxFt = { property = "SkyboxFt", convert = "string" },
	skyboxLf = { property = "SkyboxLf", convert = "string" },
	skyboxRt = { property = "SkyboxRt", convert = "string" },
	skyboxUp = { property = "SkyboxUp", convert = "string" },
	starCount = { property = "StarCount", convert = "nonNegative" },
	sunAngularSize = { property = "SunAngularSize", convert = "number" },
	sunTextureId = { property = "SunTextureId", convert = "string" },
}

local cloudsBindings: Bindings = {
	color = { property = "Color", convert = "color" },
	cover = { property = "Cover", convert = "unit" },
	density = { property = "Density", convert = "unit" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local colorCorrectionEffectBindings: Bindings = {
	brightness = { property = "Brightness", convert = "number" },
	contrast = { property = "Contrast", convert = "number" },
	saturation = { property = "Saturation", convert = "number" },
	tintColor = { property = "TintColor", convert = "color" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local bloomEffectBindings: Bindings = {
	intensity = { property = "Intensity", convert = "nonNegative" },
	size = { property = "Size", convert = "nonNegative" },
	threshold = { property = "Threshold", convert = "nonNegative" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local sunRaysEffectBindings: Bindings = {
	intensity = { property = "Intensity", convert = "unit" },
	spread = { property = "Spread", convert = "unit" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local depthOfFieldEffectBindings: Bindings = {
	farIntensity = { property = "FarIntensity", convert = "unit" },
	nearIntensity = { property = "NearIntensity", convert = "unit" },
	focusDistance = { property = "FocusDistance", convert = "nonNegative" },
	inFocusRadius = { property = "InFocusRadius", convert = "nonNegative" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local cameraBindings: Bindings = { fieldOfView = { property = "FieldOfView", convert = "number" } }

local highlightBindings: Bindings = {
	depthMode = { property = "DepthMode", convert = "string", enum = "HighlightDepthMode" },
	fillColor = { property = "FillColor", convert = "color" },
	outlineColor = { property = "OutlineColor", convert = "color" },
	fillTransparency = { property = "FillTransparency", convert = "unit" },
	outlineTransparency = { property = "OutlineTransparency", convert = "unit" },
	enabled = { property = "Enabled", convert = "boolean" },
}

local trailBindings: Bindings = {
	color = { property = "Color", convert = "colorSequence" },
	brightness = { property = "Brightness", convert = "nonNegative" },
	transparency = { property = "Transparency", convert = "numberSequence" },
	lightEmission = { property = "LightEmission", convert = "unit" },
	lightInfluence = { property = "LightInfluence", convert = "unit" },
	faceCamera = { property = "FaceCamera", convert = "boolean" },
	enabled = { property = "Enabled", convert = "boolean" },
	lifetime = { property = "Lifetime", convert = "nonNegative" },
	minLength = { property = "MinLength", convert = "nonNegative" },
	maxLength = { property = "MaxLength", convert = "nonNegative" },
	widthScale = { property = "WidthScale", convert = "numberSequence" },
	texture = { property = "Texture", convert = "string" },
	textureLength = { property = "TextureLength", convert = "tile" },
	textureMode = { property = "TextureMode", convert = "string", enum = "TextureMode" },
}

local function schema(): Design.Library
	local definitions = kinds()
	for name, kind in definitions do
		kind.call = "Design." .. name
	end
	return {
		name = "Roblox3D",
		containerKind = "Model",
		parameter = "Host",
		parameterType = "nil",
		prelude = {},
		returnType = "Instance",
		readable = "Compose.ReadOnlyValue",
		cell = "Compose.Cell",
		newCell = "Compose.cell",
		show = "Compose.show",
		keyed = "Compose.keyed",
		space = "3d",
		categories = categories(),
		kinds = definitions,
	}
end

local function create(
	runtime: Compose.Runtime,
	environment: Environment.Environment,
	sequences: Sequences?,
	meshCapacity: number?
): Design.Library
	local ui = UI.create(runtime, environment, true)
	local capacity = meshCapacity or 0
	assert(capacity >= 0 and capacity % 1 == 0, "meshCapacity must be a nonnegative integer")
	local sources: { [string]: unknown } = {}
	local slots: { string } = {}
	local cursor = 1
	local function destroy(source: unknown)
		pcall(function()
			ui.call(source, "Destroy")
		end)
	end
	if capacity > 0 then
		Compose.cleanup(function()
			capacity = 0
			for _, source in sources do
				destroy(source)
			end
			table.clear(sources)
			table.clear(slots)
		end)
	end
	local function retain(uri: string, source: unknown)
		if capacity == 0 or sources[uri] ~= nil then
			destroy(source)
			return
		end
		local older = slots[cursor]
		if older then
			destroy(sources[older])
			sources[older] = nil
		end
		slots[cursor] = uri
		sources[uri] = source
		cursor = cursor % capacity + 1
	end
	local function apply(property: Resolved?, set: (Design.Literal?) -> ())
		if property == nil then
			return
		end
		local readable = property.readable
		if readable then
			Compose.watch(function(use: Compose.Use)
				set(use(readable))
			end)
		else
			set(property.literal)
		end
	end

	local function vector(value: Design.Literal?, fallback: UI.Vector): UI.Vector
		if type(value) == "table" then
			local x, y, z = value[1], value[2], value[3]
			if type(x) == "number" and type(y) == "number" and type(z) == "number" then
				return { X = x, Y = y, Z = z }
			end
		end
		return fallback
	end

	local function enumItem(category: string, name: Design.Literal?, fallback: string): unknown
		return ui.values.enum(category, if type(name) == "string" then name else fallback)
	end

	local function place(props: Props, set: ({ number }) -> ())
		local position: UI.Vector = { X = 0, Y = 0, Z = 0 }
		local rotation: UI.Vector = { X = 0, Y = 0, Z = 0 }
		local transform = Math.frame { X = 0, Y = 0, Z = 0 }
		local function update()
			set(
				Math.multiply(
					transform,
					Math.multiply(
						Math.frame(position),
						Math.rotation(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z))
					)
				)
			)
		end
		apply(props.position, function(value: Design.Literal?)
			position = vector(value, { X = 0, Y = 0, Z = 0 })
			update()
		end)
		apply(props.rotation, function(value: Design.Literal?)
			rotation = vector(value, { X = 0, Y = 0, Z = 0 })
			update()
		end)
		apply(props.transform, function(value: Design.Literal?)
			transform = Math.frame { X = 0, Y = 0, Z = 0 }
			if type(value) == "table" then
				local rows = if type(value[1]) == "table" then value else { value }
				for _, row in rows do
					assert(type(row) == "table", "A transform needs an operation or twelve numeric CFrame components")
					local position, angles = row.position, row.angles
					if position ~= nil or angles ~= nil then
						assert(
							(position ~= nil) ~= (angles ~= nil) and #row == 0,
							"A transform operation has one position or angles"
						)
						for key in row do
							assert(
								key == (if position ~= nil then "position" else "angles"),
								"A transform operation has one operand"
							)
						end
						local operand = if position ~= nil then position else angles
						assert(type(operand) == "table" and #operand == 3, "A transform operation needs three numbers")
						local x, y, z = operand[1], operand[2], operand[3]
						assert(
							type(x) == "number" and type(y) == "number" and type(z) == "number",
							"A transform operation needs three numbers"
						)
						local components = if position ~= nil
							then Math.frame { X = x, Y = y, Z = z }
							else Math.multiply(
								Math.multiply(Math.rotation(x, 0, 0), Math.rotation(0, y, 0)),
								Math.rotation(0, 0, z)
							)
						transform = Math.multiply(transform, components)
						continue
					end
					assert(#row == 12, "A transform has twelve numeric CFrame components")
					local components: { number } = {}
					for index = 1, 12 do
						local component = row[index]
						assert(type(component) == "number", "A transform has twelve numeric CFrame components")
						components[index] = component
					end
					transform = Math.multiply(transform, components)
				end
			end
			update()
		end)
		update()
	end

	local function text(value: Design.Literal?): string?
		return if type(value) == "string" then value else nil
	end

	local function hexColor(value: Design.Literal?): unknown
		if type(value) == "string" and string.match(value, "^#%x%x%x%x%x%x$") then
			return ui.hex(value)
		end
		if type(value) == "table" then
			local r, g, b = value[1], value[2], value[3]
			assert(
				type(r) == "number" and type(g) == "number" and type(b) == "number" and #value == 3,
				"A color has three RGB channels"
			)
			for key in value do
				assert(key == 1 or key == 2 or key == 3, "A color has three RGB channels")
			end
			return ui.values.color(r, g, b)
		end
		return nil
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
			local components = rgb(value)
			if components then
				return {
					{ 0, components[1], components[2], components[3] },
					{ 1, components[1], components[2], components[3] },
				}
			end
			return nil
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
				local components = rgb(entry)
				if components == nil then
					return nil
				end
				table.insert(points, { time, components[1], components[2], components[3] })
			elseif type(entry) == "number" then
				table.insert(points, { time, entry })
			else
				return nil
			end
		end
		return if #points > 0 then points else nil
	end

	local function converted(binding: Binding, value: Design.Literal?): unknown
		local kind = binding.convert
		if kind == "number" then
			return if type(value) == "number" then value else nil
		elseif kind == "nonNegative" then
			return if type(value) == "number" then math.max(value, 0) else nil
		elseif kind == "unit" then
			return if type(value) == "number" then math.clamp(value, 0, 1) else nil
		elseif kind == "reach" then
			return if type(value) == "number" then math.clamp(value, 0, 60) else nil
		elseif kind == "angle" then
			return if type(value) == "number" then math.clamp(value, 0, 180) else nil
		elseif kind == "tile" then
			return if type(value) == "number" then math.max(value, 0.01) else nil
		elseif kind == "boolean" then
			return value == true
		elseif kind == "string" then
			local item = text(value)
			if item == nil then
				return nil
			end
			return if binding.enum then ui.values.enum(binding.enum, item) else item
		elseif kind == "color" then
			return hexColor(value)
		elseif kind == "vector3" then
			local extent = vector(value, { X = 0, Y = 0, Z = 0 })
			return ui.values.vector3(extent.X, extent.Y, extent.Z)
		elseif kind == "vector2" then
			local x, y = pair(value)
			local make = ui.values.vector2
			return if x and y then make(x, y) else nil
		elseif kind == "range" then
			local low, high = pair(value)
			local make = if sequences then sequences.numberRange else nil
			if low and high and make then
				return make(low, high)
			end
			return nil
		elseif kind == "numberSequence" then
			local points = sequence(value, false)
			local make = if sequences then sequences.numberSequence else nil
			return if points and make then make(points) else nil
		end
		local points = sequence(value, true)
		local make = if sequences then sequences.colorSequence else nil
		return if points and make then make(points) else nil
	end

	local function bind(node: Compose.Node, props: Props, bindings: Bindings)
		for key, binding in bindings do
			apply(props[key], function(value: Design.Literal?)
				local made = converted(binding, value)
				if made ~= nil then
					ui.set(node, binding.property, made)
				end
			end)
		end
	end

	local function attach(parent: Compose.Node, children: { unknown })
		for _, child in children do
			if child ~= nil then
				ui.set(child, "Parent", parent)
			end
		end
	end

	local followers: { [Compose.Node]: true } = setmetatable({}, { __mode = "k" })

	local function holding(className: string, children: { unknown }): Compose.Node
		local list: { unknown } = {}
		for _, child in children do
			if child ~= nil then
				table.insert(list, child)
			end
		end
		return ui.runtime.constructors[className](list)
	end

	local function directed(children: { unknown }): boolean
		for _, child in children do
			if type(child) == "function" then
				return true
			end
		end
		return false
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

	local function paint(part: Compose.Node, props: Props)
		apply(props.reflectance, function(value: Design.Literal?)
			if type(value) == "number" then
				ui.set(part, "Reflectance", math.clamp(value, 0, 1))
			end
		end)
		apply(props.topSurface, function(value: Design.Literal?)
			ui.set(part, "TopSurface", enumItem("SurfaceType", value, "Smooth"))
		end)
		apply(props.bottomSurface, function(value: Design.Literal?)
			ui.set(part, "BottomSurface", enumItem("SurfaceType", value, "Smooth"))
		end)
		apply(props.size, function(value: Design.Literal?)
			local extent = vector(value, { X = 4, Y = 1, Z = 4 })
			ui.set(part, "Size", ui.values.vector3(extent.X, extent.Y, extent.Z))
		end)
		apply(props.color, function(value: Design.Literal?)
			local made = hexColor(value)
			if made ~= nil then
				ui.set(part, "Color", made)
			end
		end)
		apply(props.material, function(value: Design.Literal?)
			ui.set(
				part,
				"Material",
				enumItem(
					"Material",
					if type(value) == "string" and MATERIAL_NAMES[value] then value else nil,
					"SmoothPlastic"
				)
			)
		end)
		apply(props.transparency, function(value: Design.Literal?)
			ui.set(part, "Transparency", if type(value) == "number" then math.clamp(value, 0, 1) else 0)
		end)
		apply(props.materialVariant, function(value: Design.Literal?)
			ui.set(part, "MaterialVariant", text(value) or "")
		end)
	end

	local function body(part: Compose.Node, props: Props)
		ui.set(part, "Anchored", true)
		paint(part, props)
		bind(part, props, physicsBindings)
		describe(part, props)
		place(props, function(frame: { number })
			ui.set(part, "CFrame", ui.values.cframe(frame))
		end)
	end

	local function link(node: Compose.Node, props: Props, keys: { { string } })
		for _, key in keys do
			local resolved = props[key[1]]
			local reference = if resolved then resolved.node else nil
			if reference then
				ui.runtime.scheduler().after(0, function()
					ui.runtime.decorate(node, { [key[2]] = reference })
				end)
			end
		end
	end

	local function plain(className: string, bindings: Bindings): Build
		return function(props: Props): unknown
			local node = ui.new(className)
			bind(node, props, bindings)
			return node
		end
	end

	local builds: { [string]: Build } = {
		Pattern = function(props: Props): unknown
			local template = props.render
			local render = if template then template.template else nil
			if render == nil then
				return ui.new "Model"
			end
			local config: { [string | number]: unknown } = {}
			for key, property in props do
				if key ~= "render" then
					config[key] = if property.readable then property.readable:peek() else property.literal
				end
			end
			local rows = Patterns.rows(config)
			local model = ui.new "Model"
			local function vectorLiteral(value: { number }): Design.Literal
				local result: { [string | number]: Design.Literal } = {}
				for index, component in value do
					result[index] = component
				end
				return result
			end
			for _, row in rows do
				local current: Design.Row = {
					id = row.id,
					name = row.name,
					visible = row.visible,
					position = vectorLiteral(row.position),
					rotation = vectorLiteral(row.rotation),
					size = vectorLiteral(row.size),
					color = if type(row.color) == "string" then row.color else vectorLiteral(row.color),
				}
				ui.set(render(Compose.cell(current)), "Parent", model)
			end
			return model
		end,
		Array = function(props: Props): unknown
			local source, template = props.from, props.render
			local rows = if source then source.rows else nil
			local render = if template then template.template else nil
			if rows == nil or render == nil then
				return ui.new "Model"
			end
			local key = assert(source and source.key, "An Array needs a key")
			local current = rows:peek()
			local seen: { [string | number]: boolean } = {}
			for _, row in current do
				local id = row[key]
				assert(type(id) == "string" or type(id) == "number", "An Array row needs a string or number key")
				assert(not seen[id], `Duplicate Array key {id}`)
				seen[id] = true
			end
			local model = ui.new "Model"
			for _, row in current do
				ui.set(render(Compose.cell(row)), "Parent", model)
			end
			return model
		end,
		Model = function(props: Props, children: { unknown }): unknown
			local resolved = props.primaryPart
			local reference = if resolved then resolved.node else nil
			local primary: Compose.Node? = nil
			local model: Compose.Node
			if reference then
				model = holding("Model", children)
				Compose.watch(function(use: Compose.Use)
					local part = UI.node(use(reference))
					assert(
						ui.isA(part, "BasePart") and table.find(ui.descendants(model), part),
						"Model primaryPart must reference a descendant BasePart"
					)
					ui.set(model, "PrimaryPart", part)
				end)
			else
				primary = ui.new "Part"
				ui.set(primary, "Name", "Pivot")
				ui.set(primary, "Anchored", true)
				ui.set(primary, "Transparency", 1)
				ui.set(primary, "CanCollide", false)
				ui.set(primary, "CanQuery", false)
				ui.set(primary, "Size", ui.values.vector3(0.2, 0.2, 0.2))
				model = holding("Model", { primary, table.unpack(children) })
				ui.set(model, "PrimaryPart", primary)
			end
			apply(props.streamingMode, function(value: Design.Literal?)
				ui.set(model, "ModelStreamingMode", enumItem("ModelStreamingMode", value, "Default"))
			end)
			describe(model, props)
			local offsets: { [Compose.Node]: { number } } = {}
			for _, part in ui.descendants(model) do
				if part ~= primary and ui.isA(part, "BasePart") then
					offsets[part] = ui.components(ui.get(part, "CFrame"))
				end
			end
			local current = Math.frame { X = 0, Y = 0, Z = 0 }
			place(props, function(frame: { number })
				current = frame
				if primary then
					ui.set(primary, "CFrame", ui.values.cframe(frame))
				end
				for part, offset in offsets do
					ui.set(part, "CFrame", ui.values.cframe(Math.multiply(frame, offset)))
				end
			end)
			if directed(children) then
				local function adopt(part: Compose.Node)
					if offsets[part] == nil and part ~= primary and ui.isA(part, "BasePart") then
						local offset = ui.components(ui.get(part, "CFrame"))
						offsets[part] = offset
						ui.set(part, "CFrame", ui.values.cframe(Math.multiply(current, offset)))
					end
				end
				ui.connect(model, "DescendantAdded", function(added: unknown)
					local node = UI.node(added)
					local parent = ui.get(node, "Parent")
					if
						offsets[node] ~= nil or (followers[node] and parent ~= nil and offsets[UI.node(parent)] ~= nil)
					then
						return
					end
					adopt(node)
					for _, part in ui.descendants(node) do
						adopt(part)
					end
				end)
				ui.connect(model, "DescendantRemoving", function(removed: unknown)
					offsets[UI.node(removed)] = nil
				end)
			end
			return model
		end,
		Folder = function(_props: Props, children: { unknown }): unknown
			return holding("Folder", children)
		end,
		SpecialMesh = plain("SpecialMesh", {
			meshId = { property = "MeshId", convert = "string" },
			textureId = { property = "TextureId", convert = "string" },
			scale = { property = "Scale", convert = "vector3" },
			offset = { property = "Offset", convert = "vector3" },
			meshType = { property = "MeshType", convert = "string", enum = "MeshType" },
			vertexColor = { property = "VertexColor", convert = "vector3" },
		}),
		Part = function(props: Props, children: { unknown }): unknown
			local shape = props.shape and props.shape.literal
			local class = props.partClass and props.partClass.literal
			local part: Compose.Node = if class == "Part"
					or class == "WedgePart"
					or class == "CornerWedgePart"
				then holding(class, children)
				elseif shape == "Wedge" then holding("WedgePart", children)
				elseif shape == "CornerWedge" then holding("CornerWedgePart", children)
				else holding("Part", children)
			if ui.isA(part, "Part") then
				local block = part
				apply(props.shape, function(value: Design.Literal?)
					ui.set(block, "Shape", enumItem("PartType", value, "Block"))
				end)
			end
			if props.meshId ~= nil or props.textureId ~= nil then
				local mesh = ui.new "SpecialMesh"
				ui.set(mesh, "MeshType", ui.values.enum("MeshType", "FileMesh"))
				apply(props.meshId, function(value: Design.Literal?)
					ui.set(mesh, "MeshId", text(value) or "")
				end)
				apply(props.textureId, function(value: Design.Literal?)
					ui.set(mesh, "TextureId", text(value) or "")
				end)
				ui.set(mesh, "Parent", part)
			end
			body(part, props)
			return part
		end,
		MeshPart = function(props: Props, children: { unknown }): unknown
			local part = holding("MeshPart", children)
			local load = ui.values.mesh
			local texture = ""
			local generation = 0
			local status = Compose.cell(if props.meshId then "loading" else "fallback")
			ui.runtime.decorate(part, { Attributes = { MeshStatus = status } })
			local block: Compose.Node? = nil
			if props.fallback then
				local fallback = ui.new "Part"
				ui.set(fallback, "Name", "Fallback")
				ui.set(fallback, "Anchored", false)
				ui.set(fallback, "Massless", true)
				ui.set(fallback, "CanCollide", false)
				ui.set(fallback, "CanQuery", false)
				ui.set(fallback, "CanTouch", false)
				local weld = ui.new "WeldConstraint"
				ui.set(weld, "Part0", part)
				ui.set(weld, "Part1", fallback)
				ui.set(weld, "Parent", fallback)
				followers[fallback] = true
				block = fallback
			end
			apply(props.meshId, function(value: Design.Literal?)
				local uri = text(value) or ""
				generation += 1
				if load == nil or uri == "" then
					local written = pcall(ui.set, part, "MeshId", uri)
					status:set(if written and uri ~= "" then "ready" else "fallback")
					return
				end
				status:set "loading"
				local current = generation
				local loader: (string) -> unknown = load
				local function install(source: unknown): boolean
					local applied = pcall(function()
						ui.call(part, "ApplyMesh", source)
					end)
					pcall(ui.set, part, "TextureID", texture)
					status:set(if applied then "ready" else "fallback")
					return applied
				end
				local ready = sources[uri]
				if ready ~= nil then
					install(ready)
					return
				end
				ui.runtime.scheduler().after(0, function()
					if current ~= generation then
						return
					end
					local cached = sources[uri]
					if cached ~= nil then
						install(cached)
						return
					end
					local loaded, source = pcall(loader, uri)
					if not loaded or source == nil then
						if current == generation then
							status:set "fallback"
						end
						return
					end
					if current == generation and install(source) then
						retain(uri, source)
					else
						destroy(source)
					end
				end)
			end)
			apply(props.textureId, function(value: Design.Literal?)
				texture = text(value) or ""
				pcall(ui.set, part, "TextureID", texture)
			end)
			bind(part, props, meshBindings)
			local surface = props
			if load and props.meshId then
				local transparency = props.transparency
				surface = table.clone(props)
				surface.transparency = {
					readable = Compose.formula(function(use: Compose.Use): Design.Literal?
						if use(status) == "loading" then
							return 1
						end
						local live = if transparency then transparency.readable else nil
						return if live then use(live) elseif transparency then transparency.literal else 0
					end),
				}
			end
			body(part, surface)
			if block then
				local fallback = block
				paint(fallback, props)
				local wanted = Compose.cell(false)
				apply(props.fallback, function(value: Design.Literal?)
					wanted:set(value == true)
				end)
				Compose.watch(function(use: Compose.Use)
					local shown = use(wanted) and use(status) ~= "ready"
					if shown then
						ui.set(fallback, "CFrame", ui.get(part, "CFrame"))
					end
					ui.set(fallback, "Parent", if shown then part else nil)
				end)
			end
			return part
		end,
		SurfaceAppearance = function(props: Props, _children: { unknown }, label: string): unknown
			local appearance = ui.new "SurfaceAppearance"
			local load = ui.values.surfaceAppearance
			local owner = assert(Compose.currentOwner())
			local timers = ui.runtime.scheduler()
			local maps: { [string]: string } = {}
			local current = appearance
			local held: Compose.Owner? = nil
			local generation = 0
			bind(appearance, props, appearanceBindings)
			for _, map in MAPS do
				apply(props[map[1]], function(value: Design.Literal?)
					local uri = text(value) or ""
					maps[map[2]] = if uri ~= "" then uri else nil
					if load == nil then
						pcall(ui.set, appearance, map[2], uri)
						return
					end
					generation += 1
					local requested = generation
					local loader: ({ [string]: string }) -> unknown = load
					timers.replace("maps", 0, function()
						local parent = ui.get(current, "Parent")
						local previous = held
						local request = table.clone(maps)
						if next(request) == nil then
							ui.set(current, "Parent", nil)
							ui.set(appearance, "Parent", parent)
							current, held = appearance, nil
						else
							local loaded, made = pcall(loader, request)
							if not loaded or made == nil then
								return
							end
							if requested ~= generation then
								pcall(function()
									ui.call(made, "Destroy")
								end)
								return
							end
							parent = ui.get(current, "Parent")
							previous = held
							local scope = Compose.owner.createChild(owner)
							Compose.withOwner(scope, function()
								local adopted = ui.runtime.adopt(ui.node(made))
								ui.set(adopted, "Name", label)
								bind(adopted, props, appearanceBindings)
								ui.set(current, "Parent", nil)
								ui.set(adopted, "Parent", parent)
								current = adopted
							end)
							held = scope
						end
						if previous then
							Compose.owner.dispose(previous)
						end
					end)
				end)
			end
			return appearance
		end,
		Seat = function(props: Props, children: { unknown }): unknown
			local seat = holding("Seat", children)
			apply(props.shape, function(value: Design.Literal?)
				ui.set(seat, "Shape", enumItem("PartType", value, "Block"))
			end)
			bind(seat, props, seatBindings)
			body(seat, props)
			return seat
		end,
		Attachment = function(props: Props, children: { unknown }): unknown
			local attachment = holding("Attachment", children)
			place(props, function(frame: { number })
				ui.set(attachment, "CFrame", ui.values.cframe(frame))
			end)
			bind(attachment, props, {
				axis = { property = "Axis", convert = "vector3" },
				worldPosition = {
					property = "WorldPosition",
					convert = "vector3",
				},
			})
			return attachment
		end,
		Bone = function(props: Props, children: { unknown }): unknown
			local bone = holding("Bone", children)
			place(props, function(frame: { number })
				ui.set(bone, "CFrame", ui.values.cframe(frame))
			end)
			return bone
		end,
		Accessory = function(_props: Props, children: { unknown }): unknown
			return holding("Accessory", children)
		end,
		WorldModel = function(_props: Props, children: { unknown }): unknown
			return holding("WorldModel", children)
		end,
		Atmosphere = plain("Atmosphere", atmosphereBindings),
		Sky = plain("Sky", skyBindings),
		Clouds = plain("Clouds", cloudsBindings),
		ColorCorrectionEffect = plain("ColorCorrectionEffect", colorCorrectionEffectBindings),
		BloomEffect = plain("BloomEffect", bloomEffectBindings),
		SunRaysEffect = plain("SunRaysEffect", sunRaysEffectBindings),
		DepthOfFieldEffect = plain("DepthOfFieldEffect", depthOfFieldEffectBindings),
		Camera = plain("Camera", cameraBindings),
		Highlight = function(props: Props): unknown
			local node = ui.new "Highlight"
			bind(node, props, highlightBindings)
			link(node, props, { { "adornee", "Adornee" } })
			return node
		end,
		Trail = function(props: Props): unknown
			local node = ui.new "Trail"
			bind(node, props, trailBindings)
			link(node, props, { { "attachment0", "Attachment0" }, { "attachment1", "Attachment1" } })
			return node
		end,
		PointLight = plain("PointLight", lightBindings),
		SpotLight = plain("SpotLight", lightBindings),
		SurfaceLight = plain("SurfaceLight", lightBindings),
		ParticleEmitter = plain("ParticleEmitter", emitterBindings),
		Beam = function(props: Props): unknown
			local beam = ui.new "Beam"
			bind(beam, props, beamBindings)
			link(beam, props, { { "attachment0", "Attachment0" }, { "attachment1", "Attachment1" } })
			return beam
		end,
		Motor6D = function(props: Props): unknown
			local motor = ui.new "Motor6D"
			for _, joint in { { "c0Position", "c0Rotation", "C0" }, { "c1Position", "c1Rotation", "C1" } } do
				local position: UI.Vector = { X = 0, Y = 0, Z = 0 }
				local rotation: UI.Vector = { X = 0, Y = 0, Z = 0 }
				local function update()
					ui.set(
						motor,
						joint[3],
						ui.values.cframe(
							Math.multiply(
								Math.frame(position),
								Math.rotation(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z))
							)
						)
					)
				end
				apply(props[joint[1]], function(value: Design.Literal?)
					position = vector(value, { X = 0, Y = 0, Z = 0 })
					update()
				end)
				apply(props[joint[2]], function(value: Design.Literal?)
					rotation = vector(value, { X = 0, Y = 0, Z = 0 })
					update()
				end)
			end
			link(motor, props, { { "part0", "Part0" }, { "part1", "Part1" } })
			return motor
		end,
		Weld = function(props: Props): unknown
			local weld = ui.new "Weld"
			bind(weld, props, weldBindings)
			for _, key in { "c0", "c1" } do
				if props[key] ~= nil then
					place({ transform = props[key] }, function(frame: { number })
						ui.set(weld, string.upper(key), ui.values.cframe(frame))
					end)
				end
			end
			link(weld, props, { { "part0", "Part0" }, { "part1", "Part1" } })
			return weld
		end,
		WeldConstraint = function(props: Props): unknown
			local weld = ui.new "WeldConstraint"
			bind(weld, props, weldBindings)
			link(weld, props, { { "part0", "Part0" }, { "part1", "Part1" } })
			return weld
		end,
		AnimationController = function(): unknown
			local controller = ui.new "AnimationController"
			attach(controller, { ui.new "Animator" })
			return controller
		end,
		Fire = plain("Fire", fireBindings),
		Smoke = plain("Smoke", smokeBindings),
		Sparkles = plain("Sparkles", sparklesBindings),
		Sound = plain("Sound", soundBindings),
	}
	builds.Fragment = builds.Model
	for _, className in { "Decal", "Texture" } do
		builds[className] = function(props: Props): unknown
			local node = ui.new(className)
			apply(props.image, function(value: Design.Literal?)
				ui.set(node, "Texture", text(value) or "")
			end)
			apply(props.color, function(value: Design.Literal?)
				local made = hexColor(value)
				if made ~= nil then
					ui.set(node, "Color3", made)
				end
			end)
			bind(node, props, imageBindings)
			return node
		end
	end

	local library = schema()
	for name, kind in library.kinds do
		local build = assert(builds[name], `{name} has no build`)
		kind.build = function(props: Props, children: { unknown }, label: string): unknown
			local built = build(props, children, label)
			if built ~= nil then
				ui.set(built, "Name", label)
			end
			return built
		end
	end

	return library
end

local nativeFields: { [string]: Design.Kind }? = nil
local nativeAliases: { [string]: { [string]: string } } = {
	Model = { streamingMode = "ModelStreamingMode" },
	Decal = { image = "Texture", color = "Color3" },
	Texture = {
		image = "Texture",
		color = "Color3",
		tileU = "StudsPerTileU",
		tileV = "StudsPerTileV",
		offsetU = "OffsetStudsU",
		offsetV = "OffsetStudsV",
	},
	Sparkles = { color = "SparkleColor" },
	MeshPart = { textureId = "TextureID" },
}

local function renderLayer<T>(
	construct: (string, Compose.Props, string) -> T,
	kind: string,
	label: string,
	fields: { read [string | number]: unknown },
	bindings: Compose.Props?
): T
	local definitions = nativeFields or kinds()
	nativeFields = definitions
	local definition = assert(definitions[kind], "Unknown 3D layer " .. kind)
	assert(
		not definition.template and kind ~= "Fragment" and kind ~= "AnimationController",
		"Expected a native 3D layer"
	)
	local props: Compose.Props = if bindings then table.clone(bindings) else {}
	local aliases = nativeAliases[kind]
	local childCount = #props
	local class = kind
	if kind == "Part" then
		local selected = fields.partClass
		if selected == "WedgePart" or selected == "CornerWedgePart" then
			class = selected
		elseif selected == nil or selected == "Auto" then
			if fields.shape == "Wedge" then
				class = "WedgePart"
			elseif fields.shape == "CornerWedge" then
				class = "CornerWedgePart"
			end
		else
			assert(selected == "Part", "Invalid partClass")
		end
	end
	if kind == "Part" or kind == "MeshPart" or kind == "Seat" then
		props.Anchored = true
	end
	for key, value in fields do
		if type(key) == "number" then
			props[childCount + key] = value
			continue
		end
		assert(definition.fields[key], kind .. " has no field " .. key)
		if key == "partClass" or (key == "shape" and class ~= kind) then
			continue
		end
		assert(
			key ~= "fallback" and not (kind == "Part" and (key == "meshId" or key == "textureId")),
			"Native layers require explicit mesh children"
		)
		assert(key ~= "rotation" or kind == "ParticleEmitter", "Supply native rotation as a transform")
		local property = if key == "transform"
			then "CFrame"
			elseif aliases and aliases[key] then aliases[key]
			else key:sub(1, 1):upper() .. key:sub(2)
		props[property] = value
	end
	return construct(class, props, label)
end

return { create = create, schema = schema, renderLayer = renderLayer }
