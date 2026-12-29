--!strict

local Types = require "./types"
local arity: { [string]: number } = { UDim2 = 4, UDim = 2, Vector2 = 2, Vector3 = 3, Rect = 4, NumberRange = 2 }

local function reference(component: Types.Literal, kind: string): string?
	if type(component) ~= "table" then
		return nil
	end
	local name = component[kind]
	return if type(name) == "string" and next(component) == kind and next(component, kind) == nil then name else nil
end

local function literal(components: { Types.DatatypeComponent }): Types.Literal
	local result: { [string | number]: Types.Literal } = {}
	for index, component in components do
		if type(component) == "number" then
			result[index] = component
		else
			local ref: { [string | number]: Types.Literal } = {}
			for key, value in component do
				ref[key] = value
			end
			result[index] = ref
		end
	end
	return result
end

return {
	arity = arity,
	token = function(component: Types.Literal): string?
		return reference(component, "token")
	end,
	input = function(component: Types.Literal): string?
		return reference(component, "input")
	end,
	literal = literal,
}
