--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Emulator = require "../../test-scene/roblox"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function serviceWith(enabled: boolean): (Emulator.Emulator, Emulator.Instance)
	Compose.__resetForTests()
	ComposeRoblox.__resetForTests()
	local emulator = Support.emulator()
	emulator.environment.defineClass("GuiService", {
		super = "Instance",
		properties = { ReducedMotionEnabled = enabled },
	})
	return emulator, emulator.createInstance "GuiService"
end

describe("ComposeRoblox.reducedMotion", function()
	it("reads the platform setting and follows it until its owner ends", function()
		local emulator, service = serviceWith(false)
		local before = emulator.environment.liveConnections()
		local owner = Compose.createOwner()
		local source = Compose.withOwner(owner, function()
			return ComposeRoblox.reducedMotion(service, emulator.engine)
		end)
		expect(source:peek()):toBe(false)
		expect(emulator.environment.liveConnections()):toBe(before + 1)
		service.ReducedMotionEnabled = true
		expect(source:peek()):toBe(true)
		Compose.owner.dispose(owner)
		expect(emulator.environment.liveConnections()):toBe(before)
	end)

	it("drives a runtime's animations as its default policy", function()
		local emulator, service = serviceWith(true)
		local owner = Compose.createOwner()
		local value, target = Compose.withOwner(owner, function()
			local runtime = ComposeRoblox.createRuntime(emulator.engine, {
				reducedMotion = ComposeRoblox.reducedMotion(service, emulator.engine),
			})
			local target = Compose.cell(0)
			return runtime.tween(function(use): number
				return use(target)
			end, { seconds = 1 }), target
		end)
		target:set(5)
		expect(value:peek()):toBe(5)
		service.ReducedMotionEnabled = false
		target:set(10)
		emulator.environment.step(1 / 60)
		expect(value:peek() > 5 and value:peek() < 10):toBe(true)
		Compose.owner.dispose(owner)
	end)
end)

return nil
