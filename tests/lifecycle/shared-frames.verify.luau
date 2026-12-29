--!strict
local Compose = require "../../src/core"
local TestScene = require "../../test-scene"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
describe("one host driving several runtimes", function()
	local function runtimeOn(host: TestScene.TestScene, own: (() -> ()) -> ())
		local runtime = Compose.createRuntime(host.adapter)
		local owner = Compose.createOwner(runtime.reactor)
		own(function()
			Compose.owner.dispose(owner)
			runtime:dispose()
		end)
		return runtime, owner
	end
	it("defers compaction until the outer frame completes after a nested frame removes a listener", function(own)
		local host, seen = TestScene.create(), 0
		local runtime, owner = runtimeOn(host, own)
		local timeline = Compose.withOwner(owner, function()
			runtime.scheduler().after(0, function()
				host.step(0.01)
			end)
			runtime.scheduler().after(0, function()
				seen += 1
			end)
			return runtime.timeline { duration = 1 }
		end)
		local ok = pcall(host.step, 0.01)
		local mid = { ok, seen, timeline.elapsed:peek(), host.counts().frameListeners }
		Compose.owner.dispose(owner)
		expect({ mid, host.counts().frameListeners }):toEqual { { true, 1, 0.02, 1 }, 0 }
	end)
	it("continues frame work after a callback failure and releases the shared subscription", function(own)
		local host = TestScene.create()
		local runtime, owner = runtimeOn(host, own)
		local timeline = Compose.withOwner(owner, function()
			runtime.scheduler().after(0, function()
				error "frame callback failed"
			end)
			return runtime.timeline { duration = 1 }
		end)
		local ok, err = pcall(host.step, 0.5)
		local elapsed = timeline.elapsed:peek()
		host.step(0.5)
		expect({ ok, elapsed, timeline.completed:peek(), host.counts().frameListeners }):toEqual { false, 0.5, true, 0 }
		expect(tostring(err)):toContain "frame callback failed"
	end)
	it("gives each runtime its own listener on the one clock, in the order they took it", function(own)
		Compose.__resetForTests()
		local host, order: { string } = TestScene.create(), {}
		local first, watcher = runtimeOn(host, own)
		local second, later = runtimeOn(host, own)
		local function springOn(runtime: Compose.Runtime, owner: Compose.Owner, name: string)
			local target = Compose.cell(0)
			local spring = Compose.withOwner(owner, function()
				return runtime.spring(Support.readOf(target), { period = 0.1 })
			end)
			Compose.owner.watch(owner, function(use)
				use(spring)
				table.insert(order, name)
			end)
			return target, spring
		end
		local firstTarget, firstSpring = springOn(first, watcher, "first")
		local secondTarget, secondSpring = springOn(second, later, "second")
		firstTarget:set(10)
		secondTarget:set(10)
		first:settle()
		second:settle()
		table.clear(order)
		expect(host.counts().frameListeners):toBe(2)
		host.step(1 / 60)
		first:settle()
		second:settle()
		expect(order):toEqual { "first", "second" }
		expect({ firstSpring:peek() == 0, secondSpring:peek() == 0 }):toEqual { false, false }
		Compose.owner.dispose(watcher)
		expect(host.counts().frameListeners):toBe(1)
		Compose.owner.dispose(later)
		expect(host.counts().frameListeners):toBe(0)
	end)
end)
return nil
