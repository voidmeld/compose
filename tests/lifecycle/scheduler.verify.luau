--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local FRAME = 1 / 60

local function step(world: Support.World, seconds: number)
	for _ = 1, math.round(seconds / FRAME) do
		world.host.step(FRAME)
	end
	world.settle()
end

local function withScheduler(fn: (Support.World, Compose.Scheduler, Compose.Owner) -> ())
	local world = Support.world()
	local owner = Compose.createOwner(world.runtime.reactor)
	local scheduler = Compose.withOwner(owner, function()
		return world.runtime.scheduler()
	end)
	fn(world, scheduler, owner)
	if not Compose.owner.isDisposed(owner) then
		Compose.owner.dispose(owner)
	end
end

describe("owner scheduler", function()
	it("runs a task once after its delay and holds no frame listener while idle", function()
		withScheduler(function(world, scheduler)
			local ran = 0
			expect(world.host.counts().frameListeners):toBe(0)
			scheduler.after(0.2, function()
				ran += 1
			end)
			expect({ scheduler.pending(), world.host.counts().frameListeners }):toEqual { 1, 1 }
			step(world, 0.1)
			expect(ran):toBe(0)
			step(world, 0.2)
			expect(ran):toBe(1)
			step(world, 0.5)
			expect({ ran, scheduler.pending(), world.host.counts().frameListeners }):toEqual { 1, 0, 0 }
		end)
	end)

	it("runs a zero delay on the next frame, not inside the call", function()
		withScheduler(function(world, scheduler)
			local ran = false
			scheduler.after(0, function()
				ran = true
			end)
			expect(ran):toBe(false)
			step(world, FRAME)
			expect(ran):toBe(true)
		end)
	end)

	it("runs due tasks in delay order, then scheduling order", function()
		withScheduler(function(world, scheduler)
			local order: { string } = {}
			local function push(tag: string)
				return function()
					table.insert(order, tag)
				end
			end
			scheduler.after(0.1, push "late")
			scheduler.after(0.05, push "first")
			scheduler.after(0.05, push "second")
			step(world, 0.2)
			expect(order):toEqual { "first", "second", "late" }
		end)
	end)

	it("cancels one task and reports whether it was still pending", function()
		withScheduler(function(world, scheduler)
			local ran = 0
			local cancel = scheduler.after(0.1, function()
				ran += 1
			end)
			expect({ cancel(), cancel(), scheduler.pending(), world.host.counts().frameListeners }):toEqual {
				true,
				false,
				0,
				0,
			}
			step(world, 0.3)
			expect(ran):toBe(0)
			local fired = scheduler.after(0.01, function() end)
			step(world, 0.1)
			expect(fired()):toBe(false)
		end)
	end)

	it("replaces earlier work scheduled under the same key", function()
		withScheduler(function(world, scheduler)
			local ran: { string } = {}
			local function push(tag: string)
				return function()
					table.insert(ran, tag)
				end
			end
			scheduler.replace("appearance", 0.1, push "old")
			step(world, 0.05)
			scheduler.replace("appearance", 0.1, push "new")
			scheduler.replace("other", 0.1, push "other")
			expect(scheduler.pending()):toBe(2)
			step(world, 0.2)
			expect(ran):toEqual { "new", "other" }
		end)
	end)

	it("cancels by key and refuses a nil key", function()
		withScheduler(function(world, scheduler)
			local ran = 0
			scheduler.replace("a", 0.1, function()
				ran += 1
			end)
			expect({ scheduler.cancel "a", scheduler.cancel "a", scheduler.cancel "missing" }):toEqual {
				true,
				false,
				false,
			}
			step(world, 0.3)
			expect(ran):toBe(0)
			expect(function()
				scheduler.replace(nil, 0.1, function() end)
			end):toThrow "scheduler/invalid-key"
		end)
	end)

	it("clears every pending task without ending the scheduler", function()
		withScheduler(function(world, scheduler)
			local ran = 0
			local function bump()
				ran += 1
			end
			scheduler.after(0.1, bump)
			scheduler.replace("k", 0.1, bump)
			scheduler.clear()
			expect(scheduler.pending()):toBe(0)
			step(world, 0.3)
			expect(ran):toBe(0)
			scheduler.after(0.05, bump)
			step(world, 0.2)
			expect(ran):toBe(1)
		end)
	end)

	it("releases every task and the frame listener when the owner is disposed", function()
		withScheduler(function(world, scheduler, owner)
			local ran = 0
			local function bump()
				ran += 1
			end
			scheduler.after(0.1, bump)
			scheduler.replace("k", 0.1, bump)
			Compose.owner.dispose(owner)
			expect({ scheduler.pending(), world.host.counts().frameListeners }):toEqual { 0, 0 }
			step(world, 0.3)
			expect(ran):toBe(0)
			local late = scheduler.after(0.1, bump)
			expect({ late(), scheduler.pending() }):toEqual { false, 0 }
			step(world, 0.3)
			expect(ran):toBe(0)
		end)
	end)

	it("disposes only its own scope and leaves the parent usable", function()
		withScheduler(function(world, scheduler, owner)
			local ran = 0
			scheduler.after(0.1, function()
				ran += 1
			end)
			scheduler.dispose()
			scheduler.dispose()
			step(world, 0.3)
			expect({ ran, Compose.owner.isDisposed(owner) }):toEqual { 0, false }
		end)
	end)

	it("takes an explicit owner and refuses a missing one", function()
		local world = Support.world()
		local owner = Compose.createOwner(world.runtime.reactor)
		local scheduler, ran = world.runtime.scheduler(owner), 0
		scheduler.after(0.05, function()
			ran += 1
		end)
		step(world, 0.1)
		expect(ran):toBe(1)
		Compose.owner.dispose(owner)
		expect(function()
			world.runtime.scheduler()
		end):toThrow "owner/no-active-owner"
		expect(function()
			Support.invoke(world.runtime.scheduler, {})
		end):toThrow "scheduler/invalid-owner"
	end)

	it("refuses bad delays and bodies without scheduling", function()
		withScheduler(function(world, scheduler)
			for _, bad in { -1, math.huge - math.huge, math.huge, "1" } do
				expect(function()
					Support.invoke(scheduler.after, bad, function() end)
				end):toThrow "scheduler/invalid-delay"
			end
			expect(function()
				Support.invoke(scheduler.after, 0.1, nil)
			end):toThrow "scheduler/invalid-body"
			expect({ scheduler.pending(), world.host.counts().frameListeners }):toEqual { 0, 0 }
		end)
	end)

	it("runs a body with the scheduler's scope active so its resources end with the owner", function()
		local released = 0
		withScheduler(function(world, scheduler)
			scheduler.after(0.05, function()
				Compose.cleanup(function()
					released += 1
				end)
			end)
			step(world, 0.1)
			expect(released):toBe(0)
		end)
		expect(released):toBe(1)
	end)

	it("lets a body schedule more work, including a zero delay, without spinning", function()
		withScheduler(function(world, scheduler)
			local ticks = 0
			local function again()
				ticks += 1
				if ticks < 5 then
					scheduler.after(0, again)
				end
			end
			scheduler.after(0, again)
			step(world, FRAME)
			expect(ticks):toBe(1)
			step(world, FRAME * 4)
			expect(ticks):toBe(5)
			step(world, FRAME * 4)
			expect({ ticks, world.host.counts().frameListeners }):toEqual { 5, 0 }
		end)
	end)

	it("lets a body replace its own key and keeps only the replacement", function()
		withScheduler(function(world, scheduler)
			local runs = 0
			local function body()
				runs += 1
				if runs < 3 then
					scheduler.replace("loop", 0.05, body)
				end
			end
			scheduler.replace("loop", 0.05, body)
			step(world, 0.5)
			expect({ runs, scheduler.pending() }):toEqual { 3, 0 }
		end)
	end)

	it("skips a due sibling cancelled by an earlier task in the same frame", function()
		withScheduler(function(world, scheduler)
			local ran: { string } = {}
			local second: { cancel: (() -> boolean)? } = {}
			scheduler.after(0.05, function()
				table.insert(ran, "first")
				local cancel = second.cancel
				if cancel ~= nil then
					cancel()
				end
			end)
			second.cancel = scheduler.after(0.05, function()
				table.insert(ran, "second")
			end)
			step(world, 0.1)
			expect(ran):toEqual { "first" }
		end)
	end)

	it("stops remaining due tasks when a body disposes the scheduler during the run", function()
		withScheduler(function(world, scheduler)
			local ran: { string } = {}
			scheduler.after(0.05, function()
				table.insert(ran, "first")
				scheduler.dispose()
			end)
			scheduler.after(0.05, function()
				table.insert(ran, "second")
			end)
			step(world, 0.1)
			expect(ran):toEqual { "first" }
			expect({ scheduler.pending(), world.host.counts().frameListeners }):toEqual { 0, 0 }
		end)
	end)

	it("runs sibling tasks and releases its state when a task throws", function()
		withScheduler(function(world, scheduler)
			local ran: { string } = {}
			local function push(tag: string)
				return function()
					table.insert(ran, tag)
				end
			end
			scheduler.after(0.05, push "before")
			scheduler.after(0.05, function()
				error("task failed", 0)
			end)
			scheduler.after(0.05, push "after")
			scheduler.after(0.5, push "later")
			expect(function()
				step(world, 0.1)
			end):toThrow "task failed"
			expect(ran):toEqual { "before", "after" }
			expect(scheduler.pending()):toBe(1)
			step(world, 0.5)
			expect(ran):toEqual { "before", "after", "later" }
			expect(world.host.counts().frameListeners):toBe(0)
		end)
	end)

	it("summarises several failing tasks and still runs the rest", function()
		withScheduler(function(world, scheduler)
			local ran = 0
			for _, msg in { "one", "two" } do
				scheduler.after(0.05, function()
					error(msg, 0)
				end)
			end
			scheduler.after(0.05, function()
				ran += 1
			end)
			expect(function()
				step(world, 0.1)
			end):toThrow "2 errors"
			expect({ ran, scheduler.pending() }):toEqual { 1, 0 }
		end)
	end)

	it("keeps working after a failed task", function()
		withScheduler(function(world, scheduler)
			scheduler.after(0.05, function()
				error("boom", 0)
			end)
			pcall(step, world, 0.1)
			local ran = false
			scheduler.after(0.05, function()
				ran = true
			end)
			step(world, 0.1)
			expect(ran):toBe(true)
		end)
	end)

	it("refuses a host without frames", function()
		local world = Support.world()
		local owner = Compose.createOwner(world.runtime.reactor)
		local frames = world.host.adapter.frames
		world.host.adapter.frames = nil
		local ok = pcall(Compose.withOwner, owner, function()
			world.runtime.scheduler()
		end)
		world.host.adapter.frames = frames
		expect({ ok, Compose.owner.size(owner) }):toEqual { false, 0 }
		Compose.owner.dispose(owner)
	end)
end)

return nil
