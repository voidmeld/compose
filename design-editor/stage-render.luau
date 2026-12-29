--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local RenderPreview = require "./render-preview"
local UI = require "./ui"

export type Context = {
	renderPreview: RenderPreview.RenderPreview?,
	token: ((name: string) -> Design.Literal)?,
	resolveToken: ((name: string) -> Design.Resolved)?,
	bindings: { [string]: Design.Resolved }?,
	outputs: { [string]: (args: { Design.Literal }) -> () }?,
	slots: { [string]: () -> unknown }?,
}
export type Options = Context & { library: Design.Library, readOnly: boolean? }

local ATTRIBUTE = "ComposeDesignNode"

return function(ui: UI.UI, options: Options, class: string, placeholder: RenderPreview.Placeholder)
	local nodes: { [string]: Compose.Node } = {}
	local players: { [string]: Design.Player } = {}
	return {
		nodes = nodes,
		attribute = ATTRIBUTE,
		play = function(sequence: string)
			assert(players[sequence], "Unknown Design sequence").play()
		end,
		render = function(value: Design.Document, use: Compose.Use): unknown
			local library = options.library
			local preview, bindings = value, options.bindings
			if options.renderPreview then
				preview, bindings = options.renderPreview(value, library, use)
			end
			local inputs, slots = RenderPreview.placeholders(preview, bindings, options.slots, placeholder)
			return Design.render(preview, library, {
				use = use,
				exclude = function(node: Design.Node): boolean
					return node.hidden == true
				end,
				inputs = inputs,
				bindings = RenderPreview.bindings(preview, bindings, use),
				outputs = options.outputs,
				slots = slots,
				token = options.token,
				resolveToken = options.resolveToken,
				players = function(made: { [string]: Design.Player })
					players = made
				end,
				decorate = function(node: Design.Node, subject: unknown)
					local built = ui.node(subject)
					if ui.isA(built, class) then
						ui.runtime.decorate(built, { Attributes = { [ATTRIBUTE] = node.id } })
						nodes[node.id] = built
					end
				end,
			})
		end,
	}
end
