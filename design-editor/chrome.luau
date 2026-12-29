--!strict

local UI = require "./ui"
local Compose = require "../src/core"

local function create(ui: UI.UI)
	local v = ui.values
	local udim, udim2, enum = v.udim, v.udim2, v.enum
	local Chrome = {}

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
	Chrome.set = set

	Chrome.color = {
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
	Chrome.font = {
		medium = v.font(sans, "Medium"),
		bold = v.font(sans, "SemiBold"),
		mono = v.font("rbxasset://fonts/families/RobotoMono.json", "Regular"),
	}

	Chrome.size = {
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
	Chrome.glyph = glyph

	function Chrome.corner(parent: Compose.Node, radius: number?)
		local corner = ui.node(ui.call(parent, "FindFirstChildOfClass", "UICorner") or ui.new "UICorner")
		set(corner, { CornerRadius = udim(0, radius or Chrome.size.radius), Parent = parent })
	end

	function Chrome.stroke(
		parent: Compose.Node,
		color: unknown,
		thickness: number?,
		transparency: number?
	): Compose.Node
		return set(ui.new "UIStroke", {
			ApplyStrokeMode = enum("ApplyStrokeMode", "Border"),
			Color = color,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			Parent = parent,
		})
	end

	function Chrome.pad(parent: Compose.Node, left: number, right: number?, top: number?, bottom: number?)
		local padding = ui.node(ui.call(parent, "FindFirstChildOfClass", "UIPadding") or ui.new "UIPadding")
		set(padding, {
			PaddingLeft = udim(0, left),
			PaddingRight = udim(0, right or left),
			PaddingTop = udim(0, top or 0),
			PaddingBottom = udim(0, bottom or top or 0),
			Parent = parent,
		})
	end

	function Chrome.list(parent: Compose.Node, direction: unknown, gap: number, align: unknown?): Compose.Node
		return set(ui.new "UIListLayout", {
			FillDirection = direction,
			SortOrder = enum("SortOrder", "LayoutOrder"),
			Padding = udim(0, gap),
			VerticalAlignment = align or enum("VerticalAlignment", "Top"),
			Parent = parent,
		})
	end

	function Chrome.frame(name: string, color: unknown?): Compose.Node
		return set(ui.new "Frame", {
			Name = name,
			BorderSizePixel = 0,
			BackgroundColor3 = color,
			BackgroundTransparency = if color then nil else 1,
		})
	end

	function Chrome.place(target: Compose.Node, parent: unknown, size: unknown, position: unknown?)
		set(target, { Position = position, Size = size, Parent = parent })
	end

	function Chrome.label(text: string, color: unknown, size: number?, font: unknown?, kind: string?): Compose.Node
		return set(ui.new(kind or "TextLabel"), {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = text,
			TextColor3 = color,
			TextSize = size or Chrome.size.text,
			FontFace = font or Chrome.font.medium,
			TextXAlignment = enum("TextXAlignment", "Left"),
			TextTruncate = enum("TextTruncate", "AtEnd"),
		})
	end

	function Chrome.button(name: string, text: string, color: unknown?, size: number?): Compose.Node
		return set(Chrome.label(text, color or Chrome.color.text, size, nil, "TextButton"), {
			Name = name,
			AutoButtonColor = false,
			TextXAlignment = enum("TextXAlignment", "Center"),
		})
	end

	function Chrome.field(text: string, mono: boolean?): Compose.Node
		local field =
			set(Chrome.label(text, Chrome.color.text, nil, if mono then Chrome.font.mono else nil, "TextBox"), {
				BackgroundTransparency = 0,
				BackgroundColor3 = Chrome.color.field,
				PlaceholderText = "—",
				PlaceholderColor3 = Chrome.color.tertiary,
				ClearTextOnFocus = false,
			})
		Chrome.corner(field, 4)
		Chrome.pad(field, 8)
		return field
	end

	function Chrome.scroller(name: string): Compose.Node
		return set(ui.new "ScrollingFrame", {
			Name = name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = Chrome.color.tertiary,
			ScrollBarImageTransparency = 0.3,
			AutomaticCanvasSize = enum("AutomaticSize", "Y"),
			CanvasSize = udim2(0, 0, 0, 0),
			ScrollingDirection = enum("ScrollingDirection", "Y"),
		})
	end

	function Chrome.point(input: Compose.Node): UI.Point
		return ui.xy(input, "Position")
	end

	local function pointer(name: string): unknown
		return enum("UserInputType", name)
	end

	Chrome.mouse1 = pointer "MouseButton1"
	Chrome.mouse2 = pointer "MouseButton2"
	Chrome.mouse3 = pointer "MouseButton3"
	Chrome.mouseMove = pointer "MouseMovement"
	Chrome.mouseWheel = pointer "MouseWheel"
	Chrome.touch = pointer "Touch"

	function Chrome.finitePair(a: number, b: number, message: string)
		assert(a == a and b == b and math.abs(a) < math.huge and math.abs(b) < math.huge, message)
	end

	function Chrome.connections()
		local held: { UI.Connection } = {}
		local function on<A...>(subject: unknown, event: string, handler: (A...) -> ())
			held[#held + 1] = ui.connect(subject, event, handler)
		end
		return {
			on = on,
			changed = function(subject: unknown, property: string, listener: () -> ())
				held[#held + 1] = ui.changed(subject, property, listener)
			end,
			press = function(
				button: Compose.Node,
				rest: unknown,
				over: unknown,
				transparency: number,
				activate: () -> ...unknown
			)
				ui.set(button, "BackgroundColor3", rest)
				on(button, "MouseEnter", function()
					set(button, { BackgroundColor3 = over, BackgroundTransparency = 0 })
				end)
				on(button, "MouseLeave", function()
					set(button, { BackgroundColor3 = rest, BackgroundTransparency = transparency })
				end)
				on(button, "Activated", function()
					activate()
				end)
			end,
			clear = function()
				for _, connection in held do
					connection:Disconnect()
				end
				table.clear(held)
			end,
		}
	end

	function Chrome.cycle<T>(list: { T }, current: T?, missing: number): T
		local at = if current ~= nil then table.find(list, current) or missing else missing
		return list[at % #list + 1]
	end

	function Chrome.watching(body: () -> ()): () -> ()
		local root = Compose.createRootOwner(function()
			body()
		end, ui.runtime.reactor)
		return Compose.owner.own(ui.owner, root.dispose)
	end

	function Chrome.within(point: UI.Point, instance: Compose.Node): boolean
		local at, extent = ui.xy(instance, "AbsolutePosition"), ui.xy(instance, "AbsoluteSize")
		return point.X >= at.X and point.Y >= at.Y and point.X <= at.X + extent.X and point.Y <= at.Y + extent.Y
	end

	function Chrome.row(name: string, icon: string, title: string, reserved: number)
		local button = set(
			Chrome.button(name, ""),
			{ Size = udim2(1, 0, 0, Chrome.size.row), BackgroundColor3 = Chrome.color.hover }
		)
		Chrome.corner(button, 4)
		local glyph = set(Chrome.label(icon, Chrome.color.tertiary, Chrome.size.small, Chrome.font.bold), {
			Name = "Glyph",
			Size = udim2(0, 16, 1, 0),
			TextXAlignment = enum("TextXAlignment", "Center"),
			Parent = button,
		})
		local label = set(Chrome.label(title, Chrome.color.secondary, Chrome.size.text), {
			Name = "Title",
			Size = udim2(1, -reserved, 1, 0),
			Position = udim2(0, 22, 0, 0),
			Parent = button,
		})
		return { button = button, glyph = glyph, name = label }
	end
	return Chrome
end

export type Connections = typeof(create(...).connections())

return create
