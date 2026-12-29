--!strict
local Compose = require "../../src/core"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
type Resource = { serial: number }
type Counts = { created: number, destroyed: { [Resource]: number } }
local function case(name: string, maxRetained: number, body: (Compose.Pool<Resource>, Counts, Compose.Owner) -> ())
	it(name, function()
		local owner, counts: Counts = Compose.createOwner(), { created = 0, destroyed = {} }
		local pool = Compose.withOwner(owner, function()
			return Compose.createPool {
				create = function(): Resource
					counts.created += 1
					return { serial = counts.created }
				end,
				destroy = function(resource: Resource)
					counts.destroyed[resource] = (counts.destroyed[resource] or 0) + 1
				end,
				maxRetained = maxRetained,
			}
		end)
		body(pool, counts, owner)
		Compose.owner.dispose(owner)
	end)
end
local function acquireThree(pool: Compose.Pool<Resource>)
	return pool.acquire(), pool.acquire(), pool.acquire()
end
local function destroyedTimes(counts: Counts): { number }
	local times: { number } = {}
	for _, count in counts.destroyed do
		table.insert(times, count)
	end
	return times
end
describe("pool identity contract", function()
	case("never hands the same resource to two holders at once", 4, function(pool)
		local first, second, third = acquireThree(pool)
		expect({ first.value ~= second.value, first.value ~= third.value, second.value ~= third.value }):toEqual {
			true,
			true,
			true,
		}
		expect(pool.active()):toBe(3)
		local released = first.value
		first.release()
		local fourth = pool.acquire().value
		expect({ fourth == released, fourth ~= second.value, fourth ~= third.value }):toEqual { true, true, true }
	end)
	case("destroys idle and leased resources exactly once on owner disposal", 4, function(pool, counts, owner)
		local idleOne, idleTwo, held = acquireThree(pool)
		idleOne.release()
		idleTwo.release()
		expect({ pool.idle(), pool.active() }):toEqual { 2, 1 }
		Compose.owner.dispose(owner)
		expect({ counts.created, destroyedTimes(counts) }):toEqual { 3, { 1, 1, 1 } }
		held.release()
		expect(counts.destroyed[held.value]):toBe(1)
	end)
	case("bounds retention at maxRetained and reuses newest-idle first, by identity", 2, function(pool, counts)
		local a, b, c = acquireThree(pool)
		local values = { a.value, b.value, c.value }
		a.release()
		b.release()
		c.release()
		expect({ pool.idle(), #destroyedTimes(counts) }):toEqual { 2, 1 }
		local reused = pool.acquire().value
		expect({ table.find(values, reused) ~= nil, counts.destroyed[reused], counts.created }):toEqual { true, nil, 3 }
	end)
	case("keeps a double release from freeing a slot twice", 2, function(pool, counts)
		local lease = pool.acquire()
		local value = lease.value
		lease.release()
		for _ = 1, 50 do
			local reused = pool.acquire()
			expect(reused.value):toBe(value)
			reused.release()
			reused.release()
			expect(pool.idle()):toBe(1)
		end
		expect(counts.created):toBe(1)
		expect(pool.acquire().value ~= pool.acquire().value):toBe(true)
	end)
end)
return nil
