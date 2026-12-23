--!strict

local UI = require "./ui"
local Math = require "./math"
local Compose = require "../src/core"
local Design = require "../src/design"
local RenderPreview = require "./render-preview"

local MAX_DISTANCE = 5000
local MODIFIERS =
	{ "LeftShift", "RightShift", "LeftControl", "RightControl", "LeftMeta", "RightMeta", "LeftSuper", "RightSuper" }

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
export type Scene = {
	viewport: Compose.Node,
	world: Compose.Node,
	camera: Compose.Node,
	nodes: { [string]: Compose.Node },
	zoom: Compose.Value<number>,
	fit: () -> (),
	zoomTo: (scale: number, around: UI.Point?) -> (),
	pick: (point: UI.Point) -> string?,
	preset: Compose.ReadOnlyValue<string>,
	setCamera: (preset: Preset) -> (),
	orbit: (yaw: number, pitch: number) -> (),
	pan: (offset: UI.Point) -> (),
	play: (sequence: string) -> (),
	guides: (enabled: boolean) -> (),
	readCamera: () -> CameraState,
	reframe: () -> (),
	dispose: () -> (),
}
export type Options = {
	renderPreview: RenderPreview.RenderPreview?,
	target: Target?,
	library: Design.Library?,
	fieldOfView: number?,
	readOnly: boolean?,
	accent: unknown?,
	token: ((name: string) -> Design.Literal)?,
	resolveToken: ((name: string) -> Design.Resolved)?,
	inputs: { [string]: Design.Literal }?,
	bindings: { [string]: Design.Resolved }?,
	outputs: { [string]: (args: { Design.Literal }) -> () }?,
	slots: { [string]: () -> unknown }?,
}

local function finitePair(a: number, b: number, message: string)
	assert(a == a and b == b and math.abs(a) < math.huge and math.abs(b) < math.huge, message)
end

local function asPreset(name: string): Preset?
	return if name == "fit"
			or name == "eye-height"
			or name == "approach-20"
			or name == "close-up"
			or name == "top-down"
		then name
		else nil
end

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set = Theme.set
	local udim2, vec3, cframe, enum = ui.values.udim2, ui.values.vector3, ui.values.cframe, ui.values.enum
	local ATTRIBUTE = "ComposeDesignNode"
	local AXES = {
		{ name = "X", direction = { X = 1, Y = 0, Z = 0 }, color = ui.rgb(242, 92, 84) },
		{ name = "Y", direction = { X = 0, Y = 1, Z = 0 }, color = ui.rgb(80, 200, 120) },
		{ name = "Z", direction = { X = 0, Y = 0, Z = 1 }, color = ui.rgb(53, 129, 247) },
	}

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
			Size = vec3(size.X, size.Y, size.Z),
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
		return ui.call(instance, "GetPivot"), { X = 1, Y = 1, Z = 1 }
	end

	local function closestOnAxis(
		origin: UI.Vector,
		axis: UI.Vector,
		rayOrigin: UI.Vector,
		rayDirection: UI.Vector
	): number
		local w = Math.vsub(origin, rayOrigin)
		local b, d, e, c =
			Math.dot(axis, rayDirection),
			Math.dot(axis, w),
			Math.dot(rayDirection, w),
			Math.dot(rayDirection, rayDirection)
		local denominator = c - b * b
		return if math.abs(denominator) < 1e-6 then 0 else (b * e - c * d) / denominator
	end

	return function(session: Design.Session, parent: Compose.Node, options: Options): Scene
		local library = options.library or session.library
		local accent = options.accent or Theme.color.accent
		local target = options.target
		local viewport = set(ui.new(if target then "Frame" else "ViewportFrame"), {
			Name = "DesignScene",
			Size = udim2(1, 0, 1, 0),
			BackgroundColor3 = Theme.color.canvas,
			BorderSizePixel = 0,
			BackgroundTransparency = if target then 1 else nil,
			Ambient = if target then nil else ui.rgb(150, 150, 160),
			LightColor = if target then nil else ui.rgb(255, 250, 240),
			LightDirection = if target then nil else vec3(-1, -2, -0.6),
			Active = true,
		})
		local world = set(ui.new(if target then "Model" else "WorldModel"), {
			Name = "DesignWorld",
			Parent = if target then target.world else viewport,
		})
		local camera = if target then target.camera else ui.new "Camera"
		local previous: { [string]: unknown } = {}
		if target then
			for _, key in { "CFrame", "Focus", "FieldOfView", "CameraType" } do
				previous[key] = ui.get(camera, key)
			end
			ui.set(camera, "CameraType", enum("CameraType", "Scriptable"))
		else
			ui.set(camera, "Parent", viewport)
			ui.set(viewport, "CurrentCamera", camera)
		end
		local restoreCamera = Compose.owner.own(ui.owner, function()
			set(camera, previous)
		end)
		ui.set(camera, "FieldOfView", options.fieldOfView or (if target then ui.number(camera, "FieldOfView") else 50))
		local guides = set(ui.new "Folder", { Name = "Guides", Parent = world })
		for step = -32, 32, 4 do
			local major = step == 0
			local tone, width, fade =
				if major then Theme.color.secondary else Theme.color.grid,
				if major then 0.08 else 0.04,
				if major then 0.3 else 0.5
			set(
				helper("GridX", { X = 64, Y = 0.02, Z = width }, tone, fade),
				{ CFrame = cframe(Math.frame { X = 0, Y = 0, Z = step }), Parent = guides }
			)
			set(
				helper("GridZ", { X = width, Y = 0.02, Z = 64 }, tone, fade),
				{ CFrame = cframe(Math.frame { X = step, Y = 0, Z = 0 }), Parent = guides }
			)
		end
		ui.set(viewport, "Parent", parent)
		local nodes: { [string]: Compose.Node } = {}
		local function blocked(id: string): boolean
			local rootNode = session.document:peek().root
			local node, parentNode = Design.document.find(rootNode, id)
			while node do
				if node.locked or node.hidden then
					return true
				end
				node = parentNode
				if node then
					local _, ancestor = Design.document.find(rootNode, node.id)
					parentNode = ancestor
				end
			end
			return false
		end
		local runtime = ui.runtime
		local stopDesign: (() -> ())? = nil
		local players: { [string]: Design.Player } = {}
		local yaw, pitch, distance, focus = math.rad(35), math.rad(-28), 28, { X = 0, Y = 1, Z = 0 }
		local zoom = Compose.cell(1)
		local preset = Compose.cell "fit"
		local function dimensions(): (UI.Point, UI.Point)
			return if target then ui.xy(camera, "ViewportSize") else ui.xy(viewport, "AbsoluteSize"),
				if target then { X = 0, Y = 0 } else ui.xy(viewport, "AbsolutePosition")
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
				local tangent = math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
				frame = Math.multiply(
					frame,
					Math.frame {
						X = (1 - center.X * 2 / math.max(size.X, 1)) * distance * tangent * size.X / math.max(
							size.Y,
							1
						),
						Y = (center.Y * 2 / math.max(size.Y, 1) - 1) * distance * tangent,
						Z = 0,
					}
				)
			end
			set(camera, { CFrame = cframe(frame), Focus = cframe(Math.frame(focus)) })
			zoom:set(28 / distance)
		end
		aim()
		local function ray(point: UI.Point): (UI.Vector, UI.Vector)
			local size, origin = dimensions()
			local local2 = Math.sub(point, origin)
			local ndc = { X = local2.X / math.max(size.X, 1) * 2 - 1, Y = 1 - local2.Y / math.max(size.Y, 1) * 2 }
			local tanY = math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
			local tanX = tanY * size.X / math.max(size.Y, 1)
			local camFrame = ui.get(camera, "CFrame")
			return ui.xyz(camFrame, "Position"),
				Math.unit(Math.transform(ui.components(camFrame), { X = ndc.X * tanX, Y = ndc.Y * tanY, Z = -1 }))
		end
		type Bounds = { left: number, top: number, right: number, bottom: number }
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
		local function projectedBounds(instance: Compose.Node): Bounds?
			local size, at = dimensions()
			local tanY = math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
			local tanX = tanY * size.X / math.max(size.Y, 1)
			local camFrame = ui.get(camera, "CFrame")
			local bounds: Bounds = { left = math.huge, top = math.huge, right = -math.huge, bottom = -math.huge }
			eachCorner(instance, function(corner: UI.Vector)
				local localPoint =
					ui.vector(ui.call(camFrame, "PointToObjectSpace", vec3(corner.X, corner.Y, corner.Z)))
				if localPoint.Z < -0.01 then
					local px = at.X + (localPoint.X / -localPoint.Z / tanX + 1) * size.X / 2
					local py = at.Y + (1 - localPoint.Y / -localPoint.Z / tanY) * size.Y / 2
					bounds.left, bounds.top = math.min(bounds.left, px), math.min(bounds.top, py)
					bounds.right, bounds.bottom = math.max(bounds.right, px), math.max(bounds.bottom, py)
				end
			end)
			return if bounds.left < math.huge then bounds else nil
		end
		local function nodeOf(instance: Compose.Node?): string?
			local current = instance
			while current and current ~= world do
				local id = ui.call(current, "GetAttribute", ATTRIBUTE)
				if type(id) == "string" then
					return id
				end
				current = ui.optionalNode(ui.get(current, "Parent"))
			end
			return nil
		end
		local gizmo = set(ui.new "Folder", { Name = "Gizmo", Parent = world })
		local selectedBox = helper("Selected", { X = 1, Y = 1, Z = 1 }, accent, 0.9, gizmo)
		local hoverBox = helper("Hovered", { X = 1, Y = 1, Z = 1 }, accent, 0.95, gizmo)
		local handles: { [Compose.Node]: UI.Vector } = {}
		for _, axis in AXES do
			local shaft = set(
				helper("Axis" .. axis.name, { X = 0.12, Y = 0.12, Z = 2.4 }, axis.color, 0),
				{ CanQuery = true, Parent = gizmo }
			)
			local tip = set(
				helper("Tip" .. axis.name, { X = 0.4, Y = 0.4, Z = 0.6 }, axis.color, 0),
				{ CanQuery = true, Parent = gizmo }
			)
			handles[shaft], handles[tip] = axis.direction, axis.direction
		end
		local function show(box: Compose.Node, id: string?)
			local instance = if id then nodes[id] else nil
			if instance == nil or ui.get(instance, "Parent") == nil then
				ui.set(box, "Transparency", 1)
				return
			end
			local frame, size = boundsOf(instance)
			set(box, {
				CFrame = frame,
				Size = vec3(size.X + 0.15, size.Y + 0.15, size.Z + 0.15),
				Transparency = if box == selectedBox then 0.9 else 0.95,
			})
		end
		local function placeGizmo(id: string?)
			local instance = if id then nodes[id] else nil
			local node = if id then Design.document.find(session.document:peek().root, id) else nil
			local position = if node then node.props.position else nil
			local movable = node ~= nil
				and session.library.kinds[node.kind].fields.position ~= nil
				and (position == nil or position.literal ~= nil)
			for part, direction in handles do
				if not movable or instance == nil or ui.get(instance, "Parent") == nil or (id and blocked(id)) then
					set(part, { Transparency = 1, CanQuery = false })
				else
					local origin = ui.xyz(ui.call(instance, "GetPivot"), "Position")
					local _, extent = boundsOf(instance)
					local reach = math.abs(Math.dot(extent, direction)) / 2 + 0.6
					local length = if string.sub(ui.text(part, "Name"), 1, 3) == "Tip" then reach + 2.7 else reach + 1.2
					set(part, {
						CFrame = cframe(
							Math.lookAt(
								Math.vadd(origin, Math.vscale(direction, length)),
								Math.vadd(origin, Math.vscale(direction, length + 1))
							)
						),
						Transparency = 0,
						CanQuery = true,
					})
				end
			end
		end
		local function pick(point: UI.Point): string?
			local origin, direction = ray(point)
			local list: { unknown } = if target then {} else { guides, gizmo }
			for id, instance in nodes do
				if target then
					if ui.isA(instance, "BasePart") and not blocked(id) then
						list[#list + 1] = instance
					end
				elseif blocked(id) then
					list[#list + 1] = instance
				end
			end
			local hit = ui.call(
				if target then target.world else world,
				"Raycast",
				vec3(origin.X, origin.Y, origin.Z),
				vec3(direction.X * 15000, direction.Y * 15000, direction.Z * 15000),
				ui.values.raycastParams(target ~= nil, list)
			)
			return if hit then nodeOf(ui.optionalNode(ui.get(hit, "Instance"))) else nil
		end
		local refreshSelection: () -> () = function() end
		local function slotPlaceholder(input: string): unknown
			return runtime.constructors.Part {
				Name = `SlotPlaceholder_{input}`,
				Anchored = true,
				CanCollide = false,
				Size = vec3(4, 4, 4),
				Color = Theme.color.accent,
				Transparency = 0.6,
			}
		end
		local root = Compose.createRootOwner(function()
			Compose.watch(function(use: Compose.Use)
				local value = use(session.document)
				if stopDesign then
					stopDesign()
				end
				table.clear(nodes)
				stopDesign = runtime.mount(function(): Compose.Node
					local preview, bindings = value, options.bindings
					if options.renderPreview then
						preview, bindings = options.renderPreview(value, library, use)
					end
					local inputs, slots =
						RenderPreview.placeholders(preview, bindings, options.inputs, options.slots, slotPlaceholder)
					return ui.node(Design.render(preview, library, {
						use = use,
						exclude = function(node: Design.Node): boolean
							return node.hidden == true
						end,
						inputs = inputs,
						bindings = RenderPreview.bindings(preview, bindings, use),
						outputs = options.outputs,
						slots = slots,
						players = function(made: { [string]: Design.Player })
							players = made
						end,
						token = options.token,
						resolveToken = options.resolveToken,
						decorate = function(node: Design.Node, subject: unknown)
							local built = ui.node(subject)
							if ui.isA(built, "PVInstance") then
								runtime.decorate(built, { Attributes = { [ATTRIBUTE] = node.id } })
								nodes[node.id] = built
							end
						end,
					}))
				end, world)
			end)
			local selectionBoxes: { [string]: Compose.Node } = {}
			Compose.watch(function(use: Compose.Use)
				use(session.document)
				local id, ids = use(session.selected), use(session.selection)
				for _, box in selectionBoxes do
					ui.destroy(box)
				end
				table.clear(selectionBoxes)
				if #ids > 1 then
					for _, selected in ids do
						if nodes[selected] then
							selectionBoxes[selected] =
								helper(`Selected_{selected}`, { X = 1, Y = 1, Z = 1 }, accent, 0.95, gizmo)
						end
					end
				end
				refreshSelection = function()
					show(selectedBox, id)
					if #ids > 1 then
						local low = { X = math.huge, Y = math.huge, Z = math.huge }
						local high = { X = -math.huge, Y = -math.huge, Z = -math.huge }
						for _, selected in ids do
							local instance = nodes[selected]
							if instance then
								show(selectionBoxes[selected], selected)
								eachCorner(instance, function(point: UI.Vector)
									low = {
										X = math.min(low.X, point.X),
										Y = math.min(low.Y, point.Y),
										Z = math.min(low.Z, point.Z),
									}
									high = {
										X = math.max(high.X, point.X),
										Y = math.max(high.Y, point.Y),
										Z = math.max(high.Z, point.Z),
									}
								end)
							end
						end
						if low.X < math.huge then
							local center = Math.vscale(Math.vadd(low, high), 0.5)
							local size = Math.vadd(Math.vsub(high, low), { X = 0.15, Y = 0.15, Z = 0.15 })
							set(selectedBox, {
								CFrame = cframe(Math.frame(center)),
								Size = vec3(size.X, size.Y, size.Z),
								Transparency = 0.9,
							})
						end
					end
					placeGizmo(id)
				end
				refreshSelection()
			end)
			Compose.watch(function(use: Compose.Use)
				use(session.document)
				local hovered = use(session.hovered)
				show(hoverBox, if hovered and table.find(use(session.selection), hovered) then nil else hovered)
			end)
		end, runtime.reactor)
		local release = Compose.owner.own(ui.owner, root.dispose)
		local function setCamera(chosen: Preset)
			assert(
				asPreset(chosen) ~= nil,
				"Unknown Camera preset; choose fit, eye-height, approach-20, close-up or top-down"
			)
			local instance = nodes[session.document:peek().root.id]
			if instance then
				local frame, size = boundsOf(instance)
				focus = ui.xyz(frame, "Position")
				local viewportSize, fullSize = ui.xy(viewport, "AbsoluteSize"), dimensions()
				local tangent = math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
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
		local function fit()
			setCamera "fit"
		end
		local function orbit(yawDegrees: number, pitchDegrees: number)
			finitePair(yawDegrees, pitchDegrees, "Orbit requires finite angles in degrees")
			yaw, pitch = math.rad(yawDegrees), math.rad(math.clamp(pitchDegrees, -89, 89))
			preset:set "orbit"
			aim()
		end
		local function zoomTo(scale: number, _around: UI.Point?)
			assert(scale > 0 and scale < math.huge, "Zoom requires a finite positive scale")
			distance = math.clamp(28 / math.max(scale, 0.005), 2, MAX_DISTANCE)
			preset:set "custom"
			aim()
		end
		local function pan(offset: UI.Point)
			finitePair(offset.X, offset.Y, "Pan requires finite pixel offsets")
			preset:set "custom"
			local fullSize = dimensions()
			local scale = distance
				* 2
				* math.tan(math.rad(ui.number(camera, "FieldOfView")) / 2)
				/ math.max(fullSize.Y, 1)
			local frame = ui.get(camera, "CFrame")
			focus = Math.vadd(
				focus,
				Math.vadd(
					Math.vscale(ui.xyz(frame, "RightVector"), -offset.X * scale),
					Math.vscale(ui.xyz(frame, "UpVector"), offset.Y * scale)
				)
			)
			aim()
		end
		local UserInputService = ui.service "UserInputService"
		type Drag = {
			kind: "orbit" | "pan" | "move" | "marquee",
			from: UI.Point,
			axis: UI.Vector?,
			origin: UI.Vector?,
			start: number?,
			origins: { [string]: UI.Vector }?,
			to: UI.Point?,
			base: { string }?,
		}
		local drag: Drag? = nil
		local moved: UI.Vector? = nil
		local marquee = set(Theme.frame("DesignMarquee", accent), {
			BackgroundTransparency = 0.85,
			Visible = false,
			ZIndex = 10,
			Parent = viewport,
		})
		Theme.stroke(marquee, accent, 1)
		local function translate(instance: Compose.Node, destination: UI.Vector)
			local delta = Math.vsub(destination, ui.xyz(ui.call(instance, "GetPivot"), "Position"))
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
		local function wheelZoom(input: Compose.Node)
			preset:set "custom"
			distance =
				math.clamp(distance * (if ui.xyz(input, "Position").Z > 0 then 0.87 else 1 / 0.87), 2, MAX_DISTANCE)
			aim()
		end
		local mouse1, mouse2, mouse3 =
			enum("UserInputType", "MouseButton1"),
			enum("UserInputType", "MouseButton2"),
			enum("UserInputType", "MouseButton3")
		local mouseMove, mouseWheel = enum("UserInputType", "MouseMovement"), enum("UserInputType", "MouseWheel")
		local connections: { UI.Connection } = {
			ui.connect(viewport, "InputBegan", function(input: Compose.Node)
				if options.readOnly then
					return
				end
				local point, kind = Theme.point(input), ui.get(input, "UserInputType")
				if kind == mouse2 then
					drag = { kind = "orbit", from = point }
				elseif
					kind == mouse3
					or (kind == mouse1 and ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "Space")) == true)
				then
					drag = { kind = "pan", from = point }
				elseif kind == mouse1 then
					local origin, direction = ray(point)
					local hit = ui.call(
						if target then target.world else world,
						"Raycast",
						vec3(origin.X, origin.Y, origin.Z),
						vec3(direction.X * 2000, direction.Y * 2000, direction.Z * 2000),
						ui.values.raycastParams(true, { gizmo })
					)
					local axis = if hit and ui.isA(ui.get(hit, "Instance"), "Part")
						then handles[ui.node(ui.get(hit, "Instance"))]
						else nil
					local selected = nodes[session.selected:peek()]
					if axis and selected and not blocked(session.selected:peek()) then
						local origins: { [string]: UI.Vector } = {}
						local ids: { string } = {}
						local docRoot = session.document:peek().root
						for _, id in session.selection:peek() do
							local node = Design.document.find(docRoot, id)
							local covered = false
							for _, ancestor in ids do
								local holder = Design.document.find(docRoot, ancestor)
								covered = covered or (holder ~= nil and Design.document.find(holder, id) ~= nil)
							end
							if
								node
								and nodes[id]
								and not blocked(id)
								and not covered
								and session.library.kinds[node.kind].fields.position
								and (node.props.position == nil or node.props.position.literal ~= nil)
							then
								ids[#ids + 1] = id
								origins[id] = ui.xyz(ui.call(nodes[id], "GetPivot"), "Position")
							end
						end
						session.selectMany(ids)
						selected = nodes[session.selected:peek()]
						if selected == nil then
							return
						end
						local pivot = ui.xyz(ui.call(selected, "GetPivot"), "Position")
						drag = {
							kind = "move",
							from = point,
							axis = axis,
							origin = pivot,
							start = closestOnAxis(pivot, axis, origin, direction),
							origins = origins,
						}
						moved = nil
					else
						local id = pick(point)
						local modified = ui.keyDown(MODIFIERS)
						if id then
							session.select(id, if modified then "toggle" else "replace")
						else
							local base = if modified then table.clone(session.selection:peek()) else {}
							drag = { kind = "marquee", from = point, base = base }
							session.selectMany(base)
						end
					end
				elseif kind == mouseWheel then
					wheelZoom(input)
				end
			end),
			ui.connect(viewport, "InputChanged", function(input: Compose.Node)
				local kind = ui.get(input, "UserInputType")
				if kind == mouseWheel then
					wheelZoom(input)
				elseif kind == mouseMove and drag == nil then
					session.hovered:set(pick(Theme.point(input)))
				end
			end),
			ui.connect(UserInputService, "InputChanged", function(input: Compose.Node)
				local active = drag
				if active == nil or ui.get(input, "UserInputType") ~= mouseMove then
					return
				end
				local point = Theme.point(input)
				local delta = Math.sub(point, active.from)
				if active.kind == "orbit" then
					preset:set "orbit"
					yaw -= delta.X * 0.008
					pitch = math.clamp(pitch - delta.Y * 0.008, math.rad(-88), math.rad(88))
					active.from = point
					aim()
				elseif active.kind == "marquee" then
					active.to = point
					local at = ui.xy(viewport, "AbsolutePosition")
					set(marquee, {
						Position = udim2(
							0,
							math.min(active.from.X, point.X) - at.X,
							0,
							math.min(active.from.Y, point.Y) - at.Y
						),
						Size = udim2(0, math.abs(delta.X), 0, math.abs(delta.Y)),
						Visible = true,
					})
				elseif active.kind == "pan" then
					pan(delta)
					active.from = point
				else
					local axis, origin, start = active.axis, active.origin, active.start
					if axis and origin and start and nodes[session.selected:peek()] then
						local rayOrigin, rayDirection = ray(point)
						local along = closestOnAxis(origin, axis, rayOrigin, rayDirection) - start
						if ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "LeftControl")) ~= true then
							along = math.round(along)
						end
						local destination = Math.vadd(origin, Math.vscale(axis, along))
						for id, from in active.origins or {} do
							translate(nodes[id], Math.vadd(from, Math.vscale(axis, along)))
						end
						moved = destination
						refreshSelection()
					end
				end
			end),
			ui.connect(UserInputService, "InputEnded", function(input: Compose.Node)
				local active, kind = drag, ui.get(input, "UserInputType")
				if active == nil or (kind ~= mouse1 and kind ~= mouse2 and kind ~= mouse3) then
					return
				end
				drag = nil
				if active.kind == "marquee" then
					ui.set(marquee, "Visible", false)
					local ids = table.clone(active.base or {})
					local point = active.to
					if point and Math.length(Math.sub(point, active.from)) >= 4 then
						local left, right = math.min(point.X, active.from.X), math.max(point.X, active.from.X)
						local top, bottom = math.min(point.Y, active.from.Y), math.max(point.Y, active.from.Y)
						for id, instance in nodes do
							if id ~= session.document:peek().root.id and not blocked(id) then
								local bounds = projectedBounds(instance)
								if
									bounds
									and bounds.left <= right
									and bounds.right >= left
									and bounds.top <= bottom
									and bounds.bottom >= top
								then
									ids[#ids + 1] = id
								end
							end
						end
					end
					session.selectMany(ids)
					return
				end
				local destination = moved
				moved = nil
				if active.kind == "move" and destination and active.origin then
					local node = Design.document.find(session.document:peek().root, session.selected:peek())
					if node and session.library.kinds[node.kind].fields.position then
						local delta = Math.vsub(destination, active.origin)
						session.change("position", function(current: Design.Node): Design.Value
							local property = current.props.position
							local literal = if property then property.literal else nil
							local x, y, z =
								if type(literal) == "table" then literal[1] else nil,
								if type(literal) == "table" then literal[2] else nil,
								if type(literal) == "table" then literal[3] else nil
							return {
								literal = {
									(if type(x) == "number" then x else 0) + delta.X,
									(if type(y) == "number" then y else 0) + delta.Y,
									(if type(z) == "number" then z else 0) + delta.Z,
								},
							}
						end)
					end
				end
			end),
		}
		return {
			viewport = viewport,
			world = world,
			camera = camera,
			nodes = nodes,
			zoom = zoom,
			fit = fit,
			zoomTo = zoomTo,
			pick = pick,
			preset = preset,
			setCamera = setCamera,
			orbit = orbit,
			pan = pan,
			play = function(sequence: string)
				assert(players[sequence], "Unknown Design sequence").play()
			end,
			guides = function(enabled: boolean)
				ui.set(guides, "Parent", if enabled then world else nil)
				ui.set(gizmo, "Parent", if enabled then world else nil)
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
			dispose = function()
				for _, connection in connections do
					connection:Disconnect()
				end
				if stopDesign then
					stopDesign()
				end
				release()
				restoreCamera()
				ui.destroy(guides)
				ui.destroy(gizmo)
				ui.destroy(world)
				ui.destroy(viewport)
			end,
		}
	end
end
