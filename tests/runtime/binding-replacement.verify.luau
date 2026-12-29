--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local publish = Spec.publish

type Own = (() -> ()) -> ()

local function setupTwo(own: Own)
	local world, first = Support.worldWithOwner(own)
	local second = Compose.createOwner(world.runtime.reactor)
	own(function()
		Compose.owner.dispose(second)
	end)
	return world, first, second, world.host.makeNode "External"
end
local function setupExternal(own: Own)
	local world, owner = Support.worldWithOwner(own)
	return world, owner, world.host.makeNode "External"
end
local function decorate(world: Support.World, owner: Compose.Owner, node: Compose.Node, props: Compose.Props)
	Compose.withOwner(owner, function()
		world.runtime.decorate(node, props)
	end)
end
local function created(world: Support.World, owner: Compose.Owner, props: Compose.Props, replacement: Compose.Props?)
	return Compose.withOwner(owner, function()
		local node = world.create "Frame"(props)
		if replacement ~= nil then
			world.runtime.decorate(node, replacement)
		end
		return node
	end)
end
local function expectProps(world: Support.World, node: Compose.Node, expected: { [string]: unknown }, ...: string)
	local actual: { [string]: unknown } = {}
	for key in expected do
		actual[key] = world.host.propertyOf(node, key)
	end
	for _, cleared in { ... } do
		actual[cleared] = world.host.propertyOf(node, cleared)
	end
	expect(actual):toEqual(expected)
end
local function afterWrite(world: Support.World, key: string?, action: () -> ())
	local write, fired = world.host.adapter.render.setProperty, false
	world.host.adapter.render.setProperty = function(node, written, value)
		write(node, written, value)
		if not fired and (key == nil or written == key) then
			fired = true
			action()
		end
	end
end
local function scaledPair(source: Compose.Value<number>, scale: number): (Compose.Use) -> (number, number)
	return function(use: Compose.Use): (number, number)
		local value = use(source)
		return value, value * scale
	end
end

describe("binding replacement", function()
	it("owns constant bindings like literal properties", function(own)
		local world, literal, bound = setupTwo(own)
		created(world, literal, { X = 12 })
		created(world, bound, {
			X = function()
				return 12
			end,
		})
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
		publish(world, replacement, 21)
		expectProps(world, node, { X = 21 })
		Compose.owner.dispose(owner)
		expect(world.host.isAlive(node)):toBe(false)
	end)
	it("replaces attributes independently from properties with the same name", function(own)
		local world, owner = Support.worldWithOwner(own)
		local property, attribute, other, replacement =
			Compose.cell(12), Compose.cell(12), Compose.cell(3), Compose.cell(12)
		local node = created(
			world,
			owner,
			{ X = property, Attributes = { X = attribute, Other = other } },
			{ Attributes = { X = 12 } }
		)
		attribute:set(100)
		property:set(20)
		publish(world, other, 8)
		expect({ world.host.attributeOf(node, "X"), world.host.attributeOf(node, "Other") }):toEqual { 12, 8 }
		expectProps(world, node, { X = 20 })
		decorate(world, owner, node, { Attributes = { X = replacement } })
		replacement:set(21)
		publish(world, attribute, 200)
		expect(world.host.attributeOf(node, "X")):toBe(21)
		expectProps(world, node, { X = 20 })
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
		publish(world, y, 8)
		world.host.dispatch(node, "Activated")
		expectProps(world, node, { X = 12, Y = 8 })
		expect({ world.host.isAlive(child), world.host.handlerCount(node, "Activated"), clicks }):toEqual { true, 1, 1 }
		local children = world.host.childrenOf(node)
		expect({ #children, children[1] == child }):toEqual { 1, true }
	end)
	it("replaces a cell with an equal-valued cell and detaches the old source", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement = Compose.cell(12), Compose.cell(12)
		local node = created(world, owner, { X = old }, { X = replacement })
		world.host.resetCounts()
		publish(world, old, 100)
		expect({ world.host.propertyOf(node, "X"), world.host.counts().setProperty }):toEqual { 12, 0 }
		publish(world, replacement, 21)
		expect({ world.host.propertyOf(node, "X"), world.host.counts().setProperty }):toEqual { 21, 1 }
	end)
	it("replaces a reactive body and stops evaluating its old dependencies", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement, oldRuns = Compose.cell(6), Compose.cell(4), 0
		local node = created(world, owner, {
			X = function(use: Compose.Use)
				oldRuns += 1
				return use(old) * 2
			end,
		}, {
			X = function(use: Compose.Use)
				return use(replacement) * 3
			end,
		})
		local runsBefore = oldRuns
		publish(world, old, 100)
		expect({ oldRuns, world.host.propertyOf(node, "X") }):toEqual { runsBefore, 12 }
		publish(world, replacement, 7)
		expectProps(world, node, { X = 21 })
	end)
	it("preserves the newer borrowed binding when its former owner disposes", function(own)
		local world, first, second, external = setupTwo(own)
		local old, replacement = Compose.cell(12), Compose.cell(12)
		decorate(world, first, external, { X = old, FirstOnly = 7 })
		decorate(world, second, external, { X = replacement })
		Compose.owner.dispose(first)
		expect(world.host.isAlive(external)):toBe(true)
		expectProps(world, external, { X = 12 }, "FirstOnly")
		old:set(100)
		publish(world, replacement, 21)
		expectProps(world, external, { X = 21 })
		Compose.owner.dispose(second)
		expectProps(world, external, {}, "X")
	end)
	it("does not resurrect a replaced borrowed binding when the newer owner disposes first", function(own)
		local world, first, second, external = setupTwo(own)
		local old = Compose.cell(12)
		decorate(world, first, external, { X = old })
		decorate(world, second, external, { X = 12 })
		Compose.owner.dispose(second)
		expectProps(world, external, {}, "X")
		world.host.resetCounts()
		publish(world, old, 100)
		expect({ world.host.propertyOf(external, "X"), world.host.counts().setProperty }):toEqual { nil, 0 }
		Compose.owner.dispose(first)
		expect({ world.host.counts().clearProperty, world.host.isAlive(external) }):toEqual { 0, true }
	end)
	it("keeps an unreplaced group member reactive until the last member is replaced", function(own)
		local world, owner = Support.worldWithOwner(own)
		local source, runs = Compose.cell(12), 0
		local node = created(world, owner, {
			[Compose.group { "X", "Y" }] = function(use: Compose.Use)
				runs += 1
				return scaledPair(source, 2)(use)
			end,
		}, { X = 12 })
		publish(world, source, 20)
		expectProps(world, node, { X = 12, Y = 40 })
		decorate(world, owner, node, { Y = 40 })
		local runsBefore = runs
		world.host.resetCounts()
		publish(world, source, 30)
		expect({ runs, world.host.counts().setProperty }):toEqual { runsBefore, 0 }
	end)
	it("replaces overlapping group properties without taking unrelated members", function(own)
		local world, owner = Support.worldWithOwner(own)
		local old, replacement = Compose.cell(2), Compose.cell(2)
		local node = created(
			world,
			owner,
			{ [Compose.group { "X", "Y" }] = scaledPair(old, 2) },
			{ [Compose.group { "X", "Z" }] = scaledPair(replacement, 3) }
		)
		publish(world, old, 5)
		expectProps(world, node, { X = 2, Y = 10, Z = 6 })
		publish(world, replacement, 7)
		expectProps(world, node, { X = 7, Y = 10, Z = 21 })
	end)
	it("keeps the old binding usable when the first replacement write refuses", function(own)
		local world, owner, external = setupExternal(own)
		local old, replacement = Compose.cell(12), Compose.cell(30)
		decorate(world, owner, external, { X = old })
		world.host.failNext("setProperty", 1)
		expect(pcall(decorate, world, owner, external, { X = replacement })):toBe(false)
		expectProps(world, external, { X = 12 })
		publish(world, replacement, 100)
		expectProps(world, external, { X = 12 })
		publish(world, old, 21)
		expectProps(world, external, { X = 21 })
	end)
	it("keeps a reentrant replacement after the outer first host write returns", function(own)
		local world, outer, inner, external = setupTwo(own)
		local source, runs = Compose.cell(1), 0
		afterWrite(world, nil, function()
			decorate(world, inner, external, { X = 20 })
		end)
		decorate(world, outer, external, {
			X = function(use: Compose.Use)
				runs += 1
				return use(source)
			end,
		})
		publish(world, source, 2)
		expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 1, 20 }
		Compose.owner.dispose(outer)
		expectProps(world, external, { X = 20 })
	end)
	it("retires a group replaced reentrantly before its watch registration completes", function(own)
		local world, outer, inner, external = setupTwo(own)
		local source, runs = Compose.cell(1), 0
		afterWrite(world, "X", function()
			decorate(world, inner, external, { X = 20, Y = 30 })
		end)
		decorate(world, outer, external, {
			[Compose.group { "X", "Y" }] = function(use: Compose.Use)
				runs += 1
				return scaledPair(source, 2)(use)
			end,
		})
		publish(world, source, 2)
		expect(runs):toBe(1)
		expectProps(world, external, { X = 20, Y = 30 })
		Compose.owner.dispose(outer)
		expectProps(world, external, { X = 20, Y = 30 })
	end)
	it("releases a group when its owner disposes inside its first host write", function(own)
		local world, owner, external = setupExternal(own)
		local source, runs = Compose.cell(1), 0
		local write = world.host.adapter.render.setProperty
		world.host.adapter.render.setProperty = function(node, key, value)
			write(node, key, value)
			Compose.owner.dispose(owner)
		end
		decorate(world, owner, external, {
			[Compose.group { "X", "Y" }] = function(use: Compose.Use)
				runs += 1
				return scaledPair(source, 2)(use)
			end,
		})
		publish(world, source, 2)
		expect(runs):toBe(1)
		expectProps(world, external, {}, "X", "Y")
	end)
	it("detaches failed first-write function and group dependencies", function(own)
		for _, grouped in { false, true } do
			local world, owner, external = setupExternal(own)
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
			publish(world, replacement, 100)
			expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 1, 12 }
			publish(world, old, 21)
			expectProps(world, external, { X = 21 })
		end
	end)
	it("does not overwrite a replacement created while an older source evaluates", function(own)
		local world, owner, external = setupExternal(own)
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
		publish(world, source, 2)
		expectProps(world, external, { X = 20 })
		publish(world, source, 3)
		expect({ runs, world.host.propertyOf(external, "X") }):toEqual { 2, 20 }
	end)
	it("keeps the current registry when a host callback replaces an emptied registry", function(own)
		local world, owner = Support.worldWithOwner(own)
		local node = created(world, owner, {})
		local outer, inner = Compose.cell(1), Compose.cell(20)
		afterWrite(world, nil, function()
			Compose.withOwner(owner, function()
				world.runtime.decorate(node, { X = 10 })
				world.runtime.decorate(node, { X = inner })
			end)
		end)
		decorate(world, owner, node, { X = outer })
		decorate(world, owner, node, { X = 30 })
		inner:set(21)
		publish(world, outer, 2)
		expectProps(world, node, { X = 30 })
	end)
end)

return nil
