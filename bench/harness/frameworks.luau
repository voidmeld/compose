--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local ComposeEngine = require "./compose-engine"
local Environment = require "../cost-model"
local Helpers = require "../helpers"

export type Framework = { name: string, workCounters: boolean }

local FRAMEWORKS: { Framework } = {
	{ name = "plain", workCounters = false },
	{ name = "compose", workCounters = true },
}

local function open(framework: Framework): Helpers.Context
	local environment = Environment.create()
	local runtime: Compose.Runtime? = nil
	if framework.name == "compose" then
		Compose.__resetForTests()
		ComposeRoblox.__resetForTests()
		runtime = ComposeRoblox.createRuntime(ComposeEngine.engineFor(environment))
	end
	return { env = environment, runtime = runtime, container = environment.container(), observe = nil }
end

return {
	all = FRAMEWORKS,
	compose = FRAMEWORKS[2],
	open = open,
}
