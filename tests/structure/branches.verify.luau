--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function kinds(world: Support.World, parent: Compose.Node): { string }
	local names: { string } = {}
	for _, child in world.host.childrenOf(parent) do
		table.insert(names, tostring(world.host.kindOf(child)))
	end
	return names
end

local function make(world: Support.World, kind: string): () -> Compose.Node
	return function()
		return world.create(kind) {}
	end
end

local function mountFrame(world: Support.World, fn: () -> { unknown }): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create "Frame"(fn())
	end, world.root)
end

describe("show", function()
	it("mounts and unmounts as the condition changes", function()
		local world, open = Support.world(), Compose.cell(false)
		local dispose, root = mountFrame(world, function()
			return { Compose.show(open, make(world, "Panel")) }
		end)
		expect(kinds(world, root)):toEqual {}
		open:set(true)
		world.settle()
		expect(kinds(world, root)):toEqual { "Panel" }
		open:set(false)
		world.settle()
		expect(kinds(world, root)):toEqual {}
		dispose()
	end)

	it("mounts the fallback when the condition is falsy", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = mountFrame(world, function()
			return { Compose.show(open, make(world, "Panel"), make(world, "Empty")) }
		end)
		expect(kinds(world, root)):toEqual { "Panel" }
		open:set(false)
		world.settle()
		expect(kinds(world, root)):toEqual { "Empty" }
		dispose()
	end)

	it("does not rebuild when truthiness is unchanged", function()
		local world, count = Support.world(), Compose.cell(1)
		local dispose, root = mountFrame(world, function()
			return {
				Compose.show(function(use)
					return use(count) > 0
				end, make(world, "Panel")),
			}
		end)
		local panel = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		count:set(2)
		count:set(3)
		world.settle()
		expect(world.host.childrenOf(root)[1]):toBe(panel)
		expect({ world.host.counts().createNode, world.host.counts().destroyNode }):toEqual { 0, 0 }
		dispose()
	end)

	it("keeps its position between static siblings", function()
		local world, open = Support.world(), Compose.cell(false)
		local dispose, root = mountFrame(world, function()
			return { world.create "Header" {}, Compose.show(open, make(world, "Panel")), world.create "Footer" {} }
		end)
		expect(kinds(world, root)):toEqual { "Header", "Footer" }
		open:set(true)
		world.settle()
		expect(kinds(world, root)):toEqual { "Header", "Panel", "Footer" }
		dispose()
	end)

	it("directly composes another structural directive", function()
		local world, open, rows = Support.world(), Compose.cell(false), Compose.cell { "A", "B" }
		local dispose, root = mountFrame(world, function()
			return {
				world.create "Header" {},
				Compose.show(open, function()
					return Compose.keyed {
						from = rows,
						render = function(_row, _index, key)
							return world.create(key) {}
						end,
					}
				end),
				world.create "Footer" {},
			}
		end)
		expect(kinds(world, root)):toEqual { "Header", "Footer" }
		open:set(true)
		world.settle()
		expect(kinds(world, root)):toEqual { "Header", "A", "B", "Footer" }
		open:set(false)
		world.settle()
		expect(kinds(world, root)):toEqual { "Header", "Footer" }
		dispose()
	end)

	it("destroys the branch's whole subtree on unmount", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose = mountFrame(world, function()
			return {
				Compose.show(open, function()
					return world.create "Panel" { world.create "Text" {}, world.create "Text" {} }
				end),
			}
		end)
		expect(world.host.liveNodes()):toBe(5)
		open:set(false)
		world.settle()
		expect(world.host.liveNodes()):toBe(2)
		dispose()
	end)
end)

describe("switch", function()
	it("mounts the branch for the current key", function()
		local world, screen = Support.world(), Compose.cell "menu"
		local dispose, root = mountFrame(world, function()
			return { Compose.switch(screen, { menu = make(world, "Menu"), playing = make(world, "Hud") }) }
		end)
		expect(kinds(world, root)):toEqual { "Menu" }
		screen:set "playing"
		world.settle()
		expect(kinds(world, root)):toEqual { "Hud" }
		dispose()
	end)

	it("mounts nothing for an unknown key, and the fallback when there is one", function()
		local world, screen = Support.world(), Compose.cell "menu"
		local dispose, root = mountFrame(world, function()
			return { Compose.switch(screen, { menu = make(world, "Menu") }, make(world, "Unknown")) }
		end)
		screen:set "something-the-server-invented"
		world.settle()
		expect(kinds(world, root)):toEqual { "Unknown" }
		dispose()
	end)

	it("does not rebuild when the key is unchanged", function()
		local world, screen = Support.world(), Compose.cell "menu"
		local dispose, root = mountFrame(world, function()
			return { Compose.switch(screen, { menu = make(world, "Menu") }) }
		end)
		local menu = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		screen:set "menu"
		world.settle()
		expect({ world.host.childrenOf(root)[1] == menu, world.host.counts().createNode }):toEqual { true, 0 }
		dispose()
	end)
end)

describe("fragment", function()
	it("contributes several siblings in one slot", function()
		local world = Support.world()
		local dispose, root = mountFrame(world, function()
			return {
				world.create "Header" {},
				Compose.fragment(function()
					return { world.create "A" {}, world.create "B" {} }
				end),
				world.create "Footer" {},
			}
		end)
		expect(kinds(world, root)):toEqual { "Header", "A", "B", "Footer" }
		dispose()
	end)
end)

describe("portal", function()
	it("mounts elsewhere while staying owned here", function()
		local world = Support.world()
		local layer = world.host.makeNode "Layer"
		local dispose, root = mountFrame(world, function()
			return {
				world.create "Body" {},
				Compose.portal(layer, function()
					return { world.create "Tooltip" {} }
				end),
			}
		end)
		expect(kinds(world, root)):toEqual { "Body" }
		expect(kinds(world, layer)):toEqual { "Tooltip" }
		dispose()
		expect(kinds(world, layer)):toEqual {}
		expect(world.host.isAlive(layer)):toBe(true)
	end)
end)

describe("indexes", function()
	it("keeps empty rows and every returned sibling through updates and disposal", function()
		local world, lines = Support.world(), Compose.cell { "one", "two", "three" }
		local dispose, root = mountFrame(world, function()
			return {
				Support.invoke(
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
				),
			}
		end)
		expect(kinds(world, root)):toEqual { "Line", "Line", "Extra" }
		local before = world.host.childrenOf(root)
		lines:set { "changed", "empty", "siblings" }
		world.settle()
		expect(world.host.childrenOf(root)):toEqual(before)
		expect({
			world.host.propertyOf(before[1], "Text"),
			world.host.propertyOf(before[2], "Text"),
			world.host.propertyOf(before[3], "Text"),
		}):toEqual { "changed", "siblings", "siblings" }
		lines:set { "changed", "empty" }
		world.settle()
		expect(kinds(world, root)):toEqual { "Line" }
		expect({ world.host.isAlive(before[2]), world.host.isAlive(before[3]) }):toEqual { false, false }
		lines:set { "changed", "empty", "again" }
		world.settle()
		expect(kinds(world, root)):toEqual { "Line", "Line", "Extra" }
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("mounts every returned node when all rows have siblings", function()
		local world = Support.world()
		local dispose, root = mountFrame(world, function()
			return {
				Support.invoke(Compose.indexes, Compose.cell { 1, 2 }, function(): ...Compose.Node
					return world.create "First" {}, world.create "Second" {}, world.create "Third" {}
				end),
			}
		end)
		expect(kinds(world, root)):toEqual { "First", "Second", "Third", "First", "Second", "Third" }
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	for _, multiple in { false, true } do
		it("unwinds an indexed row insertion failure with siblings=" .. tostring(multiple), function()
			local world, lines = Support.world(), Compose.cell { 1 }
			local dispose, root = mountFrame(world, function()
				return {
					Support.invoke(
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
					),
				}
			end)
			local before, live = world.host.childrenOf(root), world.host.liveNodes()
			expect(function()
				lines:set { 1, 2 }
			end):toThrow "injected failure in insertChild"
			expect(world.host.childrenOf(root)):toEqual(before)
			expect(world.host.liveNodes()):toBe(live)
			lines:set {}
			world.settle()
			expect(kinds(world, root)):toEqual {}
			dispose()
			expect(world.host.leaked()):toEqual { "Root#1" }
		end)
	end

	it("reuses rows by position and updates their values", function()
		local world, lines = Support.world(), Compose.cell { "one", "two" }
		local dispose, root = mountFrame(world, function()
			return {
				Compose.indexes(lines, function(value, index)
					return world.create "Line" { Text = value, Index = index }
				end),
			}
		end)
		local first = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		lines:set { "changed", "two" }
		world.settle()
		expect({
			world.host.childrenOf(root)[1] == first,
			world.host.propertyOf(first, "Text"),
			world.host.counts().createNode,
			world.host.counts().setProperty,
		}):toEqual { true, "changed", 0, 1 }
		dispose()
	end)

	it("grows and shrinks from the end", function()
		local world, lines = Support.world(), Compose.cell { "a" }
		local dispose, root = mountFrame(world, function()
			return {
				Compose.indexes(lines, function()
					return world.create "Line" {}
				end),
			}
		end)
		lines:set { "a", "b", "c" }
		world.settle()
		expect(world.host.childrenOf(root)):toHaveLength(3)
		lines:set { "a" }
		world.settle()
		expect(world.host.childrenOf(root)):toHaveLength(1)
		dispose()
	end)
end)

return nil
