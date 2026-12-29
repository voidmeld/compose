--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
type Counts = { created: number, destroyed: number }
local function makePool(maxRetained: number, reset: (({ id: number }) -> ())?)
	local owner, counts: Counts = Compose.createOwner(), { created = 0, destroyed = 0 }
	local pool = Compose.withOwner(owner, function()
		return Compose.createPool {
			create = function()
				counts.created += 1
				return { id = counts.created }
			end,
			reset = reset,
			destroy = function()
				counts.destroyed += 1
			end,
			maxRetained = maxRetained,
		}
	end)
	return pool, counts, owner
end
describe("resource pool", function()
	it("drains pools and keyed caches after every destroy callback fails", function()
		for _, kind in { "pool", "keyed-cache" } do
			local owner, destroyed = Compose.createOwner(), 0
			local function destroy(_value: unknown): ()
				destroyed += 1
				error "destroy refused"
			end
			local empty = Compose.withOwner(owner, function()
				if kind == "pool" then
					local pool = Compose.createPool {
						create = function()
							return {}
						end,
						destroy = destroy,
						maxRetained = 2,
					}
					pool.acquire().release()
					pool.acquire()
					pool.acquire()
					return function()
						return pool.idle() + pool.active()
					end
				end
				local cache = Compose.createKeyedCache {
					build = function(key: number)
						return key
					end,
					destroy = destroy,
					maxRetained = 2,
				}
				cache.get(1)
				cache.get(2)
				return cache.size
			end)
			expect(function()
				Compose.owner.dispose(owner)
			end):toThrow("2 " .. kind .. " resource destroy failures")
			expect({ destroyed, empty() }):toEqual { 2, 0 }
			Compose.owner.dispose(owner)
			expect(destroyed):toBe(2)
		end
	end)
	it("reuses reset resources and releases everything exactly once", function()
		local resets, reset = Support.tally()
		local pool, counts, owner = makePool(1, reset)
		local first = pool.acquire()
		first.release()
		first.release()
		local second = pool.acquire()
		expect({ second.value.id, counts.created, resets.count }):toEqual { 1, 1, 1 }
		Compose.owner.dispose(owner)
		expect(counts.destroyed):toBe(1)
		second.release()
		expect(counts.destroyed):toBe(1)
	end)
	it("destroys overflow instead of retaining without bound", function()
		local pool, counts, owner = makePool(0)
		pool.acquire().release()
		expect(counts.destroyed):toBe(1)
		Compose.owner.dispose(owner)
		expect(counts.destroyed):toBe(1)
	end)
	it("destroys a resource whose reset fails instead of poisoning the pool", function()
		local pool, counts, owner = makePool(1, function()
			error "cannot reset"
		end)
		expect(pool.acquire().release):toThrow "cannot reset"
		expect({ counts.destroyed, pool.idle(), pool.active() }):toEqual { 1, 0, 0 }
		Compose.owner.dispose(owner)
		expect(counts.destroyed):toBe(1)
	end)
	it("requires an explicit finite retention bound", function()
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			local unbounded = {
				create = function()
					return {}
				end,
				destroy = function() end,
			}
			Support.invalidCall("retained-memory bound", Compose.createPool, unbounded)
		end)
		Compose.owner.dispose(owner)
	end)
end)
return nil
