--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local TestScene = require "../../test-scene"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FRAME = 1 / 60

describe("host reduced motion default", function()
	it("applies the host policy to springs, tweens, typed motion, ramps and sequences that name none", function()
		Compose.__resetForTests()
		local host = TestScene.create()
		local calm = Compose.cell(true)
		local adapter = table.clone(host.adapter)
		adapter.reducedMotion = calm
		local runtime = Compose.createRuntime(adapter)
		local target = Compose.cell(0)
		local finished = false
		local owner = Compose.createOwner(runtime.reactor)
		local spring, tween, typed, ramp = Compose.withOwner(owner, function()
			local function source(use: Compose.Use): number
				return use(target)
			end
			runtime.sequence {
				steps = { { wait = 5 }, {
					run = function()
						finished = true
					end,
				} },
			}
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
		expect(spring:peek() > 10 and spring:peek() < 20):toBe(true)
		expect(tween:peek() > 10 and tween:peek() < 20):toBe(true)
		Compose.owner.dispose(owner)
	end)

	it("lets one animation override the host policy", function()
		Compose.__resetForTests()
		local host = TestScene.create()
		local adapter = table.clone(host.adapter)
		adapter.reducedMotion = Compose.cell(true)
		local runtime = Compose.createRuntime(adapter)
		local target = Compose.cell(0)
		local owner = Compose.createOwner(runtime.reactor)
		local value = Compose.withOwner(owner, function()
			return runtime.tween(function(use): number
				return use(target)
			end, {
				seconds = 1,
				reducedMotion = function(): boolean
					return false
				end,
			})
		end)
		target:set(10)
		runtime:settle()
		host.step(FRAME)
		expect(value:peek() > 0 and value:peek() < 10):toBe(true)
		Compose.owner.dispose(owner)
	end)

	it("refuses a host policy that is not a source at the first animation", function()
		Compose.__resetForTests()
		local host = TestScene.create()
		local adapter = table.clone(host.adapter)
		Support.invoke(rawset, adapter, "reducedMotion", true)
		local runtime = Compose.createRuntime(adapter)
		local owner = Compose.createOwner(runtime.reactor)
		Compose.withOwner(owner, function()
			expect(function()
				runtime.spring(function(): number
					return 0
				end)
			end):toThrow "animation/bad-reduced-motion"
		end)
		Compose.owner.dispose(owner)
	end)
end)

return nil
