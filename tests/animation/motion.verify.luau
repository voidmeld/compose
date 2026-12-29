--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local advance, listeners = Support.advance, Support.listeners

local function vector(x: number, y: number)
	local data: { x: number, y: number } = { x = x, y = y }
	local meta: { __type: string } = { __type = "vector" }
	return setmetatable(data, meta)
end

type Vector = typeof(vector(0, 0))
type Source = (Compose.Use) -> number
type Animated = Compose.ReadOnlyValue<number>

local FRAME = 1 / 60

local function stepFor(world: Support.World, seconds: number)
	local remaining = seconds
	while remaining > 1e-9 do
		local delta = math.min(FRAME, remaining)
		remaining -= delta
		world.host.step(delta)
	end
end

local opened: { () -> () } = {}

local function disposeOpened()
	for _, dispose in opened do
		dispose()
	end
	table.clear(opened)
end

local function primitiveOf(world: Support.World, primitive: string): unknown
	return if primitive == "spring" then world.runtime.spring else world.runtime.tween
end

local function mounted(build: (Support.World, Source, Compose.Value<number>) -> Animated)
	local world = Support.world()
	local target = Compose.cell(0)
	local value: Animated
	local dispose, node = world.runtime.mount(function()
		value = build(world, Support.readOf(target), target)
		return world.create "Frame" { Value = Support.readOf(value) }
	end, world.root)
	table.insert(opened, dispose)
	local function run(seconds: number): number
		stepFor(world, seconds)
		expect(world.host.propertyOf(node, "Value")):toBe(value:peek())
		return Support.numberValue(world.host.propertyOf(node, "Value"))
	end
	return {
		world = world,
		target = target,
		dispose = dispose,
		run = run,
		drive = function(wanted: number, seconds: number): number
			target:set(wanted)
			world.settle()
			return run(seconds)
		end,
		expectInert = function()
			world.host.resetCounts()
			stepFor(world, 1)
			expect({ world.host.counts().setProperty, listeners(world) }):toEqual { 0, 0 }
		end,
		settlesOn = function(seconds: number, expected: number)
			run(seconds)
			expect({ world.host.propertyOf(node, "Value"), listeners(world) }):toEqual { expected, 0 }
		end,
	}
end

local function mountSpring(options: Compose.SpringOptions?)
	return mounted(function(world, source)
		return world.runtime.spring(source, options)
	end)
end

local function mountTween(options: Compose.TweenOptions?)
	return mounted(function(world, source)
		return world.runtime.tween(source, options)
	end)
end

local function expectWithin(value: number, low: number, high: number)
	expect(value):toBeGreaterThan(low)
	expect(value):toBeLessThan(high)
end

local function expectMountRefusal(primitive: string, wanted: unknown, code: string, options: unknown)
	local world = Support.world()
	Support.invalidCall(code, world.runtime.mount, function()
		local value = Support.invoke(primitiveOf(world, primitive), function()
			return wanted
		end, options)
		return world.create "Frame" { Value = value }
	end, world.root)
end

local function vectorCodec(normalise: (({ number }) -> ())?): Compose.Codec<Vector>
	return {
		arity = 2,
		encode = function(value: Vector, out: { number })
			out[1], out[2] = value.x, value.y
		end,
		decode = function(components: { number }): Vector
			return vector(components[1], components[2])
		end,
		normalise = normalise,
	}
end

describe("runtime.spring", function()
	Test.afterEach(disposeOpened)
	it("releases an idle spring before its first movement without claiming borrowed state", function()
		local spring = mountSpring()
		expect(listeners(spring.world)):toBe(0)
		spring.dispose()
		spring.world.host.resetCounts()
		spring.target:set(100)
		spring.world.settle()
		stepFor(spring.world, 1)
		local counts = spring.world.host.counts()
		expect({ spring.target:peek(), counts.frameListeners, counts.setProperty }):toEqual { 100, 0, 0 }
	end)
	it("moves towards the target and settles exactly on it", function()
		local spring = mountSpring { period = 0.2, damping = 1 }
		spring.settlesOn(0, 0)
		spring.drive(100, 0)
		expect(listeners(spring.world)):toBe(1)
		expectWithin(spring.run(0.05), 0, 100)
		spring.settlesOn(2, 100)
		spring.expectInert()
	end)
	it("carries its velocity through an interruption", function()
		local spring = mountSpring { period = 0.4, damping = 0.4 }
		local movingFast = spring.drive(100, 0.15)
		expect(spring.drive(0, 0.15)):toBeLessThan(movingFast)
		expect(spring.run(4)):toBeCloseTo(0, 1e-6)
	end)
	it("stops completely when its owner is disposed", function()
		local spring = mountSpring { period = 0.5 }
		spring.drive(100, 0)
		spring.dispose()
		spring.expectInert()
	end)
end)

describe("reduced motion", function()
	Test.afterEach(disposeOpened)
	it("arrives at once while the policy says so, and animates again when it changes back", function()
		local reduced = Compose.cell(true)
		local spring = mountSpring { period = 0.2, damping = 1, reducedMotion = reduced }
		spring.drive(100, 0)
		spring.settlesOn(0, 100)
		reduced:set(false)
		expectWithin(spring.drive(200, 0.05), 100, 200)
		expect(spring.run(2)):toBe(200)
	end)
	it("lands a spring that was already in flight when the policy turned on", function()
		local reduced = Compose.cell(false)
		local spring = mountSpring { period = 0.2, damping = 1, reducedMotion = reduced }
		expect(spring.drive(100, 0.05)):toBeLessThan(100)
		reduced:set(true)
		spring.world.settle()
		spring.settlesOn(0, 100)
	end)
	it("takes the policy from a tween as well", function()
		local calm = Support.readOf(Compose.cell(true))
		expect(mountTween({ seconds = 0.5, reducedMotion = calm }).drive(50, 0)):toBe(50)
	end)
	it("refuses a policy it cannot read", function()
		expectMountRefusal("spring", 0, "animation/bad-reduced-motion", { reducedMotion = true })
	end)
end)

describe("runtime.tween", function()
	Test.afterEach(disposeOpened)
	local linear = Compose.easing.linear
	it("follows its curve and lands exactly on the target", function()
		local tween = mountTween { seconds = 1, ease = linear }
		expect(tween.drive(100, 0.5)):toBeCloseTo(50, 2)
		tween.settlesOn(0.6, 100)
	end)
	it("restarts its curve from where it is when retargeted", function()
		local tween = mountTween { seconds = 1 }
		local midway = tween.drive(100, 0.5)
		local resumed = tween.drive(200, FRAME)
		expect(resumed):toBeGreaterThanOrEqual(midway)
		expect(resumed):toBeLessThan(midway + 10)
		expect(tween.run(1.1)):toBe(200)
	end)
	it("keeps a fixed duration across every retarget", function()
		local tween = mountTween { seconds = 1, ease = linear }
		tween.drive(100, 0.5)
		expect(tween.drive(200, 1 - FRAME)):toBeLessThan(200)
		expect(listeners(tween.world)):toBe(1)
		tween.settlesOn(2 * FRAME, 200)
	end)
	it("samples a readable duration at each retarget and settles on that schedule", function()
		local duration = Compose.cell(1)
		local tween = mountTween { seconds = duration, ease = linear }
		local midway = tween.drive(100, 0.5)
		expect(midway):toBeCloseTo(50, 2)
		duration:set(0.25)
		local resumed = tween.drive(200, FRAME)
		expect(resumed):toBeGreaterThanOrEqual(midway)
		expect(resumed):toBeLessThan(midway + 15)
		tween.settlesOn(0.25, 200)
	end)
	it("computes a body duration fresh for every leg", function()
		local tween = mounted(function(world, source, target)
			local eased: Animated
			local function seconds(): number
				return math.abs(target:peek() - eased:peek()) / 400
			end
			eased = world.runtime.tween(source, { seconds = seconds, ease = linear })
			return eased
		end)
		expect(tween.drive(100, 0.25 - FRAME)):toBeLessThan(100)
		expect(tween.run(2 * FRAME)):toBe(100)
		expect(tween.drive(300, 0.25)):toBeCloseTo(200, 4)
		tween.settlesOn(0.3, 300)
	end)
	it("does not depend on its duration readable", function()
		local duration = Compose.cell(1)
		local tween = mountTween { seconds = duration, ease = linear }
		duration:set(0.5)
		tween.world.settle()
		expect(listeners(tween.world)):toBe(0)
		duration:set(1)
		tween.drive(100, 0.5)
		duration:set(0.05)
		tween.world.settle()
		expect(tween.run(0.25)):toBeCloseTo(75, 2)
		expect(tween.run(0.3)):toBe(100)
	end)
	it("refuses a duration that is neither seconds nor readable", function()
		expectMountRefusal("tween", 0, "animation/bad-duration", { seconds = "fast" })
	end)
	it("refuses a readable duration that produces a non-positive length", function()
		Support.invalidCall("animation/bad-duration", mountTween({ seconds = Compose.cell(0) }).drive, 100, 0)
	end)
end)

describe("codecs", function()
	Test.beforeEach(function()
		Compose.__resetForTests()
	end)
	it("animates a typed multi-component value through spring, tween and ramp", function(own)
		local target = Compose.cell(vector(0, 0))
		local world, owner = Support.worldWithOwner(own)
		local motion, source = world.runtime.motion(vectorCodec()), Support.readOf(target)
		local spring, tween, ramp = Compose.withOwner(owner, function()
			return motion.spring(source, { period = 0.3 }),
				motion.tween(source, { seconds = 0.5 }),
				motion.ramp(vector(0, 0))
		end)
		target:set(vector(3, 4))
		ramp.retarget(vector(6, 8), 0.5)
		world.settle()
		expect(listeners(world)):toBe(1)
		advance(world, FRAME, 15)
		expect(tween:peek().x):toBeCloseTo(1.5, 1e-6)
		expect(ramp.value:peek().y):toBeCloseTo(4, 1e-6)
		advance(world, FRAME, 400)
		expect({ spring:peek().x, spring:peek().y, tween:peek().y, ramp.value:peek().x }):toEqual { 3, 4, 4, 6 }
		expect(listeners(world)):toBe(0)
		Compose.owner.dispose(owner)
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("normalizes published values without changing spring momentum", function()
		local world = Support.world()
		local motion = world.runtime.motion(vectorCodec(function(components: { number })
			components[1] = math.clamp(components[1], 0, 1)
		end))
		local target = Compose.cell(vector(0, 0))
		local dispose, node = world.runtime.mount(function()
			local smooth = motion.spring(Support.readOf(target), { period = 0.3, damping = 0.2 })
			return world.create "Frame" { Value = Support.readOf(smooth) }
		end, world.root)
		local state = Compose.createSpringState({ 0, 0 }, 2)
		target:set(vector(1, 1))
		world.settle()
		for _ = 1, 30 do
			Compose.stepSpring(state, { 1, 1 }, FRAME, 0.3, 0.2)
			world.host.step(FRAME)
			local actual = Support.record(world.host.propertyOf(node, "Value"))
			expect(Support.numberValue(actual.x)):toBeCloseTo(math.clamp(state.position[1], 0, 1), 1e-9)
			expect(Support.numberValue(actual.y)):toBeCloseTo(state.position[2], 1e-9)
		end
		dispose()
	end)
	it("refuses to animate a type with no codec", function()
		expectMountRefusal("spring", "not animatable", "animation/no-codec", nil)
	end)
end)

return nil
