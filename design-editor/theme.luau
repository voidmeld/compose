--!strict

local UI = require "./ui"
local Compose = require "../src/core"

return function(ui: UI.UI)
	local v = ui.values
	local udim, udim2, enum = v.udim, v.udim2, v.enum
	local Theme = {}

	local function set(target: Compose.Node, props: { [string]: unknown }): Compose.Node
		local parent = props.Parent
		for key, value in props do
			if key ~= "Parent" then
				ui.set(target, key, value)
			end
		end
		if parent ~= nil then
			ui.set(target, "Parent", parent)
		end
		return target
	end
	Theme.set = set

	Theme.color = {
		canvas = ui.rgb(30, 30, 32),
		grid = ui.rgb(58, 58, 62),
		panel = ui.rgb(44, 44, 46),
		raised = ui.rgb(56, 56, 59),
		hover = ui.rgb(64, 64, 68),
		divider = ui.rgb(26, 26, 28),
		field = ui.rgb(36, 36, 38),
		text = ui.rgb(240, 240, 242),
		secondary = ui.rgb(176, 176, 182),
		tertiary = ui.rgb(120, 120, 126),
		accent = ui.rgb(13, 153, 255),
		accentSoft = ui.rgb(26, 64, 96),
		danger = ui.rgb(242, 92, 84),
		white = ui.rgb(255, 255, 255),
		shadow = ui.rgb(0, 0, 0),
	}

	local sans = "rbxasset://fonts/families/BuilderSans.json"
	Theme.font = {
		regular = v.font(sans, "Regular"),
		medium = v.font(sans, "Medium"),
		bold = v.font(sans, "SemiBold"),
		mono = v.font("rbxasset://fonts/families/RobotoMono.json", "Regular"),
	}

	Theme.size = {
		toolbar = 88,
		status = 26,
		side = 340,
		row = 32,
		header = 40,
		radius = 6,
		gutter = 12,
		text = 15,
		small = 14,
		title = 17,
	}

	local glyph: { [string]: string } = {
		Frame = "▢",
		Stack = "☰",
		Text = "T",
		Button = "◉",
		Image = "◩",
		List = "≡",
		Model = "⬡",
		Part = "■",
	}
	Theme.glyph = glyph

	function Theme.corner(parent: Compose.Node, radius: number?)
		local corner = ui.node(ui.call(parent, "FindFirstChildOfClass", "UICorner") or ui.new "UICorner")
		set(corner, { CornerRadius = udim(0, radius or Theme.size.radius), Parent = parent })
	end

	function Theme.stroke(parent: Compose.Node, color: unknown, thickness: number?, transparency: number?): Compose.Node
		return set(ui.new "UIStroke", {
			ApplyStrokeMode = enum("ApplyStrokeMode", "Border"),
			Color = color,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			Parent = parent,
		})
	end

	function Theme.pad(parent: Compose.Node, left: number, right: number?, top: number?, bottom: number?)
		local padding = ui.node(ui.call(parent, "FindFirstChildOfClass", "UIPadding") or ui.new "UIPadding")
		set(padding, {
			PaddingLeft = udim(0, left),
			PaddingRight = udim(0, right or left),
			PaddingTop = udim(0, top or 0),
			PaddingBottom = udim(0, bottom or top or 0),
			Parent = parent,
		})
	end

	function Theme.list(parent: Compose.Node, direction: unknown, gap: number, align: unknown?): Compose.Node
		return set(ui.new "UIListLayout", {
			FillDirection = direction,
			SortOrder = enum("SortOrder", "LayoutOrder"),
			Padding = udim(0, gap),
			VerticalAlignment = align or enum("VerticalAlignment", "Top"),
			Parent = parent,
		})
	end

	function Theme.frame(name: string, color: unknown?): Compose.Node
		return set(ui.new "Frame", {
			Name = name,
			BorderSizePixel = 0,
			BackgroundColor3 = color,
			BackgroundTransparency = if color then nil else 1,
		})
	end

	function Theme.place(target: Compose.Node, parent: unknown, size: unknown, position: unknown?)
		set(target, { Position = position, Size = size, Parent = parent })
	end

	function Theme.label(text: string, color: unknown, size: number?, font: unknown?, kind: string?): Compose.Node
		return set(ui.new(kind or "TextLabel"), {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = text,
			TextColor3 = color,
			TextSize = size or Theme.size.text,
			FontFace = font or Theme.font.medium,
			TextXAlignment = enum("TextXAlignment", "Left"),
			TextTruncate = enum("TextTruncate", "AtEnd"),
		})
	end

	function Theme.button(name: string, text: string, color: unknown?, size: number?): Compose.Node
		return set(Theme.label(text, color or Theme.color.text, size, nil, "TextButton"), {
			Name = name,
			AutoButtonColor = false,
			TextXAlignment = enum("TextXAlignment", "Center"),
		})
	end

	function Theme.field(text: string, mono: boolean?): Compose.Node
		local field = set(Theme.label(text, Theme.color.text, nil, if mono then Theme.font.mono else nil, "TextBox"), {
			BackgroundTransparency = 0,
			BackgroundColor3 = Theme.color.field,
			PlaceholderText = "—",
			PlaceholderColor3 = Theme.color.tertiary,
			ClearTextOnFocus = false,
		})
		Theme.corner(field, 4)
		Theme.pad(field, 8)
		return field
	end

	function Theme.hover(button: Compose.Node, rest: unknown, over: unknown, transparency: number?): { UI.Connection }
		ui.set(button, "BackgroundColor3", rest)
		return {
			ui.connect(button, "MouseEnter", function()
				set(button, { BackgroundColor3 = over, BackgroundTransparency = 0 })
			end),
			ui.connect(button, "MouseLeave", function()
				set(button, { BackgroundColor3 = rest, BackgroundTransparency = transparency or 0 })
			end),
		}
	end

	function Theme.scroller(name: string): Compose.Node
		return set(ui.new "ScrollingFrame", {
			Name = name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Theme.color.tertiary,
			ScrollBarImageTransparency = 0.3,
			AutomaticCanvasSize = enum("AutomaticSize", "Y"),
			CanvasSize = udim2(0, 0, 0, 0),
			ScrollingDirection = enum("ScrollingDirection", "Y"),
		})
	end

	function Theme.point(input: Compose.Node): UI.Point
		return ui.xy(input, "Position")
	end

	return Theme
end
