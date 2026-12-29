--!strict

local apply = require "./apply-property"
local UI = require "./ui"
local Environment = require "./environment"
local Math = require "./math"
local Compose = require "../core"
local Design = require "./types"
local Patterns = require "./patterns"

type Resolved = Design.Resolved
type Props = { [string]: Resolved }
type Defaults = { [string]: Design.Literal }
type Build = (props: Props, children: { unknown }, name: string) -> unknown
type Binding = { property: string, convert: string, enum: string? }
type Spec = { fields: { [string]: Design.Field }, bindings: { [string]: Binding } }
type Definition = { category: string, children: Design.Children, defaults: Defaults?, spec: Spec }
export type Sequences = {
	numberSequence: ({ { number } }) -> unknown,
	colorSequence: ({ { number } }) -> unknown,
	numberRange: (low: number, high: number) -> unknown,
}

local ZERO: UI.Vector = { X = 0, Y = 0, Z = 0 }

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
	local function setMany(target: Compose.Node, entries: { [string]: unknown })
		for key, value in entries do
			ui.set(target, key, value)
		end
	end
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
	local function text(value: Design.Literal?): string?
		return if type(value) == "string" then value else nil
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
		local options, name = CHOICES[enum], text(value)
		if (name == nil and convert ~= "s") or (name and convert == "listed" and not table.find(options, name)) then
			name = options[1]
		end
		return if name then ui.values.enum(enum, name) else nil
	end
	local function bind(node: Compose.Node, props: Props, value: Spec)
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
	local function body(part: Compose.Node, props: Props)
		ui.set(part, "Anchored", true)
		bind(part, props, finish)
		bind(part, props, physics)
		describe(part, props)
		place(props, function(frame: { number })
			ui.set(part, "CFrame", ui.values.cframe(frame))
		end)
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
			bind(model, props, streaming)
			describe(model, props)
			local offsets: { [Compose.Node]: { number } } = {}
			for _, part in ui.descendants(model) do
				if part ~= primary and ui.isA(part, "BasePart") then
					offsets[part] = ui.components(ui.get(part, "CFrame"))
				end
			end
			local current = Math.frame(ZERO)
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
				bind(part, props, shaping)
			end
			if props.meshId ~= nil or props.textureId ~= nil then
				local mesh = ui.new "SpecialMesh"
				ui.set(mesh, "MeshType", ui.values.enum("MeshType", "FileMesh"))
				bind(mesh, props, meshFiles)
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
			bind(part, props, fidelity)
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
				bind(fallback, props, finish)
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
			bind(appearance, props, appearanceStyle)
			for key, map in mapSpec.bindings do
				local property = map.property
				apply(props[key], function(value: Design.Literal?)
					local uri = text(value) or ""
					maps[property] = if uri ~= "" then uri else nil
					if load == nil then
						pcall(ui.set, appearance, property, uri)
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
								bind(adopted, props, appearanceStyle)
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
			bind(seat, props, shaping)
			bind(seat, props, seating)
			body(seat, props)
			return seat
		end,
		Motor6D = function(props: Props): unknown
			local motor = ui.new "Motor6D"
			for _, key in { "c0", "c1" } do
				local position, rotation = props[key .. "Position"], props[key .. "Rotation"]
				if position ~= nil or rotation ~= nil then
					place({ position = position, rotation = rotation }, function(frame: { number })
						ui.set(motor, string.upper(key), ui.values.cframe(frame))
					end)
				end
			end
			bind(motor, props, joint)
			return motor
		end,
		Weld = function(props: Props): unknown
			local weld = ui.new "Weld"
			bind(weld, props, weldState)
			for _, key in { "c0", "c1" } do
				if props[key] ~= nil then
					place({ transform = props[key] }, function(frame: { number })
						ui.set(weld, string.upper(key), ui.values.cframe(frame))
					end)
				end
			end
			bind(weld, props, joint)
			return weld
		end,
		AnimationController = function(): unknown
			local controller = ui.new "AnimationController"
			ui.set(ui.new "Animator", "Parent", controller)
			return controller
		end,
	}
	builds.Fragment = builds.Model
	for _, className in { "Attachment", "Bone" } do
		builds[className] = function(props: Props, children: { unknown }): unknown
			local node = holding(className, children)
			place(props, function(frame: { number })
				ui.set(node, "CFrame", ui.values.cframe(frame))
			end)
			bind(node, props, if className == "Attachment" then anchor else none)
			return node
		end
	end
	for className, definition in definitions do
		if builds[className] == nil then
			builds[className] = function(props: Props, children: { unknown }): unknown
				local node = holding(className, if definition.children == "list" then children else {})
				bind(node, props, definition.spec)
				return node
			end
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

local function renderLayer<T>(
	construct: (string, Compose.Props, string) -> T,
	kind: string,
	label: string,
	fields: { read [string | number]: unknown },
	bindings: Compose.Props?
): T
	local definition = definitions[kind]
	assert(definition or kind == "Pattern" or kind == "Array", "Unknown 3D layer " .. kind)
	assert(definition and kind ~= "Fragment" and kind ~= "AnimationController", "Expected a native 3D layer")
	local props: Compose.Props = if bindings then table.clone(bindings) else {}
	local childCount, class = #props, kind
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
		local binding = assert(definition.spec.bindings[key], kind .. " has no field " .. key)
		if key == "partClass" or (key == "shape" and class ~= kind) then
			continue
		end
		assert(
			key ~= "fallback" and not (kind == "Part" and (key == "meshId" or key == "textureId")),
			"Native layers require explicit mesh children"
		)
		assert(key ~= "rotation" or kind == "ParticleEmitter", "Supply native rotation as a transform")
		props[if key == "transform" then "CFrame" else binding.property] = value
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
