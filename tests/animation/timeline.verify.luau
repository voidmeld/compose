--!strict

local Compose = require "../../src/core"
local Types = require "../../src/core/types"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FRAME = 1 / 60

type Options = Types.TimelineOptions

local function hitch(world: Support.World, seconds: number)
	world.host.step(seconds)
	world.settle()
end

local function during(name: string, body: (Support.World, (Options) -> Types.Timeline) -> ())
	it(name, function()
		local world = Support.world()
		local dispose = world.runtime.mount(function()
			body(world, world.runtime.timeline)
			return world.create "Frame" {}
		end, world.root)
		dispose()
	end)
end

local function expectRefused(options: Options)
	local world = Support.world()
	Support.invalidCall("animation/timeline-option", world.runtime.mount, function()
		world.runtime.timeline(options)
		return world.create "Frame" {}
	end, world.root)
end

local function expectState(timeline: Types.Timeline, progress: number, moving: boolean, completed: boolean)
	expect({ timeline.progress:peek(), timeline.moving:peek(), timeline.completed:peek() }):toEqual {
		progress,
		moving,
		completed,
	}
end

describe("timeline", function()
	during("advances progress from zero to one over its duration", function(world, start)
		local before = Support.listeners(world)
		local timeline = start { duration = 0.5 }
		expectState(timeline, 0, true, false)
		expect(Support.listeners(world) > before):toBe(true)
		Support.stepSeconds(world, 0.25)
		expect(timeline.progress:peek()):toBeCloseTo(0.5, 0.05)
		Support.stepSeconds(world, 0.3)
		expectState(timeline, 1, false, true)
		expect(Support.listeners(world)):toBe(before)
	end)
	during("waits out its delay before any progress", function(world, start)
		local timeline = start { duration = 0.2, delay = 0.2 }
		Support.stepSeconds(world, 0.15)
		expect(timeline.progress:peek()):toBe(0)
		Support.stepSeconds(world, 0.15)
		expect(timeline.progress:peek() > 0):toBe(true)
	end)
	during("repeats, and alternates when asked", function(world, start)
		local normal = start { duration = 0.1, repeats = 2 }
		Support.stepSeconds(world, 0.15)
		expect(normal.progress:peek()):toBeCloseTo(0.5, 0.1)
		expect(normal.completed:peek()):toBe(false)
		local alternating = start { duration = 0.1, repeats = 2, direction = "alternate" }
		Support.stepSeconds(world, 0.15)
		expect(alternating.progress:peek()):toBeCloseTo(0.5, 0.1)
		Support.stepSeconds(world, 0.1)
		expectState(alternating, 0, false, true)
	end)
	during("pauses and resumes without losing its place", function(world, start)
		local timeline = start { duration = 1 }
		Support.stepSeconds(world, 0.3)
		local held = timeline.progress:peek()
		timeline:pause()
		expect(timeline.moving:peek()):toBe(false)
		Support.stepSeconds(world, 0.3)
		expect(timeline.progress:peek()):toBe(held)
		timeline:play()
		Support.stepSeconds(world, 0.2)
		expect(timeline.progress:peek() > held):toBe(true)
	end)
	during("seeks to an exact time", function(_, start)
		local timeline = start { duration = 2, autoplay = false }
		expect(timeline.moving:peek()):toBe(false)
		timeline:seek(0.5)
		expect(timeline.progress:peek()):toBe(0.25)
		timeline:seek(2)
		expectState(timeline, 1, false, true)
	end)
	during("scales time", function(world, start)
		local fast = start { duration = 1, scale = 2 }
		Support.stepSeconds(world, 0.25)
		expect(fast.progress:peek()):toBeCloseTo(0.5, 0.05)
	end)
	it("costs one frame subscription however many properties read it", function()
		local world = Support.world()
		local runs = 0
		local before = Support.listeners(world)
		local dispose = world.runtime.mount(function()
			local timeline = world.runtime.timeline { duration = 1 }
			local children = table.create(50)
			for index = 1, 50 do
				local function alpha(use: Compose.Use): number
					runs += 1
					return math.clamp(use(timeline.progress) - index * 0.01, 0, 1)
				end
				children[index] = world.create "Label" { Alpha = alpha }
			end
			return (world.create "Frame")(children)
		end, world.root)
		expect(Support.listeners(world)):toBe(before + 1)
		runs = 0
		hitch(world, FRAME)
		expect(runs):toBe(50)
		dispose()
		expect(Support.listeners(world)):toBe(before)
	end)
	during("publishes one coherent state per frame", function(world, start)
		local timeline = start { duration = 0.1 }
		local seen: { { progress: number, completed: boolean } } = {}
		world.runtime:watch(function(use: Compose.Use)
			table.insert(seen, { progress = use(timeline.progress), completed = use(timeline.completed) })
		end)
		Support.stepSeconds(world, 0.2)
		expect(timeline.completed:peek()):toBe(true)
		for _, state in seen do
			expect(state.progress ~= 1 or state.completed):toBe(true)
		end
	end)
	during("distinguishes pause, play and restart", function(world, start)
		local timeline = start { duration = 0.1 }
		Support.stepSeconds(world, 0.2)
		expect(timeline.completed:peek()):toBe(true)
		timeline:play()
		expectState(timeline, 1, false, true)
		timeline:restart()
		expectState(timeline, 0, true, false)
		Support.stepSeconds(world, 0.05)
		local held = timeline.progress:peek()
		timeline:pause()
		expectState(timeline, held, false, false)
	end)
	during("un-completes when seeking back from the end", function(_, start)
		local timeline = start { duration = 1, autoplay = false }
		timeline:seek(2)
		expect(timeline.completed:peek()):toBe(true)
		timeline:seek(0.5)
		expectState(timeline, 0.5, false, false)
	end)
	during("seeks before the delay, across runs, and past the end", function(_, start)
		local timeline = start { duration = 1, delay = 0.5, repeats = 3, autoplay = false }
		for _, sought in { { -1, 0 }, { 1.5, 0.5 }, { 2, 0 } } do
			timeline:seek(sought[1])
			expect(timeline.progress:peek()):toBe(sought[2])
		end
		timeline:seek(100)
		expectState(timeline, 1, false, true)
	end)
	during("ends a fractional run part way through its curve", function(_, start)
		local function expectEnd(repeats: number, direction: "alternate" | "normal" | nil, progress: number)
			local timeline = start { duration = 1, repeats = repeats, direction = direction, autoplay = false }
			timeline:seek(100)
			expect(timeline.completed:peek()):toBe(true)
			expect(timeline.progress:peek()):toBeCloseTo(progress, 1e-9)
		end
		expectEnd(1.5, nil, 0.5)
		expectEnd(2.25, nil, 0.25)
		expectEnd(2.25, "alternate", 0.25)
		expectEnd(1.5, "alternate", 0.5)
	end)
	during("advances through a hitch rather than clamping or snapping", function(world, start)
		local timeline = start { duration = 0.1, repeats = 3 }
		hitch(world, 0.25)
		expect(timeline.completed:peek()):toBe(false)
		expect(timeline.progress:peek()):toBeCloseTo(0.5, 0.01)
		hitch(world, 10)
		expectState(timeline, 1, false, true)
	end)
	during("changes its scale in place, without rebuilding anything", function(world, start)
		local timeline = start { duration = 1 }
		Support.stepSeconds(world, 0.1)
		local slow = timeline.progress:peek()
		timeline:setScale(10)
		Support.stepSeconds(world, 0.1)
		expect(timeline.progress:peek() - slow > 0.5):toBe(true)
	end)
	it("refuses a scale that is not a scale", function()
		for _, bad in { 0, -1, 0 / 0, math.huge } do
			expectRefused { scale = bad }
		end
	end)
	it("refuses a duration that is not a duration", function()
		expectRefused { duration = 0 }
	end)
end)

return nil
