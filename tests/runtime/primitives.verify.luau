--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local TICK = 1 / 60

local function steps(list: { Compose.SequenceStep }): { Compose.SequenceStep }
	return list
end
local function advance(world: Support.World, dt: number, count: number)
	for _ = 1, count do
		world.host.step(dt)
	end
end
local function frames(world: Support.World): number
	return world.host.counts().frameListeners
end
local function disposeIdle(world: Support.World, owner: Compose.Owner)
	Compose.owner.dispose(owner)
	expect({ frames(world), world.host.liveSubscriptions() }):toEqual { 0, 0 }
end
local function own<O, T>(build: (O) -> T, options: O): (T, Compose.Owner)
	return Support.owned(function()
		return build(options)
	end)
end
local function always<T>(value: T): () -> T
	return function()
		return value
	end
end
local function variable<T>(value: T): ({ value: T }, (...unknown) -> T)
	local held = { value = value }
	return held, function(...: unknown): T
		return held.value
	end
end
local function recorder<T>(calls: { T }, call: T): () -> ()
	return function()
		table.insert(calls, call)
	end
end
local function scene(kind: string, property: string?, value: unknown)
	local world = Support.world()
	local node = world.host.makeNode(kind)
	if property ~= nil then
		world.host.poke(node, property, value)
	end
	return world, node, assert(world.host.adapter.observation)
end
local function observed(world: Support.World, node: Compose.Node, property: string, options: Compose.ObserveOptions?)
	return Support.owned(function()
		return world.runtime.observe(node, property, options)
	end)
end
local function readAll(owner: Compose.Owner, ...: Compose.ReadOnlyValue<unknown>)
	local values = { ... }
	Compose.owner.watch(owner, function(use)
		for _, value in values do
			use(value)
		end
	end)
end

describe("runtime primitives", function()
	it("keeps styled readables separate and requires their explicit host capability", function()
		local world, node, observation = scene("Frame", "Width", 10)
		local listener: (() -> ())? = nil
		local styled, readStyled = variable<<unknown>>(20)
		local released = 0
		local function observeStyled()
			return world.runtime.observe(node, "Width", { styled = true })
		end
		Compose.withRootOwner(function(owner)
			local function expectRefused(capability: string)
				expect(observeStyled):toThrow(capability)
				expect(Compose.owner.size(owner)):toBe(0)
			end
			expectRefused "readStyledProperty"
			observation.readStyledProperty = readStyled
			expectRefused "observeStyledProperty"
			observation.observeStyledProperty = function(_, _, notify)
				listener = notify
				return function()
					released += 1
				end
			end
			local raw, effective = world.runtime.observe(node, "Width"), observeStyled()
			expect(effective == raw):toBe(false)
			expect(observeStyled()):toBe(effective)
			expect({ raw:peek(), effective:peek() }):toEqual { 10, 20 }
			styled.value = nil
			assert(listener)()
			expect(effective:peek()):toBe(nil)
			expect(raw:peek()):toBe(10)
		end)
		expect({ released, world.host.liveSubscriptions() }):toEqual { 1, 0 }
	end)
	it("samples styled frame and polling observations through their selected reader", function()
		local world, node, observation = scene "Frame"
		local subscriptions, listeners: { () -> () } = 0, {}
		local width, readWidth = variable(10)
		observation.readStyledProperty = readWidth
		observation.observeStyledProperty = function(_, _, listener)
			table.insert(listeners, listener)
			subscriptions += 1
			return function()
				subscriptions -= 1
			end
		end
		local values, owner = Support.owned(function()
			return {
				world.runtime.observe(node, "Width", { styled = true, frame = true }),
				world.runtime.observe(node, "Width", { styled = true, frame = true, poll = true }),
			}
		end)
		width.value = 20
		for _, listener in listeners do
			listener()
		end
		expect(values[1]:peek()):toBe(10)
		world.host.step(0)
		expect({ values[1]:peek(), values[2]:peek() }):toEqual { 20, 20 }
		width.value = 30
		world.host.step(0)
		expect({ values[1]:peek(), values[2]:peek() }):toEqual { 20, 30 }
		Compose.owner.dispose(owner)
		expect({ subscriptions, frames(world) }):toEqual { 0, 0 }
	end)
	it("samples frame observations before publishing one coherent change", function()
		local world, node = scene("Frame", "Width", 0)
		world.host.poke(node, "Height", 0)
		local seen: { string } = {}
		local owner = Compose.createOwner(world.runtime.reactor)
		local width = Compose.withOwner(owner, function()
			local width = world.runtime.observe(node, "Width", { frame = true })
			local height = world.runtime.observe(node, "Height", { frame = true })
			expect(world.runtime.observe(node, "Width", { frame = true })):toBe(width)
			Compose.watch(function(use)
				table.insert(seen, `{use(width)}:{use(height)}`)
			end)
			return width
		end)
		table.clear(seen)
		world.host.poke(node, "Width", 10)
		world.host.poke(node, "Width", 20)
		world.host.poke(node, "Height", 30)
		expect({ width:peek(), frames(world) }):toEqual { 0, 1 }
		world.host.step(TICK)
		expect(seen):toEqual { "20:30" }
		expect(frames(world)):toBe(0)
		disposeIdle(world, owner)
	end)
	it("does not enter a property reader again when its read emits a notification", function()
		local world, node, observation = scene("Frame", "AbsolutePosition", 10)
		local value, owner = observed(world, node, "AbsolutePosition", { frame = true })
		local read, reads = observation.readProperty, 0
		observation.readProperty = function(target, property)
			reads += 1
			expect(reads):toBe(1)
			local current = read(target, property)
			world.host.poke(node, property, current)
			return current
		end
		world.host.poke(node, "AbsolutePosition", 20)
		expect(reads):toBe(0)
		world.host.step(TICK)
		expect({ reads, value:peek() }):toEqual { 1, 20 }
		reads = 0
		world.host.step(TICK)
		expect(value:peek()):toBe(20)
		disposeIdle(world, owner)
	end)
	it("stops polling after three unchanged frames and polls again after a notification", function()
		local world, node, observation = scene "Text"
		local displayed: unknown, reads = 10, 0
		observation.readProperty = function()
			reads += 1
			return displayed
		end
		local value, owner = observed(world, node, "Bounds", { frame = true, poll = true })
		advance(world, TICK, 4)
		expect(frames(world)):toBe(0)
		reads = 0
		displayed = 15
		world.host.step(TICK)
		expect({ reads, value:peek() }):toEqual { 0, 10 }
		world.host.poke(node, "Bounds", 20)
		for _, expected in { 20, 25 } do
			displayed = expected
			world.host.step(TICK)
			expect(value:peek()):toBe(expected)
		end
		advance(world, TICK, 3)
		expect(frames(world)):toBe(0)
		disposeIdle(world, owner)
	end)
	it("polls silent property changes once per frame until the last holder releases", function()
		local world, node, observation = scene "Text"
		local displayed, readDisplayed = variable<<unknown>>(10)
		observation.readProperty = readDisplayed
		local first, firstOwner = observed(world, node, "Bounds", { frame = true, poll = true })
		local second, secondOwner = observed(world, node, "Bounds", { frame = true, poll = true })
		expect(first):toBe(second)
		expect(world.host.liveSubscriptions()):toBe(1)
		displayed.value = 20
		world.host.step(TICK)
		expect(first:peek()):toBe(20)
		Compose.owner.dispose(firstOwner)
		displayed.value = nil
		world.host.step(TICK)
		expect(second:peek()):toBe(nil)
		disposeIdle(world, secondOwner)
	end)
	it("does not restart settled sampling for an equal restart key", function()
		local world, revision = Support.world(), Compose.cell(0)
		local value, owner = own(world.runtime.settled, {
			sample = always(1),
			restart = function(use: Compose.Use)
				return math.floor(use(revision) / 2)
			end,
		})
		advance(world, 0, 2)
		revision:set(1)
		expect({ value:peek(), frames(world) }):toEqual { true, 0 }
		revision:set(2)
		expect(value:peek()):toBe(false)
		Compose.owner.dispose(owner)
	end)
	it("unwinds failed acquisitions and starts no work without host capabilities", function()
		local world, node, observation = scene "Panel"
		local subscribe = observation.observeProperty
		observation.observeProperty = function(): () -> ()
			error "subscription refused"
		end
		Compose.withRootOwner(function(owner)
			Support.invalidCall("subscription refused", world.runtime.observe, node, "Size")
			expect(Compose.owner.size(owner)):toBe(0)
			observation.observeProperty = subscribe
			world.runtime.observe(node, "Size")
		end)
		expect(world.host.liveSubscriptions()):toBe(0)
		world.host.adapter.frames = nil
		Compose.withRootOwner(function(owner)
			local function expectRefused(build: unknown, options: unknown)
				Support.invalidCall("host.frames", build, options)
				expect(Compose.owner.size(owner)):toBe(0)
			end
			expectRefused(world.runtime.clock, nil)
			expectRefused(world.runtime.settled, { sample = always(0) })
			expectRefused(world.runtime.sequence, { steps = {} })
		end)
	end)
	it("uses ready time for optional settlement timeout", function()
		local world, samples = Support.world(), 0
		local ready, isReady = variable(true)
		local result, owner = own(world.runtime.settled, {
			sample = function()
				samples += 1
				return samples
			end,
			ready = isReady,
			timeout = 1,
		})
		world.host.step(0.5)
		ready.value = false
		world.host.step(10)
		ready.value = true
		world.host.step(0.5)
		expect(result:peek()):toBe(false)
		world.host.step(0.5)
		expect({ result:peek(), frames(world) }):toEqual { true, 0 }
		Compose.owner.dispose(owner)
	end)
	it(
		"orders nested parallel events, completes zero tweens, cancels callback failure and unwinds bad builds",
		function()
			local world, calls: { number } = Support.world(), {}
			Compose.withRootOwner(function(owner)
				world.runtime.sequence {
					steps = {
						{
							parallel = steps {
								{ wait = 2, onComplete = recorder(calls, 2) },
								{ steps = steps { { wait = 1 }, { run = recorder(calls, 1) } } },
							},
						},
						{
							tween = { seconds = 0 },
							sample = function(value)
								table.insert(calls, value + 2)
							end,
						},
					},
				}
				world.host.step(3)
				expect(calls):toEqual { 1, 2, 3 }
				local function fail(): ()
					error "callback failed"
				end
				local bad = world.runtime.sequence { autoplay = false, steps = { { run = fail } } }
				expect(bad.play):toThrow "callback failed"
				expect({ bad.running:peek(), frames(world) }):toEqual { false, 0 }
				local before = Compose.owner.size(owner)
				Support.invalidCall("finite nonnegative", world.runtime.sequence, { steps = { { wait = -1 } } })
				expect(Compose.owner.size(owner)):toBe(before)
			end)
		end
	)
	it("catches up absolute deadlines on resubscription and refuses invalid clock options", function()
		local world = Support.world()
		Compose.withRootOwner(function()
			local value, elapsed = world.runtime.clock { deadline = 1 }, world.runtime.clock { start = -1 }
			world.host.step(2)
			local reader = Compose.createOwner(world.runtime.reactor)
			readAll(reader, value, elapsed)
			expect({ value:peek(), elapsed:peek() }):toEqual { 0, 3 }
			Compose.owner.dispose(reader)
			expect(frames(world)):toBe(0)
			Support.invalidCall("duration must be finite", world.runtime.clock, { duration = -1 })
			Support.invalidCall("interval must be finite", world.runtime.clock, { interval = math.huge })
			Support.invalidCall("deadline must be finite", world.runtime.clock, { deadline = math.sqrt(-1) })
			Support.invalidCall("duration or deadline", world.runtime.clock, { duration = 1, deadline = 1 })
		end)
	end)
	it("shares one property signal until the last holder releases it", function()
		local world, node = scene("Frame", "AbsoluteSize", 10)
		local first, firstOwner = observed(world, node, "AbsoluteSize")
		local second, secondOwner = observed(world, node, "AbsoluteSize")
		expect(first):toBe(second)
		Compose.withOwner(firstOwner, function()
			for _ = 1, 98 do
				expect(world.runtime.observe(node, "AbsoluteSize")):toBe(first)
			end
		end)
		expect({ world.host.liveSubscriptions(), frames(world) }):toEqual { 1, 0 }
		world.host.poke(node, "AbsoluteSize", 20)
		expect(first:peek()):toBe(20)
		Compose.owner.dispose(firstOwner)
		world.host.poke(node, "AbsoluteSize", nil)
		expect(second:peek()):toBe(nil)
		expect(world.host.liveSubscriptions()):toBe(1)
		Compose.owner.dispose(secondOwner)
		expect({ world.host.liveSubscriptions(), world.host.isAlive(node) }):toEqual { 0, true }
	end)
	it("unwinds observation and keeps different properties independent", function()
		local world, node = scene "Frame"
		Support.invalidCall("abort observation", Compose.withRootOwner, function()
			world.runtime.observe(node, "Size")
			world.runtime.observe(node, "Position")
			expect(world.host.liveSubscriptions()):toBe(2)
			error "abort observation"
		end)
		expect(world.host.liveSubscriptions()):toBe(0)
	end)
	it("settles only after equal ready samples and restarts without retaining idle frames", function()
		local world, restart = Support.world(), Compose.cell(0)
		local sample, readSample = variable(0)
		local ready, isReady = variable(false)
		local value, owner =
			own(world.runtime.settled, { sample = readSample, ready = isReady, restart = restart, frames = 2 })
		world.host.step(1)
		expect(value:peek()):toBe(false)
		ready.value = true
		world.host.step(1)
		sample.value = 1
		world.host.step(1)
		expect(value:peek()):toBe(false)
		world.host.step(1)
		expect({ value:peek(), frames(world) }):toEqual { true, 0 }
		restart:set(1)
		expect({ value:peek(), frames(world) }):toEqual { false, 1 }
		disposeIdle(world, owner)
	end)
	it("settles nil snapshots and custom equality and rejects invalid frame counts", function()
		local world = Support.world()
		Compose.withRootOwner(function()
			local value = world.runtime.settled { sample = always<<unknown>>(nil) }
			local tables = world.runtime.settled {
				sample = function()
					return { x = 1 }
				end,
				equals = function(left: { x: number }, right: { x: number })
					return left.x == right.x
				end,
			}
			advance(world, 0, 2)
			expect({ value:peek(), tables:peek() }):toEqual { true, true }
			Support.invalidCall("positive integer", world.runtime.settled, { sample = always(0), frames = 0 })
		end)
	end)
	it("pauses an unobserved clock and limits publishes without losing elapsed time", function()
		local world = Support.world()
		local value, owner = own(world.runtime.clock, { interval = 1 })
		world.host.step(10)
		expect({ value:peek(), frames(world) }):toEqual { 0, 0 }
		local reader = Compose.createOwner(world.runtime.reactor)
		local seen = Spec.track(reader, Support.readOf(value))
		advance(world, 0.25, 3)
		expect(#seen):toBe(1)
		world.host.step(0.25)
		expect({ value:peek(), #seen }):toEqual { 1, 2 }
		Compose.owner.dispose(reader)
		expect(frames(world)):toBe(0)
		world.host.step(10)
		local resumed = Compose.createOwner(world.runtime.reactor)
		readAll(resumed, value)
		world.host.step(1)
		expect(value:peek()):toBe(2)
		disposeIdle(world, owner)
		Compose.owner.dispose(resumed)
	end)
	it("publishes a stepped clock only when it crosses a step boundary", function()
		local world = Support.world()
		local publications = Compose.withRootOwner(function(owner)
			local seen = Spec.track(owner, Support.readOf(world.runtime.clock { deadline = 2.5, step = 1 }))
			advance(world, 0.25, 10)
			return seen
		end)
		expect(publications):toEqual { 2.5, 1.75, 0.75, 0 }
		Compose.withRootOwner(function()
			Support.invalidCall("exclusive of interval", world.runtime.clock, { step = 1, interval = 1 })
		end)
	end)
	it("counts down durations and absolute deadlines and stops at zero", function()
		local world = Support.world()
		Compose.withRootOwner(function(owner)
			local duration = world.runtime.clock { duration = 1, interval = 10 }
			local deadline = world.runtime.clock { deadline = 2 }
			readAll(owner, duration, deadline)
			expect(frames(world)):toBe(1)
			world.host.step(1)
			expect(duration:peek()):toBe(0)
			world.host.step(2)
			expect({ deadline:peek(), frames(world) }):toEqual { 0, 0 }
		end, world.runtime.reactor)
	end)
	it("shares frames across motion, timelines, scheduler, settled and clocks", function()
		local world = Support.world()
		Compose.withRootOwner(function(owner)
			local target = Compose.cell(0)
			world.runtime.tween(Support.readOf(target))
			target:set(1)
			world.runtime.timeline()
			world.runtime.scheduler().after(1, function() end)
			world.runtime.sequence { steps = { { wait = 1 } } }
			world.runtime.mount(function()
				return world.create "Frame" {
					Compose.MountBudget {
						from = Compose.cell { 1, 2 },
						mountsPerFrame = 1,
						render = function()
							return world.create "Frame" {}
						end,
					},
				}
			end, world.root)
			world.runtime.settled { sample = always(0) }
			readAll(owner, world.runtime.clock())
			expect(frames(world)):toBe(1)
		end, world.runtime.reactor)
		expect(frames(world)):toBe(0)
	end)
	it("sequences waits, callbacks, eased samples and parallel timelines across a large frame", function()
		local world, calls: { string }, progress = Support.world(), {}, 0
		local function sample(value: number)
			progress = value
		end

		local sequence, owner = own(world.runtime.sequence, {
			steps = steps {
				{ wait = 0.5 },
				{ run = recorder(calls, "start") },
				{
					parallel = steps {
						{ tween = { seconds = 1, ease = Compose.easing.inQuad }, sample = sample },
						{
							timeline = { duration = 0.5, repeats = 2, direction = "alternate" },
							sample = function() end,
						},
					},
				},
				{ run = recorder(calls, "end") },
			},
		})
		world.host.step(1)
		expect({ progress, #calls }):toEqual { 0.25, 1 }
		world.host.step(2)
		expect({ progress, calls[2], sequence.completed:peek(), frames(world) }):toEqual { 1, "end", true, 0 }
		Compose.owner.dispose(owner)
	end)
	it("cancels sequences reentrantly and collapses reduced motion in order", function()
		local world, reduced = Support.world(), Compose.cell(false)
		local calls: { string } = {}
		local sequence, owner = own(world.runtime.sequence, {
			reducedMotion = reduced,
			autoplay = false,
			steps = steps { { wait = 1 }, { run = recorder(calls, "run") }, { wait = 1 } },
		})
		expect(frames(world)):toBe(0)
		sequence.play()
		reduced:set(true)
		expect({ #calls, sequence.completed:peek(), frames(world) }):toEqual { 1, true, 0 }
		sequence.play()
		expect(#calls):toBe(2)
		Compose.owner.dispose(owner)
		local root = Compose.createOwner(world.runtime.reactor)
		local function disposeRoot()
			Compose.owner.dispose(root)
		end

		Compose.withOwner(root, function()
			world.runtime.sequence { steps = { { run = disposeRoot }, { run = recorder(calls, "after disposal") } } }
		end)
		expect({ #calls, frames(world) }):toEqual { 2, 0 }
	end)
end)

return nil
