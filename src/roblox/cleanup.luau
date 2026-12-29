--!strict

local Compose = require "../core"
local Engine = require "./engine"

local function invoking(value: unknown, method: string): Compose.Dispose
	return Compose.cleanup(function()
		Engine.invoke(Engine.readMember, value, method)
	end)
end

local function cleanupWith(nameOf: (value: unknown) -> string, value: unknown): Compose.Dispose
	local kind = nameOf(value)
	if kind == "RBXScriptConnection" then
		return invoking(value, "Disconnect")
	elseif type(value) == "thread" then
		local thread = value
		return Compose.cleanup(function()
			Engine.cancelThread(thread)
		end)
	elseif kind == "Instance" then
		return invoking(value, "Destroy")
	elseif kind == "table" then
		for _, method in { "Disconnect", "disconnect" } do
			if type(Engine.readMember(value, method)) == "function" then
				return invoking(value, method)
			end
		end
	end
	return Compose.cleanup(value)
end

local function createCleanup(typeName: ((value: unknown) -> string)?): (value: unknown) -> Compose.Dispose
	local nameOf = typeName or function(value: unknown): string
		return typeof(value)
	end

	return function(value: unknown): Compose.Dispose
		return cleanupWith(nameOf, value)
	end
end

return {
	createCleanup = createCleanup,
	cleanup = createCleanup(nil),
}
