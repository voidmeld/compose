--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, watch, dispose = Compose.cell, Compose.formula, Compose.owner.watch, Compose.owner.dispose
local domain, resume, scaled, track = Spec.ownedDomain, Spec.resume, Spec.scaled, Spec.track
local expectThrow, listen, readOf, record = Support.invalidCall, Spec.listen, Support.readOf, Support.record
local domainIt, mountNode, pending = Spec.domainIt, Spec.mountNode, Compose.reactor.pending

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
end)
return nil
