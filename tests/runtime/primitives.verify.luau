--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local advance, frames = Support.advance, Support.listeners
local disposeIdle, variable = Spec.disposeIdle, Spec.variable

local function steps(list: { Compose.SequenceStep }): { Compose.SequenceStep }
	return list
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
local function recorder<T>(calls: { T }, call: T): () -> ()
	return function()
		table.insert(calls, call)
	end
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
