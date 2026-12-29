--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function noop() end
local function frames(world: Support.World): number
	return world.host.counts().frameListeners
end
local function framed(body: (Support.World, Compose.Owner) -> ())
	local world, owner = Support.world(), Compose.createOwner()
	Compose.withOwner(owner, function()
		body(world, owner)
	end)
	Compose.owner.dispose(owner)
end
local function push(list: { string }, text: string): (number) -> ()
	return function(_delta: number)
		table.insert(list, text)
	end
end

describe("runtime.onFrame", function()
	it("runs once per shared frame with the delta, in subscription order, until its owner ends", function()
		framed(function(world, owner)
			local seen: { string } = {}
			for _, name in { "first", "second" } do
				world.runtime.onFrame(function(delta)
					table.insert(seen, ("%s %.2f"):format(name, delta))
				end)
			end
			expect(frames(world)):toBe(1)
			world.host.step(0.25)
			expect(seen):toEqual { "first 0.25", "second 0.25" }
			Compose.owner.dispose(owner)
			expect(frames(world)):toBe(0)
			world.host.step(0.25)
			expect(#seen):toBe(2)
		end)
	end)
	it("stops early through its returned release, which is safe to call twice", function()
		framed(function(world)
			local ran = 0
			local release = world.runtime.onFrame(function()
				ran += 1
			end)
			world.host.step(0.1)
			release()
			release()
			world.host.step(0.1)
			expect({ ran, frames(world) }):toEqual { 1, 0 }
		end)
	end)
	it("publishes the writes of one frame as one coherent update", function(own)
		local world, owner = Support.worldWithOwner(own)
		local x, y, sums: { number } = Compose.cell(0), Compose.cell(0), {}
		local function bump(amount: number): (number) -> ()
			return function(_delta: number)
				x:set(x:peek() + amount)
				y:set(y:peek() + amount)
			end
		end
		Compose.withOwner(owner, function()
			Compose.watch(function(use)
				table.insert(sums, use(x) + use(y))
			end)
			world.runtime.onFrame(bump(1), { phase = "simulation" })
			world.runtime.onFrame(bump(10))
		end)
		world.settle()
		world.host.stepPhase("simulation", 0.1)
		world.host.step(0.1)
		expect(sums):toEqual { 0, 2, 22 }
	end)
	it("orders a named phase by priority and releases it with the owner", function()
		framed(function(world, owner)
			local seen: { string } = {}
			world.runtime.onFrame(push(seen, "after"), { phase = "render", priority = 201 })
			world.runtime.onFrame(push(seen, "before"), { phase = "render", priority = 199 })
			world.runtime.onFrame(push(seen, "shared"))
			world.host.stepPhase("render", 0.1)
			expect(seen):toEqual { "before", "after" }
			world.host.step(0.1)
			expect(seen):toEqual { "before", "after", "shared" }
			Compose.owner.dispose(owner)
			expect(frames(world)):toBe(0)
			world.host.stepPhase("render", 0.1)
			expect(#seen):toBe(3)
		end)
	end)
	it(
		"does not run a phase listener that an earlier listener released or whose owner ended in the same step",
		function()
			local world, seen: { string } = Support.world(), {}
			local first, second, third = Compose.createOwner(), Compose.createOwner(), Compose.createOwner()
			local releaseSecond: (() -> ())? = nil
			Compose.withOwner(first, function()
				world.runtime.onFrame(function()
					table.insert(seen, "first")
					assert(releaseSecond)()
					Compose.owner.dispose(third)
				end, { phase = "render" })
			end)
			releaseSecond = Compose.withOwner(second, function()
				return world.runtime.onFrame(push(seen, "second"), { phase = "render" })
			end)
			Compose.withOwner(third, function()
				world.runtime.onFrame(push(seen, "third"), { phase = "render" })
			end)
			world.host.stepPhase("render", 0.1)
			expect(seen):toEqual { "first" }
			Compose.owner.dispose(first)
			Compose.owner.dispose(second)
			expect(frames(world)):toBe(0)
		end
	)
	it("ignores a late host delivery to a released phase listener", function()
		framed(function(world, owner)
			local adapter, delivered: { (number) -> () }, ran = table.clone(world.host.adapter), {}, 0
			local hostFrames = assert(adapter.frames)
			adapter.frames = {
				onFrame = hostFrames.onFrame,
				now = hostFrames.now,
				onPhase = function(_phase: string, listener: (number) -> ()): () -> ()
					table.insert(delivered, listener)
					return noop
				end,
			}
			Compose.createRuntime(adapter).onFrame(function()
				ran += 1
			end, { phase = "render" })
			delivered[1](0.1)
			Compose.owner.dispose(owner)
			delivered[1](0.1)
			expect(ran):toBe(1)
		end)
	end)
	it("runs the remaining phase listeners when one fails, then reports the failure", function()
		framed(function(world)
			local ran = 0
			world.runtime.onFrame(function()
				error("first listener failed", 0)
			end, { phase = "render" })
			world.runtime.onFrame(function()
				ran += 1
			end, { phase = "render" })
			expect(function()
				world.host.stepPhase("render", 0.1)
			end):toThrow "first listener failed"
			expect(ran):toBe(1)
		end)
	end)
	it(
		"refuses options that are not a table, a phase that is not a name and a priority that is not a number",
		function()
			framed(function(world, owner)
				for _, options in { "PreRender", { phase = 3 }, { phase = "render", priority = "high" } } do
					Support.invalidCall("frames/bad-options", world.runtime.onFrame, noop, options)
				end
				Compose.owner.dispose(owner)
				expect(frames(world)):toBe(0)
			end)
		end
	)
	it("refuses a missing owner, a listener that is not a function, and a priority without a phase", function()
		local world, owner = Support.world(), Compose.createOwner()
		expect(function()
			world.runtime.onFrame(noop)
		end):toThrow "owner/no-active-owner"
		Compose.withOwner(owner, function()
			expect(function()
				world.runtime.onFrame(noop, { priority = 1 })
			end):toThrow "frames/priority-without-phase"
		end)
		Compose.owner.dispose(owner)
		expect(frames(world)):toBe(0)
	end)
	it("names the missing capability on a host with one phase or no frames", function()
		framed(function(world)
			local single, still = table.clone(world.host.adapter), table.clone(world.host.adapter)
			local hostFrames = assert(single.frames)
			single.frames, still.frames = { onFrame = hostFrames.onFrame, now = hostFrames.now }, nil
			local runtime, frozen = Compose.createRuntime(single), Compose.createRuntime(still)
			expect(function()
				runtime.onFrame(noop, { phase = "render" })
			end):toThrow "frames/no-phases"
			expect(function()
				frozen.onFrame(noop)
			end):toThrow "frames/no-frames"
		end)
	end)
end)

return nil
