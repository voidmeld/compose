--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
type Entry = { key: string, serial: number }
type Fixture = {
	cache: Compose.KeyedCache<string, Entry>,
	destroyed: { Entry },
	builds: () -> number,
	owner: Compose.Owner,
}
local function withCache(maxRetained: number, body: (Fixture) -> (), touch: ((string, Entry) -> ())?)
	local owner, builds, destroyed: { Entry } = Compose.createOwner(), 0, {}
	local cache = Compose.withOwner(owner, function()
		return Compose.createKeyedCache {
			build = function(key: string): Entry
				builds += 1
				return { key = key, serial = builds }
			end,
			destroy = function(value: Entry)
				table.insert(destroyed, value)
			end,
			maxRetained = maxRetained,
			touch = touch,
		}
	end)
	body {
		cache = cache,
		destroyed = destroyed,
		builds = function(): number
			return builds
		end,
		owner = owner,
	}
	Compose.owner.dispose(owner)
end
local function case(name: string, maxRetained: number, body: (Fixture) -> ())
	it(name, function()
		withCache(maxRetained, body)
	end)
end
local function noop() end
describe("keyed cache", function()
	case("builds once per key and returns the cached value on a repeat get", 4, function(fixture)
		local cache = fixture.cache
		expect({ cache.get "sword" == cache.get "sword", fixture.builds(), cache.size() }):toEqual { true, 1, 1 }
	end)
	it("evicts the least-recently-used entry once over the cap", function()
		for _, touch in { false, true } do
			withCache(2, function(fixture)
				local cache = fixture.cache
				local sword, shield = cache.get "sword", cache.get "shield"
				expect(cache.size()):toBe(2)
				if touch then
					cache.get "sword"
				end
				cache.get "helmet"
				expect({ cache.size(), #fixture.destroyed }):toEqual { 2, 1 }
				expect(fixture.destroyed[1]):toBe(if touch then shield else sword)
				expect(cache.peek(if touch then "shield" else "sword")):toBe(nil)
				expect(cache.peek(if touch then "sword" else "shield")):toBe(if touch then sword else shield)
				expect(cache.peek "helmet" ~= nil):toBe(true)
			end)
		end
	end)
	case("keys() reports recency order, least-recently-used first", 4, function(fixture)
		for _, key in { "a", "b", "c", "a" } do
			fixture.cache.get(key)
		end
		expect(fixture.cache.keys()):toEqual { "b", "c", "a" }
	end)
	case("evict() destroys one entry and no-ops for a key that is not retained", 4, function(fixture)
		local sword = fixture.cache.get "sword"
		for _ = 1, 2 do
			fixture.cache.evict "sword"
			expect({ fixture.destroyed, fixture.cache.size() }):toEqual { { sword }, 0 }
		end
	end)
	case("peek never builds and never affects recency", 4, function(fixture)
		expect({ fixture.cache.peek "sword", fixture.builds() }):toEqual { nil, 0 }
	end)
	case("disposing the owner destroys every retained entry exactly once", 4, function(fixture)
		fixture.cache.get "sword"
		fixture.cache.get "shield"
		for _ = 1, 2 do
			Compose.owner.dispose(fixture.owner)
			expect(#fixture.destroyed):toBe(2)
		end
		Support.invalidCall("disposed", fixture.cache.get, "sword")
	end)
	it("fires the touch hook on both a miss and a hit, without changing eviction", function()
		local touches: { string } = {}
		withCache(4, function(fixture)
			fixture.cache.get "sword"
			fixture.cache.get "sword"
			expect(touches):toEqual { "sword", "sword" }
		end, function(key)
			table.insert(touches, key)
		end)
	end)
	it("requires an explicit finite retention bound", function()
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			local unbounded = { build = tostring, destroy = noop }
			Support.invalidCall("retained-entry bound", Compose.createKeyedCache, unbounded)
		end)
		Compose.owner.dispose(owner)
	end)
	it("requires an active owner", function()
		expect(function()
			Compose.createKeyedCache { build = tostring, destroy = noop, maxRetained = 4 }
		end):toThrow "createKeyedCache ran outside an owner"
	end)
	it("destroys overflow instead of retaining without bound when maxRetained is 0", function()
		local destroyed: { Entry } = {}
		withCache(0, function(fixture)
			destroyed = fixture.destroyed
			fixture.cache.get "sword"
			fixture.cache.get "shield"
			expect({ #destroyed, fixture.cache.size() }):toEqual { 1, 1 }
		end)
		expect(#destroyed):toBe(2)
	end)
end)
return nil
