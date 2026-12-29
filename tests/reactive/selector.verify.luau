--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, formula, selector, watch = Compose.cell, Compose.formula, Compose.selector, Compose.owner.watch
local function rootIt(name: string, body: (Compose.Owner) -> ())
	it(name, function()
		Compose.withRootOwner(body)
	end)
end
local function domain(own: (() -> ()) -> ()): Compose.Owner
	local owner = Compose.createOwner(Compose.reactor.create())
	own(function()
		Compose.owner.dispose(owner)
	end)
	return owner
end
local function guarded(source: Compose.Value<number>, rejected: number, message: string)
	local runs = { 0 }
	local checked = formula(function(use)
		runs[1] += 1
		local value = use(source)
		assert(value ~= rejected, message)
		return value
	end)
	return checked, runs
end
describe("selector", function()
	rootIt("keeps unobserved formulas lazy and cuts off equal results through diamonds", function(owner)
		local source, derivations, runs = cell(1), 0, 0
		local parity = formula(function(use)
			derivations += 1
			return use(source) % 2
		end)
		local left = formula(function(use)
			return use(parity) + 10
		end)
		local right = formula(function(use)
			return use(parity) + 20
		end)
		source:set(3)
		expect(derivations):toBe(0)
		watch(owner, function(use)
			expect(use(right) - use(left)):toBe(10)
			runs += 1
		end)
		source:set(5)
		expect({ derivations, runs }):toEqual { 2, 1 }
		source:set(6)
		expect({ derivations, runs }):toEqual { 3, 2 }
	end)
	rootIt("notifies only the old and new keys among 500 projections", function(owner)
		local selected, runs = cell(1), 0
		local select = selector(selected)
		for key = 1, 500 do
			local active = select(key)
			expect(select(key)):toBe(active)
			watch(owner, function(use)
				expect(use(active)):toBe(selected:peek() == key)
				runs += 1
			end)
		end
		expect(runs):toBe(500)
		for key = 2, 401 do
			selected:set(key)
		end
		expect(runs):toBe(1300)
		selected:set(401)
		expect(runs):toBe(1300)
	end)
	rootIt("keeps direct reads and diamonds coherent across batches and formula sources", function(owner)
		local source = cell(1)
		local derived = formula(function(use)
			return use(source) * 2
		end)
		local select = selector(derived)
		local first, second = select(2), select(4)
		local combined = formula(function(use)
			return `{use(first)}:{use(second)}:{use(derived)}`
		end)
		local seen: { string } = {}
		watch(owner, function(use)
			table.insert(seen, `{use(source)}:{use(combined)}`)
		end)
		Compose.reactor.batch(assert(owner.reactor), function()
			source:set(2)
			expect({ first:peek(), second:peek() }):toEqual { false, true }
			source:set(3)
			expect(#seen):toBe(1)
		end)
		expect(seen):toEqual { "1:true:false:2", "3:false:false:6" }
		source:set(2)
		expect(seen):toEqual { "1:true:false:2", "3:false:false:6", "2:false:true:4" }
	end)
	rootIt("supports nil, false, and identity keys with no subscribers", function()
		expect(selector(cell(nil))(nil):peek()):toBe(true)
		local flag = cell(false)
		local flags = selector(flag)
		expect(flags(false):peek()):toBe(true)
		flag:set(true)
		expect({ flags(false):peek(), flags(true):peek() }):toEqual { false, true }
		local first, second = {}, {}
		local object = cell(first)
		local objects = selector(object)
		object:set(second)
		expect({ objects(first):peek(), objects(second):peek() }):toEqual { false, true }
	end)
	rootIt("routes nil transitions and chained selectors before readers run", function(owner)
		local initial: number? = nil
		local source: Compose.Value<number?>, runs = cell(initial), 0
		local absent = selector(source)(nil)
		local present = selector(absent)(false)
		expect(Compose.isValue(absent)):toBe(true)
		watch(owner, function(use)
			local value = use(source)
			expect({ use(absent), use(present) }):toEqual { value == nil, value ~= nil }
			runs += 1
		end)
		source:set(1)
		source:set(2)
		source:set(nil)
		expect(runs):toBe(4)
	end)
	it("unwinds owned selectors and rejects reads after disposal", function()
		local owner, source = Compose.createOwner(Compose.reactor.create()), cell(1)
		local select = Compose.withOwner(owner, function()
			return selector(source)
		end)
		local active = select(1)
		Compose.owner.dispose(owner)
		Compose.owner.dispose(owner)
		source:set(2)
		Support.invalidCall("reactive/disposed-selector", active.peek, active)
		Support.invalidCall("reactive/disposed-selector", select, 2)
		Support.invalidCall("selector/no-active-owner", selector, source)
	end)
	it("uses key identity and settles independent reactors despite a failing reader", function(own)
		local model, view, calls = domain(own), domain(own), 0
		local equality = {
			__eq = function(): boolean
				return true
			end,
		}
		local a, b = setmetatable({}, equality), setmetatable({}, equality)
		local source = cell(a, function()
			return false
		end)
		local select = Compose.withOwner(model, function()
			return selector(source)
		end)
		local active = select(a)
		expect(select(b):peek()):toBe(false)
		watch(model, function(use)
			assert(use(active), "reader failed")
		end)
		watch(view, function(use)
			use(active)
			calls += 1
		end)
		Support.invalidCall("reader failed", source.set, source, b)
		expect({ calls, select(b):peek() }):toEqual { 2, true }
	end)
	rootIt("recovers subscriptions after a formula source raises", function(owner)
		local source, seen: { boolean } = cell(1), {}
		local derived = guarded(source, 2, "source failed")
		local active = selector(derived)(1)
		watch(owner, function(use)
			table.insert(seen, use(active))
		end)
		Support.invalidCall("source failed", source.set, source, 2)
		source:set(3)
		expect(seen):toEqual { true, false }
	end)
	rootIt("releases a failed construction while preserving its borrowed source", function(owner)
		local source = cell(1)
		local derived, runs = guarded(source, 1, "initial source failed")
		local resources = Compose.owner.size(owner)
		Support.invalidCall("initial source failed", selector, derived)
		local afterFail = Compose.owner.size(owner)
		source:set(2)
		expect({ afterFail, runs[1], derived:peek() }):toEqual { resources, 1, 2 }
	end)
end)
return nil
