--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function withDomain(fn: (Compose.Reactor, Compose.Owner) -> ())
	local reactor = Compose.reactor.create()
	local owner = Compose.createOwner(reactor)
	fn(reactor, owner)
	if not Compose.owner.isDisposed(owner) then
		Compose.owner.dispose(owner)
	end
end

local function keepPrevious(previous: number, _event: number): number
	return previous
end

local function positiveSum(previous: number, event: number): number
	if event < 0 then
		error("negative event", 0)
	end
	return previous + event
end

local function summing(owner: Compose.Owner, events: Compose.Value<number>)
	local reduces = 0
	local total = Compose.withOwner(owner, function()
		return Compose.accumulator {
			from = events,
			reduce = function(previous: number, event: number): number
				reduces += 1
				return previous + event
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
			Compose.accumulator { from = Compose.cell(0), reduce = keepPrevious, initial = 0 }
		end):toThrow "owner"
	end)

	it("refuses a source it cannot subscribe to", function()
		withDomain(function(_, owner)
			expect(function()
				Compose.withOwner(owner, function()
					Support.invoke(Compose.accumulator, { from = { latest = 1 }, reduce = keepPrevious, initial = 0 })
				end)
			end):toThrow "cell or a formula"
		end)
	end)

	it("refuses a reduce it cannot call", function()
		withDomain(function(_, owner)
			expect(function()
				Compose.withOwner(owner, function()
					Support.invoke(Compose.accumulator, { from = Compose.cell(0), reduce = 5, initial = 0 })
				end)
			end):toThrow "reduce"
		end)
	end)

	it("refuses an option it does not have", function()
		withDomain(function(_, owner)
			expect(function()
				Compose.withOwner(owner, function()
					Support.invoke(
						Compose.accumulator,
						{ from = Compose.cell(0), reduce = keepPrevious, reducer = true }
					)
				end)
			end):toThrow "option"
		end)
	end)

	it("is eager: the mount-time value of the source is the first event", function()
		withDomain(function(_, owner)
			local total, reduces = summing(owner, Compose.cell(5))
			expect({ reduces(), total:peek() }):toEqual { 1, 5 }
		end)
	end)

	it("reduces each change in write order, exactly once each", function()
		withDomain(function(_, owner)
			local events, order: { number } = Compose.cell(0), {}
			local initial: { number } = {}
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
			events:set(1)
			events:set(2)
			events:set(3)
			expect(order):toEqual { 0, 1, 2, 3 }
			expect(log:peek()):toEqual { 0, 1, 2, 3 }
		end)
	end)

	it("coalesces writes inside one batch, because a cell is a value, not a queue", function()
		withDomain(function(reactor, owner)
			local events = Compose.cell(0)
			local total, reduces = summing(owner, events)
			expect(reduces()):toBe(1)
			Compose.reactor.batch(reactor, function()
				events:set(5)
				events:set(7)
				expect(reduces()):toBe(1)
			end)
			expect({ reduces(), total:peek() }):toEqual { 2, 7 }
		end)
	end)

	it("never re-triggers itself from its own write", function()
		withDomain(function(_, owner)
			local events = Compose.cell(0)
			local _, reduces = summing(owner, events)
			events:set(1)
			events:set(2)
			expect(reduces()):toBe(3)
		end)
	end)

	it("suppresses an equal reduction on output", function()
		withDomain(function(reactor, owner)
			local events = Compose.cell(0)
			local clamped = Compose.withOwner(owner, function()
				return Compose.accumulator {
					from = events,
					reduce = function(previous: number, event: number): number
						return math.max(previous, math.min(event, 5))
					end,
					initial = 0,
				}
			end)
			local downstream = 0
			Compose.owner.watch(owner, function(use)
				use(clamped)
				downstream += 1
			end)
			expect(downstream):toBe(1)
			events:set(9)
			Compose.reactor.settle(reactor)
			expect({ clamped:peek(), downstream }):toEqual { 5, 2 }
			events:set(11)
			Compose.reactor.settle(reactor)
			expect({ clamped:peek(), downstream }):toEqual { 5, 2 }
		end)
	end)

	it("honours a supplied comparison on its output", function()
		withDomain(function(reactor, owner)
			local events = Compose.cell(1)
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
			local downstream = 0
			Compose.owner.watch(owner, function(use)
				use(latest)
				downstream += 1
			end)
			expect(downstream):toBe(1)
			events:set(1.0)
			events:set(2)
			Compose.reactor.settle(reactor)
			expect(downstream):toBe(2)
		end)
	end)

	it("tracks a formula source", function()
		withDomain(function(_, owner)
			local raw = Compose.cell(1)
			local doubled = Compose.formula(function(use)
				return use(raw) * 2
			end)
			local peak = Compose.withOwner(owner, function()
				return Compose.accumulator {
					from = doubled,
					reduce = function(previous: number, event: number): number
						return math.max(previous, event)
					end,
					initial = 0,
				}
			end)
			expect(peak:peek()):toBe(2)
			raw:set(5)
			expect(peak:peek()):toBe(10)
			raw:set(3)
			expect(peak:peek()):toBe(10)
		end)
	end)

	it("stops permanently once its owner is disposed", function()
		withDomain(function(_, owner)
			local events = Compose.cell(0)
			local total, reduces = summing(owner, events)
			events:set(4)
			expect(total:peek()):toBe(4)
			Compose.owner.dispose(owner)
			events:set(10)
			expect({ reduces(), total:peek() }):toEqual { 2, 4 }
		end)
	end)

	it("keeps its state intact when a reduce raises, and drops only that event", function()
		withDomain(function(_, owner)
			local events = Compose.cell(1)
			local total = Compose.withOwner(owner, function()
				return Compose.accumulator { from = events, reduce = positiveSum, initial = 0 }
			end)
			expect(total:peek()):toBe(1)
			expect(function()
				events:set(-1)
			end):toThrow "negative event"
			expect(total:peek()):toBe(1)
			events:set(3)
			expect(total:peek()):toBe(4)
		end)
	end)

	it("reports a raising reduce to the owner's boundary instead of raising", function()
		withDomain(function(_, owner)
			local failures: { string } = {}
			Compose.owner.guardWith(owner, {
				report = function(failure: unknown)
					table.insert(failures, tostring(failure))
				end,
			})
			local events = Compose.cell(1)
			local total = Compose.withOwner(owner, function()
				return Compose.accumulator { from = events, reduce = positiveSum, initial = 0 }
			end)
			events:set(-1)
			expect({ #failures, total:peek() }):toEqual { 1, 1 }
			events:set(3)
			expect(total:peek()):toBe(4)
		end)
	end)

	it("unwinds a construction-time raise completely", function()
		withDomain(function(_, owner)
			local events, reduces = Compose.cell(0), 0
			expect(function()
				Compose.withOwner(owner, function()
					Compose.accumulator {
						from = events,
						reduce = function(_previous: number, _event: number): number
							reduces += 1
							error("refused at mount", 0)
						end,
						initial = 0,
					}
				end)
			end):toThrow "refused at mount"
			expect(reduces):toBe(1)
			events:set(9)
			expect({ reduces, Compose.owner.size(owner) }):toEqual { 1, 0 }
		end)
	end)

	it("is readable by formulas and watches like any other source", function()
		withDomain(function(reactor, owner)
			local events = Compose.cell(0)
			local total = summing(owner, events)
			local caption = Compose.formula(function(use)
				return ("total %d"):format(use(total))
			end)
			local seen: { string } = {}
			Compose.owner.watch(owner, function(use)
				table.insert(seen, use(caption))
			end)
			events:set(2)
			events:set(3)
			Compose.reactor.settle(reactor)
			expect(seen):toEqual { "total 0", "total 2", "total 5" }
		end)
	end)
end)

return nil
