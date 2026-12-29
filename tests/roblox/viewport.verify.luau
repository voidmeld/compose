--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "../support"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local INITIAL = { width = 1280, height = 720 }

local function cameraWorld(size: { X: number, Y: number }?)
	local emulator, camera = RobloxSupport.withService("Camera", { ViewportSize = size or { X = 1280, Y = 720 } })
	local reactor = Compose.reactor.create()
	local owner = Compose.createOwner(reactor)
	local function create(options: ComposeRoblox.ViewportOptions?)
		return Compose.withOwner(owner, function()
			return ComposeRoblox.createViewport(camera, emulator.engine, options)
		end)
	end
	return camera, emulator, owner, reactor, create
end

describe("ComposeRoblox.usableViewportSize", function()
	it("accepts a pair of finite numbers at or above the threshold", function()
		expect(ComposeRoblox.usableViewportSize { X = 100, Y = 100 }):toBe(true)
		expect(ComposeRoblox.usableViewportSize { X = 1280, Y = 720 }):toBe(true)
	end)

	it("refuses a size below the threshold on either axis", function()
		expect(ComposeRoblox.usableViewportSize { X = 1, Y = 1 }):toBe(false)
		expect(ComposeRoblox.usableViewportSize { X = 1280, Y = 99 }):toBe(false)
		expect(ComposeRoblox.usableViewportSize { X = 99, Y = 720 }):toBe(false)
	end)

	it("refuses nothing, and a size that is not a finite pair of numbers", function()
		expect(ComposeRoblox.usableViewportSize(nil)):toBe(false)
		expect(ComposeRoblox.usableViewportSize { X = math.huge - math.huge, Y = 720 }):toBe(false)
		expect(ComposeRoblox.usableViewportSize { X = math.huge, Y = 720 }):toBe(false)
		expect(Support.invoke(ComposeRoblox.usableViewportSize, { X = "1280", Y = 720 })):toBe(false)
	end)

	it("takes the threshold from its second argument", function()
		expect(ComposeRoblox.usableViewportSize({ X = 64, Y = 64 }, 32)):toBe(true)
		expect(ComposeRoblox.usableViewportSize({ X = 64, Y = 64 }, 128)):toBe(false)
	end)
end)

describe("ComposeRoblox.createViewport", function()
	it("updates reactively when ViewportSize changes", function()
		local camera, emulator, owner, reactor, create = cameraWorld()
		local before = emulator.environment.liveConnections()
		local viewport = create()
		expect(viewport:peek()):toEqual(INITIAL)
		expect(emulator.environment.liveConnections()):toBe(before + 1)
		local seen: { { width: number, height: number } } = {}
		Compose.withOwner(owner, function()
			Compose.watch(function(use)
				table.insert(seen, use(viewport))
			end)
		end)
		Compose.reactor.settle(reactor)
		camera.ViewportSize = { X = 390, Y = 844 }
		Compose.reactor.settle(reactor)
		expect(seen):toEqual {
			{ width = 1280, height = 720 },
			{ width = 390, height = 844 },
		}
		Compose.owner.dispose(owner)
		expect(emulator.environment.liveConnections()):toBe(before)
		camera.ViewportSize = { X = 1, Y = 1 }
		expect(viewport:peek()):toEqual { width = 390, height = 844 }
	end)

	it("holds the last known size when the camera reports one below the threshold", function()
		local camera, _, owner, _, create = cameraWorld()
		local viewport, ready = create()
		expect(ready:peek()):toBe(true)
		camera.ViewportSize = { X = 1, Y = 1 }
		expect(viewport:peek()):toEqual(INITIAL)
		expect(ready:peek()):toBe(true)
		camera.ViewportSize = { X = 390, Y = 844 }
		expect(viewport:peek()):toEqual { width = 390, height = 844 }
		Compose.owner.dispose(owner)
	end)

	it("reports an unknown first size as not ready and stands on the fallback", function()
		local camera, _, owner, _, create = cameraWorld { X = 1, Y = 1 }
		local viewport, ready = create()
		expect(ready:peek()):toBe(false)
		expect(viewport:peek()):toEqual(INITIAL)
		camera.ViewportSize = { X = 390, Y = 844 }
		expect(ready:peek()):toBe(true)
		expect(viewport:peek()):toEqual { width = 390, height = 844 }
		Compose.owner.dispose(owner)
	end)

	it("takes the threshold and the fallback from options", function()
		local _, _, owner, _, create = cameraWorld { X = 64, Y = 64 }
		local viewport, ready = create {
			minimumSide = 32,
			fallback = { width = 800, height = 600 },
		}
		expect(ready:peek()):toBe(true)
		expect(viewport:peek()):toEqual { width = 64, height = 64 }

		local other, otherReady = create { minimumSide = 128 }
		expect(otherReady:peek()):toBe(false)
		expect(other:peek()):toEqual(INITIAL)

		local third, thirdReady = create {
			minimumSide = 128,
			fallback = { width = 800, height = 600 },
		}
		expect(thirdReady:peek()):toBe(false)
		expect(third:peek()):toEqual { width = 800, height = 600 }
		Compose.owner.dispose(owner)
	end)

	it("does not accept a size that is not a finite pair of numbers", function()
		local camera, _, owner, _, create = cameraWorld()
		local viewport = create()
		camera.ViewportSize = { X = math.huge - math.huge, Y = 844 }
		expect(viewport:peek()):toEqual(INITIAL)
		camera.ViewportSize = { X = math.huge, Y = 844 }
		expect(viewport:peek()):toEqual(INITIAL)
		Compose.owner.dispose(owner)
	end)
end)

return nil
