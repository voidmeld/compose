--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "../support"

local function fresh(handlerErrors: "raise"?): Support.Emulator
	Compose.__resetForTests()
	ComposeRoblox.__resetForTests()
	return Support.emulator(if handlerErrors then { handlerErrors = handlerErrors } else nil)
end

local function withService(class: string, properties: { [string]: unknown }): (Support.Emulator, Support.Instance)
	local emulator = fresh()
	emulator.environment.defineClass(class, { super = "Instance", properties = properties })
	return emulator, emulator.createInstance(class)
end

return { fresh = fresh, withService = withService }
