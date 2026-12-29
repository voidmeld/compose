--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local kept = List.kept

local function start(initial: { List.Item }, failingKeys: { string }, ordered: boolean?)
	local world = Support.world { ordersChildren = ordered }
	local failing: { [string]: boolean } = {}
	for _, key in failingKeys do
		failing[key] = true
	end
	local dispose, root, set = List.mount(world, initial, failing)
	local list = { world = world, failing = failing }
	function list.set(ids: string)
		set(if ids == "" then {} else List.words(ids))
	end
	function list.nodes(): { [string]: Compose.Node }
		return Support.nodesByKey(world, root)
	end
	function list.shows(ids: string)
		expect(List.order(world, root)):toBe(ids)
	end
	function list.fails(ids: string, ...: string)
		local ok, err: unknown = pcall(list.set, ids)
		expect(ok):toBe(false)
		for index = 1, select("#", ...) do
			expect(tostring(err)):toContain("row render exploded for " .. (select(index, ...)))
		end
	end
	function list.finish()
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end
	return list
end

describe("keyed after a render failure", function()
	for _, ordered in { false, true } do
		for _, nextKeys in { { "a", "c", "d" }, { "d", "c", "a" }, { "e", "c", "d" } } do
			local joined = table.concat(nextKeys, ",")
			it(`repairs survivor indices with ordered={ordered} and next={joined}`, function()
				local list = start({}, { "x" }, ordered)
				list.fails("a x c d", "x")
				local before = list.nodes()
				for round, keys in { nextKeys, { "d", "c", "a" } } do
					list.set(table.concat(keys, " "))
					local after = list.nodes()
					for index, key in keys do
						expect(list.world.host.propertyOf(after[key], "Order")):toBe(index)
						expect(round == 2 or before[key] == nil or before[key] == after[key]):toBe(true)
					end
				end
				list.finish()
			end)
		end
	end
	it("finishes independent rows before reporting a failed factory", function()
		local list = start(List.words "a b", { "c" })
		local before = list.nodes()
		list.fails("d c a e", "c")
		list.shows "d a e"
		expect(kept(before, list.nodes(), "a")):toBe(true)
		list.set ""
		list.shows ""
		list.finish()
	end)
	it("continues reordering around multiple failed factories and reports each failure", function()
		local list = start(List.words "a b c", { "x", "y" })
		local before = list.nodes()
		list.fails("d x c y a b e", "x", "y")
		list.shows "d c a b e"
		expect(kept(before, list.nodes(), "a", "b", "c")):toBe(true)
		list.failing.x = false
		list.failing.y = false
		list.set "d x c y a b e"
		list.shows "d x c y a b e"
		list.finish()
	end)
	it("retries a failed prefix addition without remounting successful rows", function()
		local list = start(List.words "a b", { "c" })
		local before = list.nodes()
		list.fails("d c a", "c")
		local partial = list.nodes()
		list.failing.c = false
		list.set "d c a"
		list.shows "d c a"
		expect({ kept(before, list.nodes(), "a"), kept(partial, list.nodes(), "d") }):toEqual { true, true }
		list.set ""
		list.shows ""
		list.finish()
	end)
	it("clears unordered survivors after a mixed reorder and failed insertion", function()
		local list = start(List.words "a b c", { "e" }, false)
		list.fails("c d e a", "e")
		list.set ""
		list.shows ""
		list.finish()
	end)
	it("clears retained rows after a new prefix row succeeds and the next factory fails", function()
		local list = start(List.words "a b", { "c" })
		local first = list.nodes().a
		list.fails("d c a", "c")
		expect(list.world.host.isAlive(first)):toBe(true)
		list.set ""
		list.shows ""
		expect(list.world.host.isAlive(first)):toBe(false)
		list.finish()
	end)
	it("recovers fully when the failed key is later removed, then re-added", function()
		local list = start(List.words "a b c", {})
		local before, host = list.nodes(), list.world.host
		local live = host.liveNodes()
		host.resetCounts()
		list.failing.d = true
		list.fails("a b c d", "d")
		list.shows "a b c"
		expect({ host.liveNodes(), host.counts().destroyNode }):toEqual { live, 0 }
		expect(kept(before, list.nodes(), "a", "b", "c")):toBe(true)
		list.set "a c"
		list.shows "a c"
		expect(host.isAlive(before.b)):toBe(false)
		expect(kept(before, list.nodes(), "a", "c")):toBe(true)
		list.failing.d = false
		list.set "a c d"
		list.shows "a c d"
		list.finish()
	end)
	it("applies a reorder of the survivors after a failed addition", function()
		local list = start(List.words "a b c", { "d" })
		local before = list.nodes()
		list.fails("a b c d", "d")
		list.shows "a b c"
		list.set "c a b"
		list.shows "c a b"
		expect(kept(before, list.nodes(), "a", "b", "c")):toBe(true)
		list.finish()
	end)
	it("survives an update that removes one key while another key's render raises", function()
		local list = start(List.words "a b c", {})
		local before = list.nodes()
		list.failing.e = true
		list.fails("a c e", "e")
		expect({ kept(before, list.nodes(), "a", "c"), list.nodes().e == nil }):toEqual { true, true }
		list.set "a c"
		list.shows "a c"
		list.failing.e = false
		list.set "a c e"
		list.shows "a c e"
		list.finish()
	end)
	it("unwinds a failure at initial mount and mounts cleanly on retry", function()
		local world = Support.world()
		local failing: { [string]: boolean } = { d = true }
		Support.invalidCall("row render exploded for d", List.mount, world, List.words "a b c d", failing)
		expect(world.host.liveNodes()):toBe(1)
		failing.d = false
		local dispose, root = List.mount(world, List.words "a b c d", failing)
		expect(List.order(world, root)):toBe "a b c d"
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)
end)

return nil
