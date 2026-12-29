--!strict

local blocked = require "./blocked"
local Compose = require "../src/core"
local Design = require "../src/design"
local Marquee = require "./marquee"
local Math = require "../src/design/math"
local UI = require "./ui"

type Drop = { destination: string, before: number, edge: UI.Point, along: UI.Point }
type Carry = { id: string, start: UI.Point, active: boolean, drop: Drop? }
type Grip = { frame: Compose.Node, corner: UI.Point }

return function(
	ui: UI.UI,
	session: Design.Session,
	library: Design.Library,
	surface: Compose.Node,
	overlay: Compose.Node,
	camera: Compose.Node,
	nodes: { [string]: Compose.Node }
)
	local Chrome = require "./chrome"(ui)
	local set, accent = Chrome.set, Chrome.color.accent
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum

	local function guiPath(instance: Compose.Node): { Compose.Node }
		local path: { Compose.Node } = {}
		local current: Compose.Node? = instance
		while current and ui.isA(current, "GuiObject") do
			path[#path + 1] = current
			current = if current == surface then nil else ui.optionalNode(ui.get(current, "Parent"))
		end
		return path
	end

	local function ancestry(instance: Compose.Node): ({ Compose.Node }, boolean)
		local path: { Compose.Node } = {}
		local current: Compose.Node? = instance
		while current and current ~= surface do
			if ui.isA(current, "GuiObject") then
				path[#path + 1] = current
			end
			current = ui.optionalNode(ui.get(current, "Parent"))
		end
		return path, current == surface
	end

	local function covered(instance: Compose.Node, area: Marquee.Bounds): boolean
		local left, top, right, bottom = area.left, area.top, area.right, area.bottom
		for _, current in guiPath(instance) do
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

	local function depthOf(instance: Compose.Node): number
		local depth, ancestor = 0, ui.get(instance, "Parent")
		while ancestor and ancestor ~= surface do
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
	local marquee = Marquee(ui, session, {
		parent = overlay,
		order = 2005,
		nodes = nodes,
		scale = function(): number
			return scaleOf(overlay)
		end,
		covers = function(instance: Compose.Node, area: Marquee.Bounds): boolean
			return ui.get(instance, "Parent") ~= nil and covered(instance, area)
		end,
	})
	local function deepestAt(point: UI.Point, accepts: ((id: string) -> boolean)?): string?
		local spot = { left = point.X, top = point.Y, right = point.X, bottom = point.Y }
		local chosen: string? = nil
		local deepest = -1
		for id, instance in nodes do
			if
				not blocked(session, id)
				and (accepts == nil or accepts(id))
				and ui.get(instance, "Parent")
				and covered(instance, spot)
			then
				local depth = depthOf(instance)
				if depth > deepest then
					chosen, deepest = id, depth
				end
			end
		end
		return chosen
	end
	local carrying: Carry? = nil
	local marker = set(Chrome.frame("DesignDropMarker", accent), { ZIndex = 2004, Visible = false, Parent = overlay })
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
	local selectionGrips: { Grip } = {}
	return {
		marquee = marquee,
		scaleOf = scaleOf,
		deepestAt = deepestAt,
		startCarry = function(id: string, point: UI.Point)
			carrying = { id = id, start = point, active = false, drop = nil }
		end,
		updateCarry = function(point: UI.Point): boolean
			local current = carrying
			if current == nil then
				return false
			end
			if not current.active and Math.length(Math.sub(point, current.start)) < 4 then
				return true
			end
			current.active = true
			local drop = dropAt(point, current.id)
			current.drop = drop
			ui.set(marker, "Visible", drop ~= nil)
			if drop then
				set(marker, {
					Position = udim2(0, drop.edge.X, 0, drop.edge.Y),
					Size = udim2(0, drop.along.X, 0, drop.along.Y),
				})
			end
			return true
		end,
		finishCarry = function()
			local current = carrying
			if current == nil then
				return
			end
			carrying = nil
			ui.set(marker, "Visible", false)
			local drop = current.drop
			if drop then
				session.move(current.id, drop.destination, drop.before)
			elseif not current.active then
				session.select(current.id)
			end
		end,
		resizable = resizable,
		gripAt = function(point: UI.Point): Grip?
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
		end,
		outline = function(
			name: string,
			thickness: number,
			handles: boolean,
			target: (Compose.Use) -> { string }
		): Compose.Node
			local box =
				set(Chrome.frame(name), { Visible = false, Interactable = false, ZIndex = 2001, Parent = overlay })
			local ring = Chrome.stroke(box, accent, thickness)
			local grips: { Compose.Node } = {}
			local badge: { label: Compose.Node, scale: Compose.Node }? = nil
			if handles then
				for _, corner in { { X = 0, Y = 0 }, { X = 1, Y = 0 }, { X = 0, Y = 1 }, { X = 1, Y = 1 } } do
					local handle = set(Chrome.frame("Handle", Chrome.color.white), {
						AnchorPoint = vec2(0.5, 0.5),
						Position = udim2(corner.X, 0, corner.Y, 0),
						Size = udim2(0, 7, 0, 7),
						ZIndex = 2002,
						Parent = box,
					})
					Chrome.stroke(handle, accent, 1)
					grips[#grips + 1] = handle
					selectionGrips[#selectionGrips + 1] = { frame = handle, corner = corner }
				end
				local badgeLabel = set(Chrome.label("", Chrome.color.white, Chrome.size.small, Chrome.font.bold), {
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
				Chrome.corner(badgeLabel, 4)
				Chrome.pad(badgeLabel, 6)
				badge = { label = badgeLabel, scale = set(ui.new "UIScale", { Parent = badgeLabel }) }
			end
			local connections = Chrome.connections()
			local shown: { Compose.Node } = {}
			local function visible(instance: Compose.Node): boolean
				local path, attached = ancestry(instance)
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
					for _, current in ancestry(instance) do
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
		end,
	}
end
