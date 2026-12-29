--!strict

local blocked = require "./blocked"
local UI = require "./ui"
local Math = require "../src/design/math"
local Compose = require "../src/core"
local Design = require "../src/design"
local StageRender = require "./stage-render"
local Overlay = require "./stage-overlay"

export type Stage = StageRender.Surface & { surface: Compose.Node, overlay: Compose.Node }

export type Options = {
	size: UI.Point,
	compact: boolean,
	backdrop: (() -> unknown)?,
}

local ADDITIVE_KEYS = { "Shift", "Ctrl", "Meta" }

type Resize = { corner: UI.Point, from: UI.Point, size: UI.Point, instance: Compose.Node, result: UI.Point? }

return function(
	ui: UI.UI,
	session: Design.Session,
	parent: Compose.Node,
	shared: StageRender.Options,
	options: Options
): Stage
	local Chrome = require "./chrome"(ui)
	local set, accent = Chrome.set, Chrome.color.accent
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local library = shared.library
	local width, height = options.size.X, options.size.Y
	local holder = set(Chrome.frame "DesignStage", {
		Size = udim2(1, 0, 1, 0),
		AnchorPoint = vec2(0.5, 0.5),
		Position = udim2(0.5, 0, 0.5, 0),
	})
	local camera = set(ui.new "UIScale", { Parent = holder })
	local zoom = Compose.cell(1)
	local pan: UI.Point = { X = 0, Y = 0 }
	local function centered(name: string, grow: number, extra: { [string]: unknown }): Compose.Node
		local created = set(Chrome.frame(name), {
			AnchorPoint = vec2(0.5, 0.5),
			Position = udim2(0.5, 0, 0.5, 0),
			Size = udim2(0, width + grow, 0, height + grow),
		})
		return set(created, extra)
	end
	for depth, spread in { 24, 12, 4 } do
		local shadow = centered("Shadow", spread, {
			Position = udim2(0.5, 0, 0.5, spread / 3),
			BackgroundColor3 = Chrome.color.shadow,
			BackgroundTransparency = 0.94 - depth * 0.06,
			ZIndex = 0,
			Parent = holder,
		})
		Chrome.corner(shadow, 4 + spread / 2)
	end
	local surface = centered("DesignSurface", 0, {
		ClipsDescendants = true,
		BackgroundTransparency = 0,
		BackgroundColor3 = ui.rgb(18, 20, 26),
		ZIndex = 1,
		Parent = holder,
	})
	local title = set(Chrome.label("", Chrome.color.secondary, Chrome.size.small, Chrome.font.bold), {
		Name = "ArtboardTitle",
		AnchorPoint = vec2(0.5, 1),
		Position = udim2(0.5, 0, 0.5, -height / 2 - 6),
		Size = udim2(0, width, 0, 24),
		Parent = holder,
	})
	local titleScale = set(ui.new "UIScale", { Parent = title })
	set(Chrome.label(`{width} × {height}`, Chrome.color.tertiary, Chrome.size.small), {
		Name = "ArtboardSize",
		TextXAlignment = enum("TextXAlignment", "Right"),
		Size = udim2(1, 0, 1, 0),
		Parent = title,
	})
	local overlay = centered("DesignOverlay", 0, { ZIndex = 2, Active = true, Parent = holder })
	ui.set(holder, "Parent", parent)
	local runtime = ui.runtime
	local function slotPlaceholder(input: string): unknown
		local create = runtime.constructors
		return create.Frame {
			Name = `SlotPlaceholder_{input}`,
			Size = udim2(1, 0, 1, 0),
			BackgroundColor3 = accent,
			BackgroundTransparency = 0.85,
			BorderSizePixel = 0,
			create.UISizeConstraint { MinSize = vec2(120, 40) },
			create.UIStroke { Color = accent, Thickness = 1 },
			create.TextLabel {
				Name = "SlotName",
				Size = udim2(1, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = Chrome.font.medium,
				Text = input,
				TextColor3 = accent,
				TextSize = Chrome.size.text,
				TextWrapped = true,
			},
		}
	end
	local renderer = StageRender(ui, shared, "GuiObject", slotPlaceholder)
	local nodes = renderer.nodes
	local overlays = Overlay(ui, session, library, surface, overlay, camera, nodes)
	local marquee, deepestAt, outline = overlays.marquee, overlays.deepestAt, overlays.outline
	local resizing: Resize? = nil
	local function startResize(corner: UI.Point, from: UI.Point)
		local id = session.selected:peek()
		if #session.selection:peek() ~= 1 or blocked(session, id) or overlays.resizable(id) == nil then
			return
		end
		local instance: Compose.Node? = nodes[id]
		if instance == nil or Design.document.find(session.document:peek().root, id) == nil then
			return
		end
		resizing = {
			corner = corner,
			from = from,
			size = Math.scale(ui.xy(instance, "AbsoluteSize"), 1 / overlays.scaleOf(instance)),
			instance = instance,
			result = nil,
		}
	end
	local function updateResize(point: UI.Point): boolean
		local current = resizing
		if current == nil then
			return false
		end
		local delta = Math.scale(Math.sub(point, current.from), 1 / overlays.scaleOf(current.instance))
		local signed = { X = delta.X * (current.corner.X * 2 - 1), Y = delta.Y * (current.corner.Y * 2 - 1) }
		local w, h =
			math.max(1, math.round(current.size.X + signed.X)), math.max(1, math.round(current.size.Y + signed.Y))
		if ui.keyDown { "LeftShift" } and current.size.Y > 0 then
			local ratio = current.size.X / current.size.Y
			if math.abs(signed.X) > math.abs(signed.Y) then
				h = math.max(1, math.round(w / ratio))
			else
				w = math.max(1, math.round(h * ratio))
			end
		end
		current.result = { X = w, Y = h }
		set(current.instance, { AutomaticSize = enum("AutomaticSize", "None"), Size = udim2(0, w, 0, h) })
		return true
	end
	local function finishResize()
		local current = resizing
		if current == nil then
			return
		end
		resizing = nil
		local result = current.result
		local id = session.selected:peek()
		local node = if result then Design.document.find(session.document:peek().root, id) else nil
		if result == nil or node == nil then
			return
		end
		if overlays.resizable(id) == "size" then
			session.change("Size", { literal = { 0, result.X, 0, result.Y } })
			return
		end
		local fields = session.library.kinds[node.kind].fields
		local changes: { [string]: Design.Value } = { width = { literal = result.X }, height = { literal = result.Y } }
		for _, key in { "fillWidth", "fillHeight" } do
			if fields[key] then
				changes[key] = { literal = false }
			end
		end
		session.changeMany(changes)
	end
	local started = false
	local release = Chrome.watching(function()
		local backdrop = options.backdrop
		if backdrop then
			runtime.mount(function(): Compose.Node
				return ui.node(backdrop())
			end, surface)
		end
		Compose.watch(function(use: Compose.Use)
			local value = use(session.document)
			ui.set(title, "Text", value.name)
			renderer.clear()
			local stopRender = runtime.mountFragment(function(): { Compose.Child }
				local rendered, content = pcall(renderer.render, value, use)
				if not rendered then
					if not started then
						error(content, 0)
					end
					table.clear(nodes)
					session.problem:set(`This design does not render: {content}`)
					return {}
				end
				local provide = library.provide
				return { ui.node(if provide then provide(content) else content) }
			end, surface)
			renderer.hold(stopRender)
		end)
		outline("DesignHover", 1, false, function(use: Compose.Use): { string }
			local id = use(session.hovered)
			return if id and not table.find(use(session.selection), id) then { id } else {}
		end)
		outline("DesignSelected", 1.5, true, function(use: Compose.Use): { string }
			use(session.document)
			return use(session.selection)
		end)
		local perNode: { Compose.Node } = {}
		Compose.watch(function(use: Compose.Use)
			use(session.document)
			local ids = use(session.selection)
			for _, box in perNode do
				ui.destroy(box)
			end
			table.clear(perNode)
			if #ids > 1 then
				for _, id in ids do
					local function only(read: Compose.Use): { string }
						read(session.document)
						return { id }
					end
					perNode[#perNode + 1] = outline(`DesignSelected_{id}`, 1, false, only)
				end
			end
		end)
	end)
	started = true
	local function apply()
		local scale = zoom:peek()
		ui.set(camera, "Scale", scale)
		ui.set(titleScale, "Scale", 1 / scale)
		set(title, { Size = udim2(0, width * scale, 0, 24), Position = udim2(0.5, 0, 0.5, -height / 2 - 6 / scale) })
		ui.set(holder, "Position", udim2(0.5, pan.X, 0.5, pan.Y))
	end
	local function zoomTo(scale: number, around: UI.Point?)
		local before, after = zoom:peek(), math.clamp(scale, 0.02, 8)
		local host = ui.get(holder, "Parent")
		if around and host and ui.isA(host, "GuiObject") then
			local center =
				Math.add(Math.add(ui.xy(host, "AbsolutePosition"), Math.scale(ui.xy(host, "AbsoluteSize"), 0.5)), pan)
			pan = Math.add(pan, Math.scale(Math.sub(around, center), 1 - after / before))
		end
		zoom:set(after)
		apply()
	end
	local function fit()
		pan = { X = 0, Y = 0 }
		local host = ui.get(holder, "Parent")
		if host and ui.isA(host, "GuiObject") and ui.xy(host, "AbsoluteSize").X > 0 then
			local room = Math.sub(
				ui.xy(host, "AbsoluteSize"),
				if options.compact then { X = 32, Y = 56 } else { X = 96, Y = 120 }
			)
			zoom:set(math.clamp(math.min(room.X / width, room.Y / height), 0.02, 1))
		else
			zoom:set(1)
		end
		apply()
	end
	local panning: UI.Point? = nil
	local connections = Chrome.connections()
	local mouse1, mouse3 = Chrome.mouse1, Chrome.mouse3
	if ui.isA(parent, "GuiObject") then
		connections.on(parent, "InputChanged", function(input: Compose.Node)
			if ui.get(input, "UserInputType") == Chrome.mouseWheel then
				local step = if ui.xyz(input, "Position").Z > 0 then 1.15 else 1 / 1.15
				zoomTo(zoom:peek() * step, Chrome.point(input))
			end
		end)
		connections.on(parent, "InputBegan", function(input: Compose.Node)
			if shared.readOnly then
				return
			end
			local kind = ui.get(input, "UserInputType")
			if kind == mouse3 or (kind == mouse1 and ui.keyDown { "Space" }) then
				panning = Chrome.point(input)
			elseif kind == mouse1 then
				local point = Chrome.point(input)
				local picked = deepestAt(point)
				if picked == nil or picked == session.document:peek().root.id then
					marquee.begin(point, ui.modified(input, ADDITIVE_KEYS))
				end
			end
		end)
	end
	local function onPointerChanged(input: Compose.Node)
		if ui.get(input, "UserInputType") ~= Chrome.mouseMove then
			return
		end
		local point = Chrome.point(input)
		if not (marquee.update(point) or updateResize(point) or overlays.updateCarry(point)) and panning then
			pan = Math.add(pan, Math.sub(point, panning))
			panning = point
			apply()
		end
	end
	local function onPointerEnded(input: Compose.Node)
		local kind = ui.get(input, "UserInputType")
		if kind == mouse1 or kind == mouse3 then
			panning = nil
		end
		if kind == mouse1 then
			marquee.finish()
			finishResize()
			overlays.finishCarry()
		end
	end
	for _, source in { ui.service "UserInputService", parent } do
		if source ~= parent or ui.isA(source, "GuiObject") then
			connections.on(source, "InputChanged", onPointerChanged)
			connections.on(source, "InputEnded", onPointerEnded)
		end
	end
	connections.on(overlay, "InputBegan", function(input: Compose.Node)
		local kind = ui.get(input, "UserInputType")
		if shared.readOnly or (kind ~= mouse1 and kind ~= Chrome.touch) then
			return
		end
		local point = Chrome.point(input)
		local grip = overlays.gripAt(point)
		if grip then
			startResize(grip.corner, point)
			return
		elseif ui.keyDown { "Space" } then
			return
		end
		local picked = deepestAt(point)
		if picked == nil or picked == session.document:peek().root.id then
			marquee.begin(point, ui.modified(input, ADDITIVE_KEYS))
		elseif ui.modified(input, ADDITIVE_KEYS) then
			session.select(picked, "toggle")
		else
			if not table.find(session.selection:peek(), picked) then
				session.select(picked)
			end
			local movable: { string } = {}
			for _, id in session.selection:peek() do
				if not blocked(session, id) then
					movable[#movable + 1] = id
				end
			end
			session.selectMany(movable)
			overlays.startCarry(picked, point)
		end
	end)
	connections.on(overlay, "InputChanged", function(input: Compose.Node)
		if ui.get(input, "UserInputType") == Chrome.mouseMove then
			session.hovered:set(deepestAt(Chrome.point(input)))
		end
	end)
	connections.on(overlay, "MouseLeave", function()
		session.hovered:set(nil)
	end)
	return {
		surface = surface,
		overlay = overlay,
		nodes = nodes,
		zoom = zoom,
		fit = fit,
		zoomTo = zoomTo,
		pan = function(offset: UI.Point)
			Chrome.finitePair(offset.X, offset.Y, "Pan requires finite pixel offsets")
			pan = Math.add(pan, offset)
			apply()
		end,
		play = renderer.play,
		dispose = function()
			connections.clear()
			renderer.stop()
			release()
			ui.destroy(holder)
		end,
	}
end
