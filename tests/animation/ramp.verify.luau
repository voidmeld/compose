--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FRAME = 1 / 60

local function fixture(initial: number, options: { ease: ((number) -> number)? }?)
	local world = Support.world()
	local owner = Compose.createOwner(world.runtime.reactor)
	local ramp = Compose.withOwner(owner, function()
		return world.runtime.ramp(initial, options)
	end)
	return {
		world = world,
		ramp = ramp,
		listeners = function(): number
			return world.host.counts().frameListeners
		end,
		after = function(seconds: number): number
			for _ = 1, math.round(seconds / FRAME) do
				world.host.step(FRAME)
			end
			world.settle()
			return ramp.value:peek()
		end,
		dispose = function()
			Compose.owner.dispose(owner)
		end,
	}
end

describe("ramp", function()
	it("holds its initial value and reaches a target over the requested seconds", function()
		local held = fixture(1)
		expect(held.ramp.value:peek()):toBe(1)
		held.ramp.retarget(0, 0.5)
		held.world.settle()
		expect(held.after(0.25)):toBeCloseTo(0.5, 0.05)
		expect({ held.after(0.3), held.listeners() }):toEqual { 0, 0 }
		held.dispose()
	end)
	it("retargets from the current value with the new duration", function()
		local moving = fixture(0)
		moving.ramp.retarget(1, 1)
		local midway = moving.after(0.5)
		expect(midway):toBeCloseTo(0.5, 0.05)
		moving.ramp.retarget(0, 0.2)
		expect(moving.after(0.1)):toBeCloseTo(midway / 2, 0.05)
		expect(moving.after(0.2)):toBe(0)
		moving.dispose()
	end)
	it("jumps at once for a zero duration and ramps again afterwards", function()
		local jumping = fixture(0)
		jumping.ramp.retarget(1, 0)
		expect({ jumping.after(0), jumping.listeners() }):toEqual { 1, 0 }
		jumping.ramp.retarget(0, 0.4)
		expect(jumping.after(0.2)):toBeCloseTo(0.5, 0.05)
		jumping.dispose()
	end)
	it("applies the easing to progress", function()
		local eased = fixture(0, { ease = Compose.easing.inQuad })
		eased.ramp.retarget(1, 1)
		expect(eased.after(0.5)):toBeCloseTo(0.25, 0.05)
		eased.dispose()
	end)
	it("drives a bound property and releases its frame listener on dispose", function()
		local bound = fixture(0)
		bound.ramp.retarget(1, 1)
		bound.world.settle()
		expect(bound.listeners()):toBe(1)
		bound.dispose()
		expect(bound.listeners()):toBe(0)
	end)
	it("refuses a non-finite duration and a missing owner", function()
		local refused = fixture(0)
		for _, bad in { math.huge - math.huge, math.huge, "1" } do
			Support.invalidCall("ramp/invalid-seconds", refused.ramp.retarget, 1, bad)
		end
		refused.dispose()
		expect(function()
			refused.world.runtime.ramp(0)
		end):toThrow "owner/no-active-owner"
	end)
end)

return nil
