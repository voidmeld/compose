--!strict

local UI = require "./ui"
local Environment = require "./environment"
local Math = require "./math"
local Compose = require "../core"
local Design = require "./types"
local Patterns = require "./patterns"

type Resolved = Design.Resolved
type Props = { [string]: Resolved }
type Fields = { [string]: Design.Field }
type Convert = "n" | "b" | "s" | "c" | "v2" | "v3" | "r" | "ns" | "cs" | "u" | "nn" | "t" | "h" | "a"
type Binding = { property: string, convert: Convert, enum: string? }
type Bindings = { [string]: Binding }
type Build = (props: Props, children: { unknown }, name: string) -> unknown
export type Sequences = {
	numberSequence: ({ { number } }) -> unknown,
	colorSequence: ({ { number } }) -> unknown,
	numberRange: (low: number, high: number) -> unknown,
}

local function words(list: string): { string }
	return string.split(list, ",")
end

local FIELD_TYPES: { [string]: Design.FieldType } = {
	n = "number",
	b = "boolean",
	s = "string",
	c = "color",
	v = "vector3",
	o = "choice",
	a = "value",
	d = "node",
}
local CONVERTS: { [string]: Convert } = {
	n = "n",
	b = "b",
	s = "s",
	c = "c",
	v2 = "v2",
	v3 = "v3",
	r = "r",
	ns = "ns",
	cs = "cs",
	u = "u",
	nn = "nn",
	t = "t",
	h = "h",
	a = "a",
}

local MATERIALS =
	words "SmoothPlastic,Plastic,Neon,Glass,Metal,CorrodedMetal,Wood,WoodPlanks,Concrete,Cobblestone,Rock,Slate,Basalt,Limestone,Grass,Ground,Mud,Fabric,ForceField,Asphalt,Brick,Cardboard,Carpet,CeramicTiles,ClayRoofTiles,CrackedLava,DiamondPlate,Foil,Glacier,Granite,Ice,LeafyGrass,Leather,Marble,Pavement,Pebble,Plaster,RoofShingles,Rubber,Salt,Sand,Sandstone,Snow"
local MATERIAL_NAMES: { [string]: boolean } = {}
for _, name in MATERIALS do
	MATERIAL_NAMES[name] = true
end
local SURFACE_TYPES = words "Smooth,Glue,Weld,Studs,Inlet,Universal,Hinge,Motor,SteppingMotor,SmoothNoOutlines"
local SHAPES = words "Block,Ball,Cylinder,Wedge,CornerWedge"
local FACES = words "Front,Back,Top,Bottom,Left,Right"
local TEXTURE_MODES = words "Stretch,Wrap,Static"
local MAPS = {
	{ "colorMap", "ColorMap" },
	{ "normalMap", "NormalMap" },
	{ "roughnessMap", "RoughnessMap" },
	{ "metalnessMap", "MetalnessMap" },
}

local function pascal(name: string): string
	return name:sub(1, 1):upper() .. name:sub(2)
end

local function schemaOnly(): unknown
	error "schema only"
end

local function merge(...: Fields): Fields
	local fields: Fields = {}
	for index = 1, select("#", ...) do
		for key, item in select(index, ...) do
			fields[key] = item
		end
	end
	return fields
end

local function gf(group: string, spec: string, choices: { [string]: { string } }?): Fields
	local fields: Fields = {}
	local order = 0
	for _, entry in string.split(spec, ",") do
		if entry == "" then
			continue
		end
		local rest = entry
		local explicitGroup: string?, explicitOrder: number?, default: Design.Literal?, advanced: boolean? =
			nil, nil, nil, nil
		local atPos = string.find(rest, "@", 1, true)
		if atPos then
			explicitOrder = tonumber(string.sub(rest, atPos + 1))
			rest = string.sub(rest, 1, atPos - 1)
		end
		local bangPos = string.find(rest, "!", 1, true)
		if bangPos then
			explicitGroup = string.sub(rest, bangPos + 1)
			rest = string.sub(rest, 1, bangPos - 1)
		end
		if string.sub(rest, -1) == "*" then
			advanced = true
			rest = string.sub(rest, 1, -2)
		end
		local eqPos = string.find(rest, "=", 1, true)
		if eqPos then
			default = string.sub(rest, eqPos + 1) == "true"
			rest = string.sub(rest, 1, eqPos - 1)
		end
		local colonPos = string.find(rest, ":", 1, true)
		assert(colonPos)
		local key = string.sub(rest, 1, colonPos - 1)
		local kind = assert(FIELD_TYPES[string.sub(rest, colonPos + 1)])
		local index = explicitOrder
		if index == nil then
			order += 1
			index = order
		end
		fields[key] = {
			type = kind,
			group = explicitGroup or group,
			order = index,
			options = if choices then choices[key] else nil,
			default = default,
			advanced = advanced,
		}
	end
	return fields
end

local function mb(spec: string): Bindings
	local result: Bindings = {}
	for _, entry in string.split(spec, ",") do
		local colon = string.find(entry, ":", 1, true)
		assert(colon)
		local left, right = string.sub(entry, 1, colon - 1), string.sub(entry, colon + 1)
		local eq = string.find(left, "=", 1, true)
		local key = if eq then string.sub(left, 1, eq - 1) else left
		local property = if eq then string.sub(left, eq + 1) else pascal(key)
		local convert = CONVERTS[right]
		result[key] = if convert
			then { property = property, convert = convert }
			else { property = property, convert = "s", enum = right }
	end
	return result
end

local placement = gf("Transform", "position:v,rotation:v,transform:a*")
local physics = gf(
	"Physics",
	"canCollide:b=true,canQuery:b=true,canTouch:b=true,castShadow:b=true,anchored:b=true,massless:b=false,archivable:b"
)
local attributes = gf("Attributes", "attributes:a*")
local surface = gf(
	"Surface",
	"color:c,material:o,transparency:n,materialVariant:s,topSurface:o*,bottomSurface:o*,reflectance:n",
	{ material = MATERIALS, topSurface = SURFACE_TYPES, bottomSurface = SURFACE_TYPES }
)
local partBase = merge(placement, physics, attributes, surface)

local function kindDef(
	category: string,
	fields: Fields,
	children: index<Design.Kind, "children">?,
	defaults: { [string]: Design.Literal }?
): Design.Kind
	return {
		fields = fields,
		defaults = defaults,
		children = children or "none",
		category = category,
		call = "",
		build = schemaOnly,
	}
end

local lightFields = gf("Light", "color:c,brightness:n,range:n,shadows:b,enabled:b=true@7")
local lightCone = merge(lightFields, gf("Light", "face:o@5,angle:n@6", { face = FACES }))
local lightDefaults: { [string]: Design.Literal } = { color = "#FFE8C2", brightness = 1, range = 12 }
local imageFields = gf("Image", "image:s,face:o,color:c,transparency:n", { face = FACES })
local imageDefaults: { [string]: Design.Literal } = { face = "Front" }
local partDefaults: { [string]: Design.Literal } =
	{ size = { 4, 1, 4 }, position = { 0, 0.5, 0 }, color = "#A3A2A5", material = "SmoothPlastic" }
local seatDefaults: { [string]: Design.Literal } =
	{ size = { 2, 1, 2 }, position = { 0, 0.5, 0 }, color = "#A3A2A5", material = "SmoothPlastic" }

type ScalarSpec = { name: string, category: string, group: string?, spec: string, choices: { [string]: { string } }? }
local SCALAR_SPECS: { ScalarSpec } = {
	{ name = "Atmosphere", category = "Light", spec = "color:c,decay:c,density:n,glare:n,haze:n,offset:n" },
	{
		name = "Sky",
		category = "Light",
		spec = "celestialBodiesShown:b,moonAngularSize:n,moonTextureId:s,skyboxBk:s,skyboxDn:s,skyboxFt:s,skyboxLf:s,skyboxRt:s,skyboxUp:s,starCount:n,sunAngularSize:n,sunTextureId:s",
	},
	{ name = "Clouds", category = "Light", spec = "color:c,cover:n,density:n,enabled:b" },
	{
		name = "ColorCorrectionEffect",
		category = "Light",
		spec = "brightness:n,contrast:n,saturation:n,tintColor:c,enabled:b",
	},
	{ name = "BloomEffect", category = "Light", spec = "intensity:n,size:n,threshold:n,enabled:b" },
	{ name = "SunRaysEffect", category = "Light", spec = "intensity:n,spread:n,enabled:b" },
	{
		name = "DepthOfFieldEffect",
		category = "Light",
		spec = "farIntensity:n,nearIntensity:n,focusDistance:n,inFocusRadius:n,enabled:b",
	},
	{ name = "Camera", category = "Structure", spec = "fieldOfView:n" },
	{
		name = "Highlight",
		category = "Effect",
		spec = "adornee:d,depthMode:o,fillColor:c,outlineColor:c,fillTransparency:n,outlineTransparency:n,enabled:b",
		choices = { depthMode = words "AlwaysOnTop,Occluded" },
	},
	{
		name = "Trail",
		category = "Effect",
		spec = "attachment0:d,attachment1:d,color:a,brightness:n,transparency:a,lightEmission:n,lightInfluence:n,faceCamera:b,enabled:b,lifetime:n,minLength:n,maxLength:n,widthScale:a,texture:s,textureLength:n,textureMode:o",
		choices = { textureMode = TEXTURE_MODES },
	},
	{
		name = "SpecialMesh",
		category = "Mesh",
		group = "Mesh",
		spec = "meshId:s,textureId:s,scale:v,offset:v,meshType:o,vertexColor:v",
		choices = { meshType = words "FileMesh,Brick,Sphere,Cylinder,Head,Wedge,Torso" },
	},
	{
		name = "Motor6D",
		category = "Structure",
		group = "Joint",
		spec = "part0:d,part1:d,c0Position:v,c0Rotation:v,c1Position:v,c1Rotation:v",
	},
	{ name = "Weld", category = "Structure", group = "Joint", spec = "part0:d,part1:d,c0:a,c1:a,enabled:b=true" },
	{ name = "WeldConstraint", category = "Structure", group = "Joint", spec = "part0:d,part1:d,enabled:b=true" },
	{ name = "AnimationController", category = "Structure", spec = "" },
	{ name = "Fire", category = "Effect", spec = "color:c,secondaryColor:c,heat:n,size:n,enabled:b=true" },
	{ name = "Smoke", category = "Effect", spec = "color:c,opacity:n,riseVelocity:n,size:n,enabled:b=true" },
	{ name = "Sparkles", category = "Effect", spec = "color:c,enabled:b=true" },
	{
		name = "Sound",
		category = "Audio",
		spec = "soundId:s,volume:n,playbackSpeed:n,looped:b,playing:b,rollOffMinDistance:n,rollOffMaxDistance:n",
	},
}

local patternFields: { Design.ItemField } = {}
for _, item in Patterns.fields do
	patternFields[#patternFields + 1] = { id = item.id, type = item.type, luauType = item.luauType }
end

local function kinds(): { [string]: Design.Kind }
	local defs: { [string]: Design.Kind } = {
		Pattern = {
			fields = gf(
				"Pattern",
				"mode:o,count:n,columns:n,rows:n,radius:n,extent:v,spacing:v,namePattern:s,indexOrigin:n,variantBy:o,variants:a*,order:o,fit:b,gap:v,phase:n*,position:v!Transform@1,rotation:v!Transform@2,size:v!Geometry@1,color:c!Surface@1",
				{ mode = words "linear,grid,radial", variantBy = words "index,sum", order = words "row,column" }
			),
			children = "template",
			template = "render",
			iteration = { fields = patternFields },
			category = "Structure",
			call = "",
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
			call = "",
			build = schemaOnly,
		},
		Model = kindDef(
			"Structure",
			merge(
				placement,
				attributes,
				gf(
					"Model",
					"streamingMode:o,primaryPart:d",
					{ streamingMode = words "Default,Atomic,Persistent,PersistentPerPlayer" }
				)
			),
			"list"
		),
		Accessory = kindDef("Structure", {}, "list"),
		WorldModel = kindDef("Structure", {}, "list"),
		Bone = kindDef("Structure", placement, "list"),
		Fragment = kindDef("Structure", placement, "list"),
		Folder = kindDef("Structure", {}, "list"),
		Part = kindDef(
			"Structure",
			merge(
				partBase,
				gf(
					"Shape",
					"shape:o,size:v,partClass:o*",
					{ shape = SHAPES, partClass = words "Auto,Part,WedgePart,CornerWedgePart" }
				),
				gf("Mesh", "meshId:s,textureId:s")
			),
			"list",
			partDefaults
		),
		MeshPart = kindDef(
			"Structure",
			merge(
				partBase,
				gf("Shape", "size:v@2"),
				gf("Mesh", "meshId:s,textureId:s,collisionFidelity:o,renderFidelity:o,fallback:b=false", {
					collisionFidelity = words "Default,Box,Hull,PreciseConvexDecomposition",
					renderFidelity = words "Automatic,Precise,Performance",
				})
			),
			"list",
			partDefaults
		),
		Seat = kindDef(
			"Structure",
			merge(partBase, gf("Shape", "shape:o,size:v", { shape = SHAPES }), gf("Seat", "disabled:b=false")),
			"list",
			seatDefaults
		),
		Attachment = kindDef("Structure", merge(placement, gf("Attachment", "axis:v,worldPosition:v")), "list"),
		PointLight = kindDef("Light", lightFields, "none", lightDefaults),
		SpotLight = kindDef("Light", lightCone, "none", lightDefaults),
		SurfaceLight = kindDef("Light", lightCone, "none", lightDefaults),
		SurfaceAppearance = kindDef(
			"Surface",
			merge(
				gf("Maps", "colorMap:s,normalMap:s,roughnessMap:s,metalnessMap:s"),
				gf("Appearance", "color:c,alphaMode:o", { alphaMode = words "Overlay,Transparency,Opaque,TintMask" })
			)
		),
		Decal = kindDef("Surface", imageFields, "none", imageDefaults),
		Texture = kindDef(
			"Surface",
			merge(imageFields, gf("Image", "tileU:n@5,tileV:n@6,offsetU:n@7,offsetV:n@8")),
			"none",
			imageDefaults
		),
		ParticleEmitter = kindDef(
			"Effect",
			merge(
				gf(
					"ParticleEmitter",
					"brightness:n,zOffset:n,squash:a,lockedToPart:b,flipbookLayout:o,flipbookMode:o",
					{
						flipbookLayout = words "None,Grid2x2,Grid4x4,Grid8x8,Custom",
						flipbookMode = words "Loop,OneShot,PingPong,Random",
					}
				),
				gf(
					"Appearance",
					"texture:s,color:a,size:a,transparency:a,lightEmission:n,lightInfluence:n,rotation:a,rotSpeed:a,orientation:o",
					{
						orientation = words "FacingCamera,FacingCameraWorldUp,VelocityParallel,VelocityPerpendicular",
					}
				),
				gf(
					"Emission",
					"rate:n,lifetime:a,speed:a,spreadAngle:a,acceleration:v,drag:n,windAffectsDrag:b,shape:o,shapeStyle:o,emissionDirection:o,enabled:b=true",
					{
						shape = words "Box,Sphere,Cylinder,Disc",
						shapeStyle = words "Volume,Surface",
						emissionDirection = FACES,
					}
				)
			)
		),
		Beam = kindDef(
			"Effect",
			merge(
				gf(
					"Beam",
					"attachment0:d,attachment1:d,width0:n,width1:n,curveSize0:n,curveSize1:n,segments:n,faceCamera:b,enabled:b=true,brightness:n@1"
				),
				gf(
					"Appearance",
					"color:a,transparency:a,lightEmission:n,lightInfluence:n,texture:s,textureLength:n,textureSpeed:n,textureMode:o,zOffset:n@10",
					{
						textureMode = TEXTURE_MODES,
					}
				)
			)
		),
	}
	for _, spec in SCALAR_SPECS do
		defs[spec.name] = kindDef(spec.category, gf(spec.group or spec.name, spec.spec, spec.choices))
	end
	return defs
end

local physicsBindings = mb "archivable:b,canCollide:b,canQuery:b,canTouch:b,castShadow:b,anchored:b,massless:b"
local lightBindings = mb "color:c,brightness:n,range:h,shadows:b,enabled:b,face:NormalId,angle:a"
local imageBindings =
	mb "transparency:u,face:NormalId,tileU=StudsPerTileU:t,tileV=StudsPerTileV:t,offsetU=OffsetStudsU:n,offsetV=OffsetStudsV:n"
local meshBindings = mb "collisionFidelity:CollisionFidelity,renderFidelity:RenderFidelity"
local weldBindings = mb "enabled:b"
local appearanceBindings = mb "color:c,alphaMode:AlphaMode"
local seatBindings = mb "disabled:b"
local attachmentBindings = mb "axis:v3,worldPosition:v3"
local attachmentLinks = { { "attachment0", "Attachment0" }, { "attachment1", "Attachment1" } }
local partLinks = { { "part0", "Part0" }, { "part1", "Part1" } }

local PLAIN_BINDINGS: { [string]: { bindings: Bindings, links: { { string } }? } } = {
	SpecialMesh = { bindings = mb "meshId:s,textureId:s,scale:v3,offset:v3,meshType:MeshType,vertexColor:v3" },
	Atmosphere = { bindings = mb "color:c,decay:c,density:u,glare:n,haze:n,offset:n" },
	Sky = {
		bindings = mb "celestialBodiesShown:b,moonAngularSize:n,moonTextureId:s,skyboxBk:s,skyboxDn:s,skyboxFt:s,skyboxLf:s,skyboxRt:s,skyboxUp:s,starCount:nn,sunAngularSize:n,sunTextureId:s",
	},
	Clouds = { bindings = mb "color:c,cover:u,density:u,enabled:b" },
	ColorCorrectionEffect = { bindings = mb "brightness:n,contrast:n,saturation:n,tintColor:c,enabled:b" },
	BloomEffect = { bindings = mb "intensity:nn,size:nn,threshold:nn,enabled:b" },
	SunRaysEffect = { bindings = mb "intensity:u,spread:u,enabled:b" },
	DepthOfFieldEffect = { bindings = mb "farIntensity:u,nearIntensity:u,focusDistance:nn,inFocusRadius:nn,enabled:b" },
	Camera = { bindings = mb "fieldOfView:n" },
	Highlight = {
		bindings = mb "depthMode:HighlightDepthMode,fillColor:c,outlineColor:c,fillTransparency:u,outlineTransparency:u,enabled:b",
		links = { { "adornee", "Adornee" } },
	},
	Trail = {
		bindings = mb "color:cs,brightness:nn,transparency:ns,lightEmission:u,lightInfluence:u,faceCamera:b,enabled:b,lifetime:nn,minLength:nn,maxLength:nn,widthScale:ns,texture:s,textureLength:t,textureMode:TextureMode",
		links = attachmentLinks,
	},
	PointLight = { bindings = lightBindings },
	SpotLight = { bindings = lightBindings },
	SurfaceLight = { bindings = lightBindings },
	ParticleEmitter = {
		bindings = mb "brightness:nn,zOffset:n,squash:ns,lockedToPart:b,flipbookLayout:ParticleFlipbookLayout,flipbookMode:ParticleFlipbookMode,texture:s,color:cs,size:ns,transparency:ns,lightEmission:u,lightInfluence:u,rotation:r,rotSpeed:r,orientation:ParticleOrientation,rate:nn,lifetime:r,speed:r,spreadAngle:v2,acceleration:v3,drag:nn,windAffectsDrag:b,shape:ParticleEmitterShape,shapeStyle:ParticleEmitterShapeStyle,emissionDirection:NormalId,enabled:b",
	},
	Beam = {
		bindings = mb "zOffset:n,brightness:nn,width0:nn,width1:nn,curveSize0:n,curveSize1:n,segments:nn,faceCamera:b,color:cs,transparency:ns,lightEmission:u,lightInfluence:u,texture:s,textureLength:t,textureSpeed:n,textureMode:TextureMode,enabled:b",
		links = attachmentLinks,
	},
	WeldConstraint = { bindings = weldBindings, links = partLinks },
	Fire = { bindings = mb "color:c,secondaryColor:c,heat:n,size:nn,enabled:b" },
	Smoke = { bindings = mb "color:c,opacity:u,riseVelocity:n,size:nn,enabled:b" },
	Sparkles = { bindings = mb "color=SparkleColor:c,enabled:b" },
	Sound = {
		bindings = mb "soundId:s,volume:nn,playbackSpeed:nn,looped:b,playing:b,rollOffMinDistance:nn,rollOffMaxDistance:nn",
	},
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
		categories = words "Structure,Light,Surface,Effect,Audio",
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
		slots[cursor], sources[uri] = uri, source
		cursor = cursor % capacity + 1
	end
	local function apply(property: Resolved?, set: (Design.Literal?) -> ())
		if property == nil then
			return
		end
		if property.readable then
			local readable = property.readable
			Compose.watch(function(use: Compose.Use)
				set(use(readable))
			end)
		else
			set(property.literal)
		end
	end
	local function setMany(target: Compose.Node, entries: { [string]: unknown })
		for key, value in entries do
			ui.set(target, key, value)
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
	local function frameOf(position: UI.Vector, rotation: UI.Vector): { number }
		return Math.multiply(
			Math.frame(position),
			Math.rotation(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z))
		)
	end
	local function place(props: Props, set: ({ number }) -> ())
		local position: UI.Vector = { X = 0, Y = 0, Z = 0 }
		local rotation: UI.Vector = { X = 0, Y = 0, Z = 0 }
		local transform = Math.frame { X = 0, Y = 0, Z = 0 }
		local function update()
			set(Math.multiply(transform, frameOf(position, rotation)))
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
						local operand = if pos ~= nil then pos else angles
						assert(type(operand) == "table" and #operand == 3, "A transform operation needs three numbers")
						local x, y, z = operand[1], operand[2], operand[3]
						assert(
							type(x) == "number" and type(y) == "number" and type(z) == "number",
							"A transform operation needs three numbers"
						)
						local components = if pos ~= nil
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
	local function converted(binding: Binding, value: Design.Literal?): unknown
		local kind = binding.convert
		if kind == "n" then
			return if type(value) == "number" then value else nil
		elseif kind == "nn" then
			return if type(value) == "number" then math.max(value, 0) else nil
		elseif kind == "u" then
			return if type(value) == "number" then math.clamp(value, 0, 1) else nil
		elseif kind == "h" then
			return if type(value) == "number" then math.clamp(value, 0, 60) else nil
		elseif kind == "a" then
			return if type(value) == "number" then math.clamp(value, 0, 180) else nil
		elseif kind == "t" then
			return if type(value) == "number" then math.max(value, 0.01) else nil
		elseif kind == "b" then
			return value == true
		elseif kind == "s" then
			local item = text(value)
			return if item == nil then nil elseif binding.enum then ui.values.enum(binding.enum, item) else item
		elseif kind == "c" then
			return hexColor(value)
		elseif kind == "v3" then
			local extent = vector(value, { X = 0, Y = 0, Z = 0 })
			return ui.values.vector3(extent.X, extent.Y, extent.Z)
		elseif kind == "v2" then
			local x, y = pair(value)
			return if x and y then ui.values.vector2(x, y) else nil
		elseif kind == "r" then
			local low, high = pair(value)
			return if low and high and sequences then sequences.numberRange(low, high) else nil
		elseif kind == "ns" then
			local points = sequence(value, false)
			return if points and sequences then sequences.numberSequence(points) else nil
		end
		local points = sequence(value, true)
		return if points and sequences then sequences.colorSequence(points) else nil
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
	local followers: { [Compose.Node]: true } = setmetatable({}, { __mode = "k" })
	local function holding(className: string, children: { unknown }): Compose.Node
		local list: { unknown } = {}
		for _, child in children do
			if child ~= nil then
				list[#list + 1] = child
			end
		end
		return ui.runtime.constructors[className](list)
	end
	local function container(className: string): Build
		return function(_props: Props, children: { unknown }): unknown
			return holding(className, children)
		end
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
			local model = ui.new "Model"
			local function vectorLiteral(value: { number }): Design.Literal
				local result: { [string | number]: Design.Literal } = {}
				for index, component in value do
					result[index] = component
				end
				return result
			end
			for _, row in Patterns.rows(config) do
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
				setMany(primary, {
					Name = "Pivot",
					Anchored = true,
					Transparency = 1,
					CanCollide = false,
					CanQuery = false,
					Size = ui.values.vector3(0.2, 0.2, 0.2),
				})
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
		Folder = container "Folder",
		Accessory = container "Accessory",
		WorldModel = container "WorldModel",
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
			local texture, generation = "", 0
			local status = Compose.cell(if props.meshId then "loading" else "fallback")
			ui.runtime.decorate(part, { Attributes = { MeshStatus = status } })
			local block: Compose.Node? = nil
			if props.fallback then
				local fallback = ui.new "Part"
				setMany(fallback, {
					Name = "Fallback",
					Anchored = false,
					Massless = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
				})
				setMany(ui.new "WeldConstraint", { Part0 = part, Part1 = fallback, Parent = fallback })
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
				local current, loader: (string) -> unknown = generation, load
				local function install(source: unknown): boolean
					local applied = pcall(function()
						ui.call(part, "ApplyMesh", source)
					end)
					pcall(ui.set, part, "TextureID", texture)
					status:set(if applied then "ready" else "fallback")
					return applied
				end
				if sources[uri] ~= nil then
					install(sources[uri])
					return
				end
				ui.runtime.scheduler().after(0, function()
					if current ~= generation then
						return
					end
					if sources[uri] ~= nil then
						install(sources[uri])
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
			local surfaceProps = props
			if load and props.meshId then
				local transparency = props.transparency
				surfaceProps = table.clone(props)
				surfaceProps.transparency = {
					readable = Compose.formula(function(use: Compose.Use): Design.Literal?
						if use(status) == "loading" then
							return 1
						end
						local live = if transparency then transparency.readable else nil
						return if live then use(live) elseif transparency then transparency.literal else 0
					end),
				}
			end
			body(part, surfaceProps)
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
			local owner, timers = assert(Compose.currentOwner()), ui.runtime.scheduler()
			local maps: { [string]: string } = {}
			local current, held: Compose.Owner?, generation = appearance, nil, 0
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
					local requested, loader: ({ [string]: string }) -> unknown = generation, load
					timers.replace("maps", 0, function()
						local parent, previous, request = ui.get(current, "Parent"), held, table.clone(maps)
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
								destroy(made)
								return
							end
							parent, previous = ui.get(current, "Parent"), held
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
			bind(attachment, props, attachmentBindings)
			return attachment
		end,
		Bone = function(props: Props, children: { unknown }): unknown
			local bone = holding("Bone", children)
			place(props, function(frame: { number })
				ui.set(bone, "CFrame", ui.values.cframe(frame))
			end)
			return bone
		end,
		Motor6D = function(props: Props): unknown
			local motor = ui.new "Motor6D"
			for _, joint in { { "c0Position", "c0Rotation", "C0" }, { "c1Position", "c1Rotation", "C1" } } do
				local position: UI.Vector, rotation: UI.Vector = { X = 0, Y = 0, Z = 0 }, { X = 0, Y = 0, Z = 0 }
				local function update()
					ui.set(motor, joint[3], ui.values.cframe(frameOf(position, rotation)))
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
			link(motor, props, partLinks)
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
			link(weld, props, partLinks)
			return weld
		end,
		AnimationController = function(): unknown
			local controller = ui.new "AnimationController"
			ui.set(ui.new "Animator", "Parent", controller)
			return controller
		end,
	}
	builds.Fragment = builds.Model
	for className, entry in PLAIN_BINDINGS do
		builds[className] = function(props: Props): unknown
			local node = ui.new(className)
			bind(node, props, entry.bindings)
			if entry.links then
				link(node, props, entry.links)
			end
			return node
		end
	end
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
	local aliases, childCount, class = nativeAliases[kind], #props, kind
	if kind == "Part" then
		local selected = fields.partClass
		if selected == "WedgePart" or selected == "CornerWedgePart" then
			class = selected
		elseif selected == nil or selected == "Auto" then
			class = if fields.shape == "Wedge"
				then "WedgePart"
				elseif fields.shape == "CornerWedge" then "CornerWedgePart"
				else kind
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
			else pascal(key)
		props[property] = value
	end
	return construct(class, props, label)
end

local function decorative(fields: Compose.Props): Compose.Props
	local result: Compose.Props = { canCollide = false, canQuery = false, canTouch = false, anchored = true }
	for key, value in fields do
		result[key] = value
	end
	return result
end

return {
	create = create,
	schema = schema,
	renderLayer = renderLayer,
	parts = Patterns.parts,
	decorative = decorative,
	contract = UI.contract,
}
