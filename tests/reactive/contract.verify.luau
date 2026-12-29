--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, watch = Compose.cell, Compose.formula, Compose.owner.watch
local commit, domainIt, expectAfter = Spec.commit, Spec.domainIt, Spec.expectAfter
local scaled, track = Spec.scaled, Spec.track
local readOf = Support.readOf

local function eq(a: number, b: number): boolean
	return a == b
end
local function runThread(body: () -> ())
	Spec.resume(coroutine.create(body))
end

describe("diagnostics", function()
	it("reads a thrown diagnostic back into structured data", function()
		Compose.__resetForTests()
		local diagnostic = Spec.expectDiag(function()
			Compose.watch(function() end)
		end, "owner/no-active-owner")
		local fields = diagnostic.fields
		expect({ #diagnostic.summary > 0, #fields.fix > 0, #fields.contract > 0 }):toEqual { true, true, true }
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
		local value = cell(stored)
		expect(value:peek()):toBe(stored)
		expect(runs):toBe(0)
		expect({ value:peek()(), runs }):toEqual { 42, 1 }
	end)
	it("reads and writes", function()
		local count = cell(0)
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
		local derived = formula(function(use): number?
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
		for _, create in { Compose.cell, Compose.sharedCell } do
			Compose.setWorkCounters(true)
			Compose.resetWorkCounters()
			local count = create(1)
			count:set(2)
			count:set(2)
			count:set(1)
			local counters = Compose.readWorkCounters()
			expect({ count:peek(), counters.cellWrites, counters.cellWritesSuppressed }):toEqual { 1, 2, 1 }
			Compose.setWorkCounters(false)
		end
	end)
	it("honours a supplied comparison", function()
		for _, create in { Compose.cell, Compose.sharedCell } do
			local calls = 0
			local word = create("cat", function(current: string, incoming: string): boolean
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
		local price, quantity, runs = cell(3), cell(4), 0
		local total = formula(function(use)
			runs += 1
			return use(price) * use(quantity)
		end)
		local caption = formula(function(use)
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
		local source, tipRuns = cell(1), 0
		local left, right = scaled(source, 2), scaled(source, 3)
		local tip = formula(function(use)
			tipRuns += 1
			return use(left) + use(right)
		end)
		expect({ tip:peek(), tipRuns }):toEqual { 5, 1 }
		source:set(2)
		expect({ tip:peek(), tipRuns }):toEqual { 10, 2 }
	end)
	it("stops a cascade when its own value is unchanged", function()
		local raw, outerRuns = cell(3), 0
		local clamped = formula(function(use)
			return math.min(use(raw), 5)
		end)
		local doubled = formula(function(use)
			outerRuns += 1
			return use(clamped) * 2
		end)
		expect({ doubled:peek(), outerRuns }):toEqual { 6, 1 }
		for _, value in { 9, 11, 12 } do
			raw:set(value)
			expect({ doubled:peek(), outerRuns }):toEqual { 10, 2 }
		end
	end)
	it("settles a whole chain from one read at the end", function()
		local depth, source = 8, cell(1)
		local runs = table.create(depth, 0)
		local current: Compose.ReadOnlyValue<number> = source
		for level = 1, depth do
			local previous = current
			current = formula(function(use)
				runs[level] += 1
				return use(previous) + 1
			end)
		end
		for value = 1, 2 do
			source:set(value)
			expect(current:peek()):toBe(value + depth)
			expect(runs):toEqual(table.create(depth, value))
		end
	end)
end)

describe("formulas with equals", function()
	domainIt("cut off an equal result before any consumer is scheduled", function(reactor, owner)
		local source, runs = cell(1), 0
		local parity = formula(function(use): number
			return use(source) % 2
		end, eq)
		for _ = 1, 50 do
			watch(owner, function(use)
				use(parity)
				runs += 1
			end)
		end
		expect(runs):toBe(50)
		Compose.setWorkCounters(true)
		Compose.resetWorkCounters()
		commit(reactor, source, 3)
		local counters = Compose.readWorkCounters()
		Compose.setWorkCounters(false)
		expect({ runs, counters.watchSchedules }):toEqual { 50, 0 }
		commit(reactor, source, 4)
		expect(runs):toBe(100)
	end)
	domainIt("reads the new value through peek right after a write", function(reactor, owner)
		local source = cell(1)
		local doubled = formula(function(use): number
			return use(source) * 2
		end, eq)
		local outer = scaled(doubled, 1, 1)
		local seen = track(owner, readOf(outer))
		Compose.reactor.batch(reactor, function()
			source:set(5)
			expect(outer:peek()):toBe(11)
		end)
		Compose.reactor.settle(reactor)
		expect(seen):toEqual { 3, 11 }
	end)
	domainIt("keeps its consumers in their propagation order", function(reactor, owner)
		local source = cell(1)
		local doubled = formula(function(use): number
			return use(source) * 2
		end, eq)
		local order: { string } = {}
		watch(owner, function(use)
			use(doubled)
			table.insert(order, "formula")
		end)
		watch(owner, function(use)
			use(source)
			table.insert(order, "direct")
		end)
		table.clear(order)
		expectAfter(reactor, source, 2, order, { "formula", "direct" })
	end)
	domainIt("leaves an error to the consumer that reads it", function(reactor, owner)
		local source, failures = cell(1), 0
		local checked = formula(function(use): number
			local value = use(source)
			assert(value > 0, "negative")
			return value
		end, eq)
		watch(owner, function(use)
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

describe("watches", function()
	domainIt("runs once immediately and again on change", function(reactor, owner)
		local count = cell(0)
		local seen = track(owner, readOf(count))
		expect(seen):toEqual { 0 }
		expectAfter(reactor, count, 1, seen, { 0, 1 })
		Compose.owner.dispose(owner)
		expectAfter(reactor, count, 2, seen, { 0, 1 })
	end)
	domainIt("does not depend on a read taken with peek", function(reactor, owner)
		local tracked, loose = cell(0), cell(0)
		local seen = track(owner, function(use)
			loose:peek()
			return use(tracked)
		end)
		expectAfter(reactor, loose, 1, seen, { 0 })
		expectAfter(reactor, tracked, 1, seen, { 0, 1 })
	end)
	domainIt("refuses a use() taken outside a reactive body", function(_, owner)
		local count = cell(1)
		local escaped: Compose.Use
		watch(owner, function(use)
			escaped = use
			use(count)
		end)
		expect(function()
			escaped(count)
		end):toThrow "outside a reactive body"
	end)
end)

describe("batching", function()
	domainIt("counts a write made after a watch registered inside the same batch as a change", function(reactor, owner)
		local source = cell "before"
		local seen: { string } = {}
		Compose.reactor.batch(reactor, function()
			local delivered = false
			watch(owner, function(use)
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
	domainIt("runs a watch once for many writes", function(reactor, owner)
		local first, second = cell(0), cell(0)
		local seen = track(owner, function(use)
			return { use(first), use(second) }
		end)
		expect(#seen):toBe(1)
		Compose.reactor.batch(reactor, function()
			first:set(1)
			second:set(2)
			expect(#seen):toBe(1)
		end)
		expect(#seen):toBe(2)
	end)
	domainIt("nests transparently", function(reactor, owner)
		local count = cell(0)
		local seen = track(owner, readOf(count))
		Compose.reactor.batch(reactor, function()
			count:set(1)
			Compose.reactor.batch(reactor, function()
				count:set(2)
			end)
			expect(#seen):toBe(1)
		end)
		expect({ #seen, count:peek() }):toEqual { 2, 2 }
	end)
	it("returns what its body returns", function()
		expect(Compose.reactor.batch(Compose.reactor.create(), function()
			return "result"
		end)):toBe "result"
	end)
	domainIt("keeps dependencies when a watch resumes another thread mid-evaluation", function(_, owner, own)
		local _, otherOwner = Spec.ownedDomain(own)
		local source, helper = cell(1), cell(10)
		local helperSeen = track(otherOwner, readOf(helper))
		track(otherOwner, readOf(helper))
		local seen = track(owner, function(use)
			local current = use(source)
			if current == 2 then
				runThread(function()
					helper:set(current + 10)
				end)
			end
			return current
		end)
		expect(seen):toEqual { 1 }
		source:set(2)
		expect({ seen, helperSeen }):toEqual { { 1, 2 }, { 10, 12 } }
		source:set(3)
		expect(seen):toEqual { 1, 2, 3 }
	end)
	domainIt("preserves outer watch evaluation after nested drain resumes another thread", function(_, owner, own)
		local _, otherOwner = Spec.ownedDomain(own)
		local outer, mid, tail, other = cell(1), cell(1), cell(100), cell(1)
		for _ = 1, 2 do
			track(otherOwner, readOf(other))
		end
		watch(owner, function(use)
			if use(mid) == 2 then
				runThread(function()
					other:set(2)
				end)
			end
		end)
		track(owner, readOf(mid))
		local seen = track(owner, function(use)
			local current = use(outer)
			if current == 1 then
				mid:set(2)
			end
			return current + use(tail)
		end)
		expect(seen):toEqual { 101 }
		tail:set(200)
		expect(seen):toEqual { 101, 201 }
	end)
end)
return nil
