--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, domainIt, expectAfter, track = Compose.cell, Spec.domainIt, Spec.expectAfter, Spec.track
local expectThrow, readOf = Support.invalidCall, Support.readOf

local function keepPrevious(previous: number, _event: number): number
	return previous
end
local function positiveSum(previous: number, event: number): number
	if event < 0 then
		error("negative event", 0)
	end
	return previous + event
end
local function accumulate(
	owner: Compose.Owner,
	from: Compose.ReadOnlyValue<number>,
	reduce: (number, number) -> number
): (Compose.ReadOnlyValue<number>, () -> number)
	local reduces = 0
	local total = Compose.withOwner(owner, function()
		return Compose.accumulator {
			from = from,
			reduce = function(previous: number, event: number): number
				reduces += 1
				return reduce(previous, event)
			end,
			initial = 0,
		}
	end)
	return total, function(): number
		return reduces
	end
end

describe("accumulators", function()
	it("refuses to run with no owner", function()
		expect(function()
			Compose.accumulator { from = cell(0), reduce = keepPrevious, initial = 0 }
		end):toThrow "owner"
	end)
	local function refuses(name: string, message: string, options: { [string]: unknown })
		domainIt(name, function(_, owner)
			expectThrow(message, Compose.withOwner, owner, function()
				Support.invoke(Compose.accumulator, options)
			end)
		end)
	end
	refuses(
		"refuses a source it cannot subscribe to",
		"cell or a formula",
		{ from = { latest = 1 }, reduce = keepPrevious, initial = 0 }
	)
	refuses("refuses a reduce it cannot call", "reduce", { from = cell(0), reduce = 5, initial = 0 })
	refuses("refuses an option it does not have", "option", { from = cell(0), reduce = keepPrevious, reducer = true })
	domainIt("is eager: the mount-time value of the source is the first event", function(_, owner)
		local total, reduces = accumulate(owner, cell(5), positiveSum)
		expect({ reduces(), total:peek() }):toEqual { 1, 5 }
	end)
	domainIt("reduces each change in write order, exactly once each", function(_, owner)
		local events, order: { number }, initial: { number } = cell(0), {}, {}
		local log = Compose.withOwner(owner, function()
			return Compose.accumulator {
				from = events,
				reduce = function(previous: { number }, event: number): { number }
					table.insert(order, event)
					local merged = table.clone(previous)
					table.insert(merged, event)
					return merged
				end,
				initial = initial,
			}
		end)
		for event = 1, 3 do
			events:set(event)
		end
		expect({ order, log:peek() }):toEqual { { 0, 1, 2, 3 }, { 0, 1, 2, 3 } }
	end)
	domainIt("coalesces writes inside one batch, because a cell is a value, not a queue", function(reactor, owner)
		local events = cell(0)
		local total, reduces = accumulate(owner, events, positiveSum)
		expect(reduces()):toBe(1)
		Compose.reactor.batch(reactor, function()
			events:set(5)
			events:set(7)
			expect(reduces()):toBe(1)
		end)
		expect({ reduces(), total:peek() }):toEqual { 2, 7 }
	end)
	domainIt("never re-triggers itself from its own write", function(_, owner)
		local events = cell(0)
		local _, reduces = accumulate(owner, events, positiveSum)
		events:set(1)
		events:set(2)
		expect(reduces()):toBe(3)
	end)
	domainIt("suppresses an equal reduction on output", function(reactor, owner)
		local events = cell(0)
		local clamped = accumulate(owner, events, function(previous, event)
			return math.max(previous, math.min(event, 5))
		end)
		local downstream = track(owner, readOf(clamped))
		expect(#downstream):toBe(1)
		for _, event in { 9, 11 } do
			expectAfter(reactor, events, event, downstream, { 0, 5 })
			expect(clamped:peek()):toBe(5)
		end
	end)
	domainIt("honours a supplied comparison on its output", function(reactor, owner)
		local events = cell(1)
		local latest = Compose.withOwner(owner, function()
			return Compose.accumulator {
				from = events,
				reduce = function(_previous: { value: number }, event: number): { value: number }
					return { value = event }
				end,
				initial = { value = 0 },
				equals = function(current: { value: number }, incoming: { value: number }): boolean
					return current.value == incoming.value
				end,
			}
		end)
		local downstream = track(owner, readOf(latest))
		expect(#downstream):toBe(1)
		events:set(1.0)
		expectAfter(reactor, events, 2, downstream, { { value = 1 }, { value = 2 } })
	end)
	domainIt("tracks a formula source", function(_, owner)
		local raw = cell(1)
		local peak = accumulate(owner, Spec.scaled(raw, 2), math.max)
		expect(peak:peek()):toBe(2)
		raw:set(5)
		expect(peak:peek()):toBe(10)
		raw:set(3)
		expect(peak:peek()):toBe(10)
	end)
	domainIt("stops permanently once its owner is disposed", function(_, owner)
		local events = cell(0)
		local total, reduces = accumulate(owner, events, positiveSum)
		events:set(4)
		expect(total:peek()):toBe(4)
		Compose.owner.dispose(owner)
		events:set(10)
		expect({ reduces(), total:peek() }):toEqual { 2, 4 }
	end)
	domainIt("keeps its state intact when a reduce raises, and drops only that event", function(_, owner)
		local events = cell(1)
		local total = accumulate(owner, events, positiveSum)
		expect(total:peek()):toBe(1)
		expectThrow("negative event", events.set, events, -1)
		expect(total:peek()):toBe(1)
		events:set(3)
		expect(total:peek()):toBe(4)
	end)
	domainIt("reports a raising reduce to the owner's boundary instead of raising", function(_, owner)
		local failures: { string } = {}
		Compose.owner.guardWith(owner, {
			report = function(failure: unknown)
				table.insert(failures, tostring(failure))
			end,
		})
		local events = cell(1)
		local total = accumulate(owner, events, positiveSum)
		events:set(-1)
		expect({ #failures, total:peek() }):toEqual { 1, 1 }
		events:set(3)
		expect(total:peek()):toBe(4)
	end)
	domainIt("unwinds a construction-time raise completely", function(_, owner)
		local events, reduces = cell(0), 0
		expectThrow("refused at mount", accumulate, owner, events, function()
			reduces += 1
			error("refused at mount", 0)
		end)
		expect(reduces):toBe(1)
		events:set(9)
		expect({ reduces, Compose.owner.size(owner) }):toEqual { 1, 0 }
	end)
	domainIt("is readable by formulas and watches like any other source", function(reactor, owner)
		local events = cell(0)
		local total = accumulate(owner, events, positiveSum)
		local caption = Compose.formula(function(use)
			return ("total %d"):format(use(total))
		end)
		local seen = track(owner, readOf(caption))
		events:set(2)
		expectAfter(reactor, events, 3, seen, { "total 0", "total 2", "total 5" })
	end)
end)
return nil
