--!strict

local blocked = require "./blocked"
local UI = require "./ui"
local Math = require "../src/design/math"
local Compose = require "../src/core"
local Design = require "../src/design"
local Camera = require "./stage3d-camera"
local Marquee = require "./marquee"
local StageRender = require "./stage-render"

local MODIFIERS =
	{ "LeftShift", "RightShift", "LeftControl", "RightControl", "LeftMeta", "RightMeta", "LeftSuper", "RightSuper" }

export type Preset = Camera.Preset
export type Target = Camera.Target
export type CameraState = Camera.CameraState
export type Scene = StageRender.Surface & {
	viewport: Compose.Node,
	world: Compose.Node,
	camera: Compose.Node,
	pick: (point: UI.Point) -> string?,
	preset: Compose.ReadOnlyValue<string>,
	setCamera: (preset: Preset) -> (),
	orbit: (yaw: number, pitch: number) -> (),
	guides: (enabled: boolean) -> (),
	readCamera: () -> CameraState,
	reframe: () -> (),
}
type Move = { axis: UI.Vector, origin: UI.Vector, start: number, origins: { [string]: UI.Vector }, to: UI.Vector? }

local function closestOnAxis(origin: UI.Vector, axis: UI.Vector, rayOrigin: UI.Vector, rayDirection: UI.Vector): number
	local w = Math.vsub(origin, rayOrigin)
	local b, d, e, c =
		Math.dot(axis, rayDirection), Math.dot(axis, w), Math.dot(rayDirection, w), Math.dot(rayDirection, rayDirection)
	local denominator = c - b * b
	return if math.abs(denominator) < 1e-6 then 0 else (b * e - c * d) / denominator
end

return function(
	ui: UI.UI,
	session: Design.Session,
	parent: Compose.Node,
	shared: StageRender.Options,
	target: Target?
): Scene
	local Chrome, parts = require "./chrome"(ui), require "./stage3d-parts"(ui)
	local helper, boundsOf = parts.helper, parts.boundsOf
	local set, accent = Chrome.set, Chrome.color.accent
	local udim2, vec3, cframe, enum = ui.values.udim2, ui.values.vector3, ui.values.cframe, ui.values.enum
	local GIZMO = {
		{ name = "Axis", size = { X = 0.12, Y = 0.12, Z = 2.4 } },
		{ name = "Tip", size = { X = 0.4, Y = 0.4, Z = 0.6 } },
	}
	local AXES = {
		{ name = "X", direction = { X = 1, Y = 0, Z = 0 }, color = ui.rgb(242, 92, 84) },
		{ name = "Y", direction = { X = 0, Y = 1, Z = 0 }, color = ui.rgb(80, 200, 120) },
		{ name = "Z", direction = { X = 0, Y = 0, Z = 1 }, color = ui.rgb(53, 129, 247) },
	}
	local viewport = set(ui.new(if target then "Frame" else "ViewportFrame"), {
		Name = "DesignScene",
		Size = udim2(1, 0, 1, 0),
		BackgroundColor3 = Chrome.color.canvas,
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
		ui.set(camera, "FieldOfView", 50)
	end
	local restoreCamera = Compose.owner.own(ui.owner, function()
		set(camera, previous)
	end)
	local guides = set(ui.new "Folder", { Name = "Guides", Parent = world })
	for step = -32, 32, 4 do
		local major = step == 0
		local tone, width, fade =
			if major then Chrome.color.secondary else Chrome.color.grid,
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
	local runtime = ui.runtime
	local renderer = StageRender(ui, shared, "PVInstance", function(input: string): unknown
		return runtime.constructors.Part {
			Name = `SlotPlaceholder_{input}`,
			Anchored = true,
			CanCollide = false,
			Size = vec3(4, 4, 4),
			Color = accent,
			Transparency = 0.6,
		}
	end)
	local nodes = renderer.nodes
	local camera3d = Camera.create(ui, viewport, camera, target, function(): Compose.Node?
		return nodes[session.document:peek().root.id]
	end)
	local function nodeOf(instance: Compose.Node?): string?
		local current = instance
		while current and current ~= world do
			local id = ui.call(current, "GetAttribute", renderer.attribute)
			if type(id) == "string" then
				return id
			end
			current = ui.optionalNode(ui.get(current, "Parent"))
		end
		return nil
	end
	local gizmo = set(ui.new "Folder", { Name = "Gizmo", Parent = world })
	local selectedBox = helper("Selected", parts.unit, accent, 0.9, gizmo)
	local hoverBox = helper("Hovered", parts.unit, accent, 0.95, gizmo)
	local handles: { [Compose.Node]: UI.Vector } = {}
	for _, axis in AXES do
		for _, piece in GIZMO do
			local part = helper(piece.name .. axis.name, piece.size, axis.color, 0, gizmo)
			ui.set(part, "CanQuery", true)
			handles[part] = axis.direction
		end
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
	local function positioned(node: Design.Node): boolean
		local position = node.props.position
		return session.library.kinds[node.kind].fields.position ~= nil and (position == nil or position.literal ~= nil)
	end
	local function placeGizmo(id: string?)
		local instance = if id then nodes[id] else nil
		local node = if id then Design.document.find(session.document:peek().root, id) else nil
		local movable = node ~= nil and positioned(node) and not blocked(session, node.id)
		for part, direction in handles do
			if not movable or instance == nil or ui.get(instance, "Parent") == nil then
				set(part, { Transparency = 1, CanQuery = false })
			else
				local origin = parts.pivotOf(instance)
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
	local refreshSelection: () -> () = function() end
	local function cast(
		origin: UI.Vector,
		direction: UI.Vector,
		reach: number,
		include: boolean,
		list: { unknown }
	): Compose.Node?
		local hit = ui.call(
			if target then target.world else world,
			"Raycast",
			parts.vector3(origin),
			parts.vector3(Math.vscale(direction, reach)),
			ui.values.raycastParams(include, list)
		)
		return if hit then ui.optionalNode(ui.get(hit, "Instance")) else nil
	end
	local function pick(point: UI.Point): string?
		local origin, direction = camera3d.ray(point)
		local list: { unknown } = if target then {} else { guides, gizmo }
		for id, instance in nodes do
			if target then
				if ui.isA(instance, "BasePart") and not blocked(session, id) then
					list[#list + 1] = instance
				end
			elseif blocked(session, id) then
				list[#list + 1] = instance
			end
		end
		return nodeOf(cast(origin, direction, 15000, target ~= nil, list))
	end
	local release = Chrome.watching(function()
		Compose.watch(function(use: Compose.Use)
			local value = use(session.document)
			renderer.clear()
			renderer.hold(runtime.mount(function(): Compose.Node
				return ui.node(renderer.render(value, use))
			end, world))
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
						selectionBoxes[selected] = helper(`Selected_{selected}`, parts.unit, accent, 0.95, gizmo)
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
							parts.eachCorner(instance, function(point: UI.Vector)
								low.X, high.X = math.min(low.X, point.X), math.max(high.X, point.X)
								low.Y, high.Y = math.min(low.Y, point.Y), math.max(high.Y, point.Y)
								low.Z, high.Z = math.min(low.Z, point.Z), math.max(high.Z, point.Z)
							end)
						end
					end
					if low.X < math.huge then
						local center = Math.vscale(Math.vadd(low, high), 0.5)
						local size = Math.vadd(Math.vsub(high, low), { X = 0.15, Y = 0.15, Z = 0.15 })
						set(selectedBox, {
							CFrame = cframe(Math.frame(center)),
							Size = parts.vector3(size),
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
	end)
	type Drag = { kind: "orbit" | "pan" | "move" | "marquee", from: UI.Point }
	local drag: Drag? = nil
	local marquee = Marquee(ui, session, {
		parent = viewport,
		order = 10,
		nodes = nodes,
		covers = function(instance: Compose.Node, area: Marquee.Bounds): boolean
			local bounds = camera3d.projectedBounds(instance)
			return bounds ~= nil
				and bounds.left <= area.right
				and bounds.right >= area.left
				and bounds.top <= area.bottom
				and bounds.bottom >= area.top
		end,
	})
	local moving: Move? = nil
	local function startMove(axis: UI.Vector, origin: UI.Vector, direction: UI.Vector): boolean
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
			if node and nodes[id] and not blocked(session, id) and not covered and positioned(node) then
				ids[#ids + 1] = id
				origins[id] = parts.pivotOf(nodes[id])
			end
		end
		session.selectMany(ids)
		local selected = nodes[session.selected:peek()]
		if selected == nil then
			return false
		end
		local pivot = parts.pivotOf(selected)
		moving = {
			axis = axis,
			origin = pivot,
			start = closestOnAxis(pivot, axis, origin, direction),
			origins = origins,
		}
		return true
	end
	local function updateMove(rayOrigin: UI.Vector, rayDirection: UI.Vector)
		local current = moving
		if current == nil or not nodes[session.selected:peek()] then
			return
		end
		local along = closestOnAxis(current.origin, current.axis, rayOrigin, rayDirection) - current.start
		if not ui.keyDown { "LeftControl" } then
			along = math.round(along)
		end
		local shift = Math.vscale(current.axis, along)
		for id, from in current.origins do
			parts.translate(nodes[id], Math.vadd(from, shift))
		end
		current.to = Math.vadd(current.origin, shift)
		refreshSelection()
	end
	local function finishMove()
		local current = moving
		moving = nil
		if current == nil or current.to == nil then
			return
		end
		local node = Design.document.find(session.document:peek().root, session.selected:peek())
		if node and session.library.kinds[node.kind].fields.position then
			local delta = Math.vsub(current.to, current.origin)
			session.change("position", function(target: Design.Node): Design.Value
				local property = target.props.position
				local literal = if property then property.literal else nil
				local shifted: { [string | number]: Design.Literal } = { delta.X, delta.Y, delta.Z }
				for index, axis in { delta.X, delta.Y, delta.Z } do
					local component = if type(literal) == "table" then literal[index] else nil
					shifted[index] = axis + (if type(component) == "number" then component else 0)
				end
				return { literal = shifted }
			end)
		end
	end
	local connections, UserInputService = Chrome.connections(), ui.service "UserInputService"
	connections.on(viewport, "InputBegan", function(input: Compose.Node)
		if shared.readOnly then
			return
		end
		local point, kind = Chrome.point(input), ui.get(input, "UserInputType")
		if kind == Chrome.mouse2 then
			drag = { kind = "orbit", from = point }
		elseif kind == Chrome.mouse3 or (kind == Chrome.mouse1 and ui.keyDown { "Space" }) then
			drag = { kind = "pan", from = point }
		elseif kind == Chrome.mouse1 then
			local origin, direction = camera3d.ray(point)
			local hit = cast(origin, direction, 2000, true, { gizmo })
			local axis = if hit then handles[hit] else nil
			local selected = session.selected:peek()
			if axis and nodes[selected] and not blocked(session, selected) then
				if startMove(axis, origin, direction) then
					drag = { kind = "move", from = point }
				end
			else
				local id = pick(point)
				local modified = ui.keyDown(MODIFIERS)
				if id then
					session.select(id, if modified then "toggle" else "replace")
				else
					drag = { kind = "marquee", from = point }
					session.selectMany(marquee.begin(point, modified))
				end
			end
		elseif kind == Chrome.mouseWheel then
			camera3d.wheel(input)
		end
	end)
	connections.on(viewport, "InputChanged", function(input: Compose.Node)
		local kind = ui.get(input, "UserInputType")
		if kind == Chrome.mouseWheel then
			camera3d.wheel(input)
		elseif kind == Chrome.mouseMove and drag == nil then
			session.hovered:set(pick(Chrome.point(input)))
		end
	end)
	connections.on(UserInputService, "InputChanged", function(input: Compose.Node)
		local active = drag
		if active == nil or ui.get(input, "UserInputType") ~= Chrome.mouseMove then
			return
		end
		local point = Chrome.point(input)
		if active.kind == "marquee" then
			marquee.update(point)
		elseif active.kind == "move" then
			updateMove(camera3d.ray(point))
		else
			local delta = Math.sub(point, active.from)
			if active.kind == "orbit" then
				camera3d.drag(delta)
			else
				camera3d.pan(delta)
			end
			active.from = point
		end
	end)
	connections.on(UserInputService, "InputEnded", function(input: Compose.Node)
		local active, kind = drag, ui.get(input, "UserInputType")
		if active == nil or (kind ~= Chrome.mouse1 and kind ~= Chrome.mouse2 and kind ~= Chrome.mouse3) then
			return
		end
		drag = nil
		if active.kind == "marquee" then
			marquee.finish()
		elseif active.kind == "move" then
			finishMove()
		end
	end)
	return {
		viewport = viewport,
		world = world,
		camera = camera,
		nodes = nodes,
		zoom = camera3d.zoom,
		fit = function()
			camera3d.setCamera "fit"
		end,
		zoomTo = camera3d.zoomTo,
		pick = pick,
		preset = camera3d.preset,
		setCamera = camera3d.setCamera,
		orbit = camera3d.orbit,
		pan = camera3d.pan,
		play = renderer.play,
		guides = function(enabled: boolean)
			ui.set(guides, "Parent", if enabled then world else nil)
			ui.set(gizmo, "Parent", if enabled then world else nil)
		end,
		reframe = camera3d.reframe,
		readCamera = camera3d.readCamera,
		dispose = function()
			connections.clear()
			renderer.stop()
			release()
			restoreCamera()
			ui.destroy(guides)
			ui.destroy(gizmo)
			ui.destroy(world)
			ui.destroy(viewport)
		end,
	}
end
