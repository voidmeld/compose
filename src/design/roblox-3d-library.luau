--!strict

local UI = require "./ui"
local Environment = require "./environment"
local Fields = require "./roblox-3d-fields"
local Math = require "./math"
local Compose = require "../core"
local Design = require "./types"
local Patterns = require "./patterns"
local Values = require "./roblox-3d-values"
local createMesh = require "./roblox-3d-mesh"

type Props = { [string]: Design.Resolved }
type Build = (props: Props, children: { unknown }, name: string) -> unknown
export type Sequences = Values.Sequences

local function directed(children: { unknown }): boolean
	for _, child in children do
		if type(child) == "function" then
			return true
		end
	end
	return false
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
	local values = Values.create(ui, sequences)
	local setMany, place, follow, bind = values.setMany, values.place, values.follow, values.bind
	local holding, describe, body = values.holding, values.describe, values.body
	local followers: { [Compose.Node]: true } = setmetatable({}, { __mode = "k" })
	local mesh = createMesh(ui, values, capacity, followers)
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
			bind(model, props, Fields.streaming)
			describe(model, props)
			local offsets: { [Compose.Node]: { number } } = {}
			for _, part in ui.descendants(model) do
				if part ~= primary and ui.isA(part, "BasePart") then
					offsets[part] = ui.components(ui.get(part, "CFrame"))
				end
			end
			local current = Math.frame(Values.ZERO)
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
				bind(part, props, Fields.shaping)
			end
			if props.meshId ~= nil or props.textureId ~= nil then
				local mesh = ui.new "SpecialMesh"
				ui.set(mesh, "MeshType", ui.values.enum("MeshType", "FileMesh"))
				bind(mesh, props, Fields.meshFiles)
				ui.set(mesh, "Parent", part)
			end
			body(part, props)
			return part
		end,
		MeshPart = mesh.MeshPart,
		SurfaceAppearance = mesh.SurfaceAppearance,
		Seat = function(props: Props, children: { unknown }): unknown
			local seat = holding("Seat", children)
			bind(seat, props, Fields.shaping)
			bind(seat, props, Fields.seating)
			body(seat, props)
			return seat
		end,
		Motor6D = function(props: Props): unknown
			local motor = ui.new "Motor6D"
			for _, key in { "c0", "c1" } do
				local position, rotation = props[key .. "Position"], props[key .. "Rotation"]
				if position ~= nil or rotation ~= nil then
					follow(motor, string.upper(key), { position = position, rotation = rotation })
				end
			end
			bind(motor, props, Fields.joint)
			return motor
		end,
		Weld = function(props: Props): unknown
			local weld = ui.new "Weld"
			bind(weld, props, Fields.weldState)
			for _, key in { "c0", "c1" } do
				if props[key] ~= nil then
					follow(weld, string.upper(key), { transform = props[key] })
				end
			end
			bind(weld, props, Fields.joint)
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
			follow(node, "CFrame", props)
			bind(node, props, if className == "Attachment" then Fields.anchor else Fields.none)
			return node
		end
	end
	for className, definition in Fields.definitions do
		if builds[className] == nil then
			builds[className] = function(props: Props, children: { unknown }): unknown
				local node = holding(className, if definition.children == "list" then children else {})
				bind(node, props, definition.spec)
				return node
			end
		end
	end

	local library = Fields.schema()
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
	local definition = Fields.definitions[kind]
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
	schema = Fields.schema,
	renderLayer = renderLayer,
	parts = Patterns.parts,
	decorative = decorative,
	contract = UI.contract,
}
