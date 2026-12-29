--!strict

local UI = require "./ui"
local Compose = require "../src/core"

local function span(from: UI.Point, to: UI.Point): (number, number, number, number)
	return math.min(from.X, to.X), math.min(from.Y, to.Y), math.max(from.X, to.X), math.max(from.Y, to.Y)
end

local function finitePair(a: number, b: number, message: string)
	assert(a == a and b == b and math.abs(a) < math.huge and math.abs(b) < math.huge, message)
end

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set, udim2, enum = Theme.set, ui.values.udim2, ui.values.enum

	local function pointer(name: string): unknown
		return enum("UserInputType", name)
	end

	return {
		theme = Theme,
		span = span,
		finitePair = finitePair,
		mouse1 = pointer "MouseButton1",
		mouse2 = pointer "MouseButton2",
		mouse3 = pointer "MouseButton3",
		mouseMove = pointer "MouseMovement",
		mouseWheel = pointer "MouseWheel",
		touch = pointer "Touch",

		connections = function()
			local held: { UI.Connection } = {}
			return {
				on = function<A...>(subject: unknown, event: string, handler: (A...) -> ())
					held[#held + 1] = ui.connect(subject, event, handler)
				end,
				changed = function(subject: unknown, property: string, listener: () -> ())
					held[#held + 1] = ui.changed(subject, property, listener)
				end,
				hover = function(button: Compose.Node, rest: unknown, over: unknown, transparency: number?)
					for _, connection in Theme.hover(button, rest, over, transparency) do
						held[#held + 1] = connection
					end
				end,
				clear = function()
					for _, connection in held do
						connection:Disconnect()
					end
					table.clear(held)
				end,
			}
		end,

		watching = function(body: () -> ()): () -> ()
			local root = Compose.createRootOwner(function()
				body()
			end, ui.runtime.reactor)
			return Compose.owner.own(ui.owner, root.dispose)
		end,

		within = function(point: UI.Point, instance: Compose.Node): boolean
			local at, extent = ui.xy(instance, "AbsolutePosition"), ui.xy(instance, "AbsoluteSize")
			return point.X >= at.X and point.Y >= at.Y and point.X <= at.X + extent.X and point.Y <= at.Y + extent.Y
		end,

		marquee = function(parent: Compose.Node, order: number): Compose.Node
			local box = set(Theme.frame("DesignMarquee", Theme.color.accent), {
				BackgroundTransparency = 0.85,
				Visible = false,
				ZIndex = order,
				Parent = parent,
			})
			Theme.stroke(box, Theme.color.accent, 1)
			return box
		end,

		row = function(name: string, icon: string, title: string, reserved: number)
			local button = set(
				Theme.button(name, ""),
				{ Size = udim2(1, 0, 0, Theme.size.row), BackgroundColor3 = Theme.color.hover }
			)
			Theme.corner(button, 4)
			local glyph = set(Theme.label(icon, Theme.color.tertiary, Theme.size.small, Theme.font.bold), {
				Name = "Glyph",
				Size = udim2(0, 16, 1, 0),
				TextXAlignment = enum("TextXAlignment", "Center"),
				Parent = button,
			})
			local label = set(Theme.label(title, Theme.color.secondary, Theme.size.text), {
				Name = "Title",
				Size = udim2(1, -reserved, 1, 0),
				Position = udim2(0, 22, 0, 0),
				Parent = button,
			})
			return { button = button, glyph = glyph, name = label }
		end,
	}
end
