--!strict

local Compose = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function eq(a: number, b: number): boolean
	return a == b
end

local function withDomain(fn: (Compose.Reactor, Compose.Owner) -> ())
	local reactor = Compose.reactor.create()
	local owner = Compose.createOwner(reactor)
	fn(reactor, owner)
	Compose.owner.dispose(owner)
end

local function runThread(fn: () -> ())
	local ok, failure = coroutine.resume(coroutine.create(fn))
	assert(ok, tostring(failure))
end

describe("diagnostics", function()
	it("reads a thrown diagnostic back into structured data", function()
		Compose.__resetForTests()
		local ok, err = pcall(function()
			Compose.watch(function() end)
		end)
		expect(ok):toBe(false)
		local diagnostic = assert(Compose.parseDiagnostic(tostring(err)))
		expect(diagnostic.code):toBe "owner/no-active-owner"
		expect({ #diagnostic.summary > 0, #diagnostic.fields.fix > 0, #diagnostic.fields.contract > 0 }):toEqual {
			true,
			true,
			true,
		}
	end)

	it("parses through a script-and-line prefix", function()
		local raw =
			Compose.formatDiagnostic("props/not-a-table", "create expects a props table", { expected = "a table" })
		local parsed = assert(Compose.parseDiagnostic(("some/file.luau:12: %s"):format(raw)))
		expect({ parsed.code, parsed.fields.expected }):toEqual { "props/not-a-table", "a table" }
	end)

	it("returns nil for anything that is not one", function()
		expect(Compose.parseDiagnostic "attempt to index nil with 'x'"):toBe(nil)
		expect(Compose.parseDiagnostic ""):toBe(nil)
	end)
end)

describe("cells", function()
	it("stores a function value without running it", function()
		local runs = 0
		local function stored(): number
			runs += 1
			return 42
		end
		local value = Compose.cell(stored)
		expect(value:peek()):toBe(stored)
		expect(runs):toBe(0)
		expect({ value:peek()(), runs }):toEqual { 42, 1 }
	end)

	it("reads and writes", function()
		local count = Compose.cell(0)
		expect(count:peek()):toBe(0)
		count:set(7)
		expect(count:peek()):toBe(7)
		count:update(function(previous: number): number
			return previous * 3
		end)
		expect(count:peek()):toBe(21)
	end)

	it("does not run a thunk until the first read", function()
		local ran = 0
		local lazy = Compose.lazyCell(function(): number
			ran += 1
			return 42
		end)
		expect(ran):toBe(0)
		expect({ lazy:peek(), ran, lazy:peek(), ran }):toEqual { 42, 1, 42, 1 }
	end)

	it("runs a thunk on a first write, so update sees the real value", function()
		local ran = 0
		local makeNumber: (() -> number, Compose.Equals<number>?) -> Compose.Value<number> = Compose.lazyCell
		local lazy = makeNumber(function(): number
			ran += 1
			return 10
		end)
		lazy:update(function(previous: number): number
			return previous + 5
		end)
		expect({ ran, lazy:peek() }):toEqual { 1, 15 }
	end)

	it("caches nil initializers and derived results", function()
		local initialized, evaluated, compared = 0, 0, 0
		local source = Compose.lazyCell(function(): number?
			initialized += 1
			return nil
		end)
		local derived = Compose.formula(function(use): number?
			evaluated += 1
			return use(source)
		end, function(current: number?, incoming: number?): boolean
			compared += 1
			return current == incoming
		end)
		expect(derived:peek()):toBe(nil)
		expect(derived:peek()):toBe(nil)
		expect({ initialized, evaluated, compared }):toEqual { 1, 1, 0 }
		source:set(3)
		expect(derived:peek()):toBe(3)
		source:set(nil)
		expect(derived:peek()):toBe(nil)
		expect({ initialized, evaluated, compared }):toEqual { 1, 3, 2 }
		derived:dispose()
	end)

	it("suppresses a write that does not change the value", function()
		for _, cell in { Compose.cell, Compose.sharedCell } do
			Compose.setWorkCounters(true)
			Compose.resetWorkCounters()
			local count = cell(1)
			count:set(2)
			count:set(2)
			count:set(1)
			local counters = Compose.readWorkCounters()
			expect({ count:peek(), counters.cellWrites, counters.cellWritesSuppressed }):toEqual { 1, 2, 1 }
			Compose.setWorkCounters(false)
		end
	end)

	it("honours a supplied comparison", function()
		for _, cell in { Compose.cell, Compose.sharedCell } do
			local calls = 0
			local word = cell("cat", function(current: string, incoming: string): boolean
				calls += 1
				return #current == #incoming
			end)
			word:set "dog"
			expect({ calls, word:peek() }):toEqual { 1, "cat" }
			word:set "horse"
			expect(word:peek()):toBe "horse"
		end
	end)
end)

describe("formulas", function()
	it("derives, and caches until something moves", function()
		local runs = 0
		local price, quantity = Compose.cell(3), Compose.cell(4)
		local total = Compose.formula(function(use)
			runs += 1
			return use(price) * use(quantity)
		end)
		local caption = Compose.formula(function(use)
			return tostring(use(total))
		end)
		expect({ Compose.isValue(total), Compose.isValue(caption), runs }):toEqual { true, true, 0 }
		expect({ total:peek(), total:peek(), runs }):toEqual { 12, 12, 1 }
		quantity:set(5)
		expect({ total:peek(), runs, caption:peek(), runs }):toEqual { 15, 2, "15", 2 }
		caption:dispose()
		total:dispose()
	end)

	it("recomputes a diamond's tip once per change", function()
		local source = Compose.cell(1)
		local left = Compose.formula(function(use)
			return use(source) * 2
		end)
		local right = Compose.formula(function(use)
			return use(source) * 3
		end)
		local tipRuns = 0
		local tip = Compose.formula(function(use)
			tipRuns += 1
			return use(left) + use(right)
		end)
		expect({ tip:peek(), tipRuns }):toEqual { 5, 1 }
		source:set(2)
		expect({ tip:peek(), tipRuns }):toEqual { 10, 2 }
	end)

	it("stops a cascade when its own value is unchanged", function()
		local raw = Compose.cell(3)
		local clamped = Compose.formula(function(use)
			return math.min(use(raw), 5)
		end)
		local outerRuns = 0
		local doubled = Compose.formula(function(use)
			outerRuns += 1
			return use(clamped) * 2
		end)
		expect({ doubled:peek(), outerRuns }):toEqual { 6, 1 }
		raw:set(9)
		expect({ doubled:peek(), outerRuns }):toEqual { 10, 2 }
		for _, v in { 11, 12 } do
			raw:set(v)
			expect({ doubled:peek(), outerRuns }):toEqual { 10, 2 }
		end
	end)

	it("settles a whole chain from one read at the end", function()
		local depth = 8
		local source = Compose.cell(1)
		local runs = table.create(depth, 0)
		local current: Compose.ReadOnlyValue<number> = source
		for level = 1, depth do
			local previous = current
			current = Compose.formula(function(use)
				runs[level] += 1
				return use(previous) + 1
			end)
		end
		expect(current:peek()):toBe(1 + depth)
		expect(runs):toEqual(table.create(depth, 1))
		source:set(2)
		expect(current:peek()):toBe(2 + depth)
		expect(runs):toEqual(table.create(depth, 2))
	end)
end)

describe("formulas with equals", function()
	it("cut off an equal result before any consumer is scheduled", function()
		withDomain(function(reactor, owner)
			local source = Compose.cell(1)
			local parity = Compose.formula(function(use): number
				return use(source) % 2
			end, eq)
			local runs = 0
			for _ = 1, 50 do
				Compose.owner.watch(owner, function(use)
					use(parity)
					runs += 1
				end)
			end
			expect(runs):toBe(50)
			Compose.setWorkCounters(true)
			Compose.resetWorkCounters()
			source:set(3)
			Compose.reactor.settle(reactor)
			local counters = Compose.readWorkCounters()
			Compose.setWorkCounters(false)
			expect({ runs, counters.watchSchedules }):toEqual { 50, 0 }
			source:set(4)
			Compose.reactor.settle(reactor)
			expect(runs):toBe(100)
		end)
	end)

	it("reads the new value through peek right after a write", function()
		withDomain(function(reactor, owner)
			local source = Compose.cell(1)
			local doubled = Compose.formula(function(use): number
				return use(source) * 2
			end, eq)
			local outer = Compose.formula(function(use): number
				return use(doubled) + 1
			end)
			local seen: { number } = {}
			Compose.owner.watch(owner, function(use)
				table.insert(seen, use(outer))
			end)
			Compose.reactor.batch(reactor, function()
				source:set(5)
				expect(outer:peek()):toBe(11)
			end)
			Compose.reactor.settle(reactor)
			expect(seen):toEqual { 3, 11 }
		end)
	end)

	it("keeps its consumers in their propagation order", function()
		withDomain(function(reactor, owner)
			local source = Compose.cell(1)
			local doubled = Compose.formula(function(use): number
				return use(source) * 2
			end, eq)
			local order: { string } = {}
			Compose.owner.watch(owner, function(use)
				use(doubled)
				table.insert(order, "formula")
			end)
			Compose.owner.watch(owner, function(use)
				use(source)
				table.insert(order, "direct")
			end)
			table.clear(order)
			source:set(2)
			Compose.reactor.settle(reactor)
			expect(order):toEqual { "formula", "direct" }
		end)
	end)

	it("leaves an error to the consumer that reads it", function()
		withDomain(function(reactor, owner)
			local source = Compose.cell(1)
			local checked = Compose.formula(function(use): number
				local value = use(source)
				assert(value > 0, "negative")
				return value
			end, eq)
			local failures = 0
			Compose.owner.watch(owner, function(use)
				if not pcall(use, checked) then
					failures += 1
				end
			end)
			expect(function()
				source:set(-1)
			end).never:toThrow()
			Compose.reactor.settle(reactor)
			expect(failures):toBe(1)
		end)
	end)
end)

describe("watches", function()
	it("runs once immediately and again on change", function()
		local reactor = Compose.reactor.create()
		local owner = Compose.createOwner(reactor)
		local count = Compose.cell(0)
		local seen: { number } = {}
		Compose.owner.watch(owner, function(use)
			table.insert(seen, use(count))
		end)
		expect(seen):toEqual { 0 }
		count:set(1)
		Compose.reactor.settle(reactor)
		expect(seen):toEqual { 0, 1 }
		Compose.owner.dispose(owner)
		count:set(2)
		Compose.reactor.settle(reactor)
		expect(seen):toEqual { 0, 1 }
	end)

	it("does not depend on a read taken with peek", function()
		withDomain(function(reactor, owner)
			local tracked, loose, runs = Compose.cell(0), Compose.cell(0), 0
			Compose.owner.watch(owner, function(use)
				use(tracked)
				loose:peek()
				runs += 1
			end)
			loose:set(1)
			Compose.reactor.settle(reactor)
			expect(runs):toBe(1)
			tracked:set(1)
			Compose.reactor.settle(reactor)
			expect(runs):toBe(2)
		end)
	end)

	it("refuses a use() taken outside a reactive body", function()
		withDomain(function(_reactor, owner)
			local count = Compose.cell(1)
			local escaped: Compose.Use
			Compose.owner.watch(owner, function(use)
				escaped = use
				use(count)
			end)
			expect(function()
				escaped(count)
			end):toThrow "outside a reactive body"
		end)
	end)
end)

describe("batching", function()
	it("counts a write made after a watch registered inside the same batch as a change", function()
		withDomain(function(reactor, owner)
			local source = Compose.cell "before"
			local seen: { string } = {}
			Compose.reactor.batch(reactor, function()
				local delivered = false
				Compose.owner.watch(owner, function(use)
					local current = use(source)
					if not delivered then
						delivered = true
						return
					end
					table.insert(seen, current)
				end)
				expect(seen):toEqual {}
				source:set "after"
				expect(seen):toEqual {}
			end)
			expect(seen):toEqual { "after" }
		end)
	end)

	it("runs a watch once for many writes", function()
		withDomain(function(reactor, owner)
			local first, second, runs = Compose.cell(0), Compose.cell(0), 0
			Compose.owner.watch(owner, function(use)
				use(first)
				use(second)
				runs += 1
			end)
			expect(runs):toBe(1)
			Compose.reactor.batch(reactor, function()
				first:set(1)
				second:set(2)
				expect(runs):toBe(1)
			end)
			expect(runs):toBe(2)
		end)
	end)

	it("nests transparently", function()
		withDomain(function(reactor, owner)
			local count, runs = Compose.cell(0), 0
			Compose.owner.watch(owner, function(use)
				use(count)
				runs += 1
			end)
			Compose.reactor.batch(reactor, function()
				count:set(1)
				Compose.reactor.batch(reactor, function()
					count:set(2)
				end)
				expect(runs):toBe(1)
			end)
			expect({ runs, count:peek() }):toEqual { 2, 2 }
		end)
	end)

	it("returns what its body returns", function()
		expect(Compose.reactor.batch(Compose.reactor.create(), function()
			return "result"
		end)):toBe "result"
	end)

	it("keeps dependencies when a watch resumes another thread mid-evaluation", function()
		withDomain(function(_, owner)
			withDomain(function(_, otherOwner)
				local source, helper, helperRuns = Compose.cell(1), Compose.cell(10), 0
				Compose.owner.watch(otherOwner, function(use)
					use(helper)
					helperRuns += 1
				end)
				Compose.owner.watch(otherOwner, function(use)
					use(helper)
				end)
				local seen: { number } = {}
				Compose.owner.watch(owner, function(use)
					local current = use(source)
					if current == 2 then
						runThread(function()
							helper:set(current + 10)
						end)
					end
					table.insert(seen, current)
				end)
				expect(seen):toEqual { 1 }
				source:set(2)
				expect(seen):toEqual { 1, 2 }
				expect(helperRuns):toBe(2)
				source:set(3)
				expect(seen):toEqual { 1, 2, 3 }
			end)
		end)
	end)

	it("preserves outer watch evaluation after nested drain resumes another thread", function()
		withDomain(function(_, owner)
			withDomain(function(_, otherOwner)
				local outer, mid, tail, other = Compose.cell(1), Compose.cell(1), Compose.cell(100), Compose.cell(1)
				for _ = 1, 2 do
					Compose.owner.watch(otherOwner, function(use)
						use(other)
					end)
				end
				Compose.owner.watch(owner, function(use)
					if use(mid) == 2 then
						runThread(function()
							other:set(2)
						end)
					end
				end)
				Compose.owner.watch(owner, function(use)
					use(mid)
				end)
				local seen: { number } = {}
				Compose.owner.watch(owner, function(use)
					local current = use(outer)
					if current == 1 then
						mid:set(2)
					end
					table.insert(seen, current + use(tail))
				end)
				expect(seen):toEqual { 101 }
				tail:set(200)
				expect(seen):toEqual { 101, 201 }
			end)
		end)
	end)
end)

return nil
