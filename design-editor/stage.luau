--!strict

local UI = require "./ui"
local Math = require "./math"
local Compose = require "../src/core"
local Design = require "../src/design"
local RenderPreview = require "./render-preview"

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
	renderPreview: RenderPreview.RenderPreview?,
	size: UI.Point,
	library: Design.Library?,
	compact: boolean?,
	readOnly: boolean?,
	accent: unknown?,
	token: ((name: string) -> Design.Literal)?,
	resolveToken: ((name: string) -> Design.Resolved)?,
	inputs: { [string]: Design.Literal }?,
	bindings: { [string]: Design.Resolved }?,
	outputs: { [string]: (args: { Design.Literal }) -> () }?,
	slots: { [string]: () -> unknown }?,
	backdrop: (() -> unknown)?,
}

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set = Theme.set
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local ATTRIBUTE = "ComposeDesignNode"

	local function contains(instance: Compose.Node, point: UI.Point, root: Compose.Node): boolean
		local current: Compose.Node? = instance
		while current and ui.isA(current, "GuiObject") do
			if not ui.get(current, "Visible") then
				return false
			end
			if current == instance or ui.get(current, "ClipsDescendants") then
				local at, size = ui.xy(current, "AbsolutePosition"), ui.xy(current, "AbsoluteSize")
				if point.X < at.X or point.Y < at.Y or point.X > at.X + size.X or point.Y > at.Y + size.Y then
					return false
				end
			end
			if current == root then
				break
			end
			current = ui.optionalNode(ui.get(current, "Parent"))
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

	return function(session: Design.Session, parent: Compose.Node, options: Options): Stage
		local library = options.library or session.library
		local accent = options.accent or Theme.color.accent
		local width, height = options.size.X, options.size.Y
		local holder = set(Theme.frame "DesignStage", {
			Size = udim2(1, 0, 1, 0),
			AnchorPoint = vec2(0.5, 0.5),
			Position = udim2(0.5, 0, 0.5, 0),
		})
		local camera = set(ui.new "UIScale", { Parent = holder })
		local zoom = Compose.cell(1)
		local pan: UI.Point = { X = 0, Y = 0 }
		local function centered(name: string, grow: number, extra: { [string]: unknown }?): Compose.Node
			local created = set(Theme.frame(name), {
				AnchorPoint = vec2(0.5, 0.5),
				Position = udim2(0.5, 0, 0.5, 0),
				Size = udim2(0, width + grow, 0, height + grow),
			})
			return if extra then set(created, extra) else created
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
		local nodes: { [string]: Compose.Node } = {}
		local UserInputService = ui.service "UserInputService"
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
		local marqueeBox = set(Theme.frame("DesignMarquee", accent), {
			BackgroundTransparency = 0.85,
			Visible = false,
			ZIndex = 2005,
			Parent = overlay,
		})
		Theme.stroke(marqueeBox, accent, 1)
		local function updateMarquee(point: UI.Point)
			local active = marquee
			if active == nil then
				return
			end
			active.to = point
			local left, top = math.min(active.from.X, point.X), math.min(active.from.Y, point.Y)
			local right, bottom = math.max(active.from.X, point.X), math.max(active.from.Y, point.Y)
			local origin, factor = ui.xy(overlay, "AbsolutePosition"), scaleOf(overlay)
			set(marqueeBox, {
				Position = udim2(0, (left - origin.X) / factor, 0, (top - origin.Y) / factor),
				Size = udim2(0, (right - left) / factor, 0, (bottom - top) / factor),
				Visible = true,
			})
		end
		local function finishMarquee()
			local active = marquee
			marquee = nil
			ui.set(marqueeBox, "Visible", false)
			if active == nil then
				return
			end
			local ids = table.clone(active.base)
			if Math.length(Math.sub(active.to, active.from)) >= 4 then
				local left, top = math.min(active.from.X, active.to.X), math.min(active.from.Y, active.to.Y)
				local right, bottom = math.max(active.from.X, active.to.X), math.max(active.from.Y, active.to.Y)
				for id, instance in nodes do
					if id ~= session.document:peek().root.id and not blocked(id) and ui.get(instance, "Parent") then
						local at, extent = ui.xy(instance, "AbsolutePosition"), ui.xy(instance, "AbsoluteSize")
						local x1: number, y1: number = math.max(at.X, left), math.max(at.Y, top)
						local x2: number, y2: number =
							math.min(at.X + extent.X, right), math.min(at.Y + extent.Y, bottom)
						local current: Compose.Node? = instance
						local visible = true
						while current and ui.isA(current, "GuiObject") do
							visible = visible and ui.get(current, "Visible") ~= false
							if ui.get(current, "ClipsDescendants") then
								local origin, size = ui.xy(current, "AbsolutePosition"), ui.xy(current, "AbsoluteSize")
								x1 = math.max(x1, origin.X)
								y1 = math.max(y1, origin.Y)
								x2 = math.min(x2, origin.X + size.X)
								y2 = math.min(y2, origin.Y + size.Y)
							end
							if current == surface then
								break
							end
							current = ui.optionalNode(ui.get(current, "Parent"))
						end
						if visible and x1 <= x2 and y1 <= y2 then
							ids[#ids + 1] = id
						end
					end
				end
			end
			session.selectMany(ids)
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
			local host: Design.Node? = nil
			local deepest = -1
			for id, instance in nodes do
				local node = Design.document.find(value.root, id)
				local kind = if node then session.library.kinds[node.kind] else nil
				if
					node
					and kind
					and kind.children == "list"
					and kind.leaf ~= true
					and not blocked(id)
					and not table.find(session.selection:peek(), id)
					and Design.document.find(movingNode, id) == nil
					and ui.get(instance, "Parent")
					and contains(instance, point, surface)
				then
					local depth = depthOf(instance, surface)
					if depth > deepest then
						host, deepest = node, depth
					end
				end
			end
			local container = host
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
		local function carry(point: UI.Point)
			local active = carrying
			if active == nil or (not active.active and Math.length(Math.sub(point, active.start)) < 4) then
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
		local function finishCarry()
			local active = carrying
			carrying = nil
			ui.set(marker, "Visible", false)
			local drop = if active and active.active then active.drop else nil
			if active and drop then
				session.move(active.id, drop.destination, drop.before)
			elseif active and not active.active then
				session.select(active.id)
			end
		end
		local function startResize(corner: UI.Point, from: UI.Point)
			local id = session.selected:peek()
			if #session.selection:peek() ~= 1 or blocked(id) or resizable(id) == nil then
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
		local function updateResize(at: UI.Point)
			local active = resizing
			if active == nil then
				return
			end
			local delta = Math.scale(Math.sub(at, active.from), 1 / scaleOf(active.instance))
			local signed = { X = delta.X * (active.corner.X * 2 - 1), Y = delta.Y * (active.corner.Y * 2 - 1) }
			local w, h =
				math.max(1, math.round(active.size.X + signed.X)), math.max(1, math.round(active.size.Y + signed.Y))
			if ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "LeftShift")) == true and active.size.Y > 0 then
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
		local function finishResize()
			local active = resizing
			resizing = nil
			local result = if active then active.result else nil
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
			if fields.fillWidth then
				changes.fillWidth = { literal = false }
			end
			if fields.fillHeight then
				changes.fillHeight = { literal = false }
			end
			session.changeMany(changes)
		end
		local runtime = ui.runtime
		local stopDesign: (() -> ())? = nil
		local function pick(point: UI.Point): string?
			local chosen: string? = nil
			local deepest = -1
			for id, instance in nodes do
				if not blocked(id) and ui.get(instance, "Parent") and contains(instance, point, surface) then
					local depth = depthOf(instance, surface)
					if depth > deepest then
						chosen, deepest = id, depth
					end
				end
			end
			return chosen
		end
		local function outline(
			name: string,
			thickness: number,
			handles: boolean,
			target: (Compose.Use) -> { string }
		): Compose.Node
			local box =
				set(Theme.frame(name), { Visible = false, Interactable = false, ZIndex = 2001, Parent = overlay })
			local ring = Theme.stroke(box, accent, thickness)
			local badge: Compose.Node? = nil
			local grips: { Compose.Node } = {}
			local badgeScale = if handles then ui.new "UIScale" else nil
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
				ui.set(badgeScale, "Parent", badgeLabel)
				badge = badgeLabel
			end
			local connections: { UI.Connection } = {}
			local function release()
				for _, connection in connections do
					connection:Disconnect()
				end
				table.clear(connections)
			end
			local shown: { Compose.Node } = {}
			local function visible(instance: Compose.Node): boolean
				local current: Compose.Node? = instance
				while current and current ~= surface do
					if ui.isA(current, "GuiObject") and ui.get(current, "Visible") == false then
						return false
					end
					current = ui.optionalNode(ui.get(current, "Parent"))
				end
				return current == surface
			end
			local function place()
				local displayed: { Compose.Node } = {}
				for _, instance in shown do
					if visible(instance) then
						displayed[#displayed + 1] = instance
					end
				end
				local first = displayed[1]
				if first == nil then
					ui.set(box, "Visible", false)
					return
				end
				local factor = scaleOf(overlay)
				local overlayPos = ui.xy(overlay, "AbsolutePosition")
				local left: number, top: number, right: number, bottom: number =
					math.huge, math.huge, -math.huge, -math.huge
				for _, other in displayed do
					local point = Math.scale(Math.sub(ui.xy(other, "AbsolutePosition"), overlayPos), 1 / factor)
					local otherSize = Math.scale(ui.xy(other, "AbsoluteSize"), 1 / factor)
					left = math.min(left, point.X)
					top = math.min(top, point.Y)
					right = math.max(right, point.X + otherSize.X)
					bottom = math.max(bottom, point.Y + otherSize.Y)
				end
				local size = { X = right - left, Y = bottom - top }
				set(box, { Position = udim2(0, left, 0, top), Size = udim2(0, size.X, 0, size.Y), Visible = true })
				ui.set(ring, "Thickness", thickness / factor)
				for _, grip in grips do
					ui.set(grip, "Size", udim2(0, 7 / factor, 0, 7 / factor))
				end
				if badgeScale then
					ui.set(badgeScale, "Scale", 1 / factor)
				end
				if badge then
					local ratio = factor / ui.number(camera, "Scale")
					set(badge, {
						Position = udim2(0.5, 0, 1, 8 / factor),
						Text = `{math.round(size.X * ratio)} × {math.round(size.Y * ratio)}`,
					})
				end
			end
			Compose.watch(function(use: Compose.Use)
				release()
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
				local canResize = #ids == 1 and resizable(ids[1]) ~= nil and not blocked(ids[1])
				for _, grip in grips do
					ui.set(grip, "Visible", canResize)
				end
				for _, instance in shown do
					connections[#connections + 1] = ui.changed(instance, "AbsolutePosition", place)
					connections[#connections + 1] = ui.changed(instance, "AbsoluteSize", place)
					connections[#connections + 1] = ui.connect(instance, "AncestryChanged", place)
					local current: Compose.Node? = instance
					while current and current ~= surface do
						if ui.isA(current, "GuiObject") then
							connections[#connections + 1] = ui.changed(current, "Visible", place)
						end
						current = ui.optionalNode(ui.get(current, "Parent"))
					end
					connections[#connections + 1] = ui.changed(overlay, "AbsolutePosition", place)
					connections[#connections + 1] = ui.changed(overlay, "AbsoluteSize", place)
				end
				place()
			end)
			Compose.cleanup(release)
			return box
		end
		local function slotPlaceholder(input: string): unknown
			local create = runtime.constructors
			return create.Frame {
				Name = `SlotPlaceholder_{input}`,
				Size = udim2(1, 0, 1, 0),
				BackgroundColor3 = Theme.color.accent,
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
				create.UISizeConstraint { MinSize = vec2(120, 40) },
				create.UIStroke { Color = Theme.color.accent, Thickness = 1 },
				create.TextLabel {
					Name = "SlotName",
					Size = udim2(1, 0, 1, 0),
					BackgroundTransparency = 1,
					FontFace = Theme.font.medium,
					Text = input,
					TextColor3 = Theme.color.accent,
					TextSize = Theme.size.text,
					TextWrapped = true,
				},
			}
		end
		local started = false
		local players: { [string]: Design.Player } = {}
		local root = Compose.createRootOwner(function()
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
					local rendered, content = pcall(function(): unknown
						local preview, bindings = value, options.bindings
						if options.renderPreview then
							preview, bindings = options.renderPreview(value, library, use)
						end
						local inputs, slots = RenderPreview.placeholders(
							preview,
							bindings,
							options.inputs,
							options.slots,
							slotPlaceholder
						)
						return Design.render(preview, library, {
							use = use,
							exclude = function(node: Design.Node): boolean
								return node.hidden == true
							end,
							inputs = inputs,
							bindings = RenderPreview.bindings(preview, bindings, use),
							outputs = options.outputs,
							slots = slots,
							token = options.token,
							resolveToken = options.resolveToken,
							players = function(made: { [string]: Design.Player })
								players = made
							end,
							decorate = function(node: Design.Node, subject: unknown)
								local built = ui.node(subject)
								if ui.isA(built, "GuiObject") then
									runtime.decorate(built, { Attributes = { [ATTRIBUTE] = node.id } })
									nodes[node.id] = built
								end
							end,
						})
					end)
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
						perNode[#perNode + 1] = outline(
							`DesignSelected_{id}`,
							1,
							false,
							function(read: Compose.Use): { string }
								read(session.document)
								return { id }
							end
						)
					end
				end
			end)
		end, runtime.reactor)
		started = true
		local release = Compose.owner.own(ui.owner, root.dispose)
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
			local picked = pick(point)
			if picked == nil or picked == session.document:peek().root.id then
				local additive = ui.modified(input, { "Shift", "Ctrl", "Meta" })
				marquee =
					{ from = point, to = point, base = if additive then table.clone(session.selection:peek()) else {} }
			end
		end
		local surfaceInput: { UI.Connection } = {}
		local mouseMove = enum("UserInputType", "MouseMovement")
		local mouse1, mouse3 = enum("UserInputType", "MouseButton1"), enum("UserInputType", "MouseButton3")
		local mouseWheel, touch = enum("UserInputType", "MouseWheel"), enum("UserInputType", "Touch")
		if ui.isA(parent, "GuiObject") then
			surfaceInput[#surfaceInput + 1] = ui.connect(parent, "InputChanged", function(input: Compose.Node)
				if ui.get(input, "UserInputType") == mouseWheel then
					zoomTo(
						zoom:peek() * (if ui.xyz(input, "Position").Z > 0 then 1.15 else 1 / 1.15),
						Theme.point(input)
					)
				end
			end)
			surfaceInput[#surfaceInput + 1] = ui.connect(parent, "InputBegan", function(input: Compose.Node)
				if options.readOnly then
					return
				end
				local kind = ui.get(input, "UserInputType")
				if
					kind == mouse3
					or (kind == mouse1 and ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "Space")) == true)
				then
					panning = Theme.point(input)
				elseif kind == mouse1 then
					beginMarquee(Theme.point(input), input)
				end
			end)
		end
		local function onPointerChanged(input: Compose.Node)
			if ui.get(input, "UserInputType") ~= mouseMove then
				return
			end
			local point = Theme.point(input)
			if marquee then
				updateMarquee(point)
			elseif resizing then
				updateResize(point)
			elseif carrying then
				carry(point)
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
					finishMarquee()
				end
				if resizing then
					finishResize()
				end
				if carrying then
					finishCarry()
				end
			end
		end
		for _, source in { UserInputService, parent } do
			if source == UserInputService or ui.isA(source, "GuiObject") then
				surfaceInput[#surfaceInput + 1] = ui.connect(source, "InputChanged", onPointerChanged)
				surfaceInput[#surfaceInput + 1] = ui.connect(source, "InputEnded", onPointerEnded)
			end
		end
		surfaceInput[#surfaceInput + 1] = ui.connect(overlay, "InputBegan", function(input: Compose.Node)
			if options.readOnly then
				return
			end
			local kind = ui.get(input, "UserInputType")
			if kind == mouse1 or kind == touch then
				local point = Theme.point(input)
				local grip = gripAt(point)
				if grip then
					startResize(grip.corner, point)
				elseif ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "Space")) ~= true then
					local picked = pick(point)
					if picked == nil or picked == session.document:peek().root.id then
						beginMarquee(point, input)
						return
					end
					local modified = ui.modified(input, { "Shift", "Ctrl", "Meta" })
					if modified then
						session.select(picked, "toggle")
					else
						if not table.find(session.selection:peek(), picked) then
							session.select(picked)
						end
						local movable: { string } = {}
						for _, id in session.selection:peek() do
							if not blocked(id) then
								movable[#movable + 1] = id
							end
						end
						session.selectMany(movable)
						carrying = { id = picked, start = point, active = false, drop = nil }
					end
				end
			end
		end)
		surfaceInput[#surfaceInput + 1] = ui.connect(overlay, "InputChanged", function(input: Compose.Node)
			if ui.get(input, "UserInputType") == mouseMove then
				session.hovered:set(pick(Theme.point(input)))
			end
		end)
		surfaceInput[#surfaceInput + 1] = ui.connect(overlay, "MouseLeave", function()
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
				assert(
					offset.X == offset.X
						and offset.Y == offset.Y
						and math.abs(offset.X) < math.huge
						and math.abs(offset.Y) < math.huge,
					"Pan requires finite pixel offsets"
				)
				pan = Math.add(pan, offset)
				apply()
			end,
			play = function(sequence: string)
				assert(players[sequence], "Unknown Design sequence").play()
			end,
			dispose = function()
				for _, connection in surfaceInput do
					connection:Disconnect()
				end
				if stopDesign then
					stopDesign()
				end
				release()
				ui.destroy(holder)
			end,
		}
	end
end
