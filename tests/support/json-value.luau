--!strict

local Json = require "@std/json"
local Support = require "../support"

local function value(input: unknown): Json.Value
	if input == nil or type(input) == "string" or type(input) == "number" or type(input) == "boolean" then
		return input
	end
	local array: Json.Array, object: Json.Object, hasNames = {}, {}, false
	for key, element in Support.record(input) do
		if type(key) == "string" then
			hasNames, object[key] = true, value(element)
		else
			assert(type(key) == "number")
			array[key] = value(element)
		end
	end
	return if hasNames then object else array
end

local function object(input: unknown): Json.Object
	local result: Json.Object = {}
	for key, element in Support.record(input) do
		assert(type(key) == "string")
		result[key] = value(element)
	end
	return result
end

return { value = value, object = object }
