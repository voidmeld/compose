--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

type Item = { id: string }

local function items(...: string): { Item }
	local list: { Item } = {}
	for index = 1, select("#", ...) do
		table.insert(list, { id = (select(index, ...)) })
	end
	return list
end

local function idOf(item: Item): string
	return item.id
end

local function order(world: Support.World, parent: Compose.Node): { string }
	local names: { string } = {}
	for _, child in world.host.childrenOf(parent) do
		table.insert(names, tostring(world.host.propertyOf(child, "Id")))
	end
	return names
end

local function mountList(world: Support.World, initial: { Item })
	local list = Compose.cell(initial)
	local dispose, root = world.runtime.mount(function()
		return world.create "Frame" {
			Compose.keyed {
				from = function(use: Compose.Use)
					return use(list)
				end,
				render = function(value, index)
					return world.create "Row" {
						Id = function(use)
							return use(value).id
						end,
						Order = function(use)
							return use(index)
						end,
					}
				end,
				key = idOf,
			},
		}
	end, world.root)
	return dispose, root, list
end

describe("keyed", function()
	it("matches prefix and suffix keys by identity without equality metamethods", function()
		local world = Support.world()
		local equality = {
			__eq = function(): boolean
				return true
			end,
		}
		local function identityKey()
			return setmetatable({}, equality)
		end
		type IdentityKey = typeof(identityKey())
		local firstKey, secondKey = identityKey(), identityKey()
		local a: Item = { id = "a" }
		local b: Item = { id = "b" }
		local initial: { Item } = { a }
		local list = Compose.cell(initial)
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.keyed {
					from = list,
					key = function(item: Item): IdentityKey
						return if item.id == "a" then firstKey else secondKey
					end,
					render = function(value: Compose.ReadOnlyValue<Item>)
						return world.create "Row" { Id = value:peek().id }
					end,
				},
			}
		end, world.root)
		local before = world.host.childrenOf(root)[1]
		list:set { b }
		expect(order(world, root)):toEqual { "b" }
		expect(world.host.childrenOf(root)[1] == before):toBe(false)
		list:set { a, b }
		expect(order(world, root)):toEqual { "a", "b" }
		list:set { b, a }
		expect(order(world, root)):toEqual { "b", "a" }
		dispose()
	end)

	it("retains matching ends across every single move and middle removal", function()
		local world = Support.world()
		local initial = items("a", "b", "c", "d", "e", "f")
		local dispose, root, list = mountList(world, initial)
		local original = world.host.childrenOf(root)
		for from = 1, #initial do
			for to = 1, #initial do
				list:set(initial)
				local moved = table.clone(initial)
				local item = table.remove(moved, from)
				assert(item ~= nil)
				table.insert(moved, to, item)
				world.host.resetCounts()
				list:set(moved)
				local children = world.host.childrenOf(root)
				for index, value in moved do
					expect(world.host.propertyOf(children[index], "Id")):toBe(value.id)
					expect(world.host.propertyOf(children[index], "Order")):toBe(index)
					for oldIndex, oldValue in initial do
						if oldValue == value then
							expect(children[index]):toBe(original[oldIndex])
						end
					end
				end
				expect(world.host.counts().moveChild):toBe(if from == to then 0 else 1)
			end
		end
		list:set { initial[1], initial[2], initial[5], initial[6] }
		expect(order(world, root)):toEqual { "a", "b", "e", "f" }
		local remaining = world.host.childrenOf(root)
		for index, child in remaining do
			expect(world.host.propertyOf(child, "Order")):toBe(index)
		end
		dispose()
	end)

	it("validates duplicate keys across matching ends before changing rows and recovers", function()
		local world = Support.world()
		local initial = items("a", "b", "c", "d")
		local dispose, root, list = mountList(world, initial)
		for _, duplicate in { items("a", "b", "c", "a"), items("a", "b", "b", "d"), items("a", "a", "c", "d") } do
			world.host.resetCounts()
			expect(function()
				list:set(duplicate)
			end):toThrow "structure/duplicate-key"
			expect(order(world, root)):toEqual { "a", "b", "c", "d" }
			expect(world.host.counts().createNode):toBe(0)
			expect(world.host.counts().destroyNode):toBe(0)
			expect(world.host.counts().setProperty):toBe(0)
			list:set(initial)
		end
		list:set(items("a", "x", "d"))
		expect(order(world, root)):toEqual { "a", "x", "d" }
		dispose()
	end)

	it("keeps node identity across a reorder", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c"))
		expect(order(world, root)):toEqual { "a", "b", "c" }
		local before = world.host.childrenOf(root)

		list:set(items("c", "a", "b"))
		world.settle()

		local after = world.host.childrenOf(root)
		expect(order(world, root)):toEqual { "c", "a", "b" }
		expect(after[1]):toBe(before[3])
		expect(after[2]):toBe(before[1])
		expect(after[3]):toBe(before[2])
		dispose()
	end)

	it("moves the first row to the end in exactly one host move", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c", "d", "e"))
		world.host.resetCounts()

		list:set(items("b", "c", "d", "e", "a"))
		world.settle()

		expect(order(world, root)):toEqual { "b", "c", "d", "e", "a" }
		expect(world.host.counts().moveChild):toBe(1)
		dispose()
	end)

	it("rotates a long list in exactly one host move", function()
		local world = Support.world()
		local initial: { Item } = {}
		for index = 1, 200 do
			table.insert(initial, { id = tostring(index) })
		end
		local dispose, _root, list = mountList(world, initial)
		world.host.resetCounts()

		local rotated = table.clone(initial)
		table.insert(rotated, 1, Support.required(table.remove(rotated, #rotated)))
		list:set(rotated)
		world.settle()

		expect(world.host.counts().moveChild):toBe(1)
		expect(world.host.counts().createNode):toBe(0)
		dispose()
	end)

	it("reverses a list in n-1 host moves", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c", "d"))
		world.host.resetCounts()

		list:set(items("d", "c", "b", "a"))
		world.settle()

		expect(order(world, root)):toEqual { "d", "c", "b", "a" }
		expect(world.host.counts().moveChild):toBe(3)
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().destroyNode):toBe(0)
		dispose()
	end)

	it("keeps a longest increasing subsequence during a shuffle", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c", "d", "e", "f"))
		world.host.resetCounts()
		list:set(items("c", "a", "e", "b", "f", "d"))
		expect(order(world, root)):toEqual { "c", "a", "e", "b", "f", "d" }
		expect(world.host.counts().moveChild):toBe(3)
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().destroyNode):toBe(0)
		dispose()
	end)

	it("replaces keys without moving retained increasing rows", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c", "d", "e"))
		world.host.resetCounts()
		list:set(items("x", "b", "y", "d", "z"))
		expect(order(world, root)):toEqual { "x", "b", "y", "d", "z" }
		expect(world.host.counts().moveChild):toBe(0)
		expect(world.host.counts().createNode):toBe(3)
		expect(world.host.counts().destroyNode):toBe(3)
		dispose()
	end)

	it("appends without touching the rows already there", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b"))
		world.host.resetCounts()

		list:set(items("a", "b", "c"))
		world.settle()

		expect(order(world, root)):toEqual { "a", "b", "c" }
		expect(world.host.counts().createNode):toBe(1)
		expect(world.host.counts().moveChild):toBe(0)
		dispose()
	end)

	it("prepends with one create and no moves", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("b", "c"))
		world.host.resetCounts()

		list:set(items("a", "b", "c"))
		world.settle()

		expect(order(world, root)):toEqual { "a", "b", "c" }
		expect(world.host.counts().createNode):toBe(1)
		expect(world.host.counts().moveChild):toBe(0)
		dispose()
	end)

	it("slides a window by trimming the head and appending the tail without moves", function()
		local world = Support.world()
		local initial: { Item } = {}
		for index = 1, 5 do
			table.insert(initial, { id = `m{index}` })
		end
		local dispose, root, list = mountList(world, initial)
		local current = initial
		for step = 6, 40 do
			local nodes: { [string]: Compose.Node } = {}
			for _, child in world.host.childrenOf(root) do
				nodes[tostring(world.host.propertyOf(child, "Id"))] = child
			end
			local nextList = table.clone(current)
			table.insert(nextList, { id = `m{step}` })
			table.remove(nextList, 1)
			if step % 7 == 0 then
				table.insert(nextList, { id = `x{step}` })
				table.remove(nextList, 1)
			end
			world.host.resetCounts()
			list:set(nextList)
			expect(world.host.counts().moveChild):toBe(0)
			expect(world.host.counts().destroyNode):toBe(world.host.counts().createNode)
			local children = world.host.childrenOf(root)
			expect(#children):toBe(#nextList)
			for index, child in children do
				local id = nextList[index].id
				expect(world.host.propertyOf(child, "Id")):toBe(id)
				expect(world.host.propertyOf(child, "Order")):toBe(index)
				if nodes[id] ~= nil then
					expect(child):toBe(nodes[id])
				end
			end
			current = nextList
		end
		local shuffled = { current[3], current[1], current[5], current[2], current[4] }
		list:set(shuffled)
		expect(order(world, root)):toEqual {
			shuffled[1].id,
			shuffled[2].id,
			shuffled[3].id,
			shuffled[4].id,
			shuffled[5].id,
		}
		for index, child in world.host.childrenOf(root) do
			expect(world.host.propertyOf(child, "Order")):toBe(index)
		end
		dispose()
		expect(#world.host.childrenOf(world.root)):toBe(0)
	end)

	it("falls back to a full reconcile when a trimmed head key reappears or the tail repeats a key", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c", "d"))
		local original = world.host.childrenOf(root)
		world.host.resetCounts()
		list:set(items("b", "c", "d", "a"))
		expect(order(world, root)):toEqual { "b", "c", "d", "a" }
		expect(world.host.childrenOf(root)[4]):toBe(original[1])
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().destroyNode):toBe(0)
		world.host.resetCounts()
		expect(function()
			list:set(items("c", "d", "a", "x", "x"))
		end):toThrow "structure/duplicate-key"
		expect(order(world, root)):toEqual { "b", "c", "d", "a" }
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().destroyNode):toBe(0)
		list:set(items("c", "d", "a", "x"))
		expect(order(world, root)):toEqual { "c", "d", "a", "x" }
		for index, child in world.host.childrenOf(root) do
			expect(world.host.propertyOf(child, "Order")):toBe(index)
		end
		dispose()
	end)

	it("inserts into the middle without moving its neighbours", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "d"))
		world.host.resetCounts()

		list:set(items("a", "b", "c", "d"))
		world.settle()

		expect(order(world, root)):toEqual { "a", "b", "c", "d" }
		expect(world.host.counts().createNode):toBe(1)
		expect(world.host.counts().moveChild):toBe(0)
		dispose()
	end)

	it("removes from the middle and destroys exactly that row", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c"))
		local before = world.host.childrenOf(root)
		world.host.resetCounts()

		list:set(items("a", "c"))
		world.settle()

		expect(order(world, root)):toEqual { "a", "c" }
		expect(world.host.counts().destroyNode):toBe(1)
		expect(world.host.isAlive(before[2])):toBe(false)
		expect(world.host.isAlive(before[1])):toBe(true)
		dispose()
	end)

	it("replaces every key by destroying and rebuilding all rows", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b"))
		world.host.resetCounts()

		list:set(items("x", "y"))
		world.settle()

		expect(order(world, root)):toEqual { "x", "y" }
		expect(world.host.counts().createNode):toBe(2)
		expect(world.host.counts().destroyNode):toBe(2)
		expect(world.host.counts().moveChild):toBe(0)
		dispose()
	end)

	it("updates a row whose data changed but whose key did not", function()
		local world = Support.world()
		local list = Compose.cell { { id = "a", label = "first" } }
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.keyed {
					from = function(use: Compose.Use)
						return use(list)
					end,
					render = function(value)
						return world.create "Row" {
							Label = function(use)
								return use(value).label
							end,
						}
					end,
					key = function(item: { id: string, label: string }): string
						return item.id
					end,
				},
			}
		end, world.root)

		local row = world.host.childrenOf(root)[1]
		world.host.resetCounts()

		list:set { { id = "a", label = "second" } }
		world.settle()

		expect(world.host.childrenOf(root)[1]):toBe(row)
		expect(world.host.propertyOf(row, "Label")):toBe "second"
		expect(world.host.counts().createNode):toBe(0)
		expect(world.host.counts().setProperty):toBe(1)
		dispose()
	end)

	it("keeps the index signal correct after a reorder", function()
		local world = Support.world()
		local dispose, root, list = mountList(world, items("a", "b", "c"))
		list:set(items("c", "b", "a"))
		world.settle()

		local children = world.host.childrenOf(root)
		expect(world.host.propertyOf(children[1], "Order")):toBe(1)
		expect(world.host.propertyOf(children[2], "Order")):toBe(2)
		expect(world.host.propertyOf(children[3], "Order")):toBe(3)
		dispose()
	end)

	it("names the later duplicate and its first index when a duplicate crosses a matching end", function()
		local world = Support.world()
		local dispose, _, list = mountList(world, items("a", "b", "c", "d"))
		for _, case in
			{
				{ next = items("a", "b", "a"), index = "index: 3", earlier = "also used at index 1" },
				{ next = items("a", "d", "x", "d"), index = "index: 4", earlier = "also used at index 2" },
			}
		do
			local ok, err: unknown = pcall(function()
				list:set(case.next)
			end)
			expect(ok):toBe(false)
			expect(tostring(err)):toContain "structure/duplicate-key"
			expect(tostring(err)):toContain(case.index)
			expect(tostring(err)):toContain(case.earlier)
			list:set(items("a", "b", "c", "d"))
		end
		dispose()
	end)

	it("rejects duplicate keys with a diagnostic that names the collision", function()
		local world = Support.world()
		local ok, err: unknown = pcall(function()
			world.runtime.mount(function()
				return world.create "Frame" {
					Compose.keyed {
						from = function()
							return items("a", "a")
						end,
						render = function()
							return world.create "Row" {}
						end,
						key = idOf,
					},
				}
			end, world.root)
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "structure/duplicate-key"
		expect(tostring(err)):toContain "also used at index 1"
	end)

	it("leaves no nodes behind after disposal", function()
		local world = Support.world()
		local dispose = mountList(world, items("a", "b", "c"))
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("keeps static siblings in place around a growing list", function()
		local world = Support.world()
		local list = Compose.cell(items "a")
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				world.create "Header" { Id = "header" },
				Compose.keyed {
					from = function(use: Compose.Use)
						return use(list)
					end,
					render = function(value)
						return world.create "Row" {
							Id = function(use)
								return use(value).id
							end,
						}
					end,
					key = idOf,
				},
				world.create "Footer" { Id = "footer" },
			}
		end, world.root)

		expect(order(world, root)):toEqual { "header", "a", "footer" }
		list:set(items("a", "b", "c"))
		world.settle()
		expect(order(world, root)):toEqual { "header", "a", "b", "c", "footer" }
		list:set {}
		world.settle()
		expect(order(world, root)):toEqual { "header", "footer" }
		dispose()
	end)

	it("does not duplicate or leak a row when render triggers re-entrant reconciliation", function()
		local world = Support.world()
		local trigger = Compose.cell(0)
		local disposed = 0
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.keyed {
					from = function(use: Compose.Use)
						use(trigger)
						return items("menu", "inline", "segmented")
					end,
					render = function(value: Compose.ReadOnlyValue<Item>)
						local id = value:peek().id
						Compose.cleanup(function()
							disposed += 1
						end)
						if id == "segmented" and trigger:peek() == 0 then
							trigger:set(1)
						end
						return world.create "Row" { Id = id }
					end,
					key = idOf,
				},
			}
		end, world.root)
		world.settle()
		expect(order(world, root)):toEqual { "menu", "inline", "segmented" }
		expect(disposed):toBe(1)
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)
end)

describe("keyed below the root", function()
	local function listOf(world: Support.World, items: Compose.ReadOnlyValue<{ { id: number } }>)
		local Label = world.create "Label"
		return Compose.keyed {
			from = function(use: Compose.Use)
				return use(items)
			end,
			render = function(item: Compose.ReadOnlyValue<{ id: number }>)
				return Label {
					Text = function(use)
						return tostring(use(item).id)
					end,
				}
			end,
			key = function(item: { id: number })
				return item.id
			end,
		}
	end

	it("disposes cleanly one level below the mount root", function()
		local world = Support.world()
		local Frame = world.create "Frame"
		local items = Compose.cell { { id = 1 }, { id = 2 } }

		local dispose = world.runtime.mount(function()
			return Frame { Frame { listOf(world, items) } }
		end, world.root)
		world.settle()

		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("disposes cleanly with two lists under two parents", function()
		local world = Support.world()
		local Frame = world.create "Frame"
		local items = Compose.cell { { id = 1 }, { id = 2 } }

		local dispose = world.runtime.mount(function()
			return Frame {
				Frame { listOf(world, items) },
				Frame { listOf(world, items) },
			}
		end, world.root)
		world.settle()

		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)
end)

return nil
