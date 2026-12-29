--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "../support"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("ComposeRoblox.reducedMotion", function()
	it("reads the platform setting and follows it until its owner ends", function()
		local emulator, service = RobloxSupport.withService("GuiService", { ReducedMotionEnabled = false })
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
		local emulator, service = RobloxSupport.withService("GuiService", { ReducedMotionEnabled = true })
		local owner = Compose.createOwner()
		local value, target = Compose.withOwner(owner, function()
			local runtime = ComposeRoblox.createRuntime(emulator.engine, {
				reducedMotion = ComposeRoblox.reducedMotion(service, emulator.engine),
			})
			local target = Compose.cell(0)
			return runtime.tween(Support.readOf(target), { seconds = 1 }), target
		end)
		target:set(5)
		expect(value:peek()):toBe(5)
		service.ReducedMotionEnabled = false
		target:set(10)
		emulator.environment.step(1 / 60)
		expect(value:peek() > 5 and value:peek() < 10):toBe(true)
		Compose.owner.dispose(owner)
	end)

	it("follows an injected service for a runtime's lifetime and releases it when the runtime is disposed", function()
		local emulator, service = RobloxSupport.withService("GuiService", { ReducedMotionEnabled = true })
		local before = emulator.environment.liveConnections()
		local runtime = ComposeRoblox.createRuntime(emulator.engine, { reducedMotion = true, guiService = service })
		expect(emulator.environment.liveConnections()):toBe(before + 1)
		local target = Compose.cell(0)
		local owner = Compose.createOwner(runtime.reactor)
		local value = Compose.withOwner(owner, function()
			return runtime.tween(Support.readOf(target), { seconds = 1 })
		end)
		target:set(5)
		runtime:settle()
		expect(value:peek()):toBe(5)
		service.ReducedMotionEnabled = false
		target:set(10)
		runtime:settle()
		emulator.environment.step(1 / 60)
		expect(value:peek() > 5 and value:peek() < 10):toBe(true)
		Compose.owner.dispose(owner)
		runtime:dispose()
		expect(emulator.environment.liveConnections()):toBe(before)
	end)
end)

return nil
