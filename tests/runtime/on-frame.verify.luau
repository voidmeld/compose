--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("runtime.onFrame", function()
	it("runs once per shared frame with the delta, in subscription order, until its owner ends", function()
		local world = Support.world()
		local seen: { string } = {}
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			world.runtime.onFrame(function(delta)
				table.insert(seen, ("first %.2f"):format(delta))
			end)
			world.runtime.onFrame(function(delta)
				table.insert(seen, ("second %.2f"):format(delta))
			end)
		end)
		expect(world.host.counts().frameListeners):toBe(1)
		world.host.step(0.25)
		expect(seen):toEqual { "first 0.25", "second 0.25" }
		Compose.owner.dispose(owner)
		expect(world.host.counts().frameListeners):toBe(0)
		world.host.step(0.25)
		expect(#seen):toBe(2)
	end)

	it("stops early through its returned release, which is safe to call twice", function()
		local world = Support.world()
		local frames = 0
		local owner = Compose.createOwner()
		local release = Compose.withOwner(owner, function()
			return world.runtime.onFrame(function()
				frames += 1
			end)
		end)
		world.host.step(0.1)
		release()
		release()
		world.host.step(0.1)
		expect(frames):toBe(1)
		expect(world.host.counts().frameListeners):toBe(0)
		Compose.owner.dispose(owner)
	end)

	it("publishes the writes of one frame as one coherent update", function()
		local world = Support.world()
		local x, y = Compose.cell(0), Compose.cell(0)
		local sums: { number } = {}
		local owner = Compose.createOwner(world.runtime.reactor)
		Compose.withOwner(owner, function()
			Compose.watch(function(use)
				table.insert(sums, use(x) + use(y))
			end)
			world.runtime.onFrame(function()
				x:set(x:peek() + 1)
				y:set(y:peek() + 1)
			end, { phase = "simulation" })
			world.runtime.onFrame(function()
				x:set(x:peek() + 10)
				y:set(y:peek() + 10)
			end)
		end)
		world.settle()
		world.host.stepPhase("simulation", 0.1)
		world.host.step(0.1)
		expect(sums):toEqual { 0, 2, 22 }
		Compose.owner.dispose(owner)
	end)

	it("orders a named phase by priority and releases it with the owner", function()
		local world = Support.world()
		local seen: { string } = {}
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			world.runtime.onFrame(function()
				table.insert(seen, "after")
			end, { phase = "render", priority = 201 })
			world.runtime.onFrame(function()
				table.insert(seen, "before")
			end, { phase = "render", priority = 199 })
			world.runtime.onFrame(function()
				table.insert(seen, "shared")
			end)
		end)
		world.host.stepPhase("render", 0.1)
		expect(seen):toEqual { "before", "after" }
		world.host.step(0.1)
		expect(seen):toEqual { "before", "after", "shared" }
		Compose.owner.dispose(owner)
		expect(world.host.counts().frameListeners):toBe(0)
		world.host.stepPhase("render", 0.1)
		expect(#seen):toBe(3)
	end)

	it("refuses a missing owner, a listener that is not a function, and a priority without a phase", function()
		local world = Support.world()
		expect(function()
			world.runtime.onFrame(function() end)
		end):toThrow "owner/no-active-owner"
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			expect(function()
				world.runtime.onFrame(function() end, { priority = 1 })
			end):toThrow "frames/priority-without-phase"
		end)
		Compose.owner.dispose(owner)
		expect(world.host.counts().frameListeners):toBe(0)
	end)

	it("names the missing capability on a host with one phase or no frames", function()
		local world = Support.world()
		local single = table.clone(world.host.adapter)
		local frames = assert(single.frames)
		single.frames = { onFrame = frames.onFrame, now = frames.now }
		local runtime = Compose.createRuntime(single)
		local still = table.clone(world.host.adapter)
		still.frames = nil
		local frozen = Compose.createRuntime(still)
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			expect(function()
				runtime.onFrame(function() end, { phase = "render" })
			end):toThrow "frames/no-phases"
			expect(function()
				frozen.onFrame(function() end)
			end):toThrow "frames/no-frames"
		end)
		Compose.owner.dispose(owner)
	end)
end)

return nil
