--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("ComposeRoblox.preferredInput", function()
	it("maps each PreferredInput enum value to its input class and style token", function()
		for _, spec in
			{
				{ class = "Touch", token = "touch" },
				{ class = "KeyboardAndMouse", token = "keyboard-and-mouse" },
				{ class = "Gamepad", token = "gamepad" },
			}
		do
			expect(ComposeRoblox.preferredInputSpec("Enum.PreferredInput." .. spec.class)):toEqual(spec)
		end
	end)

	it("updates when PreferredInput changes", function()
		local emulator, service =
			RobloxSupport.withService("UserInputService", { PreferredInput = "Enum.PreferredInput.Touch" })
		local before = emulator.environment.liveConnections()
		local reactor = Compose.reactor.create()
		local owner = Compose.createOwner(reactor)
		local source = Compose.withOwner(owner, function()
			return ComposeRoblox.preferredInput(service, emulator.engine)
		end)
		expect(emulator.environment.liveConnections()):toBe(before + 1)
		local seen: { string } = {}
		Compose.withOwner(owner, function()
			Compose.watch(function(use)
				table.insert(seen, use(source))
			end)
		end)
		Compose.reactor.settle(reactor)
		service.PreferredInput = "Enum.PreferredInput.Gamepad"
		Compose.reactor.settle(reactor)
		expect(seen):toEqual { "Touch", "Gamepad" }
		Compose.owner.dispose(owner)
		expect(emulator.environment.liveConnections()):toBe(before)
	end)
end)

return nil
