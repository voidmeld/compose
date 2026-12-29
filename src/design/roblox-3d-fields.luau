--!strict

local Design = require "./types"
local Patterns = require "./patterns"

type Defaults = { [string]: Design.Literal }
type Binding = { property: string, convert: string, enum: string? }
export type Spec = { fields: { [string]: Design.Field }, bindings: { [string]: Binding } }
export type Definition = { category: string, children: Design.Children, defaults: Defaults?, spec: Spec }

local function words(list: string): { string }
	return string.split(list, ",")
end

local FIELD_TYPES: { [string]: { type: Design.FieldType, convert: string } } = {
	n = { type = "number", convert = "n" },
	b = { type = "boolean", convert = "b" },
	s = { type = "string", convert = "s" },
	c = { type = "color", convert = "c" },
	v = { type = "vector3", convert = "v3" },
	a = { type = "value", convert = "" },
	d = { type = "node", convert = "d" },
}
local CHOICES: { [string]: { string } } = {
	Material = words "SmoothPlastic,Plastic,Neon,Glass,Metal,CorrodedMetal,Wood,WoodPlanks,Concrete,Cobblestone,Rock,Slate,Basalt,Limestone,Grass,Ground,Mud,Fabric,ForceField,Asphalt,Brick,Cardboard,Carpet,CeramicTiles,ClayRoofTiles,CrackedLava,DiamondPlate,Foil,Glacier,Granite,Ice,LeafyGrass,Leather,Marble,Pavement,Pebble,Plaster,RoofShingles,Rubber,Salt,Sand,Sandstone,Snow",
	SurfaceType = words "Smooth,Glue,Weld,Studs,Inlet,Universal,Hinge,Motor,SteppingMotor,SmoothNoOutlines",
	PartType = words "Block,Ball,Cylinder,Wedge,CornerWedge",
	PartClass = words "Auto,Part,WedgePart,CornerWedgePart",
	NormalId = words "Front,Back,Top,Bottom,Left,Right",
	TextureMode = words "Stretch,Wrap,Static",
	MeshType = words "FileMesh,Brick,Sphere,Cylinder,Head,Wedge,Torso",
	AlphaMode = words "Overlay,Transparency,Opaque,TintMask",
	HighlightDepthMode = words "AlwaysOnTop,Occluded",
	ModelStreamingMode = words "Default,Atomic,Persistent,PersistentPerPlayer",
	CollisionFidelity = words "Default,Box,Hull,PreciseConvexDecomposition",
	RenderFidelity = words "Automatic,Precise,Performance",
	ParticleFlipbookLayout = words "None,Grid2x2,Grid4x4,Grid8x8,Custom",
	ParticleFlipbookMode = words "Loop,OneShot,PingPong,Random",
	ParticleOrientation = words "FacingCamera,FacingCameraWorldUp,VelocityParallel,VelocityPerpendicular",
	ParticleEmitterShape = words "Box,Sphere,Cylinder,Disc",
	ParticleEmitterShapeStyle = words "Volume,Surface",
	PatternMode = words "linear,grid,radial",
	PatternVariant = words "index,sum",
	PatternOrder = words "row,column",
}
local FIELD_PATTERN = "^(%w+)>?(%w*):(%a%w*)~?(%w*)=?(%a*)(%*?)!?(%a*)@?(%d*)$"

local function pascal(name: string): string
	return name:sub(1, 1):upper() .. name:sub(2)
end

local function schemaOnly(): unknown
	error "schema only"
end

local function merge(...: Spec): Spec
	local result: Spec = { fields = {}, bindings = {} }
	for _, part in { ... } do
		for key, field in part.fields do
			result.fields[key], result.bindings[key] = field, part.bindings[key]
		end
	end
	return result
end

local function spec(group: string, source: string): Spec
	local result: Spec = { fields = {}, bindings = {} }
	local order = 0
	for entry in string.gmatch(source, "[^,]+") do
		local key, property, kind, convert, default, advanced, ownGroup, ownOrder = string.match(entry, FIELD_PATTERN)
		assert(key and property and kind and convert, entry)
		local position = tonumber(ownOrder)
		if position == nil then
			order += 1
			position = order
		end
		local base, options = FIELD_TYPES[kind], CHOICES[kind]
		assert(base or options, entry)
		result.fields[key] = {
			type = if base then base.type else "choice",
			group = if ownGroup ~= "" then ownGroup else group,
			order = position,
			options = options,
			default = if default ~= "" then default == "true" else nil,
			advanced = if advanced ~= "" then true else nil,
		}
		result.bindings[key] = {
			property = if property ~= "" then property else pascal(key),
			convert = if convert ~= "" then convert elseif base then base.convert else "s",
			enum = if options then kind else nil,
		}
	end
	return result
end

local definitions: { [string]: Definition } = {}

local function define(name: string, category: string, children: Design.Children, value: Spec, defaults: Defaults?)
	definitions[name] = { category = category, children = children, spec = value, defaults = defaults }
end

local function leaf(name: string, category: string, source: string)
	define(name, category, "none", spec(name, source))
end

local none = spec("", "")
local placement = spec("Transform", "position:v,rotation:v,transform:a*")
local physics = spec(
	"Physics",
	"canCollide:b=true,canQuery:b=true,canTouch:b=true,castShadow:b=true,anchored:b=true,massless:b=false,archivable:b"
)
local attributes = spec("Attributes", "attributes:a*")
local finish = merge(
	spec("Shape", "size:v~extent@2"),
	spec(
		"Surface",
		"color:c,material:Material~listed,transparency:n~alpha,materialVariant:s~text,topSurface:SurfaceType~first*,bottomSurface:SurfaceType~first*,reflectance:n~unit"
	)
)
local partBase = merge(placement, physics, attributes, finish)
local shaping = spec("Shape", "shape:PartType~first")
local streaming = spec("Model", "streamingMode>ModelStreamingMode:ModelStreamingMode~first")
local meshFiles = spec("Mesh", "meshId:s~text,textureId:s~text")
local fidelity = spec("Mesh", "collisionFidelity:CollisionFidelity@3,renderFidelity:RenderFidelity@4")
local seating = spec("Seat", "disabled:b=false")
local anchor = spec("Attachment", "axis:v,worldPosition:v")
local appearanceStyle = spec("Appearance", "color:c,alphaMode:AlphaMode")
local mapSpec = spec("Maps", "colorMap:s,normalMap:s,roughnessMap:s,metalnessMap:s")
local joint = spec("Joint", "part0:d,part1:d")
local weldState = spec("Joint", "enabled:b=true@5")
local light = spec("Light", "color:c,brightness:n,range:n~reach,shadows:b,enabled:b=true@7")
local lightCone = merge(light, spec("Light", "face:NormalId@5,angle:n~angle@6"))
local lightDefaults: Defaults = { color = "#FFE8C2", brightness = 1, range = 12 }
local image = spec("Image", "image>Texture:s~text,face:NormalId,color>Color3:c,transparency:n~unit")
local imageDefaults: Defaults = { face = "Front" }
local partDefaults: Defaults =
	{ size = { 4, 1, 4 }, position = { 0, 0.5, 0 }, color = "#A3A2A5", material = "SmoothPlastic" }
local seatDefaults: Defaults = table.clone(partDefaults)
seatDefaults.size = { 2, 1, 2 }

define("Model", "Structure", "list", merge(placement, attributes, streaming, spec("Model", "primaryPart:d@2")))
define("Accessory", "Structure", "list", none)
define("WorldModel", "Structure", "list", none)
define("Bone", "Structure", "list", placement)
define("Fragment", "Structure", "list", placement)
define("Folder", "Structure", "list", none)
define(
	"Part",
	"Structure",
	"list",
	merge(partBase, shaping, meshFiles, spec("Shape", "partClass:PartClass*@3")),
	partDefaults
)
define(
	"MeshPart",
	"Structure",
	"list",
	merge(partBase, fidelity, spec("Mesh", "meshId:s,textureId>TextureID:s,fallback:b=false@5")),
	partDefaults
)
define("Seat", "Structure", "list", merge(partBase, seating, shaping), seatDefaults)
define("Attachment", "Structure", "list", merge(placement, anchor))
define(
	"Motor6D",
	"Structure",
	"none",
	merge(joint, spec("Joint", "c0Position:v@3,c0Rotation:v@4,c1Position:v@5,c1Rotation:v@6"))
)
define("Weld", "Structure", "none", merge(joint, weldState, spec("Joint", "c0:a@3,c1:a@4")))
define("WeldConstraint", "Structure", "none", merge(joint, spec("Joint", "enabled:b=true@3")))
define("AnimationController", "Structure", "none", none)
leaf("Camera", "Structure", "fieldOfView:n")
define("PointLight", "Light", "none", light, lightDefaults)
define("SpotLight", "Light", "none", lightCone, lightDefaults)
define("SurfaceLight", "Light", "none", lightCone, lightDefaults)
leaf("Atmosphere", "Light", "color:c,decay:c,density:n~unit,glare:n,haze:n,offset:n")
leaf(
	"Sky",
	"Light",
	"celestialBodiesShown:b,moonAngularSize:n,moonTextureId:s,skyboxBk:s,skyboxDn:s,skyboxFt:s,skyboxLf:s,skyboxRt:s,skyboxUp:s,starCount:n~positive,sunAngularSize:n,sunTextureId:s"
)
leaf("Clouds", "Light", "color:c,cover:n~unit,density:n~unit,enabled:b")
leaf("ColorCorrectionEffect", "Light", "brightness:n,contrast:n,saturation:n,tintColor:c,enabled:b")
leaf("BloomEffect", "Light", "intensity:n~positive,size:n~positive,threshold:n~positive,enabled:b")
leaf("SunRaysEffect", "Light", "intensity:n~unit,spread:n~unit,enabled:b")
leaf(
	"DepthOfFieldEffect",
	"Light",
	"farIntensity:n~unit,nearIntensity:n~unit,focusDistance:n~positive,inFocusRadius:n~positive,enabled:b"
)
define("SurfaceAppearance", "Surface", "none", merge(appearanceStyle, mapSpec))
define("Decal", "Surface", "none", image, imageDefaults)
define(
	"Texture",
	"Surface",
	"none",
	merge(
		image,
		spec(
			"Image",
			"tileU>StudsPerTileU:n~tile@5,tileV>StudsPerTileV:n~tile@6,offsetU>OffsetStudsU:n@7,offsetV>OffsetStudsV:n@8"
		)
	),
	imageDefaults
)
leaf(
	"Highlight",
	"Effect",
	"adornee:d,depthMode:HighlightDepthMode,fillColor:c,outlineColor:c,fillTransparency:n~unit,outlineTransparency:n~unit,enabled:b"
)
leaf(
	"Trail",
	"Effect",
	"attachment0:d,attachment1:d,color:a~cs,brightness:n~positive,transparency:a~ns,lightEmission:n~unit,lightInfluence:n~unit,faceCamera:b,enabled:b,lifetime:n~positive,minLength:n~positive,maxLength:n~positive,widthScale:a~ns,texture:s,textureLength:n~tile,textureMode:TextureMode"
)
define(
	"Beam",
	"Effect",
	"none",
	merge(
		spec(
			"Beam",
			"attachment0:d,attachment1:d,width0:n~positive,width1:n~positive,curveSize0:n,curveSize1:n,segments:n~positive,faceCamera:b,enabled:b=true,brightness:n~positive@1"
		),
		spec(
			"Appearance",
			"color:a~cs,transparency:a~ns,lightEmission:n~unit,lightInfluence:n~unit,texture:s,textureLength:n~tile,textureSpeed:n,textureMode:TextureMode,zOffset:n@10"
		)
	)
)
define(
	"ParticleEmitter",
	"Effect",
	"none",
	merge(
		spec(
			"ParticleEmitter",
			"brightness:n~positive,zOffset:n,squash:a~ns,lockedToPart:b,flipbookLayout:ParticleFlipbookLayout,flipbookMode:ParticleFlipbookMode"
		),
		spec(
			"Appearance",
			"texture:s,color:a~cs,size:a~ns,transparency:a~ns,lightEmission:n~unit,lightInfluence:n~unit,rotation:a~nr,rotSpeed:a~nr,orientation:ParticleOrientation"
		),
		spec(
			"Emission",
			"rate:n~positive,lifetime:a~nr,speed:a~nr,spreadAngle:a~v2,acceleration:v,drag:n~positive,windAffectsDrag:b,shape:ParticleEmitterShape,shapeStyle:ParticleEmitterShapeStyle,emissionDirection:NormalId,enabled:b=true"
		)
	)
)
leaf("Fire", "Effect", "color:c,secondaryColor:c,heat:n,size:n~positive,enabled:b=true")
leaf("Smoke", "Effect", "color:c,opacity:n~unit,riseVelocity:n,size:n~positive,enabled:b=true")
leaf("Sparkles", "Effect", "color>SparkleColor:c,enabled:b=true")
define(
	"SpecialMesh",
	"Mesh",
	"none",
	spec("Mesh", "meshId:s,textureId:s,scale:v,offset:v,meshType:MeshType,vertexColor:v")
)
leaf(
	"Sound",
	"Audio",
	"soundId:s,volume:n~positive,playbackSpeed:n~positive,looped:b,playing:b,rollOffMinDistance:n~positive,rollOffMaxDistance:n~positive"
)
local patternSpec = spec(
	"Pattern",
	"mode:PatternMode,count:n,columns:n,rows:n,radius:n,extent:v,spacing:v,namePattern:s,indexOrigin:n,variantBy:PatternVariant,variants:a*,order:PatternOrder,fit:b,gap:v,phase:n*,position:v!Transform@1,rotation:v!Transform@2,size:v!Geometry@1,color:c!Surface@1"
)

local function schema(): Design.Library
	local iterated: { Design.ItemField } = {}
	for _, item in Patterns.fields do
		iterated[#iterated + 1] = { id = item.id, type = item.type, luauType = item.luauType }
	end
	local kinds: { [string]: Design.Kind } = {
		Pattern = {
			fields = table.clone(patternSpec.fields),
			children = "template",
			template = "render",
			iteration = { fields = iterated },
			category = "Structure",
			call = "Design.Pattern",
			build = schemaOnly,
		},
		Array = {
			fields = {},
			children = "template",
			template = "render",
			source = "from",
			key = "key",
			staticRows = true,
			category = "Structure",
			call = "Design.Array",
			build = schemaOnly,
		},
	}
	for name, definition in definitions do
		kinds[name] = {
			fields = table.clone(definition.spec.fields),
			defaults = definition.defaults,
			children = definition.children,
			category = definition.category,
			call = "Design." .. name,
			build = schemaOnly,
		}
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
		categories = words "Structure,Light,Surface,Effect,Audio",
		kinds = kinds,
	}
end

return {
	choices = CHOICES,
	definitions = definitions,
	schema = schema,
	none = none,
	physics = physics,
	finish = finish,
	shaping = shaping,
	streaming = streaming,
	meshFiles = meshFiles,
	fidelity = fidelity,
	seating = seating,
	anchor = anchor,
	appearanceStyle = appearanceStyle,
	mapSpec = mapSpec,
	joint = joint,
	weldState = weldState,
}
