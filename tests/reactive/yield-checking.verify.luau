--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect, beforeEach, afterEach = Test.describe, Test.it, Test.expect, Test.beforeEach, Test.afterEach
local cell = Compose.cell
local function yielding<T>(value: T): (...unknown) -> T
	return function()
		coroutine.yield()
		return value
	end
end
local yieldingNumber, yieldingComparison = yielding(1), yielding(false)
describe("setYieldChecking", function()
	beforeEach(function()
		Compose.setYieldChecking(true)
	end)
	afterEach(function()
		Compose.setYieldChecking(false)
	end)
	it("preserves the checked run scope around an explicit nested owner", function()
		local owner, source = Compose.createOwner(), cell(0)
		local nested, runReleases: { string }, nestedReleases: { string } = Compose.owner.createChild(owner), {}, {}
		Compose.owner.watch(owner, function(use)
			use(source)
			Compose.withOwner(nested, function()
				Support.recordCleanup(nestedReleases, "")
			end)
			Support.recordCleanup(runReleases, "")
		end)
		source:set(1)
		expect({ #runReleases, #nestedReleases }):toEqual { 1, 0 }
		Compose.owner.dispose(owner)
		Compose.owner.dispose(owner)
		expect({ #runReleases, #nestedReleases }):toEqual { 2, 2 }
	end)
	it("reports a lazy cell initialiser that yields as an error, not a suspension", function()
		local lazy = Compose.lazyCell(yieldingNumber)
		local ok, failure = pcall(lazy.peek, lazy)
		expect(ok):toBe(false)
		expect(tostring(failure)):toContain "yielded"
		expect(tostring(failure)):toContain "async resource"
	end)
	it("reports an update function that yields", function()
		local count = cell(1)
		Support.invalidCall("yielded", count.update, count, yieldingNumber)
		expect(count:peek()):toBe(1)
	end)
	it("reports a supplied comparison that yields", function()
		local word = cell("cat", yieldingComparison)
		Support.invalidCall("yielded", word.set, word, "dog")
	end)
	it("reports a formula body that yields", function()
		local derived = Compose.formula(yieldingNumber)
		Support.invalidCall("yielded", derived.peek, derived)
	end)
	it("reports a watch body that yields, from the first run and from a queued run", function()
		local owner, source = Compose.createOwner(), cell(0)
		local function watchUntilYield(completeRuns: number)
			Compose.withOwner(owner, function()
				local runs = 0
				Compose.watch(function(use)
					use(source)
					runs += 1
					if runs > completeRuns then
						coroutine.yield()
					end
				end)
			end)
		end
		Support.invalidCall("yielded", watchUntilYield, 0)
		watchUntilYield(1)
		Support.invalidCall("yielded", source.set, source, 1)
		Compose.owner.dispose(owner)
	end)
	it("leaves the graph healthy after reporting a yield", function()
		local count = cell(2)
		pcall(count.update, count, yieldingNumber)
		local doubled = Compose.formula(function(use)
			return use(count) * 2
		end)
		expect(doubled:peek()):toBe(4)
		count:set(5)
		expect(doubled:peek()):toBe(10)
	end)
	it("runs a guarded function on a fresh coroutine while on, and on the caller's while off", function()
		local seen: { thread }, count, main = {}, cell(1), coroutine.running()
		local function record(value: number): number
			table.insert(seen, coroutine.running())
			return value * 10
		end
		for _, on in { false, true, true, false } do
			Compose.setYieldChecking(on)
			count:update(record)
		end
		expect({ #seen, count:peek(), seen[1] == main, seen[4] == main }):toEqual { 4, 10000, true, true }
		expect({ seen[2] ~= main, seen[3] ~= main, seen[2] ~= seen[3] }):toEqual { true, true, true }
	end)
	it("propagates an ordinary error from a checked function with its message intact", function()
		local count = cell(1)
		Support.invalidCall("deliberate failure inside the body", count.update, count, function()
			error "deliberate failure inside the body"
		end)
	end)
end)
return nil
