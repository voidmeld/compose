--!strict
local Test = require "../harness"
local Pool = require "../../src/roblox/spatial-billboard-pool"
local Fade = require "../../src/roblox/camera-proximity-fade"
local describe, it, expect = Test.describe, Test.it, Test.expect
describe("World overlays", function()
	it("culls before allocation, retains assignments and reuses hidden overlays", function()
		local created, destroyed = 0, 0
		local checked: { number } = {}
		local visible: { [number]: number } = {}
		local options: Pool.Options<number, number> = {
			capacity = 2,
			maxDistance = 5,
			distance = function(id)
				return id
			end,
			occluded = function(id)
				table.insert(checked, id)
				return id == 2
			end,
			create = function()
				created += 1
				return created
			end,
			show = function(slot, id)
				visible[slot] = id
			end,
			hide = function(slot)
				visible[slot] = nil
			end,
			destroy = function()
				destroyed += 1
			end,
		}
		local pool = Pool.create(options)
		pool.update { 6, 2, 5, 5, 1, 3 }
		expect(checked):toEqual { 2, 5, 1 }
		pool.update { 1, 3 }
		expect(visible):toEqual { 3, 1 }
		pool.update { 1 }
		expect(visible[1]):toBe(nil)
		pool.dispose()
		pool.dispose()
		expect(created):toBe(2)
		expect(destroyed):toBe(2)
	end)
	it("restores borrowed values on removal, distance and disposal", function()
		local values: { [string]: number } = { a = 0.25, b = 0.75 }
		local distance = 3
		local options: Fade.Options<string> = {
			near = 1,
			far = 5,
			distance = function()
				return distance
			end,
			read = function(id)
				return values[id]
			end,
			write = function(id, value)
				values[id] = value
			end,
		}
		local fade = Fade.create(options)
		fade.update { "a", "b" }
		expect(values.a):toBe(0.5)
		expect(values.b):toBe(0.75)
		distance = 0
		fade.update { "b" }
		expect(values.a):toBe(0.25)
		expect(values.b):toBe(1)
		distance = 5
		fade.update { "b" }
		expect(values.b):toBe(0.75)
		distance = 1
		fade.update { "a" }
		fade.dispose()
		fade.dispose()
		expect(values.a):toBe(0.25)
	end)

	it("attempts every restoration and retries only failed writes", function()
		local attempts = 0
		local options: Fade.Options<number> = {
			near = 0,
			far = 1,
			distance = function()
				return 0
			end,
			read = function()
				return 0
			end,
			write = function(id, value)
				if value == 0 then
					attempts += 1
					if id == 1 and attempts <= 2 then
						error "unavailable"
					end
				end
			end,
		}
		local fade = Fade.create(options)
		fade.update { 1, 2 }
		local ok = pcall(fade.dispose)
		expect(ok):toBe(false)
		expect(attempts):toBe(2)
		fade.dispose()
		expect(attempts):toBe(3)
	end)
end)
return nil
