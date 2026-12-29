--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local FRAME = 1 / 60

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
			local ran, run = Support.tally()
			expect(Support.listeners(world)):toBe(0)
			scheduler.after(0.2, run)
			expect({ scheduler.pending(), Support.listeners(world) }):toEqual { 1, 1 }
			Support.stepSeconds(world, 0.1)
			expect(ran.count):toBe(0)
			Support.stepSeconds(world, 0.2)
			expect(ran.count):toBe(1)
			Support.stepSeconds(world, 0.5)
			expect({ ran.count, scheduler.pending(), Support.listeners(world) }):toEqual { 1, 0, 0 }
		end)
	end)

	it("runs a zero delay on the next frame, not inside the call", function()
		withScheduler(function(world, scheduler)
			local ran = false
			scheduler.after(0, function()
				ran = true
			end)
			expect(ran):toBe(false)
			Support.stepSeconds(world, FRAME)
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
			Support.stepSeconds(world, 0.2)
			expect(order):toEqual { "first", "second", "late" }
		end)
	end)

	it("cancels one task and reports whether it was still pending", function()
		withScheduler(function(world, scheduler)
			local ran, run = Support.tally()
			local cancel = scheduler.after(0.1, run)
			expect({ cancel(), cancel(), scheduler.pending(), Support.listeners(world) }):toEqual {
				true,
				false,
				0,
				0,
			}
			Support.stepSeconds(world, 0.3)
			expect(ran.count):toBe(0)
			local fired = scheduler.after(0.01, function() end)
			Support.stepSeconds(world, 0.1)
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
			Support.stepSeconds(world, 0.05)
			scheduler.replace("appearance", 0.1, push "new")
			scheduler.replace("other", 0.1, push "other")
			expect(scheduler.pending()):toBe(2)
			Support.stepSeconds(world, 0.2)
			expect(ran):toEqual { "new", "other" }
		end)
	end)

	it("cancels by key and refuses a nil key", function()
		withScheduler(function(world, scheduler)
			local ran, run = Support.tally()
			scheduler.replace("a", 0.1, run)
			expect({ scheduler.cancel "a", scheduler.cancel "a", scheduler.cancel "missing" }):toEqual {
				true,
				false,
				false,
			}
			Support.stepSeconds(world, 0.3)
			expect(ran.count):toBe(0)
			expect(function()
				scheduler.replace(nil, 0.1, function() end)
			end):toThrow "scheduler/invalid-key"
		end)
	end)

	it("clears every pending task without ending the scheduler", function()
		withScheduler(function(world, scheduler)
			local ran, run = Support.tally()
			scheduler.after(0.1, run)
			scheduler.replace("k", 0.1, run)
			scheduler.clear()
			expect(scheduler.pending()):toBe(0)
			Support.stepSeconds(world, 0.3)
			expect(ran.count):toBe(0)
			scheduler.after(0.05, run)
			Support.stepSeconds(world, 0.2)
			expect(ran.count):toBe(1)
		end)
	end)

	it("releases every task and the frame listener when the owner is disposed", function()
		withScheduler(function(world, scheduler, owner)
			local ran, run = Support.tally()
			scheduler.after(0.1, run)
			scheduler.replace("k", 0.1, run)
			Compose.owner.dispose(owner)
			expect({ scheduler.pending(), Support.listeners(world) }):toEqual { 0, 0 }
			Support.stepSeconds(world, 0.3)
			expect(ran.count):toBe(0)
			local late = scheduler.after(0.1, run)
			expect({ late(), scheduler.pending() }):toEqual { false, 0 }
			Support.stepSeconds(world, 0.3)
			expect(ran.count):toBe(0)
		end)
	end)

	it("disposes only its own scope and leaves the parent usable", function()
		withScheduler(function(world, scheduler, owner)
			local ran, run = Support.tally()
			scheduler.after(0.1, run)
			scheduler.dispose()
			scheduler.dispose()
			Support.stepSeconds(world, 0.3)
			expect({ ran.count, Compose.owner.isDisposed(owner) }):toEqual { 0, false }
		end)
	end)

	it("takes an explicit owner and refuses a missing one", function()
		local world = Support.world()
		local owner = Compose.createOwner(world.runtime.reactor)
		local scheduler, ran = world.runtime.scheduler(owner), 0
		scheduler.after(0.05, function()
			ran += 1
		end)
		Support.stepSeconds(world, 0.1)
		expect(ran):toBe(1)
		Compose.owner.dispose(owner)
		Support.invalidCall("owner/no-active-owner", world.runtime.scheduler)
		Support.invalidCall("scheduler/invalid-owner", world.runtime.scheduler, {})
	end)

	it("refuses bad delays and bodies without scheduling", function()
		withScheduler(function(world, scheduler)
			for _, bad in { -1, math.huge - math.huge, math.huge, "1" } do
				Support.invalidCall("scheduler/invalid-delay", scheduler.after, bad, function() end)
			end
			Support.invalidCall("scheduler/invalid-body", scheduler.after, 0.1, nil)
			expect({ scheduler.pending(), Support.listeners(world) }):toEqual { 0, 0 }
		end)
	end)

	it("runs a body with the scheduler's scope active so its resources end with the owner", function()
		local released, release = Support.tally()
		withScheduler(function(world, scheduler)
			scheduler.after(0.05, function()
				Compose.cleanup(release)
			end)
			Support.stepSeconds(world, 0.1)
			expect(released.count):toBe(0)
		end)
		expect(released.count):toBe(1)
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
			Support.stepSeconds(world, FRAME)
			expect(ticks):toBe(1)
			Support.stepSeconds(world, FRAME * 4)
			expect(ticks):toBe(5)
			Support.stepSeconds(world, FRAME * 4)
			expect({ ticks, Support.listeners(world) }):toEqual { 5, 0 }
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
			Support.stepSeconds(world, 0.5)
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
			Support.stepSeconds(world, 0.1)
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
			Support.stepSeconds(world, 0.1)
			expect(ran):toEqual { "first" }
			expect({ scheduler.pending(), Support.listeners(world) }):toEqual { 0, 0 }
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
			Support.invalidCall("task failed", Support.stepSeconds, world, 0.1)
			expect(ran):toEqual { "before", "after" }
			expect(scheduler.pending()):toBe(1)
			Support.stepSeconds(world, 0.5)
			expect(ran):toEqual { "before", "after", "later" }
			expect(Support.listeners(world)):toBe(0)
		end)
	end)

	it("summarises several failing tasks and still runs the rest", function()
		withScheduler(function(world, scheduler)
			local ran, run = Support.tally()
			for _, msg in { "one", "two" } do
				scheduler.after(0.05, function()
					error(msg, 0)
				end)
			end
			scheduler.after(0.05, run)
			Support.invalidCall("2 errors", Support.stepSeconds, world, 0.1)
			expect({ ran.count, scheduler.pending() }):toEqual { 1, 0 }
		end)
	end)

	it("keeps working after a failed task", function()
		withScheduler(function(world, scheduler)
			scheduler.after(0.05, function()
				error("boom", 0)
			end)
			pcall(Support.stepSeconds, world, 0.1)
			local ran = false
			scheduler.after(0.05, function()
				ran = true
			end)
			Support.stepSeconds(world, 0.1)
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
