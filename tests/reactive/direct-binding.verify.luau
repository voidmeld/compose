--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, watchStatic = Compose.cell, Compose.formula, Compose.owner.watchStatic
local domain, domainIt, scaled = Spec.ownedDomain, Spec.domainIt, Spec.scaled
local expectThrow, readOf = Support.invalidCall, Support.readOf

type Own = (() -> ()) -> ()
type Bound = Compose.ReadOnlyValue<unknown> | ((Compose.Use) -> unknown)

local function mountLabel(world: Support.World, own: Own, key: string, bound: Bound): (() -> unknown, () -> number)
	local node = Spec.mountNode(world, own, "Label", { [key] = bound })
	world.host.resetCounts()
	return function()
		return world.host.propertyOf(node, key)
	end, function()
		return world.host.counts().setProperty
	end
end
local function textOf(source: Compose.Value<number>): (Compose.Use) -> string
	return function(use)
		return tostring(use(source))
	end
end
local function setAll(source: Compose.Value<number>, ...: number)
	for _, value in { ... } do
		source:set(value)
	end
end
local function expectFailures(body: () -> (), ...: string)
	local ok, failure = pcall(body)
	expect(ok):toBe(false)
	for _, message in { ... } do
		expect(tostring(failure)):toContain(message)
	end
end
local function interceptedRuntime(world: Support.World, after: (string, unknown) -> ()): Compose.Runtime
	local render = table.clone(world.host.adapter.render)
	local write = render.setProperty
	render.setProperty = function(node, key, value)
		write(node, key, value)
		after(key, value)
	end
	local host = table.clone(world.host.adapter)
	host.render = render
	return Compose.createRuntime(host)
end

describe("direct property bindings", function()
	it("writes every binding of a shared cell after a batch that writes it twice", function(own)
		local world, source = Support.world(), cell(0)
		local first, second = mountLabel(world, own, "Text", source), mountLabel(world, own, "Text", source)
		for _, writes in { { 1, 2 }, { 3 }, { 4, 5 }, { 6 } } do
			world.batch(function()
				setAll(source, table.unpack(writes))
			end)
			expect({ first(), second() }):toEqual { writes[#writes], writes[#writes] }
		end
	end)
	domainIt("continues a single queued listener through failures and appended work", function(reactor, owner)
		local source, nextSource = cell(0), cell(0)
		local seen: { string } = {}
		watchStatic(owner, nextSource, function(value)
			if value > 0 then
				table.insert(seen, "next " .. tostring(value))
				if value == 1 then
					error("appended listener failed", 0)
				end
			end
		end)
		watchStatic(owner, source, function(value)
			if value > 0 then
				table.insert(seen, "source " .. tostring(value))
				nextSource:set(value)
				if value == 1 then
					error("single listener failed", 0)
				end
			end
		end)
		local function batchWrite(value: number)
			Compose.reactor.batch(reactor, function()
				source:set(value)
			end)
		end
		expectFailures(function()
			batchWrite(1)
		end, "single listener failed", "appended listener failed")
		expect({ table.concat(seen, ","), Compose.reactor.pending(reactor) }):toEqual { "source 1,next 1", 0 }
		batchWrite(2)
		expect(table.concat(seen, ",")):toBe "source 1,next 1,source 2,next 2"
		expect(Compose.reactor.pending(reactor)):toBe(0)
	end)
	it("continues formula bindings after a refresh fails and recovers on the next write", function(own)
		local world, source = Support.world(), cell(0)
		local first = formula(function(use)
			local value = use(source)
			if value == 1 then
				error("bound formula failed", 0)
			end
			return value * 2
		end)
		local second = scaled(source, 1, 10)
		own(function()
			first:dispose()
			second:dispose()
		end)
		local dispose, frame = world.runtime.mount(function()
			return world.create "Frame" {
				world.create "Label" { Value = first },
				world.create "Label" { Value = second },
			}
		end, world.root)
		own(dispose)
		local labels = world.host.childrenOf(frame)
		local function batchWrite(value: number)
			world.batch(function()
				source:set(value)
			end)
		end
		local function state(): { unknown }
			local left, right = labels[1], labels[2]
			return { world.host.propertyOf(left, "Value"), world.host.propertyOf(right, "Value"), world.pending() }
		end
		expectThrow("bound formula failed", batchWrite, 1)
		expect(state()):toEqual { 0, 11, 0 }
		batchWrite(2)
		expect(state()):toEqual { 4, 12, 0 }
	end)
	domainIt("reports both an immediate listener failure and a queued listener failure", function(_, owner)
		local source, queued, seen = cell(0), cell(0), 0
		watchStatic(owner, queued, function(value)
			seen = value
			if value == 1 then
				error("queued listener failed", 0)
			end
		end)
		watchStatic(owner, source, function(value)
			if value > 0 then
				queued:set(value)
			end
			if value == 1 then
				error("immediate listener failed", 0)
			end
		end)
		expectFailures(function()
			source:set(1)
		end, "immediate listener failed", "queued listener failed")
		source:set(2)
		expect(seen):toBe(2)
	end)
	for _, terminal in { true, false } do
		local kind = if terminal then "terminal" else "listener"
		local group = if terminal then "terminal bindings" else "listeners"
		it(`continues outer {group} after a nested {kind} group fails`, function(own)
			local _, outer = domain(own, if terminal then nil else Support.world().runtime.reactor)
			local _, inner = domain(own, if terminal then nil else Support.world().runtime.reactor)
			local source, nested = cell(0), cell(0)
			local outerSeen, innerSeen, failing = 0, 0, true
			local function attach(owner: Compose.Owner, target: Compose.Value<number>, body: (number) -> ())
				if terminal then
					Compose.owner.watchTerminal(owner, function(use)
						body(use(target))
					end)
				else
					watchStatic(owner, target, body)
				end
			end
			if terminal then
				attach(inner, nested, function() end)
			end
			attach(inner, nested, function(value)
				if value > 0 and failing then
					error(`nested {kind} failed`, 0)
				end
			end)
			attach(inner, nested, function(value)
				innerSeen = value
			end)
			if terminal then
				attach(outer, source, function() end)
			end
			attach(outer, source, function(value)
				if value > 0 then
					nested:set(value)
				end
			end)
			attach(outer, source, function(value)
				outerSeen = value
			end)
			expectThrow(`nested {kind} failed`, source.set, source, 1)
			expect({ innerSeen, outerSeen }):toEqual { 1, 1 }
			failing = false
			source:set(2)
			expect({ innerSeen, outerSeen }):toEqual { 2, 2 }
		end)
	end
	it("can append after either end of a two-listener group is removed", function(own)
		local _, owner = Support.worldWithOwner(own)
		local source = cell(0)
		local seen: { number } = {}
		local function listen(id: number)
			return watchStatic(owner, source, function(value)
				seen[id] = value
			end)
		end
		local stop = listen(1)
		for index = 2, 5 do
			local remove = listen(index)
			source:set(index)
			expect(seen[index]):toBe(index)
			if index % 2 == 0 then
				remove()
			else
				stop()
				stop = remove
			end
		end
		source:set(6)
		expect(seen):toEqual { 3, 2, 5, 4, 6 }
		stop()
		source:set(7)
		expect(seen[5]):toBe(6)
	end)
	it("keeps new consumers live when a direct listener group changes", function(own)
		local first, second = Support.world(), Support.world()
		local _, left = domain(own, first.runtime.reactor)
		local _, right = domain(own, second.runtime.reactor)
		local source, seen = cell(0), { 0, 0, 0, 0 }
		local function listen(owner: Compose.Owner, id: number)
			return watchStatic(owner, source, function(value)
				seen[id] = value
			end)
		end
		local stopFirst, stopSecond = listen(left, 1), listen(left, 2)
		source:set(1)
		local stopThird = listen(right, 3)
		source:set(2)
		expect(seen):toEqual { 2, 2, 2, 0 }
		stopFirst()
		source:set(3)
		expect(seen):toEqual { 2, 3, 3, 0 }
		stopSecond()
		stopThird()
		listen(left, 1)
		Compose.withOwner(left, function()
			local doubled = scaled(source, 2)
			Compose.watch(function(use)
				seen[4] = use(doubled)
			end)
		end)
		source:set(4)
		expect(seen):toEqual { 4, 3, 3, 8 }
	end)
	it("restores a coalesced setter after an abandoned terminal cascade", function(own)
		local world, owner = Support.worldWithOwner(own)
		local source, looping, seen = cell(0), false, 0
		Compose.owner.watchTerminal(owner, function(use)
			seen = use(source)
			if looping then
				setAll(source, seen + 1, seen + 2, seen + 3)
			end
		end)
		looping = true
		expectThrow("did not settle", source.set, source, 1)
		looping = false
		local nextValue = source:peek() + 1
		source:set(nextValue)
		expect({ seen, world.pending() }):toEqual { nextValue, 0 }
	end)
	it("writes a function-bound property only when its value changes", function(own)
		local world, selected, runs = Support.world(), cell(1), 0
		local value, writes = mountLabel(world, own, "Value", function(use: Compose.Use)
			runs += 1
			return if use(selected) == 7 then "chosen" else "idle"
		end)
		for index = 2, 6 do
			selected:set(index)
			world.settle()
		end
		expect({ runs, writes() }):toEqual { 6, 0 }
		selected:set(7)
		world.settle()
		expect({ value(), writes() }):toEqual { "chosen", 1 }
	end)
	it("writes an unchanged function-bound value again after the host changed the property", function(own)
		local world, request = Support.world(), cell(1)
		local node = Spec.mountNode(world, own, "Label", {
			Value = function(use: Compose.Use)
				use(request)
				return 0
			end,
		})
		world.host.adapter.render.setProperty(node, "Value", 300)
		world.host.resetCounts()
		request:set(2)
		world.settle()
		expect({ world.host.propertyOf(node, "Value"), world.host.counts().setProperty }):toEqual { 0, 1 }
		request:set(3)
		world.settle()
		expect(world.host.counts().setProperty):toBe(1)
	end)
	it("keeps cached setters valid after flushes and value type changes", function(own)
		local world = Support.world()
		local initial: unknown = 0
		local source = cell(initial)
		local saved, comparisons = source.set, 0
		local class = {
			__eq = function(_first: {}, _second: {}): boolean
				comparisons += 1
				return false
			end,
		}
		local first, second = setmetatable({}, class), setmetatable({}, class)
		local value = mountLabel(world, own, "Value", readOf(source))
		world.batch(function()
			source:set(1)
			source:set(2)
			saved = source.set
			source:set(3)
			source:set(first)
			saved(source, second)
			source:set(first)
		end)
		expect({ comparisons, rawequal(value(), first) }):toEqual { 2, true }
		saved(source, 4)
		expect(value()):toBe(4)
	end)
	it("recovers a queued terminal that fails before reading its source", function(own)
		local world, source, failing = Support.world(), cell(0), false
		local value = mountLabel(world, own, "Value", function(use: Compose.Use)
			if failing then
				error("failed before read", 0)
			end
			return use(source)
		end)
		failing = true
		expectThrow("failed before read", world.batch, function()
			setAll(source, 1, 2, 3)
		end)
		failing = false
		source:set(4)
		expect({ value(), world.pending() }):toEqual { 4, 0 }
	end)
	it("restores notifications after a queued body runs, fails or gains another reader", function(own)
		local world, source, fail = Support.world(), cell(0), false
		local text = mountLabel(world, own, "Text", function(use: Compose.Use)
			if fail then
				error("binding failed", 0)
			end
			return tostring(use(source))
		end)
		world.batch(function()
			setAll(source, 1, 2)
			local seen = -1
			own(world.runtime:watch(function(use: Compose.Use)
				seen = use(source)
			end))
			source:set(3)
			expect(seen):toBe(2)
		end)
		expect(text()):toBe "3"
		fail = true
		expectThrow("binding failed", world.batch, function()
			setAll(source, 4, 5)
		end)
		fail = false
		source:set(6)
		expect({ text(), world.pending() }):toEqual { "6", 0 }
	end)
	it("keeps instrumentation accurate when enabled after a binding is queued", function(own)
		local world, source = Support.world(), cell(0)
		own(function()
			Compose.setWorkCounters(false)
			Compose.setYieldChecking(false)
		end)
		local text = mountLabel(world, own, "Text", textOf(source))
		world.batch(function()
			setAll(source, 1, 2)
			Compose.setWorkCounters(true)
			Compose.resetWorkCounters()
			setAll(source, 3, 3)
		end)
		local counters = Compose.readWorkCounters()
		expect({ counters.cellWrites, counters.cellWritesSuppressed }):toEqual { 1, 1 }
		Compose.setWorkCounters(false)
		world.batch(function()
			source:set(4)
			Compose.setYieldChecking(true)
			source:set(5)
		end)
		expect(text()):toBe "5"
	end)
	it("coalesces cell and body writes through nested batches", function(own)
		local world, source = Support.world(), cell(0)
		local node = Spec.mountNode(world, own, "Label", { Value = source, Text = textOf(source) })
		world.host.resetCounts()
		local function state(): { unknown }
			local host = world.host
			return { host.propertyOf(node, "Value"), host.propertyOf(node, "Text"), host.counts().setProperty }
		end
		world.batch(function()
			source:set(1)
			world.batch(function()
				for value = 2, 500 do
					source:set(value)
				end
			end)
			world.settle()
			expect(state()):toEqual { 0, "0", 0 }
		end)
		expect(state()):toEqual { 500, "500", 2 }
		expect(world.pending()):toBe(0)
	end)
	it("commits coherent formula values in first notification order", function(own)
		local world, first, second = Support.world(), cell(0), cell(0)
		local order: { string } = {}
		local runtime = interceptedRuntime(world, function(key, value)
			table.insert(order, key .. "=" .. tostring(value))
		end)
		own(function()
			runtime:dispose()
		end)
		own((runtime.mount(function()
			local firstNode = runtime.create "Label" { First = first }
			local secondNode = runtime.create "Label" {
				Sum = function(use: Compose.Use)
					return use(first) + use(second)
				end,
			}
			return runtime.create "Frame" { firstNode, secondNode }
		end, world.root)))
		table.clear(order)
		runtime:batch(function()
			first:set(1)
			second:set(2)
			first:set(3)
			expect(order):toEqual {}
		end)
		expect(order):toEqual { "First=3", "Sum=5" }
	end)
	it("stops remaining property writes when disposed during notification", function(own)
		local world, source, writes = Support.world(), cell(0), 0
		local dispose: () -> () = function() end
		local runtime = interceptedRuntime(world, function(_, value)
			if value == 1 then
				writes += 1
				dispose()
			end
		end)
		dispose = runtime.mount(function()
			local children = {}
			for index = 1, 3 do
				children[index] = runtime.create "Label" { Value = source }
			end
			return runtime.create "Frame"(children)
		end, world.root)
		own(dispose)
		setAll(source, 1, 2)
		expect({ writes, #world.host.childrenOf(world.root), world.pending() }):toEqual { 1, 0, 0 }
	end)
	it("retracks a bound formula after its dependencies change inside a batch", function(own)
		local world, choose, first, second = Support.world(), cell(true), cell(1), cell(10)
		local derived = formula(function(use: Compose.Use)
			return if use(choose) then use(first) else use(second)
		end)
		own(function()
			derived:dispose()
		end)
		local value, writes = mountLabel(world, own, "Value", derived)
		world.batch(function()
			setAll(first, 2, 3)
			expect(derived:peek()):toBe(3)
			first:set(4)
			choose:set(false)
			setAll(second, 20, 30)
			expect(derived:peek()):toBe(30)
			second:set(40)
		end)
		expect({ value(), writes() }):toEqual { 40, 1 }
		first:set(5)
		expect(writes()):toBe(1)
		second:set(50)
		expect(value()):toBe(50)
	end)
end)
return nil
