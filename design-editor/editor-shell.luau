--!strict

local Compose = require "../src/core"
local UI = require "./ui"

return function(ui: UI.UI, parent: Compose.Node, transparent3D: boolean)
	local Chrome = require "./chrome"(ui)
	local set, color, size = Chrome.set, Chrome.color, Chrome.size
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum

	local function group(name: string, order: number, alignment: unknown): Compose.Node
		local frame = set(Chrome.frame(name), {
			AutomaticSize = enum("AutomaticSize", "X"),
			Size = udim2(0, 0, 0, size.toolbar / 2),
			LayoutOrder = order,
		})
		ui.set(
			Chrome.list(frame, enum("FillDirection", "Horizontal"), 2, enum("VerticalAlignment", "Center")),
			"HorizontalAlignment",
			alignment
		)
		return frame
	end

	local root = set(Chrome.frame("ComposeDesign", color.canvas), {
		BackgroundTransparency = if transparent3D then 1 else nil,
		Size = udim2(1, 0, 1, 0),
	})
	local toolbar = Chrome.frame("Toolbar", color.panel)
	Chrome.place(toolbar, root, udim2(1, 0, 0, size.toolbar))
	set(Chrome.frame("Rule", color.divider), {
		AnchorPoint = vec2(0, 1),
		Size = udim2(1, 0, 0, 1),
		Position = udim2(0, 0, 1, 0),
		Parent = toolbar,
	})
	local leftTools = set(group("Insert", 1, enum("HorizontalAlignment", "Left")), {
		Position = udim2(0, size.gutter, 0, size.toolbar / 2),
		Parent = toolbar,
	})
	set(Chrome.label("◆", color.accent, 18, Chrome.font.bold), {
		Name = "Brand",
		Size = udim2(0, 24, 0, 30),
		TextXAlignment = enum("TextXAlignment", "Center"),
		LayoutOrder = 0,
		Parent = leftTools,
	})
	local rightTools = set(group("Actions", 3, enum("HorizontalAlignment", "Right")), {
		AnchorPoint = vec2(1, 0),
		Position = udim2(1, -size.gutter, 0, 0),
		Parent = toolbar,
	})
	local function side(name: string, title: string, anchor: number): (Compose.Node, Compose.Node)
		local frame = set(Chrome.frame(name, color.panel), {
			AnchorPoint = vec2(anchor, 0),
			Position = udim2(anchor, 0, 0, size.toolbar),
			Size = udim2(0, size.side, 1, -size.toolbar - size.status),
			Parent = root,
		})
		set(Chrome.frame("Rule", color.divider), {
			AnchorPoint = vec2(1 - anchor, 0),
			Size = udim2(0, 1, 1, 0),
			Position = udim2(1 - anchor, 0, 0, 0),
			Parent = frame,
		})
		set(Chrome.label(title, color.text, size.small, Chrome.font.bold), {
			Name = "Caption",
			Position = udim2(0, size.gutter + 4, 0, 0),
			Size = udim2(1, -2 * size.gutter, 0, size.header),
			Parent = frame,
		})
		local body = Chrome.frame "Body"
		Chrome.place(body, frame, udim2(1, -1, 1, -size.header), udim2(0, 0, 0, size.header))
		return frame, body
	end
	local libraryFrame, libraryBody = side("LibraryPanel", "Library", 0)
	ui.set(libraryFrame, "Size", udim2(0, size.side, 0.45, -size.toolbar))
	local layersFrame, left = side("LayersPanel", "Layers", 0)
	set(layersFrame, { Position = udim2(0, 0, 0.45, 0), Size = udim2(0, size.side, 0.55, -size.status) })
	local _, right = side("InspectorPanel", "Design", 1)
	local center = set(Chrome.frame("StagePanel", color.canvas), {
		BackgroundTransparency = if transparent3D then 1 else nil,
		Position = udim2(0, size.side, 0, size.toolbar),
		Size = udim2(1, -2 * size.side, 1, -size.toolbar - size.status),
		ClipsDescendants = true,
		Parent = root,
	})
	local status = set(Chrome.frame("StatusBar", color.panel), {
		AnchorPoint = vec2(0, 1),
		Size = udim2(1, 0, 0, size.status),
		Position = udim2(0, 0, 1, 0),
		Parent = root,
	})
	Chrome.place(Chrome.frame("Rule", color.divider), status, udim2(1, 0, 0, 1))
	local problem = set(Chrome.label("", color.tertiary, size.small), {
		Name = "Problem",
		Position = udim2(0, size.gutter, 0, 0),
		Size = udim2(0.5, -size.gutter - 40, 1, 0),
		TextTruncate = enum("TextTruncate", "AtEnd"),
		Parent = status,
	})
	local zoomLabel = set(Chrome.button("Zoom", "", color.secondary, size.small), {
		AnchorPoint = vec2(0.5, 0),
		Position = udim2(0.5, 0, 0, 0),
		Size = udim2(0, 64, 0, size.status),
		FontFace = Chrome.font.bold,
		Parent = status,
	})
	local heading = set(Chrome.label("", color.text, size.small, Chrome.font.bold), {
		Name = "DocumentTitle",
		AnchorPoint = vec2(1, 0),
		Position = udim2(1, -size.gutter, 0, 0),
		Size = udim2(0.25, 0, 1, 0),
		TextXAlignment = enum("TextXAlignment", "Right"),
		RichText = true,
		Parent = status,
	})
	local syncButton = set(Chrome.button("Sync", "", nil, size.small), {
		AnchorPoint = vec2(0, 0),
		Position = udim2(0.5, 40, 0, 0),
		Size = udim2(0, 160, 0, size.status),
		FontFace = Chrome.font.bold,
		Parent = status,
	})
	ui.set(root, "Parent", parent)
	return {
		root = root,
		leftTools = leftTools,
		rightTools = rightTools,
		library = libraryBody,
		layers = left,
		inspector = right,
		center = center,
		problem = problem,
		zoom = zoomLabel,
		heading = heading,
		sync = syncButton,
	}
end
