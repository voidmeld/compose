--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local function vector(x: number, y: number)
	local data: { x: number, y: number } = { x = x, y = y }
	local meta: { __type: string } = { __type = "vector" }
	return setmetatable(data, meta)
end

type Vector = typeof(vector(0, 0))
type Source = (Compose.Use) -> number
type Animated = Compose.ReadOnlyValue<number>

local describe, it, expect = Test.describe, Test.it, Test.expect

local FRAME = 1 / 60

local function stepFor(world: Support.World, seconds: number)
	local remaining = seconds
	while remaining > 1e-9 do
		local delta = math.min(FRAME, remaining)
		remaining -= delta
		world.host.step(delta)
	end
end

local function stepFrames(world: Support.World, count: number)
	for _ = 1, count do
		world.host.step(FRAME)
	end
end

local function listeners(world: Support.World): number
	return world.host.counts().frameListeners
end

local opened: { () -> () } = {}

local function disposeOpened()
	for _, dispose in opened do
		dispose()
	end
	table.clear(opened)
end

local function owned<T>(build: (Support.World, Source) -> T, initial: number?, separateReactor: boolean?)
	local world = Support.world()
	local target = Compose.cell(initial or 0)
	local owner = Compose.createOwner(if separateReactor then nil else world.runtime.reactor)
	local function dispose(): number
		Compose.owner.dispose(owner)
		return listeners(world)
	end
	table.insert(opened, function()
		dispose()
	end)
	local value = Compose.withOwner(owner, function()
		return build(world, Support.readOf(target))
	end)
	local function to(wanted: number): number
		target:set(wanted)
		world.settle()
		return listeners(world)
	end
	return world, value, to, dispose
end

local function primitiveOf(world: Support.World, primitive: string): unknown
	return if primitive == "spring" then world.runtime.spring else world.runtime.tween
end

local function animateFailing(world: Support.World, primitive: string, source: Source): unknown
	local function failing(use: Compose.Use): number
		local value = source(use)
		assert(value ~= 1, "initial motion source failed")
		return value
	end
	return (Support.invoke(primitiveOf(world, primitive), failing))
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

describe("shared motion frames", function()
	Test.afterEach(disposeOpened)
	it("queries the same activity readable without changing animation return arity", function()
		local world = Support.world()
		local function zero()
			return 0
		end
		local value, owner = Support.owned(function()
			expect(select("#", world.runtime.tween(zero))):toBe(1)
			return world.runtime.spring(zero)
		end)
		local running = world.runtime.running(value)
		expect({ world.runtime.running(value) == running, running:peek() }):toEqual { true, false }
		Support.invalidCall("animation/not-animated", world.runtime.running, Compose.cell(0))
		Compose.owner.dispose(owner)
		expect({ world.runtime.running(value) == running, running:peek() }):toEqual { true, false }
	end)
	for _, primitive in { "spring", "tween" } do
		local function animation(world: Support.World, source: Source): Animated
			return if primitive == "spring" then world.runtime.spring(source) else world.runtime.tween(source)
		end
		it("first queries " .. primitive .. " activity during motion or after disposal", function()
			for _, afterDispose in { false, true } do
				local world, value, to, dispose = owned(animation, 0, true)
				to(10)
				if afterDispose then
					dispose()
				end
				local running = world.runtime.running(value)
				expect({ world.runtime.running(value) == running, running:peek() }):toEqual { true, not afterDispose }
				if not afterDispose then
					stepFrames(world, 300)
					world.settle()
					expect(running:peek()):toBe(false)
					to(20)
					expect(running:peek()):toBe(true)
					dispose()
					expect(running:peek()):toBe(false)
				end
			end
		end)
		it("exposes " .. primitive .. " activity through retargeting completion and disposal", function()
			local world, value, to, dispose = owned(animation)
			local running = world.runtime.running(value)
			local observer = Compose.createOwner(world.runtime.reactor)
			local activity: { boolean } = {}
			Compose.owner.watch(observer, function(use)
				table.insert(activity, use(running))
			end)
			local function runningAfter(wanted: number): boolean
				to(wanted)
				return running:peek()
			end
			expect(running:peek()):toBe(false)
			expect(runningAfter(10)):toBe(true)
			world.host.step(0.1)
			expect(runningAfter(20)):toBe(true)
			stepFrames(world, 300)
			world.settle()
			expect({ value:peek(), running:peek(), listeners(world) }):toEqual { 20, false, 0 }
			expect(runningAfter(30)):toBe(true)
			dispose()
			expect({ running:peek(), listeners(world) }):toEqual { false, 0 }
			expect(activity):toEqual { false, true, false, true, false }
			Compose.owner.dispose(observer)
		end)
		it("clears typed " .. primitive .. " activity when reduced motion snaps to its target", function()
			local reduced = Compose.cell(false)
			local world, typed, to = owned(function(world, source)
				local motion = world.runtime.motion(Compose.numberCodec)
				local value = if primitive == "spring"
					then motion.spring(source, { reducedMotion = reduced })
					else motion.tween(source, { reducedMotion = reduced })
				return { value = value, motion = motion }
			end)
			local running = typed.motion.running(typed.value)
			to(10)
			expect(running:peek()):toBe(true)
			reduced:set(true)
			world.settle()
			expect({ running:peek(), typed.value:peek(), listeners(world) }):toEqual { false, 10, 0 }
			to(20)
			expect({ running:peek(), typed.value:peek() }):toEqual { false, 20 }
		end)
		it("returns nil after a guarded initial " .. primitive .. " source failure", function()
			local reports: { string } = {}
			local _, result, to, dispose = owned(function(world, source)
				local function report(failure: unknown)
					table.insert(reports, tostring(failure))
				end
				Compose.owner.guardWith(assert(Compose.currentOwner()), { report = report })
				return animateFailing(world, primitive, source)
			end, 1)
			expect({ result == nil, #reports }):toEqual { true, 1 }
			expect(reports[1]):toContain "initial motion source failed"
			expect({ to(2), #reports }):toEqual { 0, 1 }
			expect(to(3)):toBe(1)
			expect(dispose()):toBe(0)
		end)
		it("keeps the boundary fallback and retry after an initial " .. primitive .. " source failure", function()
			local world = Support.world()
			local target = Compose.cell(1)
			local reported: unknown = nil
			local retry = function() end
			local dispose, root = world.runtime.mount(function()
				local guarded = Compose.boundary(function()
					local value = animateFailing(world, primitive, Support.readOf(target))
					return world.create "Animated" { Value = value }
				end, function(failure, again)
					reported, retry = failure, again
					return world.create "Fallback" {}
				end)
				return world.create "Frame" { guarded }
			end, world.root)
			local function expectOnlyChild(kind: string, value: unknown)
				local children = world.host.childrenOf(root)
				expect({ #children, world.host.kindOf(children[1]) }):toEqual { 1, kind }
				expect(world.host.propertyOf(children[1], "Value")):toBe(value)
			end
			world.settle()
			expect(tostring(reported)):toContain "initial motion source failed"
			expectOnlyChild("Fallback", nil)
			target:set(2)
			retry()
			world.settle()
			expectOnlyChild("Animated", 2)
			target:set(3)
			world.settle()
			expect(listeners(world)):toBe(1)
			dispose()
			expect(listeners(world)):toBe(0)
			expect(world.host.leaked()):toEqual { "Root#1" }
		end)
	end
	it("uses one subscription only while mixed animations are active", function()
		local world, _, to, dispose = owned(function(world, source)
			for _ = 1, 32 do
				world.runtime.spring(source, { period = 0.1 })
				world.runtime.tween(source, { seconds = 0.1 })
			end
			return nil
		end)
		expect(listeners(world)):toBe(0)
		expect(to(1)):toBe(1)
		stepFrames(world, 120)
		expect(listeners(world)):toBe(0)
		expect(to(2)):toBe(1)
		expect(dispose()):toBe(0)
	end)
	it("advances later motions after an easing callback fails", function()
		local function failingEase(): number
			error "motion easing failed"
		end
		local world, healthy, to, dispose = owned(function(world, source)
			world.runtime.tween(source, { seconds = 1, ease = failingEase })
			return world.runtime.tween(source, { seconds = 1 })
		end)
		to(10)
		Support.invalidCall("motion easing failed", world.host.step, 0.5)
		expect(healthy:peek()):toBe(5)
		expect(dispose()):toBe(0)
	end)
	it("skips a motion disposed by an earlier codec publication", function()
		local world = Support.world()
		local first = Compose.createOwner(world.runtime.reactor)
		local later = Compose.createOwner(world.runtime.reactor)
		local target = Compose.cell(0)
		local publications = 0
		local motion = world.runtime.motion {
			arity = 1,
			encode = Compose.numberCodec.encode,
			decode = function(components: { number }): number
				publications += 1
				Compose.owner.dispose(later)
				return components[1]
			end,
		}
		for _, owner in { first, later } do
			Compose.withOwner(owner, function()
				motion.tween(Support.readOf(target), { seconds = 1 })
			end)
		end
		target:set(10)
		world.settle()
		for expected = 1, 2 do
			world.host.step(0.5)
			expect(publications):toBe(expected)
		end
		expect(listeners(world)):toBe(0)
		Compose.owner.dispose(first)
	end)
end)

local function curveValue(curve: unknown, progress: number): number
	return Support.numberValue(Support.invoke(curve, progress))
end

describe("easing", function()
	it("evaluates cubic bezier timing by solving its x coordinate", function()
		local ease = Compose.cubicBezier(0.42, 0, 1, 1)
		expect({ ease(0), ease(1) }):toEqual { 0, 1 }
		expect(ease(0.5)):toBeCloseTo(0.3153568125725393, 1e-7)
		local opposite = Compose.cubicBezier(0, 0, 0.58, 1)
		expect(opposite(0.5)):toBeCloseTo(1 - ease(0.5), 1e-7)
		local linear = Compose.cubicBezier(0, 0, 1, 1)
		for step = 0, 100 do
			local t = step / 100
			expect(linear(t)):toBeCloseTo(t, 1e-7)
			expect(ease(t) + opposite(1 - t)):toBeCloseTo(1, 1e-7)
		end
	end)
	it("keeps cubic bezier overshoot and solves flat x tangents", function()
		local overshoot = Compose.cubicBezier(0, 1.5, 1, 1.5)
		expect(overshoot(0.5) > 1):toBe(true)
		for _, controls in { { 0, 0 }, { 1, 1 }, { 1, 0 } } do
			local ease = Compose.cubicBezier(controls[1], 0.2, controls[2], 0.8)
			for index = 1, 99 do
				local t = index / 100
				local remaining = 1 - t
				local function bezier(first: number, second: number): number
					return 3 * remaining * remaining * t * first + 3 * remaining * t * t * second + t * t * t
				end
				expect(ease(bezier(controls[1], controls[2]))):toBeCloseTo(bezier(0.2, 0.8), 1e-7)
			end
		end
	end)
	it("rejects cubic bezier control points that cannot describe a timing function", function()
		Support.invalidCall("x control points", Compose.cubicBezier, -0.1, 0, 1, 1)
		Support.invalidCall("x control points", Compose.cubicBezier, 0, 0, 1.1, 1)
		Support.invalidCall("finite control points", Compose.cubicBezier, 0, math.huge, 1, 1)
	end)
	it("uses a cubic bezier in a tween without choosing a named curve", function()
		local world, value, to, dispose = owned(function(world, source)
			return world.runtime.tween(source, { seconds = 1, ease = Compose.cubicBezier(0.42, 0, 1, 1) })
		end, 0, true)
		to(1)
		world.host.step(0.5)
		world.settle()
		expect(value:peek()):toBeCloseTo(0.3153568125725393, 1e-7)
		expect(dispose()):toBe(0)
	end)
	it("pins both ends of every curve", function()
		for name, curve in Support.record(Compose.easing) do
			assert(type(name) == "string")
			for _, bound in { 0, 1 } do
				local value = curveValue(curve, bound)
				assert(math.abs(value - bound) <= 1e-9, `curve {name} is {value} at {bound}`)
			end
		end
	end)
	it("derives inOut from in, so the midpoint is exactly half", function()
		expect(Compose.easing.inOutQuad(0.5)):toBeCloseTo(0.5, 1e-9)
		expect(Compose.easing.inOutCubic(0.5)):toBeCloseTo(0.5, 1e-9)
	end)
	it("moves monotonically for the standard curves", function()
		local curves = Support.record(Compose.easing)
		for _, name in { "linear", "inQuad", "outQuad", "inOutQuad", "inSine", "outExpo" } do
			local previous = -math.huge
			for step = 0, 20 do
				local value = curveValue(curves[name], step / 20)
				assert(value >= previous - 1e-9, `curve {name} went backwards`)
				previous = value
			end
		end
	end)
end)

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
	it("animates a typed multi-component value through spring, tween and ramp", function()
		local target = Compose.cell(vector(0, 0))
		local world, motions, _, dispose = owned(function(world)
			local motion = world.runtime.motion(vectorCodec())
			local source = Support.readOf(target)
			return {
				spring = motion.spring(source, { period = 0.3 }),
				tween = motion.tween(source, { seconds = 0.5 }),
				ramp = motion.ramp(vector(0, 0)),
			}
		end)
		local spring, tween, ramp = motions.spring, motions.tween, motions.ramp
		target:set(vector(3, 4))
		ramp.retarget(vector(6, 8), 0.5)
		world.settle()
		expect(listeners(world)):toBe(1)
		stepFrames(world, 15)
		expect(tween:peek().x):toBeCloseTo(1.5, 1e-6)
		expect(ramp.value:peek().y):toBeCloseTo(4, 1e-6)
		stepFrames(world, 400)
		expect({ spring:peek().x, spring:peek().y, tween:peek().y, ramp.value:peek().x }):toEqual { 3, 4, 4, 6 }
		expect(listeners(world)):toBe(0)
		dispose()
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
