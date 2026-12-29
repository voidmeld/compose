--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local TestScene = require "../../test-scene"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FRAME = 1 / 60

local function hosted()
	Compose.__resetForTests()
	local host = TestScene.create()
	return host, table.clone(host.adapter)
end

local function expectBetween(value: number, low: number, high: number)
	expect(value > low and value < high):toBe(true)
end

describe("host reduced motion default", function()
	it("applies the host policy to springs, tweens, typed motion, ramps and sequences that name none", function()
		local host, adapter = hosted()
		local calm = Compose.cell(true)
		adapter.reducedMotion = calm
		local runtime = Compose.createRuntime(adapter)
		local target = Compose.cell(0)
		local finished = false
		local owner = Compose.createOwner(runtime.reactor)
		local spring, tween, typed, ramp = Compose.withOwner(owner, function()
			local source = Support.readOf(target)
			local function finish()
				finished = true
			end
			runtime.sequence { steps = { { wait = 5 }, { run = finish } } }
			return runtime.spring(source),
				runtime.tween(source, { seconds = 1 }),
				runtime.motion(Compose.numberCodec).tween(source, { seconds = 1 }),
				runtime.ramp(0)
		end)
		target:set(10)
		ramp.retarget(10, 1)
		runtime:settle()
		expect({ spring:peek(), tween:peek(), typed:peek(), ramp.value:peek() }):toEqual { 10, 10, 10, 10 }
		expect(finished):toBe(true)
		expect(host.counts().frameListeners):toBe(0)
		calm:set(false)
		target:set(20)
		runtime:settle()
		host.step(FRAME)
		expectBetween(spring:peek(), 10, 20)
		expectBetween(tween:peek(), 10, 20)
		Compose.owner.dispose(owner)
	end)
	it("lets one animation override the host policy", function()
		local host, adapter = hosted()
		adapter.reducedMotion = Compose.cell(true)
		local runtime = Compose.createRuntime(adapter)
		local target = Compose.cell(0)
		local owner = Compose.createOwner(runtime.reactor)
		local function lively(): boolean
			return false
		end
		local value = Compose.withOwner(owner, function()
			return runtime.tween(Support.readOf(target), { seconds = 1, reducedMotion = lively })
		end)
		target:set(10)
		runtime:settle()
		host.step(FRAME)
		expectBetween(value:peek(), 0, 10)
		Compose.owner.dispose(owner)
	end)
	it("refuses a host policy that is not a source when the runtime is created", function()
		local _, adapter = hosted()
		for _, policy in { true, {} } do
			Support.invoke(rawset, adapter, "reducedMotion", policy)
			expect(function()
				Compose.createRuntime(adapter)
			end):toThrow "animation/bad-reduced-motion"
		end
	end)
end)

return nil
