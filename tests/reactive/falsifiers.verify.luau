--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, watch, dispose = Compose.cell, Compose.formula, Compose.owner.watch, Compose.owner.dispose
local commit, domain, resume, scaled, track = Spec.commit, Spec.ownedDomain, Spec.resume, Spec.scaled, Spec.track
local expectThrow, listen, readOf, record = Support.invalidCall, Spec.listen, Support.readOf, Support.record
local domainIt, expectAfter, mountNode = Spec.domainIt, Spec.expectAfter, Spec.mountNode
local pending, publish, settle = Compose.reactor.pending, Spec.publish, Compose.reactor.settle

local function edgesOf(source: unknown): number
	local total = 0
	local edge = record(source).first
	while edge ~= nil do
		total += 1
		edge = record(edge)[4]
	end
	return total
end
local function start(body: () -> ()): thread
	local created = coroutine.create(body)
	resume(created)
	return created
end
local function expectDetached(source: unknown)
	expect(record(source).first):toBe(nil)
	expect(record(source).lastSubscriber):toBe(nil)
end
local function expectPeekThrows(message: string, source: Compose.Value<number>)
	expectThrow(message, source.peek, source)
end
local function rejecting<T>(source: Compose.Value<T>, rejected: T, message: string): (Compose.Use) -> T
	return function(use)
		local value = use(source)
		assert(value ~= rejected, message)
		return value
	end
end
local function cellAsReadable<T>(value: Compose.ReadOnlyValue<T>): Compose.ReadOnlyValue<T>
	return value
end

describe("falsifiers", function()
	domainIt("inherits the active reader when an idle evaluation thread resumes again", function(_, owner, own)
		local trigger, inherited, probe = cell(0), cell(10), cell(5)
		local inner = scaled(probe, 1)
		own(function()
			inner:dispose()
		end)
		local read: Compose.Use? = nil
		local seen = 0
		local worker = coroutine.create(function()
			inner:peek()
			coroutine.yield()
			local use = assert(read)
			seen = use(inherited)
		end)
		local started = false
		watch(owner, function(use)
			use(trigger)
			if started then
				seen = use(inherited)
				return
			end
			started = true
			read = use
			for _ = 1, 2 do
				resume(worker)
			end
		end)
		expect(seen):toBe(10)
		inherited:set(20)
		expect(seen):toBe(20)
		dispose(owner)
		inherited:set(30)
		expect(seen):toBe(20)
	end)
	domainIt("keeps mixed subscribers when the leading reactive subscriber detaches", function(_, owner)
		local source = cell(0)
		local _, release = track(owner, readOf(source))
		local direct = listen(owner, source)
		local reactive = track(owner, readOf(source), true)
		release()
		source:set(1)
		expect({ direct, reactive }):toEqual { { 0, 1 }, { 0, 1 } }
	end)
	domainIt("keeps dependencies after a watch normalizes its own source during its first run", function(_, owner)
		local revision, size = cell(0), cell(48)
		local measured = scaled(size, 1)
		local seen = track(owner, function(use)
			if use(revision) == 0 then
				revision:set(1)
			end
			return use(measured)
		end)
		expect(seen[#seen]):toBe(48)
		size:set(66)
		expect(seen[#seen]):toBe(66)
		dispose(owner)
		measured:dispose()
	end)
	domainIt("shares consecutive reads and trims the next dependency after a branch changes", function(_, owner)
		local source, other, repeated = cell(1), cell(10), cell(true)
		local seen = track(owner, function(use)
			local twice = use(repeated)
			local value = use(source)
			return value + if twice then use(source) else use(other)
		end)
		Compose.setWorkCounters(true)
		Compose.resetWorkCounters()
		source:set(2)
		expect({ Compose.readWorkCounters().notifications, seen[#seen] }):toEqual { 1, 4 }
		repeated:set(false)
		other:set(20)
		expect(seen[#seen]):toBe(22)
		repeated:set(true)
		local before = #seen
		other:set(30)
		expect(#seen):toBe(before)
		dispose(owner)
		Compose.resetWorkCounters()
		source:set(3)
		expect(Compose.readWorkCounters().notifications):toBe(0)
		Compose.setWorkCounters(false)
	end)
	describe("coroutine evaluation isolation", function()
		it("restores a nested formula check after another coroutine evaluates", function(own)
			Support.world()
			local source, offset, suspend = cell(1), cell(10), false
			local inner = formula(function(use)
				local value = use(source)
				if suspend then
					coroutine.yield()
				end
				return value * 2
			end)
			local outer = formula(function(use)
				return use(inner) + use(offset)
			end)
			local independent = scaled(offset, 3)
			own(function()
				outer:dispose()
				inner:dispose()
				independent:dispose()
			end)
			expect(outer:peek()):toBe(12)
			source:set(2)
			suspend = true
			local seen = 0
			local reading = start(function()
				seen = outer:peek()
			end)
			expect(coroutine.status(reading)):toBe "suspended"
			expect(independent:peek()):toBe(30)
			resume(reading)
			expect(seen):toBe(14)
			suspend = false
			source:set(3)
			offset:set(20)
			expect({ outer:peek(), independent:peek() }):toEqual { 26, 60 }
		end)
		it("keeps outer formula dependencies after catching an inner refresh failure", function(own)
			local world = Support.world()
			local source, fallback = cell(1), cell(10)
			local inner = formula(function(use)
				local value = use(source)
				assert(value >= 0, "inner refresh failed")
				return value * 2
			end)
			local outer = formula(function(use)
				local ok, value = pcall(use, inner)
				return if ok then value else use(fallback)
			end)
			own(function()
				outer:dispose()
				inner:dispose()
			end)
			source:set(-1)
			local node = mountNode(world, own, "Label", { Value = outer })
			local function expectValue(value: number)
				expect(world.host.propertyOf(node, "Value")):toBe(value)
			end
			expectValue(10)
			fallback:set(20)
			expectValue(20)
			source:set(3)
			expectValue(6)
			fallback:set(30)
			expectValue(6)
			expect(world.pending()):toBe(0)
		end)
		domainIt(
			"refuses independent reads and cleanup while another unchecked reactive body is suspended",
			function(_, owner)
				local source = cell(0)
				local read: ((Compose.ReadOnlyValue<number>) -> number)? = nil
				local watching = start(function()
					watch(owner, function(use)
						read = use
						use(source)
						coroutine.yield()
					end)
				end)
				assert(read ~= nil)
				local readOk, readFailure = pcall(read, source)
				local cleanupOk, cleanupFailure = pcall(Compose.cleanup, function() end)
				resume(watching)
				dispose(owner)
				expect({ readOk, cleanupOk }):toEqual { false, false }
				expect(tostring(readFailure)):toContain "reactive/no-evaluation"
				expect(tostring(cleanupFailure)):toContain "owner/no-active-owner"
			end
		)
		domainIt("restores each suspended evaluation when another coroutine fails", function(_, first, own)
			local _, second = domain(own)
			local source, seen, runs = cell(0), -1, 0
			local failed = start(function()
				watch(first, function()
					coroutine.yield()
					error("independent_body_failure", 0)
				end)
			end)
			local surviving = start(function()
				watch(second, function(use)
					runs += 1
					if runs == 1 then
						coroutine.yield()
					end
					seen = use(source)
				end)
			end)
			local failedOk, failedCause = coroutine.resume(failed)
			local survived, survivorFailure = coroutine.resume(surviving)
			source:set(7)
			expect({ failedOk, survived, survivorFailure == nil, seen, runs }):toEqual { false, true, true, 7, 2 }
			expect(tostring(failedCause)):toContain "independent_body_failure"
		end)
	end)
	it("accepts cells through the generic readable contract", function()
		local source: Compose.Value<number> = cell(2)
		local readable = cellAsReadable(source)
		local derived: Compose.Value<number> = formula(function(use)
			return use(readable) * 2
		end)
		expect(derived:peek()):toBe(4)
		source:set(3)
		source:update(function(previous)
			return previous + 1
		end)
		expect({ readable:peek(), derived:peek() }):toEqual { 4, 8 }
		derived:dispose()
	end)
	describe("released dependencies", function()
		it("keeps a formula disposed when propagation releases it", function(own)
			for mode = 1, 3 do
				local _, owner = domain(own)
				local source = cell(0)
				local victim: Compose.Value<number>? = nil

				local first = formula(function(use)
					local value = use(source)
					local current = victim
					if value > 0 and current ~= nil then
						current:dispose()
					end
					return if mode == 3 then 0 else value
				end, if mode == 1 then rawequal else nil)
				local target = scaled(if mode == 1 then source else first, 2)
				victim = target
				if mode == 1 then
					listen(owner, first)
				end
				expect(target:peek()):toBe(0)
				source:set(1)
				if mode == 3 then
					expect((pcall(target.peek, target))):toBe(false)
				end
				expectPeekThrows("reactive/disposed-formula", target)
				dispose(owner)
				first:dispose()
			end
		end)
		domainIt("stops the remaining direct listeners when their owner is disposed during delivery", function(_, owner)
			local source = cell(0)
			Compose.owner.watchStatic(owner, source, function(value)
				if value == 1 then
					dispose(owner)
				end
			end)
			local later = listen(owner, source)
			source:set(1)
			expect(#later):toBe(1)
			expectDetached(source)
		end)
		it("disposes an unevaluated formula without running its body", function()
			local calls = 0
			local derived = formula(function()
				calls += 1
				return 1
			end)
			derived:dispose()
			expect(calls):toBe(0)
			expectPeekThrows("disposed", derived)
		end)
		domainIt("unregisters explicitly disposed owned formulas", function(_, owner)
			local derived = Compose.withOwner(owner, function()
				return scaled(cell(1), 1)
			end)
			expect(Compose.owner.size(owner)):toBe(1)
			derived:dispose()
			expect(Compose.owner.size(owner)):toBe(0)
		end)
		domainIt("preserves a borrowed formula after the consuming owner is disposed", function(_, owner)
			local source = cell(1)
			local derived = scaled(source, 2)
			track(owner, readOf(derived))
			dispose(owner)
			source:set(3)
			expect(derived:peek()):toBe(6)
			derived:dispose()
			expectDetached(source)
		end)
		it("unwinds formula dependencies when a mount fails", function()
			local world, source = Support.world(), cell(1)
			expectThrow("failed build", world.runtime.mount, function()
				scaled(source, 1):peek()
				error "failed build"
			end, world.root)
			expectDetached(source)
		end)
		domainIt("keeps fused watch self-disposal from reconnecting or skipping peers", function(_, owner)
			local source, later = cell(0), cell(1)
			local stops: { () -> () } = {}
			local runs = table.create(20, 0)
			for index = 1, 20 do
				stops[index] = Compose.owner.watchTerminal(owner, function(use)
					runs[index] += 1
					if use(source) == 1 and index == 9 then
						stops[index]()
						use(later)
					end
				end)
			end
			source:set(1)
			expect(runs):toEqual(table.create(20, 2))
			expectDetached(later)
			dispose(owner)
			expectDetached(source)
		end)
		domainIt("releases owned formulas with their owner", function(_, owner)
			local source = cell(1)
			local derived = Compose.withOwner(owner, function()
				return scaled(source, 2)
			end)
			track(owner, readOf(derived))
			dispose(owner)
			expectDetached(source)
			expectPeekThrows("disposed", derived)
		end)
		it("supports explicit formula disposal and rejects subsequent reads", function(own)
			local source = cell(3)
			local derived = scaled(source, 2)
			local readable: Compose.ReadOnlyValue<number> = derived
			expect(readable:peek()):toBe(6)
			derived:dispose()
			derived:dispose()
			expectDetached(source)
			expectPeekThrows("disposed", derived)
			local _, owner = domain(own)
			expectThrow("disposed", watch, owner, readOf(derived))
			expectDetached(derived)
		end)
		it("detaches every fused binding when its tree is disposed", function()
			local world, source = Support.world(), cell(0)
			local Host = world.runtime.constructors
			local unmount = world.runtime.mount(function()
				local children = {}
				for index = 1, 20 do
					children[index] = Host.Label {
						Text = function(use)
							return tostring(use(source))
						end,
					}
				end
				return Host.Frame(children)
			end, world.root)
			unmount()
			expectDetached(source)
			source:set(1)
			expect(world.pending()):toBe(0)
		end)
		domainIt("detaches the last direct listener and supports a fresh subscription", function(reactor, owner)
			local source = cell(0)
			local first, stop = listen(owner, source)
			stop()
			stop()
			expectDetached(source)
			source:set(1)
			expect({ #first, pending(reactor) }):toEqual { 1, 0 }
			local second = listen(owner, source)
			source:set(2)
			expect(#first + #second):toBe(3)
			dispose(owner)
			expectDetached(source)
		end)
		domainIt("keeps reads after self-disposal untracked", function(reactor, owner)
			local trigger, later = cell(false), cell(7)
			local seen, calls = 0, 0
			local stop: () -> () = function() end
			stop = watch(owner, function(use)
				calls += 1
				if use(trigger) then
					stop()
					seen = use(later)
					use(trigger)
				end
			end)
			trigger:set(true)
			expect(seen):toBe(7)
			expectDetached(trigger)
			expectDetached(later)
			later:set(8)
			expect({ calls, pending(reactor) }):toEqual { 2, 0 }
		end)
	end)
	describe("formulas that raise", function()
		it("raises again on the next read and recovers after a valid write", function()
			local source = cell(1)
			local derived = formula(rejecting(source, -1, "negative input"))
			expect(derived:peek()):toBe(1)
			source:set(-1)
			expectPeekThrows("negative input", derived)
			expectPeekThrows("negative input", derived)
			source:set(4)
			expect(derived:peek()):toBe(4)
		end)
		domainIt("recovers a dependent formula and watch after the inner formula raised", function(reactor, owner)
			local source = cell(1)
			local outer = scaled(formula(rejecting(source, -1, "negative input")), 2)
			local seen: { number } = {}
			watch(owner, function(use)
				local ok, value = pcall(use, outer)
				if ok then
					table.insert(seen, value)
				end
			end)
			settle(reactor)
			pcall(commit, reactor, source, -1)
			expectPeekThrows("negative input", outer)
			commit(reactor, source, 3)
			expect({ outer:peek(), seen[#seen] }):toEqual { 6, 6 }
		end)
	end)
	describe("a raising formula bound to a host property", function()
		local function recover(world: Support.World, label: Compose.Value<string>)
			pcall(publish, world, label, "")
			publish(world, label, "Ready")
		end
		it("writes the recovered value after a rejected input", function(own)
			local world, label = Support.world(), cell "New"
			local text = formula(rejecting(label, "", "empty label"))
			local node = mountNode(world, own, "Frame", { Text = text })
			expect(world.host.propertyOf(node, "Text")):toBe "New"
			recover(world, label)
			expect(world.host.propertyOf(node, "Text")):toBe "Ready"
		end)
		it("writes the recovered value through a derived formula binding", function(own)
			local world, label = Support.world(), cell "New"
			local checked = formula(rejecting(label, "", "empty label"))
			local shown = formula(function(use)
				return "[" .. use(checked) .. "]"
			end)
			local node = mountNode(world, own, "Frame", { Text = shown, Title = readOf(checked) })
			recover(world, label)
			local shownText, title = world.host.propertyOf(node, "Text"), world.host.propertyOf(node, "Title")
			expect({ shownText, title }):toEqual { "[Ready]", "Ready" }
		end)
	end)
	for _, scoped in { false, true } do
		describe(if scoped then "cleanup inside a watch" else "cleanup inside an owner watch", function()
			domainIt("releases each run's cleanup before the next run and on disposal", function(_, owner)
				local source = cell(0)
				local released: { number } = {}
				local function body(use: Compose.Use)
					local value = use(source)
					Compose.cleanup(function()
						table.insert(released, value)
					end)
				end
				if scoped then
					Compose.withOwner(owner, function()
						Compose.watch(body)
					end)
				else
					watch(owner, body)
				end
				source:set(1)
				source:set(2)
				expect(released):toEqual { 0, 1 }
				dispose(owner)
				expect(released):toEqual { 0, 1, 2 }
			end)
		end)
	end
	describe("a boundary around a raising property formula", function()
		it("owns directive branches and fallbacks without retaining guard scopes on retry", function()
			for _, directives in { false, true } do
				local world = Support.world()
				Compose.inspect.start()
				local label = cell "New"
				local retry: () -> () = function() end
				local function build()
					return world.create "TextLabel" { Text = rejecting(label, "", "empty label") }
				end
				local unmount, root = world.runtime.mount(function()
					return world.create "Frame" {
						Compose.boundary(function()
							return if directives then Compose.show(readOf(cell(true)), build) else build()
						end, function(_, again)
							retry = again
							if not directives then
								return world.create "Frame" {}
							end
							return Compose.fragment(function()
								return { world.create "Frame" {}, world.create "Frame" {} }
							end)
						end),
					}
				end, world.root)
				local baseline = Compose.inspect.snapshot().mounts[1].totalHolding
				for _ = 1, 4 do
					publish(world, label, "")
					expect(#world.host.childrenOf(root)):toBe(if directives then 2 else 1)
					label:set "Restored"
					retry()
					world.settle()
					local children = world.host.childrenOf(root)
					expect({ #children, world.host.kindOf(children[1]) }):toEqual { 1, "TextLabel" }
					expect(Compose.inspect.snapshot().mounts[1].totalHolding):toBe(baseline)
				end
				unmount()
				expect(world.host.leaked()):toEqual { "Root#1" }
				Compose.inspect.stop()
			end
		end)
		it("renders the fallback when a bound formula raises after mount", function(own)
			local world, label = Support.world(), cell "New"
			local text = formula(rejecting(label, "", "empty label"))
			local reported: unknown = nil
			local unmount, root = world.runtime.mount(function()
				return world.create "Frame" {
					Compose.boundary(function()
						return world.create "TextLabel" { Text = text }
					end, function(failure)
						reported = failure
						return world.create "Frame" { Name = "Fallback" }
					end),
				}
			end, world.root)
			own(unmount)
			publish(world, label, "")
			expect(tostring(reported)):toContain "empty label"
			local children = world.host.childrenOf(root)
			expect({ #children, world.host.kindOf(children[1]) }):toEqual { 1, "Frame" }
		end)
	end)
	describe("dynamic dependency churn", function()
		domainIt("forgets a source a rerun no longer reads", function(reactor, owner)
			local useLeft, left, right = cell(true), cell "L", cell "R"
			local seen = track(owner, function(use)
				return if use(useLeft) then use(left) else use(right)
			end)
			expect(seen):toEqual { "L" }
			expectAfter(reactor, useLeft, false, seen, { "L", "R" })
			expectAfter(reactor, left, "L2", seen, { "L", "R" })
			expectAfter(reactor, right, "R2", seen, { "L", "R", "R2" })
		end)
		domainIt("survives a dependency list that grows, shrinks, and reorders", function(reactor, owner)
			local cells, shape = Spec.cells { 1, 2, 3, 4, 5, 6 }, cell { 1, 2, 3 }
			local seen = track(owner, function(use)
				local total = 0
				for _, index in use(shape) do
					total += use(cells[index])
				end
				return total
			end)
			expect(seen):toEqual { 6 }
			expectAfter(reactor, shape, { 1, 2, 3, 4, 5 }, seen, { 6, 15 })
			expectAfter(reactor, shape, { 5, 1 }, seen, { 6, 15, 6 })
			expectAfter(reactor, cells[3], 300, seen, { 6, 15, 6 })
			expectAfter(reactor, cells[5], 50, seen, { 6, 15, 6, 51 })
		end)
	end)
	describe("lifetime is deterministic, and needs no retained handle", function()
		domainIt("keeps running with the dispose thrown away", function(reactor, owner)
			local count = cell(0)
			local seen = track(owner, readOf(count))
			for _ = 1, 200 do
				local junk: { { number } } = {}
				for index = 1, 200 do
					junk[index] = { index }
				end
			end
			expectAfter(reactor, count, 1, seen, { 0, 1 })
		end)
		domainIt("stops exactly when the owner is disposed, not before or after", function(reactor, root)
			local count, child = cell(0), Compose.owner.createChild(root)
			local seen = { (track(root, readOf(count))), (track(child, readOf(count))) }
			expectAfter(reactor, count, 1, seen, { { 0, 1 }, { 0, 1 } })
			dispose(child)
			expectAfter(reactor, count, 2, seen, { { 0, 1, 2 }, { 0, 1 } })
			dispose(root)
			expectAfter(reactor, count, 3, seen, { { 0, 1, 2 }, { 0, 1 } })
		end)
		it("leaves no edge behind on the producer after disposal", function(own)
			Compose.setWorkCounters(true)
			local reactor, owner = domain(own)
			local count = cell(0)
			track(owner, readOf(count))
			dispose(owner)
			Compose.resetWorkCounters()
			commit(reactor, count, 1)
			expect(Compose.readWorkCounters().notifications):toBe(0)
			Compose.setWorkCounters(false)
		end)
	end)
	describe("independent runtimes", function()
		it("preserves outer readers when a nested write settles several other reactors", function(own)
			local source, nested = cell(0), cell(0)
			local outerSeen, nestedSeen = { 0, 0, 0 }, { 0, 0, 0 }
			for index = 1, 3 do
				local _, owner = domain(own)
				watch(owner, function(use)
					local value = use(source)
					outerSeen[index] = value
					if index == 1 then
						nested:set(value)
					end
				end)
			end
			for index = 1, 3 do
				local _, owner = domain(own)
				watch(owner, function(use)
					nestedSeen[index] = use(nested)
				end)
			end
			for value = 1, 2 do
				source:set(value)
				expect({ outerSeen, nestedSeen }):toEqual { { value, value, value }, { value, value, value } }
			end
		end)
		domainIt("do not share a queue, a batch, or an error", function(first, ownerOne, own)
			local _, ownerTwo = domain(own)
			local shared = cell(0)
			local one, two = (track(ownerOne, readOf(shared))), (track(ownerTwo, readOf(shared)))
			Compose.reactor.batch(first, function()
				shared:set(1)
				expect({ #one, #two }):toEqual { 1, 2 }
			end)
			expect(#one):toBe(2)
		end)
		domainIt("keep working after the other one's watch raises", function(first, ownerOne, own)
			local second, ownerTwo = domain(own)
			local trigger = cell(false)
			track(ownerOne, rejecting(trigger, true, "first domain failed"))
			local survived = track(ownerTwo, readOf(trigger))
			expectThrow("first domain failed", trigger.set, trigger, true)
			expect(#survived):toBe(2)
			commit(first, trigger, false)
			settle(second)
			expect(#survived):toBe(3)
		end)
	end)
	describe("writes from inside a drain", function()
		domainIt("re-runs a watch that wrote to something it reads", function(reactor, owner)
			local input, mirror = cell(1), cell(0)
			watch(owner, function(use)
				mirror:set(use(input) * 10)
			end)
			local seen = track(owner, readOf(mirror))
			expect(seen):toEqual { 10 }
			expectAfter(reactor, input, 2, seen, { 10, 20 })
			expect(pending(reactor)):toBe(0)
		end)
		domainIt("lets a watch mark itself from inside its own first run", function(reactor, owner)
			local ticks, runs = cell(0), 0
			watch(owner, function(use)
				local value = use(ticks)
				runs += 1
				if value < 3 then
					ticks:set(value + 1)
				end
			end)
			settle(reactor)
			expect({ ticks:peek(), runs }):toEqual { 3, 4 }
		end)
		domainIt("disposes a watch mid-drain without running it", function(reactor, owner)
			local count = cell(0)
			local stopSecond: Compose.Dispose
			local first = track(owner, function(use)
				if use(count) == 1 then
					stopSecond()
				end
				return use(count)
			end)
			local second, stop = track(owner, readOf(count))
			stopSecond = stop
			expect({ first, second }):toEqual { { 0 }, { 0 } }
			expectAfter(reactor, count, 1, { first, second }, { { 0, 1 }, { 0 } })
		end)
	end)
	local function climb(source: Compose.Value<number>)
		return function(use: Compose.Use)
			source:set(use(source) + 1)
		end
	end
	describe("bounded cascades", function()
		domainIt("raises rather than hanging when a cascade will not settle", function(_, owner)
			expectThrow("did not settle", watch, owner, climb(cell(0)))
		end)
	end)
	describe("recovery after an abandoned drain", function()
		for _, chained in { false, true } do
			local name = if chained
				then "wakes an abandoned watch through a stale formula chain"
				else "wakes the abandoned watch after its feedback stops"
			domainIt(name, function(reactor, owner)
				local source, looping = cell(0), false
				local observed = if chained then scaled(scaled(source, 1, 1), 1, 1) else source
				local seen = track(owner, function(use)
					local value = use(observed)
					if looping then
						source:set(if chained then value else value + 1)
					end
					return value
				end)
				looping = true
				expectThrow("did not settle", source.set, source, 1)
				looping = false
				local before, nextValue = #seen, source:peek() + 1
				expect(pending(reactor)):toBe(0)
				source:set(nextValue)
				expect({ #seen, seen[#seen] }):toEqual { before + 1, if chained then nextValue + 2 else nextValue }
				expect(pending(reactor)):toBe(0)
			end)
		end
		domainIt("keeps marking a watch whose drain gave up", function(reactor, owner)
			local runaway, quiet = cell(0), cell(0)
			local seen = track(owner, readOf(quiet))
			expect(#seen):toBe(1)
			expectThrow("did not settle", watch, owner, climb(runaway))
			expectAfter(reactor, quiet, 1, seen, { 0, 1 })
			expectAfter(reactor, quiet, 2, seen, { 0, 1, 2 })
		end)
	end)
	describe("errors", function()
		domainIt("reports every failing watch in a drain and still runs the rest", function(_, owner)
			local trigger = cell(0)
			track(owner, rejecting(trigger, 1, "first failed"))
			local survivors = track(owner, readOf(trigger))
			track(owner, rejecting(trigger, 1, "third failed"))
			local ok, failure = pcall(trigger.set, trigger, 1)
			expect(ok):toBe(false)
			expect(tostring(failure)):toContain "first failed"
			expect(tostring(failure)):toContain "third failed"
			expect(#survivors):toBe(2)
		end)
		domainIt("keeps the reactor usable after a batch body raises", function(reactor, owner)
			local count = cell(0)
			local seen = track(owner, readOf(count))
			expectThrow("halfway", Compose.reactor.batch, reactor, function()
				count:set(1)
				error "halfway"
			end)
			expect({ count:peek(), #seen, pending(reactor) }):toEqual { 1, 2, 0 }
			expectAfter(reactor, count, 2, seen, { 0, 1, 2 })
		end)
		it("unwinds a failed build through the owner, leaving nothing behind", function()
			local world, fail = Support.world(), cell(false)
			local ok = pcall(world.runtime.mount, function()
				local children = {}
				for index = 1, 5 do
					children[index] = world.create "Row" { Order = index }
				end
				assert(fail:peek(), "build failed")
				return world.create "Frame"(children)
			end, world.root)
			expect({ ok, #world.host.childrenOf(world.root), world.host.liveNodes() }):toEqual { false, 0, 1 }
		end)
	end)
	describe("standing graph memory", function()
		domainIt("returns every edge when a subtree is released", function(reactor, root)
			local count, owners = cell(0), {}
			expect(edgesOf(count)):toBe(0)
			for index = 1, 50 do
				owners[index] = Compose.owner.createChild(root)
				track(owners[index], readOf(count))
			end
			expect(edgesOf(count)):toBe(50)
			for index = 1, 25 do
				dispose(owners[index])
			end
			expect(edgesOf(count)):toBe(25)
			dispose(root)
			expect(edgesOf(count)):toBe(0)
			commit(reactor, count, 1)
			expect(edgesOf(count)):toBe(0)
		end)
		domainIt("does not grow edges when a body re-reads the same shape", function(reactor, owner)
			local a, b = cell(1), cell(2)
			watch(owner, function(use)
				use(a)
				use(b)
			end)
			for step = 1, 40 do
				commit(reactor, a, step)
			end
			expect({ edgesOf(a), edgesOf(b) }):toEqual { 1, 1 }
		end)
	end)
end)
return nil
