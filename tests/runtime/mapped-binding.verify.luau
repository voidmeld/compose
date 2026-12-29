--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local publish = Spec.publish

local function created(world: Support.World, owner: Compose.Owner, props: Compose.Props, replacement: Compose.Props?)
	return Compose.withOwner(owner, function()
		local node = world.create "Frame"(props)
		if replacement ~= nil then
			world.runtime.decorate(node, replacement)
		end
		return node
	end)
end

describe("mapped bindings", function()
	it("retains mapped attribute failure recovery, replacement and borrowed cleanup", function(own)
		local world, owner = Support.worldWithOwner(own)
		local source, replacement = Compose.cell(1), Compose.cell(10)
		local borrowed = world.host.makeNode "Frame"
		local function expectValue(expected: unknown)
			expect(world.host.attributeOf(borrowed, "Value")):toBe(expected)
		end
		Compose.withOwner(owner, function()
			world.runtime.borrow(borrowed)
			world.runtime.decorate(borrowed, {
				Attributes = {
					Value = Compose.map(source, function(value: number): number
						if value == 2 then
							error("mapped attribute rejected", 0)
						end
						return value * 2
					end),
				},
			})
		end)
		expectValue(2)
		expect(function()
			publish(world, source, 2)
		end):toThrow "mapped attribute rejected"
		expectValue(2)
		publish(world, source, 3)
		expectValue(6)
		Compose.withOwner(owner, function()
			world.runtime.decorate(borrowed, { Attributes = { Value = Compose.map(replacement, tostring) } })
		end)
		source:set(4)
		publish(world, replacement, 11)
		expectValue "11"
		Compose.owner.dispose(owner)
		expectValue(nil)
	end)
	it("retires each fast property replaced by a group under guarded and ordinary owners", function(own)
		for _, guarded in { false, true } do
			local world, owner = Support.worldWithOwner(own)
			if guarded then
				Compose.owner.guardWith(owner, {
					report = function(failure)
						error(failure, 0)
					end,
				})
			end
			local old, replacement = Compose.cell(1), Compose.cell(10)
			local node = created(world, owner, {
				X = old,
				Y = function(use: Compose.Use)
					return use(old) * 2
				end,
				Z = old,
			}, {
				[Compose.group { "X", "Y" }] = function(use: Compose.Use)
					local current = use(replacement)
					return current, current * 3
				end,
			})
			local propertyOf = world.host.propertyOf
			publish(world, old, 2)
			expect({ propertyOf(node, "X"), propertyOf(node, "Y"), propertyOf(node, "Z") }):toEqual { 10, 30, 2 }
			publish(world, replacement, 11)
			expect({ propertyOf(node, "X"), propertyOf(node, "Y") }):toEqual { 11, 33 }
			Compose.owner.dispose(owner)
			world.host.resetCounts()
			old:set(3)
			publish(world, replacement, 12)
			expect(world.host.counts().setProperty):toBe(0)
		end
	end)
	it("retires guarded bindings when a property is decorated again", function(own)
		local world, owner = Support.worldWithOwner(own)
		local reports, old, replacement = 0, Compose.cell(1), Compose.cell(10)
		Compose.owner.guardWith(owner, {
			report = function()
				reports += 1
			end,
		})
		local node = created(world, owner, { X = old }, { X = replacement })
		world.host.resetCounts()
		publish(world, old, 2)
		expect(world.host.counts().setProperty):toBe(0)
		publish(world, replacement, 11)
		expect(world.host.propertyOf(node, "X")):toBe(11)
		world.host.failNext("setProperty", 1)
		publish(world, replacement, 12)
		expect(reports):toBe(1)
		Compose.owner.dispose(owner)
		publish(world, replacement, 13)
		expect(reports):toBe(1)
	end)
	it("unwinds guarded property failures and retries every binding form", function(own)
		local function check(current: number): number
			if current == 2 then
				error "guarded property failure"
			end
			return current
		end
		for form = 1, 4 do
			local world, value, reports = Support.world(), Compose.cell(1), 0
			local function read(use: Compose.Use): number
				return check(use(value))
			end
			local sources: { unknown } = { value, Compose.formula(read), Compose.map(value, check), read }
			local source = sources[form]
			local retry: () -> () = function() end
			local dispose, root = world.runtime.mount(function()
				return world.create "Frame" {
					Compose.boundary(function()
						return world.create "TextLabel" { X = source }
					end, function(_, again)
						reports += 1
						retry = again
						return world.create "Fallback" {}
					end),
				}
			end, world.root)
			own(dispose)
			for attempt = 1, 3 do
				if form == 1 then
					world.host.failNext("setProperty", 1)
				end
				publish(world, value, 2)
				expect({ reports, world.host.kindOf(world.host.childrenOf(root)[1]) }):toEqual { attempt, "Fallback" }
				value:set(3)
				retry()
				world.settle()
				local node = world.host.childrenOf(root)[1]
				expect({ world.host.kindOf(node), world.host.propertyOf(node, "X") }):toEqual { "TextLabel", 3 }
			end
			dispose()
			publish(world, value, 4)
			expect(world.host.leaked()):toEqual { "Root#1" }
		end
	end)
	it("writes the transformed source on mount and on each change", function(own)
		local world, owner = Support.worldWithOwner(own)
		local index, runs = Compose.cell(3), 0
		local node = created(world, owner, {
			X = Compose.map(index, function(at: number): number
				runs += 1
				return at * 10
			end),
		})
		expect(world.host.propertyOf(node, "X")):toBe(30)
		publish(world, index, 4)
		expect(world.host.propertyOf(node, "X")):toBe(40)
		publish(world, index, 4)
		expect(runs):toBe(2)
	end)
	it("follows a formula source and stops writing after disposal", function(own)
		local world, owner = Support.worldWithOwner(own)
		local base, calls = Compose.cell(1), 0
		local doubled = Compose.formula(function(use: Compose.Use): number
			return use(base) * 2
		end)
		local node = created(world, owner, {
			X = Compose.map(doubled, function(value: number): number
				calls += 1
				return value + 1
			end),
		})
		expect(world.host.propertyOf(node, "X")):toBe(3)
		publish(world, base, 5)
		expect(world.host.propertyOf(node, "X")):toBe(11)
		Compose.owner.dispose(owner)
		publish(world, base, 9)
		expect(calls):toBe(2)
	end)
	it("is an ordinary reactive body wherever a function is accepted", function(own)
		local world, owner = Support.worldWithOwner(own)
		local count = Compose.cell(2)
		local label = Compose.map(count, function(value: number): string
			return `{value} items`
		end)
		local text = Compose.formula(label)
		expect(text:peek()):toBe "2 items"
		local node = created(world, owner, {}, { Name = label })
		publish(world, count, 5)
		expect({ text:peek(), world.host.propertyOf(node, "Name") }):toEqual { "5 items", "5 items" }
	end)
end)

return nil
