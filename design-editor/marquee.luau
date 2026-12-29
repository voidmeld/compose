--!strict

local blocked = require "./blocked"
local UI = require "./ui"
local Math = require "../src/design/math"
local Compose = require "../src/core"
local Design = require "../src/design"

export type Bounds = { left: number, top: number, right: number, bottom: number }
export type Options = {
	parent: Compose.Node,
	order: number,
	nodes: { [string]: Compose.Node },
	scale: (() -> number)?,
	covers: (instance: Compose.Node, area: Bounds) -> boolean,
}
type Selection = { from: UI.Point, to: UI.Point, base: { string } }

local function span(from: UI.Point, to: UI.Point): Bounds
	return {
		left = math.min(from.X, to.X),
		top = math.min(from.Y, to.Y),
		right = math.max(from.X, to.X),
		bottom = math.max(from.Y, to.Y),
	}
end

return function(ui: UI.UI, session: Design.Session, options: Options)
	local Chrome = require "./chrome"(ui)
	local set, udim2 = Chrome.set, ui.values.udim2
	local parent = options.parent
	local active: Selection? = nil
	local box = set(Chrome.frame("DesignMarquee", Chrome.color.accent), {
		BackgroundTransparency = 0.85,
		Visible = false,
		ZIndex = options.order,
		Parent = parent,
	})
	Chrome.stroke(box, Chrome.color.accent, 1)
	return {
		begin = function(point: UI.Point, additive: boolean): { string }
			local base = if additive then table.clone(session.selection:peek()) else {}
			active = { from = point, to = point, base = base }
			return base
		end,
		update = function(point: UI.Point): boolean
			local current = active
			if current == nil then
				return false
			end
			current.to = point
			local area = span(current.from, point)
			local origin, factor = ui.xy(parent, "AbsolutePosition"), if options.scale then options.scale() else 1
			set(box, {
				Position = udim2(0, (area.left - origin.X) / factor, 0, (area.top - origin.Y) / factor),
				Size = udim2(0, (area.right - area.left) / factor, 0, (area.bottom - area.top) / factor),
				Visible = true,
			})
			return true
		end,
		finish = function()
			local current = active
			if current == nil then
				return
			end
			active = nil
			ui.set(box, "Visible", false)
			local ids = table.clone(current.base)
			if Math.length(Math.sub(current.to, current.from)) >= 4 then
				local area = span(current.from, current.to)
				for id, instance in options.nodes do
					if
						id ~= session.document:peek().root.id
						and not blocked(session, id)
						and options.covers(instance, area)
					then
						ids[#ids + 1] = id
					end
				end
			end
			session.selectMany(ids)
		end,
	}
end
