--!strict

local UI = require "./ui"
local Environment = require "./environment"
local Compose = require "../src/core"
local Design = require "../src/design"

type Resolved = Design.Resolved
type Props = { [string]: Resolved }

return function(runtime: Compose.Runtime, environment: Environment.Environment): Design.Library
	local ui = UI.create(runtime, environment, true)
	local udim, udim2, enum = ui.values.udim, ui.values.udim2, ui.values.enum
	local FONT = ui.values.font("rbxasset://fonts/families/BuilderSans.json", "Medium")

	local function color(text: string): unknown?
		return if string.match(text, "^#%x%x%x%x%x%x$") then ui.hex(text) else nil
	end

	local function textOf(value: Design.Literal?): string?
		return if type(value) == "string"
			then value
			elseif type(value) == "number" or type(value) == "boolean" then tostring(value)
			else nil
	end

	local function numberOf(value: Design.Literal?): number?
		return if type(value) == "number" then value else nil
	end

	local function apply(property: Resolved?, set: (Design.Literal?) -> ())
		if property == nil then
			return
		end
		if property.readable then
			local readable = property.readable
			Compose.watch(function(use: Compose.Use)
				set(use(readable))
			end)
		else
			set(property.literal)
		end
	end

	local function sized(props: Props, instance: Compose.Node)
		ui.set(instance, "BackgroundTransparency", 1)
		Compose.watch(function(use: Compose.Use)
			local function read(property: Resolved?): Design.Literal?
				return if property == nil
					then nil
					elseif property.readable then use(property.readable)
					else property.literal
			end
			local width, height = numberOf(read(props.width)) or 0, numberOf(read(props.height)) or 0
			local fillWidth, fillHeight = read(props.fillWidth) == true, read(props.fillHeight) == true
			ui.set(instance, "Size", udim2(if fillWidth then 1 else 0, width, if fillHeight then 1 else 0, height))
			local automatic = if width == 0 and not fillWidth
				then if height == 0 and not fillHeight then "XY" else "X"
				elseif height == 0 and not fillHeight then "Y"
				else "None"
			ui.set(instance, "AutomaticSize", enum("AutomaticSize", automatic))
		end)
		apply(props.background, function(value: Design.Literal?)
			local parsed = if type(value) == "string" then color(value) else nil
			if parsed then
				ui.set(instance, "BackgroundColor3", parsed)
			end
			ui.set(instance, "BackgroundTransparency", if parsed then 0 else 1)
		end)
		apply(props.Visible, function(value: Design.Literal?)
			ui.set(instance, "Visible", value ~= false)
		end)
	end

	local function textual(props: Props, node: Compose.Node, defaultColor: unknown)
		ui.set(node, "FontFace", FONT)
		ui.set(node, "TextSize", 16)
		ui.set(node, "TextColor3", defaultColor)
		apply(props.text, function(value: Design.Literal?)
			ui.set(node, "Text", textOf(value) or "")
		end)
		apply(props.textSize, function(value: Design.Literal?)
			ui.set(node, "TextSize", numberOf(value) or 16)
		end)
		apply(props.textColor, function(value: Design.Literal?)
			local parsed = if type(value) == "string" then color(value) else nil
			ui.set(node, "TextColor3", parsed or ui.rgb(235, 238, 242))
		end)
	end

	local function listLayout(props: Props, parent: Compose.Node): Compose.Node
		local layout = ui.new "UIListLayout"
		ui.set(layout, "SortOrder", enum("SortOrder", "LayoutOrder"))
		apply(props.gap, function(value: Design.Literal?)
			ui.set(layout, "Padding", udim(0, numberOf(value) or 0))
		end)
		ui.set(layout, "Parent", parent)
		return layout
	end

	local box: { [string]: Design.Field } = {
		width = { type = "number", tokens = true, group = "Layout", order = 1 },
		height = { type = "number", tokens = true, group = "Layout", order = 2 },
		fillWidth = { type = "boolean", group = "Layout", order = 3 },
		fillHeight = { type = "boolean", group = "Layout", order = 4 },
		background = { type = "color", group = "Fill", order = 1 },
		Visible = { type = "boolean", group = "Fill", order = 2, default = true },
	}

	local function with(extra: { [string]: Design.Field }): { [string]: Design.Field }
		local fields = table.clone(box)
		for key, field in extra do
			fields[key] = field
		end
		return fields
	end

	local textFields = with {
		text = { type = "string", group = "Text", order = 1 },
		textSize = { type = "number", tokens = true, group = "Text", order = 2 },
		textColor = { type = "color", group = "Text", order = 3 },
	}
	local buttonFields = table.clone(textFields)
	buttonFields.onActivate = { type = "event", group = "Interaction", order = 1 }

	local stackDefaults: { [string]: Design.Literal } = { direction = "vertical", gap = 8, fillWidth = true }
	local textDefaults: { [string]: Design.Literal } = { text = "Text" }
	local buttonDefaults: { [string]: Design.Literal } = { text = "Button", background = "#3581F7" }
	local listDefaults: { [string]: Design.Literal } = { fillWidth = true, height = 240, gap = 4 }

	local library: Design.Library = {
		name = "Roblox",
		containerKind = "Stack",
		parameter = "Host",
		parameterType = "nil",
		prelude = {},
		returnType = "GuiObject",
		readable = "Compose.ReadOnlyValue",
		cell = "Compose.Cell",
		token = "tokens",
		kinds = {
			Frame = {
				fields = box,
				children = "list",
				call = "Design.Frame",
				build = function(props: Props, children: { unknown }): unknown
					local frame = ui.new "Frame"
					ui.set(frame, "BorderSizePixel", 0)
					sized(props, frame)
					for _, child in children do
						if child ~= nil then
							ui.set(child, "Parent", frame)
						end
					end
					return frame
				end,
			},
			Stack = {
				fields = with {
					direction = {
						type = "choice",
						options = { "vertical", "horizontal" },
						group = "Auto layout",
						order = 1,
					},
					gap = { type = "number", tokens = true, group = "Auto layout", order = 2 },
					padding = { type = "number", tokens = true, group = "Auto layout", order = 3 },
				},
				defaults = stackDefaults,
				children = "list",
				call = "Design.Stack",
				build = function(props: Props, children: { unknown }): unknown
					local frame = ui.new "Frame"
					ui.set(frame, "BorderSizePixel", 0)
					sized(props, frame)
					local layout = listLayout(props, frame)
					apply(props.direction, function(value: Design.Literal?)
						ui.set(
							layout,
							"FillDirection",
							enum("FillDirection", if value == "horizontal" then "Horizontal" else "Vertical")
						)
					end)
					local padding = ui.new "UIPadding"
					apply(props.padding, function(value: Design.Literal?)
						local inset = udim(0, numberOf(value) or 0)
						for _, side in { "PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight" } do
							ui.set(padding, side, inset)
						end
					end)
					ui.set(padding, "Parent", frame)
					for order, child in children do
						if child ~= nil then
							if ui.isA(child, "GuiObject") then
								ui.set(child, "LayoutOrder", order)
							end
							ui.set(child, "Parent", frame)
						end
					end
					return frame
				end,
			},
			Text = {
				fields = textFields,
				defaults = textDefaults,
				children = "none",
				call = "Design.Text",
				build = function(props: Props): unknown
					local label = ui.new "TextLabel"
					sized(props, label)
					ui.set(label, "BackgroundTransparency", 1)
					textual(props, label, ui.rgb(235, 238, 242))
					return label
				end,
			},
			Button = {
				fields = buttonFields,
				defaults = buttonDefaults,
				children = "none",
				call = "Design.Button",
				build = function(props: Props): unknown
					local button = ui.new "TextButton"
					ui.set(button, "AutoButtonColor", true)
					ui.set(button, "BorderSizePixel", 0)
					sized(props, button)
					local corner = ui.new "UICorner"
					ui.set(corner, "CornerRadius", udim(0, 8))
					ui.set(corner, "Parent", button)
					local inset = ui.new "UIPadding"
					ui.set(inset, "PaddingLeft", udim(0, 16))
					ui.set(inset, "PaddingRight", udim(0, 16))
					ui.set(inset, "PaddingTop", udim(0, 10))
					ui.set(inset, "PaddingBottom", udim(0, 10))
					ui.set(inset, "Parent", button)
					textual(props, button, ui.rgb(255, 255, 255))
					local activate = props.onActivate
					local callback = if activate then activate.callback else nil
					if callback then
						local run = callback
						local connection = ui.connect(button, "Activated", function()
							run()
						end)
						Compose.cleanup(function()
							connection:Disconnect()
						end)
					end
					return button
				end,
			},
			Image = {
				fields = with { image = { type = "string", group = "Image", order = 1 } },
				children = "none",
				call = "Design.Image",
				build = function(props: Props): unknown
					local image = ui.new "ImageLabel"
					sized(props, image)
					apply(props.image, function(value: Design.Literal?)
						ui.set(image, "Image", textOf(value) or "")
					end)
					return image
				end,
			},
			List = {
				fields = with { gap = { type = "number", tokens = true, group = "Auto layout", order = 1 } },
				defaults = listDefaults,
				children = "template",
				template = "render",
				source = "from",
				key = "key",
				call = "Design.List",
				build = function(props: Props): unknown
					local scroller = ui.new "ScrollingFrame"
					ui.set(scroller, "BorderSizePixel", 0)
					ui.set(scroller, "ScrollBarThickness", 6)
					ui.set(scroller, "AutomaticCanvasSize", enum("AutomaticSize", "Y"))
					ui.set(scroller, "CanvasSize", udim2(0, 0, 0, 0))
					sized(props, scroller)
					listLayout(props, scroller)
					local source, templateProp = props.from, props.render
					local rows = if source then source.rows else nil
					local template = if templateProp then templateProp.template else nil
					if rows and template then
						local listRows, build = rows, template
						local owner: Compose.Owner? = nil
						Compose.watch(function(use: Compose.Use)
							local items = use(listRows)
							if owner then
								Compose.owner.dispose(owner)
							end
							local current = Compose.createOwner()
							owner = current
							Compose.withOwner(current, function()
								for order, item in items do
									local built = build(Compose.cell(item))
									if built ~= nil and ui.isA(built, "GuiObject") then
										ui.set(built, "LayoutOrder", order)
										ui.set(built, "Parent", scroller)
									end
								end
							end)
						end)
						Compose.cleanup(function()
							if owner then
								Compose.owner.dispose(owner)
							end
						end)
					end
					return scroller
				end,
			},
		},
	}

	for _, kind in library.kinds do
		local build = kind.build
		kind.build = function(props: Props, children: { unknown }, name: string): unknown
			local built = build(props, children, name)
			if built ~= nil then
				ui.set(built, "Name", name)
			end
			return built
		end
	end

	return library
end
