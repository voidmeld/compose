--!strict

local Compose = require "../src/core"
local Design = require "../src/design"

local function library(runtime: Compose.Runtime): Design.Library
	local Host = runtime.constructors
	local function value(resolved: Design.Resolved?): unknown
		if resolved == nil then
			return nil
		end
		return resolved.readable or resolved.callback or resolved.literal
	end
	return {
		name = "Cards",
		parameter = "UI",
		parameterType = "Cards.Controls",
		prelude = { 'local Cards = require("./Cards")' },
		returnType = "Cards.Node",
		readable = "Cards.Readable",
		cell = "Cards.Cell",
		show = "UI.show",
		keyed = "UI.keyed",
		kinds = {
			Stack = {
				fields = { gap = { type = "number" } },
				children = "list",
				call = "UI.Stack",
				build = function(props, children, name): unknown
					local built: { [string | number]: unknown } = { Name = name, Gap = value(props.gap) }
					for index, child in children do
						built[index] = child
					end
					return Host.Stack(built)
				end,
			},
			Row = {
				fields = { gap = { type = "number" } },
				children = "list",
				call = "UI.Row",
				build = function(props, children, name): unknown
					local built: { [string | number]: unknown } = { Name = name, Gap = value(props.gap) }
					for index, child in children do
						built[index] = child
					end
					return Host.Row(built)
				end,
			},
			Label = {
				fields = { text = { type = "string" } },
				children = "none",
				call = "UI.Label",
				build = function(props, _children, name): unknown
					return Host.Label { Name = name, Text = value(props.text) }
				end,
			},
			Button = {
				fields = { label = { type = "string" }, onActivate = { type = "event" } },
				children = "none",
				call = "UI.Button",
				build = function(props, _children, name): unknown
					return Host.Button {
						Name = name,
						Text = value(props.label),
						[Compose.event "Activated"] = value(props.onActivate),
					}
				end,
			},
		},
	}
end

return {
	library = library,
}
