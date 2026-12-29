--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Spec = require "../support/spec"
local List = require "./keyed-list"
local Ordered = require "./ordered-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local at, emptyRow, grid, mount, offsetFrom =
	Ordered.at, Ordered.emptyRow, Ordered.grid, Ordered.mount, Ordered.offsetFrom
local rows, idOf = Spec.rows, Spec.idOf

type Own = Ordered.Own
type Layout = Ordered.Layout
type Scene = Ordered.Scene

local world: Support.World

local function rejects(name: string, problem: string, given: { [string]: unknown })
	it(name, function()
		local options = table.clone(given)
		options.from = Compose.cell(rows(3))
		options.render = emptyRow(world)
		expect(function()
			List.frame(world, function()
				return Support.invoke(Compose.OrderedCollection, options)
			end)
		end):toThrow(problem)
	end)
end

describe("OrderedCollection recycle", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("binds controls to the geometry of each mount", function()
		local items = Compose.cell(rows(3))
		local controls: Compose.OrderedCollectionControls<string> = {}
		local directive = Compose.OrderedCollection {
			from = items,
			key = idOf,
			controls = controls,
			mode = "all",
			render = emptyRow(world),
		}
		local function build()
			return directive
		end
		local release = List.frame(world, build)
		local first = assert(controls.indexOfKey)
		expect(first "r3"):toBe(3)
		release()
		items:set(rows(1))
		local close = List.frame(world, build)
		expect(assert(controls.indexOfKey) "r3"):toBeNil()
		expect(first "r3"):toBe(3)
		close()
	end)

	local function recycled(count: number, size: number, own: Own): (Scene, () -> number)
		local renders = 0
		local list = mount(world, own, {
			count = count,
			window = at(0, size),
			overscan = 0,
			recycle = function(value, placement, key)
				renders += 1
				return world.create "Row" {
					Id = List.idFrom(value),
					Key = Support.readOf(key),
					Offset = offsetFrom(placement),
				}
			end,
		})
		return list, function(): number
			return renders
		end
	end
	local function keysMatch(mounted: Scene, before: { Compose.Node }?)
		for _, node in mounted.children() do
			if before then
				expect(table.find(before, node) ~= nil):toBe(true)
			else
				expect(Compose.custodyOf(node)):toBe "owned"
			end
			expect(world.host.propertyOf(node, "Key")):toBe(world.host.propertyOf(node, "Id"))
		end
	end
	it("reuses mounted rows when the window scrolls to new keys", function(own)
		local list, renders = recycled(500, 30, own)
		local before = list.children()
		list.shows "r1 r2 r3"
		expect(renders()):toBe(3)
		list.viewport:set(at(2000, 30))
		list.shows "r201 r202 r203"
		expect(renders()):toBe(3)
		keysMatch(list, before)
	end)
	it("reuses surplus rows when fractional scrolling alternates the visible count", function(own)
		local list, renders = recycled(500, 30, own)
		for offset = 5, 205, 5 do
			list.scroll(offset, 30)
			expect({ #list.children(), renders() }):toEqual { if offset % 10 == 0 then 3 else 4, 4 }
			keysMatch(list)
		end
		list.finish()
	end)
	it("bounds spare recycled rows by the retained count and releases them for an empty window", function(own)
		local list, renders = recycled(500, 100, own)
		expect(renders()):toBe(10)
		list.scroll(0, 20)
		expect({ #list.children(), world.host.liveNodes() }):toEqual { 2, 6 }
		list.scroll(0, 40)
		expect({ #list.children(), renders() }):toEqual { 4, 10 }
		list.update {}
		expect({ #list.children(), world.host.liveNodes() }):toEqual { 0, 2 }
		list.viewport:set(at(0, 20))
		list.update(rows(500))
		expect(renders()):toBe(12)
		list.finish()
	end)
	it("releases spare row resources when their key leaves the source", function(own)
		local released: { string } = {}
		local list = mount(world, own, {
			count = 3,
			window = at(0, 30),
			overscan = 0,
			recycle = function(value, _placement, key: Compose.ReadOnlyValue<string>)
				Compose.cleanup(function()
					table.insert(released, key:peek())
				end)
				return world.create "Row" { Id = Compose.map(value, idOf) }
			end,
		})
		local original = list.items:peek()
		list.viewport:set(at(0, 20))
		list.shows "r1 r2"
		expect(released):toEqual {}
		list.items:set { original[1], original[2] }
		expect(released):toEqual { "r3" }
		list.items:set { original[2] }
		list.shows "r2"
		expect(released):toEqual { "r3", "r1" }
		list.dispose()
		expect(released):toEqual { "r3", "r1", "r2" }
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("keeps a row for a key that stays in the window", function(own)
		local list, renders = recycled(500, 30, own)
		local second = list.byKey().r2
		list.viewport:set(at(10, 30))
		list.shows "r2 r3 r4"
		expect(list.byKey().r2):toBe(second)
		expect(renders()):toBe(3)
	end)
	it("recycles the same bounded rows through repeated forward and backward scroll passes", function(own)
		local list, renders = recycled(500, 30, own)
		local before = table.clone(list.children())
		world.host.resetCounts()
		for _, direction in { 1, -1 } do
			for step = 0, 40 do
				list.scroll(if direction == 1 then step * 10 else (40 - step) * 10, 30)
				expect(renders()):toBe(3)
				keysMatch(list, before)
			end
		end
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
		list.finish()
	end)
	it("reuses every row when the order reverses", function(own)
		local list, renders = recycled(3, 30, own)
		local original = list.items:peek()
		list.items:set { original[3], original[2], original[1] }
		list.shows "r3 r2 r1"
		expect(renders()):toBe(3)
	end)
	rejects("needs exactly one of render and recycle", "collection/render-or-recycle", { recycle = function() end })
end)

describe("OrderedCollection", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("composes arrival stagger and removal motion from sequences and presence", function()
		local items = Compose.cell(rows(3))
		local shown = { r1 = Compose.cell(true), r2 = Compose.cell(true), r3 = Compose.cell(true) }
		local opacity: { [string]: Compose.Value<number> } = {}
		local content: { [string]: Compose.Node } = {}
		local function removeKey(key: string)
			items:update(function(previous)
				local nextRows = table.clone(previous)
				for index, row in previous do
					if row.id == key then
						table.remove(nextRows, index)
					end
				end
				return nextRows
			end)
		end
		local function step(seconds: number)
			world.host.step(seconds)
			world.settle()
		end
		local dispose, root = List.frame(world, function()
			return Compose.OrderedCollection {
				from = items,
				key = idOf,
				render = function(_, placement, key)
					local progress = Compose.cell(0)
					opacity[key] = progress
					local function fade(from: number, to: number): Compose.SequenceStep
						return {
							tween = { seconds = 0.2 },
							sample = function(value: number)
								progress:set(from + (to - from) * value)
							end,
						}
					end
					return world.create "Row" {
						Compose.presence(shown[key], function()
							world.runtime.sequence {
								steps = { { wait = (placement:peek().index - 1) * 0.1 }, fade(0, 1) },
							}
							local node = world.create "Content" { Opacity = Support.readOf(progress) }
							content[key] = node
							return node
						end, {
							exit = function()
								local remove: Compose.SequenceStep = {
									run = function()
										removeKey(key)
									end,
								}
								return world.runtime.sequence { steps = { fade(1, 0), remove } }
							end,
						}),
					}
				end,
			}
		end)
		step(0.1)
		expect(opacity.r1:peek()):toBeCloseTo(0.5, 1e-9)
		expect({ opacity.r2:peek(), opacity.r3:peek() }):toEqual { 0, 0 }
		step(0.3)
		expect(opacity.r3:peek()):toBe(1)
		shown.r2:set(false)
		world.settle()
		step(0.1)
		expect(opacity.r2:peek()):toBeCloseTo(0.5, 1e-9)
		expect({ world.host.isAlive(content.r2), #world.host.childrenOf(root) }):toEqual { true, 3 }
		step(0.1)
		expect({ world.host.isAlive(content.r2), #world.host.childrenOf(root) }):toEqual { false, 2 }
		expect({ world.host.isAlive(content.r1), world.host.isAlive(content.r3) }):toEqual { true, true }
		shown.r1:set(false)
		world.settle()
		dispose()
		step(1)
		expect({ #items:peek(), Support.listeners(world), world.host.liveNodes() }):toEqual { 2, 0, 1 }
	end)
	it("builds each row's child on every mount of a reused collection directive", function()
		local renders = 0
		local collection = Compose.OrderedCollection {
			from = Compose.cell(rows(2)),
			key = idOf,
			render = function()
				renders += 1
				return world.create "Row" { world.create "UIFlexItem" {} }
			end,
		}
		local function build()
			return collection
		end
		local function filled(parent: Compose.Node)
			for _, row in world.host.childrenOf(parent) do
				expect(world.host.childrenOf(row)):toHaveLength(1)
			end
		end
		local disposeFirst, first = List.frame(world, build)
		local disposeSecond, second = List.frame(world, build)
		expect(renders):toBe(4)
		filled(first)
		filled(second)
		disposeFirst()
		disposeSecond()
		local disposeThird, third = List.frame(world, build)
		expect(renders):toBe(6)
		filled(third)
		disposeThird()
		expect(world.host.liveNodes()):toBe(1)
	end)
	describe("mode", function()
		it("mounts every item in all mode", function(own)
			local list = mount(world, own, { count = 6, mode = "all" })
			expect(#list.children()):toBe(6)
		end)
		it("mounts only what the viewport covers in windowed mode", function(own)
			local list = mount(world, own, { count = 500, window = at(0, 30) })
			list.shows "r1 r2 r3"
		end)
		rejects(
			"refuses windowed mode without a viewport, where the mistake was made",
			"collection/no-viewport",
			{ mode = "windowed" }
		)
		rejects(
			"names a mode it does not have rather than guessing one",
			"collection/unknown-mode",
			{ mode = "virtual" }
		)
	end)
	describe("scrolling", function()
		it("keeps the rows that stayed visible instead of rebuilding them", function(own)
			local list = mount(world, own, { count = 100, window = at(0, 30) })
			list.shows "r1 r2 r3"
			local second = list.children()[2]
			expect(world.host.propertyOf(second, "Offset")):toBe(10)
			world.host.resetCounts()
			list.scroll(10, 30)
			list.shows "r2 r3 r4"
			list.holds(1, second)
			expect(world.host.propertyOf(second, "Offset")):toBe(10)
			expect(List.counts(world, "createNode", "destroyNode")):toEqual { 1, 1 }
		end)
		it("mounts nothing at all when the viewport does not move", function(own)
			local list = mount(world, own, { count = 100, window = at(0, 30) })
			world.host.resetCounts()
			list.scroll(0, 30)
			expect(world.host.counts().createNode):toBe(0)
		end)
		it("retains overscan rows on both sides", function(own)
			local list = mount(world, own, { count = 100, window = at(50, 30), overscan = 2 })
			list.shows "r4 r5 r6 r7 r8 r9 r10"
		end)
	end)
	describe("grids", function()
		it("wraps into rows and retains whole rows", function(own)
			local list = mount(world, own, { count = 40, window = at(0, 20), layout = grid(4, 10, 10) })
			expect(#list.children()):toBe(8)
		end)
	end)
	describe("status and controls", function()
		it("publishes the retained range and the full extent", function(own)
			local list = mount(world, own, { count = 50, window = at(0, 30), status = true })
			local now = list.now()
			expect({ now.total, now.retained, now.first, now.last, now.extent }):toEqual { 50, 3, 1, 3, 500 }
			expect(now.mode):toBe "windowed"
		end)
		it("answers no index for any key before the first layout", function()
			local controls: Compose.OrderedCollectionControls<string> = {}
			local before: { number? } = {}
			local dispose = List.frame(world, function()
				local layout: Layout = { itemSize = 10 }
				local collection = Compose.OrderedCollection {
					from = Compose.cell(rows(3)),
					key = idOf,
					mode = "all",
					layout = layout,
					controls = controls,
					render = emptyRow(world),
				}
				if controls.indexOfKey ~= nil then
					table.insert(before, controls.indexOfKey "r1")
				end
				return collection
			end)
			expect(before[1]):toBeNil()
			expect((Support.required(controls.indexOfKey)) "r1"):toBe(1)
			dispose()
		end)
		it("computes the offset that brings an item to each alignment", function(own)
			local list = mount(world, own, { count = 50, window = at(0, 30), controls = true })
			local offsetOf = Support.required(list.controls.offsetOf)
			local indexOfKey = Support.required(list.controls.indexOfKey)
			expect({
				offsetOf(11, "start", 30),
				offsetOf(11, "end", 30),
				offsetOf(11, "center", 30),
				offsetOf(50, "start", 30),
				indexOfKey "r11",
			}):toEqual { 100, 80, 90, 470, 11 }
			expect(indexOfKey "nope"):toBeNil()
		end)
	end)
	describe("scrolling inside one window", function()
		it("hands back the same placement for a row the window keeps", function(own)
			local list = mount(world, own, { count = 10000, window = at(0, 100), controls = true })
			local placementOf = Support.required(list.controls.placementOf)
			local held = placementOf(5)
			expect(table.isfrozen(held)):toBe(true)
			for offset = 0, 9 do
				list.scroll(offset, 100)
				expect(placementOf(5)):toBe(held)
			end
		end)
		it("touches the host no further once the retained range settles", function(own)
			local list = mount(world, own, { count = 10000, window = at(0, 100) })
			list.scroll(1, 100)
			world.host.resetCounts()
			for offset = 1, 9 do
				list.scroll(offset, 100)
			end
			expect(List.counts(world, "createNode", "destroyNode", "setProperty")):toEqual { 0, 0, 0 }
			expect(List.counts(world, "insertChild", "moveChild", "removeChild")):toEqual { 0, 0, 0 }
		end)
		it("leaves the status alone while every published field stays the same", function(own)
			local list = mount(world, own, { count = 10000, window = at(0, 100), status = true })
			list.scroll(1, 100)
			local owner = Compose.createOwner(world.runtime.reactor)
			local writes = Spec.track(owner, Support.readOf(list.status))
			expect(#writes):toBe(1)
			for offset = 1, 9 do
				list.scroll(offset, 100)
			end
			expect(#writes):toBe(1)
			list.scroll(40, 100)
			expect({ #writes, list.now().first }):toEqual { 2, 5 }
			Compose.owner.dispose(owner)
		end)
		it("drops the cached placements when a measurement moves a later row", function(own)
			local list = mount(world, own, { count = 10000, window = at(0, 100), measured = {}, controls = true })
			local placementOf = Support.required(list.controls.placementOf)
			local before = placementOf(5)
			expect(before.offset):toBe(40)
			list.measure { r2 = 30 }
			local after = placementOf(5)
			expect(after).never:toBe(before)
			expect(after.offset):toBe(60)
		end)
		it("re-reads a list a body hands back after changing it in place", function(own)
			local source, revision = rows(40), Compose.cell(0)
			local list = mount(world, own, {
				window = at(0, 100),
				from = function(use)
					use(revision)
					return source
				end,
				render = List.idRow(world, "Row"),
			})
			local function leads(id: string)
				expect(world.host.propertyOf(list.children()[1], "Id")):toBe(id)
			end
			leads "r1"
			source[1] = { id = "moved", label = "row 1" }
			revision:set(1)
			world.settle()
			leads "moved"
		end)
	end)
	describe("lifetime", function()
		it("returns every node after a long scroll, not only the last window", function(own)
			local before = world.host.liveNodes()
			local list = mount(world, own, { count = 500, window = at(0, 30) })
			for offset = 0, 400, 10 do
				list.scroll(offset, 30)
			end
			list.dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)
		it("unwinds completely when a row fails to build", function(own)
			local before = world.host.liveNodes()
			world.host.failNext("createNode", 1)
			expect(function()
				mount(world, own, { count = 50, window = at(0, 30) })
			end):toThrow()
			world.host.clearFailures()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)
	describe("arguments", function()
		local problem = "structure/unknown-option"
		rejects("names an option it does not have", problem, { renderer = function() end })
		rejects("names a layout option it does not have", problem, { layout = { rowHeight = 10 } })
	end)
end)

return nil
