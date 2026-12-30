--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Item = List.Item
local words = List.words
local world: Support.World

local function order(root: Compose.Node): string
	return List.order(world, root)
end
local function numbersRows(root: Compose.Node)
	for index, child in world.host.childrenOf(root) do
		expect(world.host.propertyOf(child, "Order")):toBe(index)
	end
end

describe("keyed", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("matches prefix and suffix keys by identity without equality metamethods", function()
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
		local list = Compose.cell(words "a")
		local dispose, root = List.frame(world, function()
			return Compose.keyed {
				from = list,
				key = function(item: Item): IdentityKey
					return if item.id == "a" then firstKey else secondKey
				end,
				render = function(value: Compose.ReadOnlyValue<Item>)
					return world.create "Row" { Id = value:peek().id }
				end,
			}
		end)
		local before = world.host.childrenOf(root)[1]
		list:set(words "b")
		expect({ order(root), world.host.childrenOf(root)[1] == before }):toEqual { "b", false }
		for _, ids in { "a b", "b a" } do
			list:set(words(ids))
			expect(order(root)):toBe(ids)
		end
		dispose()
	end)
	it("retains matching ends across every single move and middle removal", function()
		local initial = words "a b c d e f"
		local dispose, root, set = List.mount(world, initial)
		local original = world.host.childrenOf(root)
		for from = 1, #initial do
			for to = 1, #initial do
				set(initial)
				local moved = table.clone(initial)
				table.insert(moved, to, assert(table.remove(moved, from)))
				world.host.resetCounts()
				set(moved)
				local children = world.host.childrenOf(root)
				for index, value in moved do
					expect(List.props(world, children[index], "Id", "Order")):toEqual { value.id, index }
					expect(children[index]):toBe(original[assert(table.find(initial, value))])
				end
				expect(world.host.counts().moveChild):toBe(if from == to then 0 else 1)
			end
		end
		set { initial[1], initial[2], initial[5], initial[6] }
		expect(order(root)):toBe "a b e f"
		numbersRows(root)
		dispose()
	end)
	it("validates duplicate keys across matching ends before changing rows and recovers", function()
		local initial = words "a b c d"
		local dispose, root, set = List.mount(world, initial)
		for _, duplicate in { "a b c a", "a b b d", "a a c d" } do
			world.host.resetCounts()
			Support.invalidCall("structure/duplicate-key", set, words(duplicate))
			expect(order(root)):toBe "a b c d"
			expect(List.counts(world, "createNode", "destroyNode", "setProperty")):toEqual { 0, 0, 0 }
			set(initial)
		end
		set(words "a x d")
		expect(order(root)):toBe "a x d"
		dispose()
	end)
	it("keeps node identity across a reorder", function()
		local dispose, root, set = List.mount(world, words "a b c")
		expect(order(root)):toBe "a b c"
		local before = Support.nodesByKey(world, root)
		set(words "c a b")
		expect(order(root)):toBe "c a b"
		expect(List.keptAll(before, Support.nodesByKey(world, root))):toBe(true)
		dispose()
	end)

	local function reorders(
		name: string,
		initial: string,
		after: string,
		moves: number,
		creates: number,
		destroys: number
	)
		it(name, function()
			local dispose, root, set = List.mount(world, words(initial))
			world.host.resetCounts()
			set(words(after))
			expect(order(root)):toBe(after)
			expect(List.counts(world, "moveChild", "createNode", "destroyNode")):toEqual { moves, creates, destroys }
			dispose()
		end)
	end
	reorders("moves the first row to the end in exactly one host move", "a b c d e", "b c d e a", 1, 0, 0)
	reorders("reverses a list in n-1 host moves", "a b c d", "d c b a", 3, 0, 0)
	reorders("keeps a longest increasing subsequence during a shuffle", "a b c d e f", "c a e b f d", 3, 0, 0)
	reorders("replaces keys without moving retained increasing rows", "a b c d e", "x b y d z", 0, 3, 3)
	reorders("appends without touching the rows already there", "a b", "a b c", 0, 1, 0)
	reorders("prepends with one create and no moves", "b c", "a b c", 0, 1, 0)
	reorders("inserts into the middle without moving its neighbours", "a b d", "a b c d", 0, 1, 0)
	reorders("replaces every key by destroying and rebuilding all rows", "a b", "x y", 0, 2, 2)

	it("rotates a long list in exactly one host move", function()
		local initial = List.numbered(200, "")
		local dispose, _, set = List.mount(world, initial)
		world.host.resetCounts()
		local rotated = table.clone(initial)
		table.insert(rotated, 1, assert(table.remove(rotated)))
		set(rotated)
		expect(List.counts(world, "moveChild", "createNode")):toEqual { 1, 0 }
		dispose()
	end)
	it("slides a window by trimming the head and appending the tail without moves", function()
		local current = List.numbered(5, "m")
		local dispose, root, set = List.mount(world, current)
		for step = 6, 40 do
			local nodes = Support.nodesByKey(world, root)
			current = table.clone(current)
			for _, prefix in if step % 7 == 0 then { "m", "x" } else { "m" } do
				table.insert(current, { id = prefix .. step })
				table.remove(current, 1)
			end
			world.host.resetCounts()
			set(current)
			local counts, children = world.host.counts(), world.host.childrenOf(root)
			expect({ counts.moveChild, counts.destroyNode, #children }):toEqual { 0, counts.createNode, #current }
			for index, child in children do
				local id = current[index].id
				expect(List.props(world, child, "Id", "Order")):toEqual { id, index }
				expect(nodes[id] == nil or nodes[id] == child):toBe(true)
			end
		end
		local shuffled = { current[3], current[1], current[5], current[2], current[4] }
		set(shuffled)
		for index, id in Support.idsOf(world, root) do
			expect(id):toBe(shuffled[index].id)
		end
		expect(#world.host.childrenOf(root)):toBe(5)
		numbersRows(root)
		dispose()
		expect(#world.host.childrenOf(world.root)):toBe(0)
	end)
	it("falls back to a full reconcile when a trimmed head key reappears or the tail repeats a key", function()
		local dispose, root, set = List.mount(world, words "a b c d")
		local original = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		set(words "b c d a")
		expect(world.host.childrenOf(root)[4]):toBe(original)
		expect({ order(root), List.counts(world, "createNode", "destroyNode") }):toEqual { "b c d a", { 0, 0 } }
		world.host.resetCounts()
		Support.invalidCall("structure/duplicate-key", set, words "c d a x x")
		expect({ order(root), List.counts(world, "createNode", "destroyNode") }):toEqual { "b c d a", { 0, 0 } }
		set(words "c d a x")
		expect(order(root)):toBe "c d a x"
		numbersRows(root)
		dispose()
	end)
	it("removes from the middle and destroys exactly that row", function()
		local dispose, root, set = List.mount(world, words "a b c")
		local before = world.host.childrenOf(root)
		world.host.resetCounts()
		set(words "a c")
		expect(order(root)):toBe "a c"
		expect({ world.host.counts().destroyNode, world.host.isAlive(before[2]), world.host.isAlive(before[1]) }):toEqual {
			1,
			false,
			true,
		}
		dispose()
	end)
	it("updates a row whose data changed but whose key did not", function()
		local list = Compose.cell { { id = "a", label = "first" } }
		local dispose, root = List.frame(world, function()
			return Compose.keyed {
				from = Support.readOf(list),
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
			}
		end)
		local row = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		List.setter(world, list) { { id = "a", label = "second" } }
		expect(world.host.childrenOf(root)[1]):toBe(row)
		expect(world.host.propertyOf(row, "Label")):toBe "second"
		expect(List.counts(world, "createNode", "setProperty")):toEqual { 0, 1 }
		dispose()
	end)
	it("keeps the index signal correct after a reorder", function()
		local dispose, root, set = List.mount(world, words "a b c")
		set(words "c b a")
		expect(#world.host.childrenOf(root)):toBe(3)
		numbersRows(root)
		dispose()
	end)
	it("names the later duplicate and its first index when a duplicate crosses a matching end", function()
		local dispose, _, set = List.mount(world, words "a b c d")
		for _, case in { { "a b a", "index: 3", "index 1" }, { "a d x d", "index: 4", "index 2" } } do
			local ok, err: unknown = pcall(set, words(case[1]))
			expect(ok):toBe(false)
			for _, fragment in { "structure/duplicate-key", case[2], "also used at " .. case[3] } do
				expect(tostring(err)):toContain(fragment)
			end
			set(words "a b c d")
		end
		dispose()
	end)
	it("rejects duplicate keys with a diagnostic that names the collision", function()
		local ok, err: unknown = pcall(List.frame, world, function()
			return Compose.keyed {
				from = function()
					return words "a a"
				end,
				render = function()
					return world.create "Row" {}
				end,
				key = List.idOf,
			}
		end)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "structure/duplicate-key"
		expect(tostring(err)):toContain "also used at index 1"
	end)
	it("leaves no nodes behind after disposal", function()
		List.mount(world, words "a b c")()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)
	it("keeps static siblings in place around a growing list", function()
		local list = Compose.cell(words "a")
		local dispose, root = List.frame(world, function()
			return world.create "Header" { Id = "header" },
				Compose.keyed { from = Support.readOf(list), render = List.idRow(world, "Row"), key = List.idOf },
				world.create "Footer" { Id = "footer" }
		end)
		local set = List.setter(world, list)
		expect(order(root)):toBe "header a footer"
		set(words "a b c")
		expect(order(root)):toBe "header a b c footer"
		set {}
		expect(order(root)):toBe "header footer"
		dispose()
	end)
	for _, case in { { "keyed", "a b c d" }, { "render", "a b c d" }, { "recycle", "a b c" } } do
		local kind, expected = case[1], case[2]
		it("builds each row once when a first build updates its own list through " .. kind, function()
			local list, built: { string }, disposed = Compose.cell(words "a b c"), {}, 0
			local function build(value: Compose.ReadOnlyValue<Item>): Compose.Node
				table.insert(built, value:peek().id)
				Compose.cleanup(function()
					disposed += 1
				end)
				if built[#built] == "b" then
					list:set(words "b a d")
				end
				return world.create "Row" { Id = List.idFrom(value) }
			end
			local options: { [string]: unknown } = { from = list, key = List.idOf }
			options[if kind == "recycle" then kind else "render"] = build
			local dispose, root = List.frame(world, function()
				return Support.invoke(if kind == "keyed" then Compose.keyed else Compose.OrderedCollection, options)
			end)
			expect({ order(root), table.concat(built, " "), disposed }):toEqual { "b a d", expected, #expected // 7 }
			list:set(words "d b")
			expect({ order(root), table.concat(built, " ") }):toEqual { "d b", expected }
			dispose()
			expect(world.host.leaked()):toEqual { "Root#1" }
		end)
	end
end)

describe("keyed below the root", function()
	local function nests(name: string, count: number)
		it(name, function()
			world = Support.world()
			local list = Compose.cell { { id = 1 }, { id = 2 } }
			local dispose = List.frame(world, function()
				local children = {}
				for index = 1, count do
					children[index] = world.create "Frame" {
						Compose.keyed {
							from = Support.readOf(list),
							render = function(item: Compose.ReadOnlyValue<{ id: number }>)
								return world.create "Label" {
									Text = function(use)
										return tostring(use(item).id)
									end,
								}
							end,
							key = function(item: { id: number })
								return item.id
							end,
						},
					}
				end
				return table.unpack(children)
			end)
			world.settle()
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end
	nests("disposes cleanly one level below the mount root", 1)
	nests("disposes cleanly with two lists under two parents", 2)
end)

return nil
