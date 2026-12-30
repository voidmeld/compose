--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, watch, dispose = Compose.cell, Compose.formula, Compose.owner.watch, Compose.owner.dispose
local commit, domain, scaled, track = Spec.commit, Spec.ownedDomain, Spec.scaled, Spec.track
local expectThrow, readOf, record, domainIt = Support.invalidCall, Support.readOf, Support.record, Spec.domainIt
local expectAfter, mountNode, pending, publish = Spec.expectAfter, Spec.mountNode, Compose.reactor.pending, Spec.publish
local settle = Compose.reactor.settle

local function edgesOf(source: unknown): number
	local total, edge = 0, record(source).first
	while edge ~= nil do
		total += 1
		edge = if record(edge).effect == nil then record(edge)[4] else nil
	end
	return total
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

describe("falsifiers", function()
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
