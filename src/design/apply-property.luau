--!strict

local Compose = require "../core"
local Design = require "./types"

return function(property: Design.Resolved?, set: (Design.Literal?) -> ())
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
