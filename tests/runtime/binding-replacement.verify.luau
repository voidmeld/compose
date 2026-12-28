--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function setupTwo(own: (() -> ()) -> ())
	local world, first = Support.worldWithOwner(own)
	local second = Compose.createOwner(world.runtime.reactor)
	own(function()
		Compose.owner.dispose(second)
	end)
	return world, first, second
end

local function decorate(world: Support.World, owner: Compose.Owner, node: Compose.Node, props: Compose.Props)
	Compose.withOwner(owner, function()
		world.runtime.decorate(node, props)
	end)
end

describe("binding replacement", function()
	it("owns constant bindings like literal properties", function(own)
		local world, literal, bound = setupTwo(own)
		Compose.withOwner(literal, function()
			world.create "Frame" { X = 12 }
		end)
		Compose.withOwner(bound, function()
			world.create "Frame" {
				X = function()
					return 12
				end,
			}
		end)
		expect(Compose.owner.size(bound)):toBe(Compose.owner.size(literal))
	end)

	it("releases a constant binding callback and permits a reactive replacement", function(own)
		local world, owner = Support.worldWithOwner(own)
		local weak: { { number } } = {}
		Support.weakValues(weak)
		local node = Compose.withOwner(owner, function()
			local payload = { 12 }
			weak[1] = payload
			return world.create "Frame" {
				X = function()
					return payload[1]
				end,
			}
		end)
		for _ = 1, 200 do
			local garbage = table.create(4000)
			for index = 1, 4000 do
				garbage[index] = { index, index + 1 }
			end
		end
		expect({ weak[1], world.host.propertyOf(node, "X") }):toEqual { nil, 12 }
		local replacement = Compose.cell(12)
		decorate(world, owner, node, { X = replacement })
		replacement:set(21)
		world.settle()
		expect(world.host.propertyOf(node, "X")):toBe(21)
		Compose.owner.dispose(owner)
		expect(world.host.isAlive(node)):toBe(false)
	end)

	it("replaces attributes independently from properties with the same name", function(own)
		local world, owner = Support.worldWithOwner(own)
		local property, attribute, other, replacement =
			Compose.cell(12), Compose.cell(12), Compose.cell(3), Compose.cell(12)
		local node = Compose.withOwner(owner, function()
			local created = world.create "Frame" { X = property, Attributes = { X = attribute, Other = other } }
			world.runtime.decorate(created, { Attributes = { X = 12 } })
			return created
		end)
		attribute:set(100)
		property:set(20)
		other:set(8)
		world.settle()
		expect({
			world.host.attributeOf(node, "X"),
			world.host.propertyOf(node, "X"),
			world.host.attributeOf(node, "Other"),
		}):toEqual { 12, 20, 8 }
		decorate(world, owner, node, { Attributes = { X = replacement } })
		replacement:set(21)
		attribute:set(200)
		world.settle()
		expect({ world.host.attributeOf(node, "X"), world.host.propertyOf(node, "X") }):toEqual { 21, 20 }
	end)

	it("replaces an equal literal without disturbing other bindings, children, or events", function(own)
		local world, owner = Support.worldWithOwner(own)
		local x, y, clicks = Compose.cell(12), Compose.cell(3), 0
		local node = Compose.withOwner(owner, function()
			local props: Compose.Props = {
				X = x,
				Y = y,
				[Compose.event "Activated"] = function()
					clicks += 1
				end,
				world.create "Text" { Text = "child" },
			}
			return world.create "Frame"(props)
		end)
		local child = world.host.childrenOf(node)[1]
		decorate(world, owner, node, { X = 12 })
		x:set(100)
		y:set(8)
		world.settle()
		world.host.dispatch(node, "Activated")
		expect({
			world.host.propertyOf(node, "X"),
			world.host.propertyOf(node, "Y"),
			world.host.isAlive(child),
			world.host.handlerCount(node, "Activated"),
			clicks,
		}):toEqual { 12, 8, true, 1, 1 }
		expect(world.host.childrenOf(node)):toEqual { child }
	end)

	it("replaces a cell with an equal-valued cell and detaches the old source", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement = Compose.cell(12), Compose.cell(12)
		local node = Compose.withOwner(owner, function()
			local created = world.create "Frame" { X = old }
			world.runtime.decorate(created, { X = replacement })
			return created
		end)
		world.host.resetCounts()
		old:set(100)
		world.settle()
		expect({ world.host.propertyOf(node, "X"), world.host.counts().setProperty }):toEqual { 12, 0 }
		replacement:set(21)
		world.settle()
		expect({ world.host.propertyOf(node, "X"), world.host.counts().setProperty }):toEqual { 21, 1 }
	end)

	it("replaces a reactive body and stops evaluating its old dependencies", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement, oldRuns = Compose.cell(6), Compose.cell(4), 0
		local node = Compose.withOwner(owner, function()
			local created = world.create "Frame" {
				X = function(use: Compose.Use)
					oldRuns += 1
					return use(old) * 2
				end,
			}
			world.runtime.decorate(created, {
				X = function(use: Compose.Use)
					return use(replacement) * 3
				end,
			})
			return created
		end)
		local runsBefore = oldRuns
		old:set(100)
		world.settle()
		expect({ oldRuns, world.host.propertyOf(node, "X") }):toEqual { runsBefore, 12 }
		replacement:set(7)
		world.settle()
		expect(world.host.propertyOf(node, "X")):toBe(21)
	end)

	it("preserves the newer borrowed binding when its former owner disposes", function(own)
		local world, first, second = setupTwo(own)
		local external = world.host.makeNode "External"
		local old, replacement = Compose.cell(12), Compose.cell(12)
		decorate(world, first, external, { X = old, FirstOnly = 7 })
		decorate(world, second, external, { X = replacement })
		Compose.owner.dispose(first)
		expect({
			world.host.isAlive(external),
			world.host.propertyOf(external, "FirstOnly"),
			world.host.propertyOf(external, "X"),
		}):toEqual { true, nil, 12 }
		old:set(100)
		replacement:set(21)
		world.settle()
		expect(world.host.propertyOf(external, "X")):toBe(21)
		Compose.owner.dispose(second)
		expect(world.host.propertyOf(external, "X")):toBeNil()
	end)

	it("does not resurrect a replaced borrowed binding when the newer owner disposes first", function(own)
		local world, first, second = setupTwo(own)
		local external = world.host.makeNode "External"
		local old = Compose.cell(12)
		decorate(world, first, external, { X = old })
		decorate(world, second, external, { X = 12 })
		Compose.owner.dispose(second)
		expect(world.host.propertyOf(external, "X")):toBeNil()
		world.host.resetCounts()
		old:set(100)
		world.settle()
		expect({ world.host.propertyOf(external, "X"), world.host.counts().setProperty }):toEqual { nil, 0 }
		Compose.owner.dispose(first)
		expect({ world.host.counts().clearProperty, world.host.isAlive(external) }):toEqual { 0, true }
	end)

	it("keeps an unreplaced group member reactive until the last member is replaced", function(own)
		local world, owner = Support.worldWithOwner(own)
		local source, runs = Compose.cell(12), 0
		local node = Compose.withOwner(owner, function()
			local created = world.create "Frame" {
				[Compose.group { "X", "Y" }] = function(use: Compose.Use)
					runs += 1
					local value = use(source)
					return value, value * 2
				end,
			}
			world.runtime.decorate(created, { X = 12 })
			return created
		end)
		source:set(20)
		world.settle()
		expect({ world.host.propertyOf(node, "X"), world.host.propertyOf(node, "Y") }):toEqual { 12, 40 }
		decorate(world, owner, node, { Y = 40 })
		local runsBefore = runs
		world.host.resetCounts()
		source:set(30)
		world.settle()
		expect({ runs, world.host.counts().setProperty }):toEqual { runsBefore, 0 }
	end)

	it("replaces overlapping group properties without taking unrelated members", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement = Compose.cell(2), Compose.cell(2)
		local node = Compose.withOwner(owner, function()
			local created = world.create "Frame" {
				[Compose.group { "X", "Y" }] = function(use: Compose.Use)
					local value = use(old)
					return value, value * 2
				end,
			}
			world.runtime.decorate(created, {
				[Compose.group { "X", "Z" }] = function(use: Compose.Use)
					local value = use(replacement)
					return value, value * 3
				end,
			})
			return created
		end)
		old:set(5)
		world.settle()
		expect({
			world.host.propertyOf(node, "X"),
			world.host.propertyOf(node, "Y"),
			world.host.propertyOf(node, "Z"),
		}):toEqual { 2, 10, 6 }
		replacement:set(7)
		world.settle()
		expect({
			world.host.propertyOf(node, "X"),
			world.host.propertyOf(node, "Y"),
			world.host.propertyOf(node, "Z"),
		}):toEqual { 7, 10, 21 }
	end)

	it("keeps the old binding usable when the first replacement write refuses", function(own)
		local world, owner = Support.worldWithOwner(own)
		local external = world.host.makeNode "External"
		local old, replacement = Compose.cell(12), Compose.cell(30)
		decorate(world, owner, external, { X = old })
		world.host.failNext("setProperty", 1)
		local accepted = pcall(decorate, world, owner, external, { X = replacement })
		expect({ accepted, world.host.propertyOf(external, "X") }):toEqual { false, 12 }
		replacement:set(100)
		world.settle()
		expect(world.host.propertyOf(external, "X")):toBe(12)
		old:set(21)
		world.settle()
		expect(world.host.propertyOf(external, "X")):toBe(21)
	end)

	it("keeps a reentrant replacement after the outer first host write returns", function(own)
		local world, outer, inner = setupTwo(own)
		local external = world.host.makeNode "External"
		local source, runs, fired = Compose.cell(1), 0, false
		local write = world.host.adapter.render.setProperty
		world.host.adapter.render.setProperty = function(node, key, value)
			write(node, key, value)
			if not fired then
				fired = true
				decorate(world, inner, external, { X = 20 })
			end
		end
		decorate(world, outer, external, {
			X = function(use: Compose.Use)
				runs += 1
				return use(source)
			end,
		})
		source:set(2)
		world.settle()
		expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 1, 20 }
		Compose.owner.dispose(outer)
		expect(world.host.propertyOf(external, "X")):toBe(20)
	end)

	it("retires a group replaced reentrantly before its watch registration completes", function(own)
		local world, outer, inner = setupTwo(own)
		local external = world.host.makeNode "External"
		local source, runs, fired = Compose.cell(1), 0, false
		local write = world.host.adapter.render.setProperty
		world.host.adapter.render.setProperty = function(node, key, value)
			write(node, key, value)
			if not fired and key == "X" then
				fired = true
				decorate(world, inner, external, { X = 20, Y = 30 })
			end
		end
		decorate(world, outer, external, {
			[Compose.group { "X", "Y" }] = function(use: Compose.Use)
				runs += 1
				local value = use(source)
				return value, value * 2
			end,
		})
		source:set(2)
		world.settle()
		expect({ runs, world.host.propertyOf(external, "X"), world.host.propertyOf(external, "Y") }):toEqual { 1, 20, 30 }
		Compose.owner.dispose(outer)
		expect({ world.host.propertyOf(external, "X"), world.host.propertyOf(external, "Y") }):toEqual { 20, 30 }
	end)

	it("releases a group when its owner disposes inside its first host write", function(own)
		local world, owner = Support.worldWithOwner(own)
		local external = world.host.makeNode "External"
		local source, runs = Compose.cell(1), 0
		local write = world.host.adapter.render.setProperty
		world.host.adapter.render.setProperty = function(node, key, value)
			write(node, key, value)
			Compose.owner.dispose(owner)
		end
		decorate(world, owner, external, {
			[Compose.group { "X", "Y" }] = function(use: Compose.Use)
				runs += 1
				local value = use(source)
				return value, value * 2
			end,
		})
		source:set(2)
		world.settle()
		expect({ runs, world.host.propertyOf(external, "X"), world.host.propertyOf(external, "Y") }):toEqual {
			1,
			nil,
			nil,
		}
	end)

	it("detaches failed first-write function and group dependencies", function(own)
		for _, grouped in { false, true } do
			local world, owner = Support.worldWithOwner(own)
			local external = world.host.makeNode "External"
			local old, replacement, runs = Compose.cell(12), Compose.cell(30), 0
			decorate(world, owner, external, { X = old })
			local props: Compose.Props = {}
			props[if grouped then Compose.group { "X", "Y" } else "X"] = function(use: Compose.Use): (number, number?)
				runs += 1
				local value = use(replacement)
				return value, if grouped then value * 2 else nil
			end
			world.host.failNext("setProperty", 1)
			expect(pcall(decorate, world, owner, external, props)):toBe(false)
			replacement:set(100)
			world.settle()
			expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 1, 12 }
			old:set(21)
			world.settle()
			expect(world.host.propertyOf(external, "X")):toBe(21)
		end
	end)

	it("does not overwrite a replacement created while an older source evaluates", function(own)
		local world, owner = Support.worldWithOwner(own)
		local external = world.host.makeNode "External"
		local source, runs = Compose.cell(1), 0
		decorate(world, owner, external, {
			X = function(use: Compose.Use)
				runs += 1
				local value = use(source)
				if value == 2 then
					decorate(world, owner, external, { X = 20 })
				end
				return value
			end,
		})
		source:set(2)
		world.settle()
		expect(world.host.propertyOf(external, "X")):toBe(20)
		source:set(3)
		world.settle()
		expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 2, 20 }
	end)

	it("keeps the current registry when a host callback replaces an emptied registry", function(own)
		local world, owner = Support.worldWithOwner(own)
		local node = Compose.withOwner(owner, function()
			return world.create "Frame" {}
		end)
		local outer, inner, fired = Compose.cell(1), Compose.cell(20), false
		local write = world.host.adapter.render.setProperty
		world.host.adapter.render.setProperty = function(target, key, value)
			write(target, key, value)
			if not fired then
				fired = true
				Compose.withOwner(owner, function()
					world.runtime.decorate(node, { X = 10 })
					world.runtime.decorate(node, { X = inner })
				end)
			end
		end
		decorate(world, owner, node, { X = outer })
		decorate(world, owner, node, { X = 30 })
		inner:set(21)
		outer:set(2)
		world.settle()
		expect(world.host.propertyOf(node, "X")):toBe(30)
	end)
end)

return nil
