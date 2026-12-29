--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local world: Support.World

local function kinds(parent: Compose.Node): string
	local names: { string } = {}
	for _, child in world.host.childrenOf(parent) do
		table.insert(names, tostring(world.host.kindOf(child)))
	end
	return table.concat(names, " ")
end
local function make(kind: string): () -> Compose.Node
	return function()
		return world.create(kind) {}
	end
end
local function mount(build: () -> ...unknown): (() -> (), Compose.Node)
	return List.frame(world, build)
end
local function finish(dispose: () -> ())
	dispose()
	expect(world.host.leaked()):toEqual { "Root#1" }
end
beforeEach(function()
	world = Support.world()
end)

describe("show", function()
	local function toggles(
		name: string,
		first: boolean,
		shown: string,
		hidden: string,
		build: (Compose.Value<boolean>) -> ...unknown
	)
		it(name, function()
			local open = Compose.cell(first)
			local dispose, root = mount(function()
				return build(open)
			end)
			expect(kinds(root)):toBe(if first then shown else hidden)
			for _, state in { not first, first } do
				List.setter(world, open)(state)
				expect(kinds(root)):toBe(if state then shown else hidden)
			end
			dispose()
		end)
	end
	toggles("mounts and unmounts as the condition changes", false, "Panel", "", function(open)
		return Compose.show(open, make "Panel")
	end)
	toggles("mounts the fallback when the condition is falsy", true, "Panel", "Empty", function(open)
		return Compose.show(open, make "Panel", make "Empty")
	end)
	it("does not rebuild when truthiness is unchanged", function()
		local count = Compose.cell(1)
		local dispose, root = mount(function()
			return Compose.show(function(use)
				return use(count) > 0
			end, make "Panel")
		end)
		local panel = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		count:set(2)
		List.setter(world, count)(3)
		expect(world.host.childrenOf(root)[1]):toBe(panel)
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
		dispose()
	end)
	toggles("keeps its position between static siblings", false, "Header Panel Footer", "Header Footer", function(open)
		return world.create "Header" {}, Compose.show(open, make "Panel"), world.create "Footer" {}
	end)
	toggles(
		"directly composes another structural directive",
		false,
		"Header A B Footer",
		"Header Footer",
		function(open)
			local rows = Compose.cell { "A", "B" }
			return world.create "Header" {},
				Compose.show(open, function()
					return Compose.keyed {
						from = rows,
						render = function(_row, _index, key)
							return world.create(key) {}
						end,
					}
				end),
				world.create "Footer" {}
		end
	)
	it("destroys the branch's whole subtree on unmount", function()
		local open = Compose.cell(true)
		local dispose = mount(function()
			return Compose.show(open, function()
				return world.create "Panel" { world.create "Text" {}, world.create "Text" {} }
			end)
		end)
		expect(world.host.liveNodes()):toBe(5)
		List.setter(world, open)(false)
		expect(world.host.liveNodes()):toBe(2)
		dispose()
	end)
end)

describe("switch", function()
	local function mountSwitch(build: (Compose.Value<string>) -> Compose.Directive)
		local screen = Compose.cell "menu"
		local dispose, root = mount(function()
			return build(screen)
		end)
		expect(kinds(root)):toBe "Menu"
		return dispose, root, List.setter(world, screen)
	end
	it("mounts the branch for the current key", function()
		local dispose, root, set = mountSwitch(function(screen)
			return Compose.switch(screen, { menu = make "Menu", playing = make "Hud" })
		end)
		set "playing"
		expect(kinds(root)):toBe "Hud"
		dispose()
	end)
	it("mounts nothing for an unknown key, and the fallback when there is one", function()
		local dispose, root, set = mountSwitch(function(screen)
			return Compose.switch(screen, { menu = make "Menu" }, make "Unknown")
		end)
		set "something-the-server-invented"
		expect(kinds(root)):toBe "Unknown"
		dispose()
	end)
	it("does not rebuild when the key is unchanged", function()
		local dispose, root, set = mountSwitch(function(screen)
			return Compose.switch(screen, { menu = make "Menu" })
		end)
		local menu = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		set "menu"
		expect({ world.host.childrenOf(root)[1] == menu, world.host.counts().createNode }):toEqual { true, 0 }
		dispose()
	end)
end)

describe("fragment", function()
	it("contributes several siblings in one slot", function()
		local dispose, root = mount(function()
			return world.create "Header" {},
				Compose.fragment(function()
					return { world.create "A" {}, world.create "B" {} }
				end),
				world.create "Footer" {}
		end)
		expect(kinds(root)):toBe "Header A B Footer"
		dispose()
	end)
end)

describe("portal", function()
	it("mounts elsewhere while staying owned here", function()
		local layer = world.host.makeNode "Layer"
		local dispose, root = mount(function()
			return world.create "Body" {},
				Compose.portal(layer, function()
					return { world.create "Tooltip" {} }
				end)
		end)
		expect({ kinds(root), kinds(layer) }):toEqual { "Body", "Tooltip" }
		dispose()
		expect({ kinds(layer), world.host.isAlive(layer) }):toEqual { "", true }
	end)
end)

describe("indexes", function()
	it("keeps empty rows and every returned sibling through updates and disposal", function()
		local lines = Compose.cell { "one", "two", "three" }
		local dispose, root = mount(function()
			return Support.invoke(
				Compose.indexes,
				lines,
				function(value: Compose.ReadOnlyValue<string>, index: number): ...Compose.Node?
					if index == 2 then
						return nil
					end
					local first = world.create "Line" { Text = value }
					if index == 3 then
						return first, world.create "Extra" { Text = value }
					end
					return first
				end
			)
		end)
		local set, before = List.setter(world, lines), world.host.childrenOf(root)
		expect(kinds(root)):toBe "Line Line Extra"
		set { "changed", "empty", "siblings" }
		local after = world.host.childrenOf(root)
		expect({ #after, List.kept(before, after, 1, 2, 3) }):toEqual { 3, true }
		for index, text in { "changed", "siblings", "siblings" } do
			expect(world.host.propertyOf(before[index], "Text")):toBe(text)
		end
		set { "changed", "empty" }
		expect(kinds(root)):toBe "Line"
		expect({ world.host.isAlive(before[2]), world.host.isAlive(before[3]) }):toEqual { false, false }
		set { "changed", "empty", "again" }
		expect(kinds(root)):toBe "Line Line Extra"
		finish(dispose)
	end)
	it("mounts every returned node when all rows have siblings", function()
		local dispose, root = mount(function()
			return Support.invoke(Compose.indexes, Compose.cell { 1, 2 }, function(): ...Compose.Node
				return world.create "First" {}, world.create "Second" {}, world.create "Third" {}
			end)
		end)
		expect(kinds(root)):toBe "First Second Third First Second Third"
		finish(dispose)
	end)
	for _, multiple in { false, true } do
		it("unwinds an indexed row insertion failure with siblings=" .. tostring(multiple), function()
			local lines = Compose.cell { 1 }
			local dispose, root = mount(function()
				return Support.invoke(
					Compose.indexes,
					lines,
					function(_: Compose.ReadOnlyValue<number>, index: number): ...Compose.Node
						local node = world.create "Line" {}
						if index == 2 then
							world.host.failNext "insertChild"
						end
						if multiple then
							return node, world.create "Extra" {}
						end
						return node
					end
				)
			end)
			local before, live = world.host.childrenOf(root), world.host.liveNodes()
			expect(function()
				lines:set { 1, 2 }
			end):toThrow "injected failure in insertChild"
			local after = world.host.childrenOf(root)
			expect({ #after, List.keptAll(before, after), world.host.liveNodes() }):toEqual { #before, true, live }
			List.setter(world, lines) {}
			expect(kinds(root)):toBe ""
			finish(dispose)
		end)
	end
	it("reuses rows by position and updates their values", function()
		local lines = Compose.cell { "one", "two" }
		local dispose, root = mount(function()
			return Compose.indexes(lines, function(value, index)
				return world.create "Line" { Text = value, Index = index }
			end)
		end)
		local first = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		List.setter(world, lines) { "changed", "two" }
		expect({ world.host.childrenOf(root)[1] == first, world.host.propertyOf(first, "Text") }):toEqual {
			true,
			"changed",
		}
		expect(List.counts(world, "createNode", "setProperty")):toEqual { 0, 1 }
		dispose()
	end)
	it("grows and shrinks from the end", function()
		local lines = Compose.cell { "a" }
		local dispose, root = mount(function()
			return Compose.indexes(lines, function()
				return world.create "Line" {}
			end)
		end)
		for _, values in { { "a", "b", "c" }, { "a" } } do
			List.setter(world, lines)(values)
			expect(world.host.childrenOf(root)):toHaveLength(#values)
		end
		dispose()
	end)
end)

return nil
