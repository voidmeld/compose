--!strict

local Compose = require "../src/core"
local Design = require "../src/design"

local function library(runtime: Compose.Runtime): Design.Library
	local Host = runtime.constructors
	local function value(resolved: Design.Resolved?): unknown
		return if resolved == nil then nil else resolved.readable or resolved.callback or resolved.literal
	end
	local function container(kind: string): Design.Kind
		return {
			fields = { gap = { type = "number" } },
			children = "list",
			call = "UI." .. kind,
			build = function(props, children, name): unknown
				local built: { [string | number]: unknown } = { Name = name, Gap = value(props.gap) }
				for index, child in children do
					built[index] = child
				end
				return Host[kind](built)
			end,
		}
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
			Stack = container "Stack",
			Row = container "Row",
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

local function render(document: Design.Document, lib: Design.Library, options: Design.RenderContext?): Compose.Node
	local built = Design.render(document, lib, options)
	assert(type(built) == "table" or type(built) == "userdata")
	return built
end

local function addNode(
	value: Design.Document,
	lib: Design.Library,
	parent: string,
	kind: string,
	name: string?,
	prop: string?,
	propValue: Design.Value?
): (Design.Document, string)
	local doc = Design.document
	local nextDoc, id = doc.insert(value, lib, parent, kind)
	if name ~= nil then
		nextDoc = doc.rename(nextDoc, lib, id, name)
	end
	if prop ~= nil and propValue ~= nil then
		nextDoc = doc.change(nextDoc, lib, id, prop, propValue)
	end
	return nextDoc, id
end

return { library = library, render = render, addNode = addNode }
