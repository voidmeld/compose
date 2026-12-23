--!strict

local UI = require "./ui"
local Compose = require "../src/core"
local Design = require "../src/design"

export type Layers = { root: Compose.Node, dispose: () -> () }
export type Options = { indent: number? }

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set, color, size = Theme.set, Theme.color, Theme.size
	local udim, udim2, enum = ui.values.udim, ui.values.udim2, ui.values.enum

	type Row = { button: Compose.Node, glyph: Compose.Node, name: Compose.Node }

	local function row(id: string): Row
		local button = set(Theme.button(id, ""), { Size = udim2(1, 0, 0, size.row), BackgroundColor3 = color.hover })
		Theme.corner(button, 4)
		local glyph = set(Theme.label("", color.tertiary, size.small, Theme.font.bold), {
			Name = "Glyph",
			Size = udim2(0, 16, 1, 0),
			TextXAlignment = enum("TextXAlignment", "Center"),
			Parent = button,
		})
		local name = set(Theme.label("", color.secondary, size.text), {
			Name = "Title",
			Size = udim2(1, -74, 1, 0),
			Position = udim2(0, 22, 0, 0),
			Parent = button,
		})
		return { button = button, glyph = glyph, name = name }
	end

	return function(session: Design.Session, parent: Compose.Node, options: Options?): Layers
		local indent = if options and options.indent then options.indent else 16
		local scroller = set(Theme.scroller "DesignLayers", { Size = udim2(1, 0, 1, 0), Parent = parent })
		Theme.list(scroller, enum("FillDirection", "Vertical"), 1)
		Theme.pad(scroller, 8, 8, 4, 8)
		local rows: { [string]: Row } = {}
		local UserInputService = ui.service "UserInputService"
		local mouse1, mouse2, mouseMove =
			enum("UserInputType", "MouseButton1"),
			enum("UserInputType", "MouseButton2"),
			enum("UserInputType", "MouseMovement")
		local menu = set(Theme.frame("LayerContextMenu", color.panel), {
			Size = udim2(0, 160, 0, 64),
			Visible = false,
			ZIndex = 30,
			Parent = parent,
		})
		local menuConnections: { UI.Connection } = {
			ui.connect(UserInputService, "InputBegan", function(input: Compose.Node)
				if ui.get(input, "UserInputType") == mouse1 then
					local point = Theme.point(input)
					local at, extent = ui.xy(menu, "AbsolutePosition"), ui.xy(menu, "AbsoluteSize")
					if point.X < at.X or point.Y < at.Y or point.X > at.X + extent.X or point.Y > at.Y + extent.Y then
						ui.set(menu, "Visible", false)
					end
				end
			end),
		}
		for index, action in { "Wrap", "Unwrap" } do
			local button = set(Theme.button(action, action), {
				BackgroundColor3 = color.panel,
				BackgroundTransparency = 0,
				Size = udim2(1, 0, 0, 32),
				Position = udim2(0, 0, 0, (index - 1) * 32),
				ZIndex = 31,
				Parent = menu,
			})
			menuConnections[#menuConnections + 1] = ui.connect(button, "Activated", function()
				ui.set(menu, "Visible", false)
				if action == "Wrap" then
					session.wrap()
				else
					session.unwrap()
				end
			end)
		end
		local indicator = set(Theme.frame("DropIndicator", color.accent), {
			Size = udim2(1, -16, 0, 2),
			Visible = false,
			ZIndex = 10,
			Parent = parent,
		})
		type Drop = { destination: string, before: number?, into: boolean }
		type Drag = { id: string, start: UI.Point, active: boolean, drop: Drop? }
		local dragging: Drag? = nil
		local consumed: string? = nil
		local function dropAt(point: UI.Point, moving: string): (Drop?, Row?)
			local value = session.document:peek()
			for id, entry in rows do
				local at, extent = ui.xy(entry.button, "AbsolutePosition"), ui.xy(entry.button, "AbsoluteSize")
				if point.Y >= at.Y and point.Y < at.Y + extent.Y then
					local node, parentNode, index = Design.document.find(value.root, id)
					local movingNode = Design.document.find(value.root, moving)
					if node == nil or movingNode == nil or Design.document.find(movingNode, id) then
						return nil, nil
					end
					local fraction = (point.Y - at.Y) / extent.Y
					local container = session.library.kinds[node.kind].children == "list"
					if parentNode == nil or (container and fraction > 0.25 and fraction < 0.75) then
						return if container then { destination = id, before = nil, into = true } else nil, entry
					end
					local before = if fraction <= 0.5 then index else (index or 0) + 1
					local _, from, origin = Design.document.find(value.root, moving)
					if from == parentNode and origin and before then
						local sel = session.selection:peek()
						local selMoving = table.find(sel, moving) ~= nil
						local removed = 0
						for position, child in parentNode.children do
							if
								position < before and (child.id == moving or (selMoving and table.find(sel, child.id)))
							then
								removed += 1
							end
						end
						before -= removed
					end
					return { destination = parentNode.id, before = before, into = false }, entry
				end
			end
			return nil, nil
		end
		local function showDrop(drop: Drop?, entry: Row?, point: UI.Point)
			ui.set(indicator, "Visible", false)
			if drop == nil or entry == nil then
				return
			end
			local origin = ui.xy(parent, "AbsolutePosition")
			local at, extent = ui.xy(entry.button, "AbsolutePosition"), ui.xy(entry.button, "AbsoluteSize")
			if drop.into then
				set(indicator, {
					Position = udim2(0, at.X - origin.X, 0, at.Y - origin.Y),
					Size = udim2(0, extent.X, 0, extent.Y),
					BackgroundTransparency = 0.8,
					Visible = true,
				})
			else
				local y = if (point.Y - at.Y) / extent.Y <= 0.5 then at.Y else at.Y + extent.Y
				set(indicator, {
					Position = udim2(0, at.X - origin.X, 0, y - origin.Y - 1),
					Size = udim2(0, extent.X, 0, 2),
					BackgroundTransparency = 0,
					Visible = true,
				})
			end
		end
		local connections: { UI.Connection } = {}
		local function clear()
			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)
			for _, entry in rows do
				ui.destroy(entry.button)
			end
			table.clear(rows)
		end
		local function paint(selected: { string }, hovered: string?)
			for id, entry in rows do
				local active = table.find(selected, id) ~= nil
				set(entry.button, {
					BackgroundColor3 = if active then color.accentSoft else color.hover,
					BackgroundTransparency = if active then 0 elseif id == hovered then 0.4 else 1,
				})
				set(entry.name, {
					TextColor3 = if active then color.text else color.secondary,
					FontFace = if active then Theme.font.bold else Theme.font.medium,
				})
				ui.set(entry.glyph, "TextColor3", if active then color.accent else color.tertiary)
			end
		end
		local root = Compose.createRootOwner(function()
			Compose.watch(function(use: Compose.Use)
				local value = use(session.document)
				ui.set(menu, "Visible", false)
				clear()
				for order, entry in Design.document.nodes(value.root) do
					local node = entry.node
					local created = row(node.id)
					ui.set(created.button, "LayoutOrder", order)
					ui.set(created.glyph, "Text", Theme.glyph[node.kind] or "◇")
					ui.set(created.name, "Text", node.name)
					set(ui.new "UIPadding", {
						PaddingLeft = udim(0, 6 + entry.depth * indent),
						PaddingRight = udim(0, 6),
						Parent = created.button,
					})
					local id = node.id
					for index, action in { "Hide", "Lock" } do
						local active = if action == "Hide" then node.hidden else node.locked
						local toggle = set(Theme.button(action, "", nil, size.small), {
							Text = if action == "Hide"
								then (if active then "○" else "◉")
								else (if active then "▣" else "□"),
							TextColor3 = if active then color.accent else color.tertiary,
							Size = udim2(0, 24, 1, 0),
							Position = udim2(1, -54 + (index - 1) * 24, 0, 0),
							Parent = created.button,
						})
						connections[#connections + 1] = ui.connect(toggle, "Activated", function()
							if action == "Hide" then
								session.hide(id, not active)
							else
								session.lock(id, not active)
							end
						end)
					end
					connections[#connections + 1] = ui.connect(
						created.button,
						"Activated",
						function(input: Compose.Node?)
							if consumed == id then
								consumed = nil
								return
							end
							if dragging and dragging.active then
								return
							end
							local shift, command =
								ui.modified(input, { "Shift" }), ui.modified(input, { "Ctrl", "Meta" })
							session.select(id, if command then "toggle" elseif shift then "range" else "replace")
						end
					)
					connections[#connections + 1] = ui.connect(
						created.button,
						"InputBegan",
						function(input: Compose.Node)
							local kind = ui.get(input, "UserInputType")
							if kind == mouse2 then
								if not table.find(session.selection:peek(), id) then
									session.select(id)
								end
								local point = Theme.point(input)
								local origin, extent = ui.xy(parent, "AbsolutePosition"), ui.xy(parent, "AbsoluteSize")
								set(menu, {
									Position = udim2(
										0,
										math.clamp(point.X - origin.X, 0, math.max(0, extent.X - 160)),
										0,
										math.clamp(point.Y - origin.Y, 0, math.max(0, extent.Y - 64))
									),
									Visible = true,
								})
							elseif kind == mouse1 and node.id ~= value.root.id then
								consumed = nil
								dragging = { id = id, start = Theme.point(input), active = false, drop = nil }
							end
						end
					)
					connections[#connections + 1] = ui.connect(created.button, "MouseEnter", function()
						session.hovered:set(id)
					end)
					connections[#connections + 1] = ui.connect(created.button, "MouseLeave", function()
						if session.hovered:peek() == id then
							session.hovered:set(nil)
						end
					end)
					rows[id] = created
					ui.set(created.button, "Parent", scroller)
				end
				paint(session.selection:peek(), session.hovered:peek())
			end)
			Compose.watch(function(use: Compose.Use)
				use(session.document)
				paint(use(session.selection), use(session.hovered))
			end)
		end, ui.runtime.reactor)
		local release = Compose.owner.own(ui.owner, root.dispose)
		menuConnections[#menuConnections + 1] = ui.connect(
			UserInputService,
			"InputChanged",
			function(input: Compose.Node)
				local drag = dragging
				if drag == nil or ui.get(input, "UserInputType") ~= mouseMove then
					return
				end
				local point = Theme.point(input)
				if not drag.active and math.sqrt((point.X - drag.start.X) ^ 2 + (point.Y - drag.start.Y) ^ 2) < 4 then
					return
				end
				drag.active = true
				local drop, entry = dropAt(point, drag.id)
				drag.drop = drop
				showDrop(drop, entry, point)
			end
		)
		menuConnections[#menuConnections + 1] = ui.connect(UserInputService, "InputEnded", function(input: Compose.Node)
			local drag = dragging
			if drag == nil or ui.get(input, "UserInputType") ~= mouse1 then
				return
			end
			dragging = nil
			showDrop(nil, nil, { X = 0, Y = 0 })
			if drag.active and drag.drop then
				consumed = drag.id
				session.move(drag.id, drag.drop.destination, drag.drop.before)
			end
		end)
		return {
			root = scroller,
			dispose = function()
				release()
				clear()
				for _, connection in menuConnections do
					connection:Disconnect()
				end
				ui.destroy(menu)
				ui.destroy(indicator)
				ui.destroy(scroller)
			end,
		}
	end
end
