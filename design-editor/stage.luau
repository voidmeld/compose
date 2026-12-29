--!strict

local blocked = require "./blocked"
local UI = require "./ui"
local Math = require "./math"
local Compose = require "../src/core"
local Design = require "../src/design"
local StageRender = require "./stage-render"

export type Stage = {
	surface: Compose.Node,
	overlay: Compose.Node,
	nodes: { [string]: Compose.Node },
	zoom: Compose.Value<number>,
	fit: () -> (),
	zoomTo: (scale: number, around: UI.Point?) -> (),
	pan: (offset: UI.Point) -> (),
	play: (sequence: string) -> (),
	dispose: () -> (),
}

export type Options = {
	size: UI.Point,
	compact: boolean,
	backdrop: (() -> unknown)?,
}

return function(ui: UI.UI)
	local Chrome = require "./chrome"(ui)
	local Theme = Chrome.theme
	local set, accent = Theme.set, Theme.color.accent
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum

	local function guiPath(instance: Compose.Node, root: Compose.Node): { Compose.Node }
		local path: { Compose.Node } = {}
		local current: Compose.Node? = instance
		while current and ui.isA(current, "GuiObject") do
			path[#path + 1] = current
			current = if current == root then nil else ui.optionalNode(ui.get(current, "Parent"))
		end
		return path
	end

	local function ancestry(instance: Compose.Node, root: Compose.Node): ({ Compose.Node }, boolean)
		local path: { Compose.Node } = {}
		local current: Compose.Node? = instance
		while current and current ~= root do
			if ui.isA(current, "GuiObject") then
				path[#path + 1] = current
			end
			current = ui.optionalNode(ui.get(current, "Parent"))
		end
		return path, current == root
	end

	local function contains(instance: Compose.Node, point: UI.Point, root: Compose.Node): boolean
		for _, current in guiPath(instance, root) do
			if not ui.get(current, "Visible") then
				return false
			end
			if (current == instance or ui.get(current, "ClipsDescendants")) and not Chrome.within(point, current) then
				return false
			end
		end
		return true
	end

	local function depthOf(instance: Compose.Node, root: Compose.Node): number
		local depth, ancestor = 0, ui.get(instance, "Parent")
		while ancestor and ancestor ~= root do
			depth += 1
			ancestor = ui.get(ancestor, "Parent")
		end
		return depth
	end

	local function scaleOf(instance: Compose.Node): number
		local factor, current: Compose.Node? = 1, instance
		while current do
			local uiScale = ui.call(current, "FindFirstChildWhichIsA", "UIScale")
			if uiScale then
				factor *= ui.number(uiScale, "Scale")
			end
			current = ui.optionalNode(ui.get(current, "Parent"))
		end
		return factor
	end

	return function(session: Design.Session, parent: Compose.Node, shared: StageRender.Options, options: Options): Stage
		local library = shared.library
		local width, height = options.size.X, options.size.Y
		local holder = set(Theme.frame "DesignStage", {
			Size = udim2(1, 0, 1, 0),
			AnchorPoint = vec2(0.5, 0.5),
			Position = udim2(0.5, 0, 0.5, 0),
		})
		local camera = set(ui.new "UIScale", { Parent = holder })
		local zoom = Compose.cell(1)
		local pan: UI.Point = { X = 0, Y = 0 }
		local function centered(name: string, grow: number, extra: { [string]: unknown }): Compose.Node
			local created = set(Theme.frame(name), {
				AnchorPoint = vec2(0.5, 0.5),
				Position = udim2(0.5, 0, 0.5, 0),
				Size = udim2(0, width + grow, 0, height + grow),
			})
			return set(created, extra)
		end
		for depth, spread in { 24, 12, 4 } do
			local shadow = centered("Shadow", spread, {
				Position = udim2(0.5, 0, 0.5, spread / 3),
				BackgroundColor3 = Theme.color.shadow,
				BackgroundTransparency = 0.94 - depth * 0.06,
				ZIndex = 0,
				Parent = holder,
			})
			Theme.corner(shadow, 4 + spread / 2)
		end
		local surface = centered("DesignSurface", 0, {
			ClipsDescendants = true,
			BackgroundTransparency = 0,
			BackgroundColor3 = ui.rgb(18, 20, 26),
			ZIndex = 1,
			Parent = holder,
		})
		local title = set(Theme.label("", Theme.color.secondary, Theme.size.small, Theme.font.bold), {
			Name = "ArtboardTitle",
			AnchorPoint = vec2(0.5, 1),
			Position = udim2(0.5, 0, 0.5, -height / 2 - 6),
			Size = udim2(0, width, 0, 24),
			Parent = holder,
		})
		local titleScale = set(ui.new "UIScale", { Parent = title })
		set(Theme.label(`{width} × {height}`, Theme.color.tertiary, Theme.size.small), {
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
					FontFace = Theme.font.medium,
					Text = input,
					TextColor3 = accent,
					TextSize = Theme.size.text,
					TextWrapped = true,
				},
			}
		end
		local renderer = StageRender(ui, shared, "GuiObject", slotPlaceholder)
		local nodes = renderer.nodes
		type Resize = { corner: UI.Point, from: UI.Point, size: UI.Point, instance: Compose.Node, result: UI.Point? }
		type Grip = { frame: Compose.Node, corner: UI.Point }
		type Drop = { destination: string, before: number, edge: UI.Point, along: UI.Point }
		type Carry = { id: string, start: UI.Point, active: boolean, drop: Drop? }
		type Marquee = { from: UI.Point, to: UI.Point, base: { string } }
		local resizing: Resize? = nil
		local selectionGrips: { Grip } = {}
		local carrying: Carry? = nil
		local marquee: Marquee? = nil
		local function gripAt(point: UI.Point): Grip?
			for _, grip in selectionGrips do
				local holderParent = ui.get(grip.frame, "Parent")
				if
					ui.get(grip.frame, "Visible")
					and holderParent
					and ui.isA(holderParent, "GuiObject")
					and ui.get(holderParent, "Visible")
				then
					local center = Math.add(
						ui.xy(grip.frame, "AbsolutePosition"),
						Math.scale(ui.xy(grip.frame, "AbsoluteSize"), 0.5)
					)
					if Math.length(Math.sub(point, center)) <= 8 then
						return grip
					end
				end
			end
			return nil
		end
		local function resizable(id: string?): ("fields" | "size")?
			local node = if id then Design.document.find(session.document:peek().root, id) else nil
			local kind = if node then session.library.kinds[node.kind] else nil
			if kind == nil then
				return nil
			end
			if kind.fields.width ~= nil and kind.fields.height ~= nil then
				return "fields"
			end
			local native = kind.fields.Size
			return if native ~= nil and native.type == "datatype" and native.datatype == "UDim2" then "size" else nil
		end
		local marqueeBox = Chrome.marquee(overlay, 2005)
		local function updateMarquee(active: Marquee, point: UI.Point)
			active.to = point
			local left, top, right, bottom = Chrome.span(active.from, point)
			local origin, factor = ui.xy(overlay, "AbsolutePosition"), scaleOf(overlay)
			set(marqueeBox, {
				Position = udim2(0, (left - origin.X) / factor, 0, (top - origin.Y) / factor),
				Size = udim2(0, (right - left) / factor, 0, (bottom - top) / factor),
				Visible = true,
			})
		end
		local function visibleWithin(instance: Compose.Node, from: UI.Point, to: UI.Point): boolean
			local left: number, top: number, right: number, bottom: number = Chrome.span(from, to)
			for _, current in guiPath(instance, surface) do
				if ui.get(current, "Visible") == false then
					return false
				end
				if current == instance or ui.get(current, "ClipsDescendants") then
					local at, extent = ui.xy(current, "AbsolutePosition"), ui.xy(current, "AbsoluteSize")
					left = math.max(left, at.X)
					top = math.max(top, at.Y)
					right = math.min(right, at.X + extent.X)
					bottom = math.min(bottom, at.Y + extent.Y)
				end
			end
			return left <= right and top <= bottom
		end
		local function finishMarquee(active: Marquee)
			marquee = nil
			ui.set(marqueeBox, "Visible", false)
			local ids = table.clone(active.base)
			if Math.length(Math.sub(active.to, active.from)) >= 4 then
				for id, instance in nodes do
					if
						id ~= session.document:peek().root.id
						and not blocked(session, id)
						and ui.get(instance, "Parent")
						and visibleWithin(instance, active.from, active.to)
					then
						ids[#ids + 1] = id
					end
				end
			end
			session.selectMany(ids)
		end
		local function deepestAt(point: UI.Point, accepts: ((id: string) -> boolean)?): string?
			local chosen: string? = nil
			local deepest = -1
			for id, instance in nodes do
				if
					not blocked(session, id)
					and (accepts == nil or accepts(id))
					and ui.get(instance, "Parent")
					and contains(instance, point, surface)
				then
					local depth = depthOf(instance, surface)
					if depth > deepest then
						chosen, deepest = id, depth
					end
				end
			end
			return chosen
		end
		local marker =
			set(Theme.frame("DesignDropMarker", accent), { ZIndex = 2004, Visible = false, Parent = overlay })
		local function horizontal(instance: Compose.Node): boolean
			local layout = ui.call(instance, "FindFirstChildWhichIsA", "UIListLayout")
			return layout ~= nil and ui.get(layout, "FillDirection") == enum("FillDirection", "Horizontal")
		end
		local function dropAt(point: UI.Point, moving: string): Drop?
			local value = session.document:peek()
			local movingNode = Design.document.find(value.root, moving)
			if movingNode == nil then
				return nil
			end
			local host = deepestAt(point, function(id: string): boolean
				local node = Design.document.find(value.root, id)
				local kind = if node then session.library.kinds[node.kind] else nil
				return kind ~= nil
					and kind.children == "list"
					and kind.leaf ~= true
					and not table.find(session.selection:peek(), id)
					and Design.document.find(movingNode, id) == nil
			end)
			local container = if host then Design.document.find(value.root, host) else nil
			if container == nil then
				return nil
			end
			local box = nodes[container.id]
			local across = horizontal(box)
			local origin = ui.xy(overlay, "AbsolutePosition")
			local at, extent = ui.xy(box, "AbsolutePosition"), ui.xy(box, "AbsoluteSize")
			local before, count = 1, 0
			local edge = if across then at.X else at.Y
			for _, child in container.children do
				if child.id ~= moving and not table.find(session.selection:peek(), child.id) then
					count += 1
					local instance = nodes[child.id]
					if instance then
						local position, size = ui.xy(instance, "AbsolutePosition"), ui.xy(instance, "AbsoluteSize")
						local middle = if across then position.X + size.X / 2 else position.Y + size.Y / 2
						if (if across then point.X else point.Y) > middle then
							before = count + 1
							edge = if across then position.X + size.X else position.Y + size.Y
						end
					end
				end
			end
			return {
				destination = container.id,
				before = before,
				edge = if across
					then { X = edge - origin.X, Y = at.Y - origin.Y }
					else { X = at.X - origin.X, Y = edge - origin.Y },
				along = if across then { X = 2, Y = extent.Y } else { X = extent.X, Y = 2 },
			}
		end
		local function carry(active: Carry, point: UI.Point)
			if not active.active and Math.length(Math.sub(point, active.start)) < 4 then
				return
			end
			active.active = true
			local drop = dropAt(point, active.id)
			active.drop = drop
			ui.set(marker, "Visible", drop ~= nil)
			if drop then
				set(marker, {
					Position = udim2(0, drop.edge.X, 0, drop.edge.Y),
					Size = udim2(0, drop.along.X, 0, drop.along.Y),
				})
			end
		end
		local function finishCarry(active: Carry)
			carrying = nil
			ui.set(marker, "Visible", false)
			local drop = active.drop
			if drop then
				session.move(active.id, drop.destination, drop.before)
			elseif not active.active then
				session.select(active.id)
			end
		end
		local function startResize(corner: UI.Point, from: UI.Point)
			local id = session.selected:peek()
			if #session.selection:peek() ~= 1 or blocked(session, id) or resizable(id) == nil then
				return
			end
			local instance: Compose.Node? = nodes[id]
			if instance == nil or Design.document.find(session.document:peek().root, id) == nil then
				return
			end
			resizing = {
				corner = corner,
				from = from,
				size = Math.scale(ui.xy(instance, "AbsoluteSize"), 1 / scaleOf(instance)),
				instance = instance,
				result = nil,
			}
		end
		local function updateResize(active: Resize, at: UI.Point)
			local delta = Math.scale(Math.sub(at, active.from), 1 / scaleOf(active.instance))
			local signed = { X = delta.X * (active.corner.X * 2 - 1), Y = delta.Y * (active.corner.Y * 2 - 1) }
			local w, h =
				math.max(1, math.round(active.size.X + signed.X)), math.max(1, math.round(active.size.Y + signed.Y))
			if ui.keyDown { "LeftShift" } and active.size.Y > 0 then
				local ratio = active.size.X / active.size.Y
				if math.abs(signed.X) > math.abs(signed.Y) then
					h = math.max(1, math.round(w / ratio))
				else
					w = math.max(1, math.round(h * ratio))
				end
			end
			active.result = { X = w, Y = h }
			set(active.instance, { AutomaticSize = enum("AutomaticSize", "None"), Size = udim2(0, w, 0, h) })
		end
		local function finishResize(active: Resize)
			resizing = nil
			local result = active.result
			local id = session.selected:peek()
			local node = if result then Design.document.find(session.document:peek().root, id) else nil
			if result == nil or node == nil then
				return
			end
			if resizable(id) == "size" then
				session.change("Size", { literal = { 0, result.X, 0, result.Y } })
				return
			end
			local fields = session.library.kinds[node.kind].fields
			local changes: { [string]: Design.Value } =
				{ width = { literal = result.X }, height = { literal = result.Y } }
			for _, key in { "fillWidth", "fillHeight" } do
				if fields[key] then
					changes[key] = { literal = false }
				end
			end
			session.changeMany(changes)
		end
		local stopDesign: (() -> ())? = nil
		local function outline(
			name: string,
			thickness: number,
			handles: boolean,
			target: (Compose.Use) -> { string }
		): Compose.Node
			local box =
				set(Theme.frame(name), { Visible = false, Interactable = false, ZIndex = 2001, Parent = overlay })
			local ring = Theme.stroke(box, accent, thickness)
			local grips: { Compose.Node } = {}
			local badge: { label: Compose.Node, scale: Compose.Node }? = nil
			if handles then
				for _, corner in { { X = 0, Y = 0 }, { X = 1, Y = 0 }, { X = 0, Y = 1 }, { X = 1, Y = 1 } } do
					local handle = set(Theme.frame("Handle", Theme.color.white), {
						AnchorPoint = vec2(0.5, 0.5),
						Position = udim2(corner.X, 0, corner.Y, 0),
						Size = udim2(0, 7, 0, 7),
						ZIndex = 2002,
						Parent = box,
					})
					Theme.stroke(handle, accent, 1)
					grips[#grips + 1] = handle
					selectionGrips[#selectionGrips + 1] = { frame = handle, corner = corner }
				end
				local badgeLabel = set(Theme.label("", Theme.color.white, Theme.size.small, Theme.font.bold), {
					Name = "SizeBadge",
					TextTruncate = enum("TextTruncate", "None"),
					AutomaticSize = enum("AutomaticSize", "X"),
					AnchorPoint = vec2(0.5, 0),
					Position = udim2(0.5, 0, 1, 8),
					Size = udim2(0, 0, 0, 24),
					BackgroundTransparency = 0,
					BackgroundColor3 = accent,
					TextXAlignment = enum("TextXAlignment", "Center"),
					ZIndex = 2003,
					Parent = box,
				})
				Theme.corner(badgeLabel, 4)
				Theme.pad(badgeLabel, 6)
				badge = { label = badgeLabel, scale = set(ui.new "UIScale", { Parent = badgeLabel }) }
			end
			local connections = Chrome.connections()
			local shown: { Compose.Node } = {}
			local function visible(instance: Compose.Node): boolean
				local path, attached = ancestry(instance, surface)
				for _, current in path do
					if ui.get(current, "Visible") == false then
						return false
					end
				end
				return attached
			end
			local function place()
				local factor = scaleOf(overlay)
				local overlayPos = ui.xy(overlay, "AbsolutePosition")
				local left: number, top: number, right: number, bottom: number =
					math.huge, math.huge, -math.huge, -math.huge
				for _, instance in shown do
					if visible(instance) then
						local point = Math.scale(Math.sub(ui.xy(instance, "AbsolutePosition"), overlayPos), 1 / factor)
						local extent = Math.scale(ui.xy(instance, "AbsoluteSize"), 1 / factor)
						left = math.min(left, point.X)
						top = math.min(top, point.Y)
						right = math.max(right, point.X + extent.X)
						bottom = math.max(bottom, point.Y + extent.Y)
					end
				end
				if left == math.huge then
					ui.set(box, "Visible", false)
					return
				end
				local size = { X = right - left, Y = bottom - top }
				set(box, { Position = udim2(0, left, 0, top), Size = udim2(0, size.X, 0, size.Y), Visible = true })
				ui.set(ring, "Thickness", thickness / factor)
				for _, grip in grips do
					ui.set(grip, "Size", udim2(0, 7 / factor, 0, 7 / factor))
				end
				if badge then
					ui.set(badge.scale, "Scale", 1 / factor)
					local ratio = factor / ui.number(camera, "Scale")
					set(badge.label, {
						Position = udim2(0.5, 0, 1, 8 / factor),
						Text = `{math.round(size.X * ratio)} × {math.round(size.Y * ratio)}`,
					})
				end
			end
			Compose.watch(function(use: Compose.Use)
				connections.clear()
				local ids = target(use)
				table.clear(shown)
				for _, id in ids do
					local built = nodes[id]
					local node = Design.document.find(session.document:peek().root, id)
					local kind = if node then library.kinds[node.kind] else nil
					local resolve = if kind then kind.selectionTarget else nil
					local instance = if built
						then ui.optionalNode(if resolve then resolve(built, use) else built)
						else nil
					if instance and ui.isA(instance, "GuiObject") then
						shown[#shown + 1] = instance
					end
				end
				local canResize = #ids == 1 and resizable(ids[1]) ~= nil and not blocked(session, ids[1])
				for _, grip in grips do
					ui.set(grip, "Visible", canResize)
				end
				for _, instance in shown do
					connections.on(instance, "AncestryChanged", place)
					for _, current in ancestry(instance, surface) do
						connections.changed(current, "Visible", place)
					end
					for _, subject in { instance, overlay } do
						connections.changed(subject, "AbsolutePosition", place)
						connections.changed(subject, "AbsoluteSize", place)
					end
				end
				place()
			end)
			Compose.cleanup(connections.clear)
			return box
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
				if stopDesign then
					stopDesign()
				end
				table.clear(nodes)
				stopDesign = runtime.mountFragment(function(): { Compose.Child }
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
			set(
				title,
				{ Size = udim2(0, width * scale, 0, 24), Position = udim2(0.5, 0, 0.5, -height / 2 - 6 / scale) }
			)
			ui.set(holder, "Position", udim2(0.5, pan.X, 0.5, pan.Y))
		end
		local function zoomTo(scale: number, around: UI.Point?)
			local before, after = zoom:peek(), math.clamp(scale, 0.02, 8)
			local host = ui.get(holder, "Parent")
			if around and host and ui.isA(host, "GuiObject") then
				local center = Math.add(
					Math.add(ui.xy(host, "AbsolutePosition"), Math.scale(ui.xy(host, "AbsoluteSize"), 0.5)),
					pan
				)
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
		local function beginMarquee(point: UI.Point, input: Compose.Node)
			local picked = deepestAt(point)
			if picked == nil or picked == session.document:peek().root.id then
				local additive = ui.modified(input, { "Shift", "Ctrl", "Meta" })
				marquee =
					{ from = point, to = point, base = if additive then table.clone(session.selection:peek()) else {} }
			end
		end
		local connections = Chrome.connections()
		local mouse1, mouse3 = Chrome.mouse1, Chrome.mouse3
		if ui.isA(parent, "GuiObject") then
			connections.on(parent, "InputChanged", function(input: Compose.Node)
				if ui.get(input, "UserInputType") == Chrome.mouseWheel then
					local step = if ui.xyz(input, "Position").Z > 0 then 1.15 else 1 / 1.15
					zoomTo(zoom:peek() * step, Theme.point(input))
				end
			end)
			connections.on(parent, "InputBegan", function(input: Compose.Node)
				if shared.readOnly then
					return
				end
				local kind = ui.get(input, "UserInputType")
				if kind == mouse3 or (kind == mouse1 and ui.keyDown { "Space" }) then
					panning = Theme.point(input)
				elseif kind == mouse1 then
					beginMarquee(Theme.point(input), input)
				end
			end)
		end
		local function onPointerChanged(input: Compose.Node)
			if ui.get(input, "UserInputType") ~= Chrome.mouseMove then
				return
			end
			local point = Theme.point(input)
			if marquee then
				updateMarquee(marquee, point)
			elseif resizing then
				updateResize(resizing, point)
			elseif carrying then
				carry(carrying, point)
			elseif panning then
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
				if marquee then
					finishMarquee(marquee)
				end
				if resizing then
					finishResize(resizing)
				end
				if carrying then
					finishCarry(carrying)
				end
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
			local point = Theme.point(input)
			local grip = gripAt(point)
			if grip then
				startResize(grip.corner, point)
				return
			elseif ui.keyDown { "Space" } then
				return
			end
			local picked = deepestAt(point)
			if picked == nil or picked == session.document:peek().root.id then
				beginMarquee(point, input)
			elseif ui.modified(input, { "Shift", "Ctrl", "Meta" }) then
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
				carrying = { id = picked, start = point, active = false, drop = nil }
			end
		end)
		connections.on(overlay, "InputChanged", function(input: Compose.Node)
			if ui.get(input, "UserInputType") == Chrome.mouseMove then
				session.hovered:set(deepestAt(Theme.point(input)))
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
				if stopDesign then
					stopDesign()
				end
				release()
				ui.destroy(holder)
			end,
		}
	end
end
