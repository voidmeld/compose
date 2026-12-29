--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Spec = require "../support/spec"
local List = require "./keyed-list"
local Ordered = require "./ordered-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local at, emptyRow, grid, mount, rows = Ordered.at, Ordered.emptyRow, Ordered.grid, Ordered.mount, Spec.rows

type Row = Spec.Row
type Layout = Ordered.Layout

local world: Support.World

describe("OrderedCollection", function()
	beforeEach(function()
		world = Support.world()
	end)
	describe("reactive layout", function()
		local function permuted(): { Row }
			local reordered = rows(10)
			table.insert(reordered, 6, assert(table.remove(reordered, 1)))
			return reordered
		end
		local function permutes(name: string, revision: number?, offset: number?, shorter: string, longer: string)
			it(name, function(own)
				local list = mount(world, own, { count = 10, window = at(0, 20), status = true })
				list.update(permuted())
				list.asks(50)
				list.shows "r1 r7"
				list.scroll(0, 20, revision)
				expect(list.viewport:peek().offset):toBe(0)
				list.asks(offset)
				list.shows(shorter)
				list.scroll(0, 30, revision)
				list.asks(offset)
				list.shows(longer)
				if revision then
					list.update(rows(10))
					list.asks(10)
				end
			end)
		end
		permutes("keeps a pending permutation offset without an explicit report", nil, 50, "r1 r7", "r1 r7 r8")
		permutes("rejects a pending permutation offset with an unchanged explicit report", 1, nil, "r2 r3", "r2 r3 r4")
		it("honors an unchanged explicit offset in the same batch as a permutation", function(own)
			local list = mount(world, own, { count = 10, window = at(0, 20, 1), status = true })
			world.batch(function()
				list.items:set(permuted())
				list.viewport:set(at(0, 20, 2))
			end)
			world.settle()
			list.asks(nil)
			list.shows "r2 r3"
		end)
		it("settles a formula-driven reflow with an adapter acknowledging the requested offset", function(own)
			local columns = Compose.cell(2)
			local layout = Compose.formula(function(use): Layout
				return grid(use(columns), 10)
			end)
			local list = mount(world, own, { count = 30, window = at(22, 10), status = true, layout = layout })
			local anchor = list.children()[1]
			local adapterOwner = Compose.createOwner()
			Compose.owner.watch(adapterOwner, function(use)
				local requested = use(list.status).desiredOffset
				if requested ~= nil then
					list.viewport:set(at(requested, 10))
				end
			end)
			columns:set(3)
			world.settle()
			expect(list.viewport:peek().offset):toBe(12)
			list.asks(nil)
			list.holds(2, anchor)
			list.shows "r4 r5 r6 r7 r8 r9"
			Compose.owner.dispose(adapterOwner)
			list.dispose()
			layout:dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
		it("clamps a removed anchor and clears an empty window", function(own)
			local list =
				mount(world, own, { count = 20, window = at(82, 10), status = true, reflow = { itemSize = 10 } })
			world.batch(function()
				list.layout:set { itemSize = 20 }
				list.items:set(rows(2))
			end)
			world.settle()
			list.asks(30)
			list.shows "r2"
			list.update {}
			list.asks(0)
			expect({ list.now().extent, #list.children() }):toEqual { 0, 0 }
			list.finish()
		end)
		it("cancels an unacknowledged end request when reflow restores the reported end", function(own)
			local list = mount(
				world,
				own,
				{ count = 10, window = at(80, 20), status = true, reflow = { itemSize = 10 }, follow = "end" }
			)
			list.reflow { itemSize = 20 }
			list.asks(180)
			list.reflow { itemSize = 10 }
			list.follows(true, nil)
			list.shows "r9 r10"
		end)
		it("keeps the placements of a uniform layout when only the list changes", function(own)
			local list =
				mount(world, own, { count = 6, layout = grid(2, 10, 20), controls = true, render = emptyRow(world) })
			local placementOf = assert(list.controls.placementOf)
			local third = placementOf(3)
			list.update(rows(8))
			expect(placementOf(3)):toBe(third)
			expect(placementOf(8)):toEqual {
				index = 8,
				row = 4,
				column = 2,
				offset = 30,
				size = 10,
				crossOffset = 20,
				crossSize = 20,
			}
		end)
		it("leaves a row alone when a recomputed placement equals the one it holds", function(own)
			local held: { [string]: Compose.Placement } = {}
			local runs = 0
			local list = mount(world, own, {
				count = 6,
				reflow = grid(2, 10, 20),
				render = function(_, placement, key)
					return world.runtime.constructors.Row {
						Placement = function(use)
							runs += 1
							local current = use(placement)
							held[key] = current
							return current
						end,
					}
				end,
			})
			local first = table.clone(held)
			expect(runs):toBe(6)
			list.reflow(grid(2, 10, 20))
			expect({ runs, held.r5 }):toEqual { 6, first.r5 }
			list.reflow(grid(2, 10, 24))
			expect({ runs, held.r5.crossSize }):toEqual { 12, 24 }
		end)
		it("reflows retained nodes and their component state from a layout cell", function(own)
			local states: { [string]: Compose.Value<number> } = {}
			local list = mount(world, own, {
				count = 6,
				reflow = grid(2, 10, 20),
				status = true,
				render = function(_, placement, key)
					local state = Compose.cell(0)
					states[key] = state
					return world.runtime.constructors.Row {
						Placement = Support.readOf(placement),
						State = Support.readOf(state),
					}
				end,
			})
			local before = table.clone(list.children())
			states.r4:set(7)
			world.settle()
			world.host.resetCounts()
			list.reflow { kind = "grid", columns = 3, itemSize = 15, gap = 4, crossSize = 30, crossGap = 5 }
			expect(list.children()):toEqual(before)
			expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
			expect({ world.host.propertyOf(before[4], "State"), list.now().extent, list.now().rowCount }):toEqual {
				7,
				34,
				2,
			}
			expect(world.host.propertyOf(before[5], "Placement")):toEqual {
				index = 5,
				row = 2,
				column = 2,
				offset = 19,
				size = 15,
				crossOffset = 35,
				crossSize = 30,
			}
			list.dispose()
			list.reflow { itemSize = 100 }
			expect({ world.host.liveNodes(), list.now().extent }):toEqual { 1, 34 }
		end)
		it(
			"anchors the visible row rather than overscan and retains the requested window until acknowledged",
			function(own)
				local list = mount(world, own, {
					count = 40,
					window = at(23, 20),
					reflow = grid(2, 10),
					status = true,
					controls = true,
					overscan = 1,
				})
				local anchor = list.children()[3]
				expect(world.host.propertyOf(anchor, "Id")):toBe "r5"
				list.reflow(grid(3, 20, nil, 5))
				list.asks(28)
				expect(list.now().extent):toBe(345)
				list.holds(5, anchor)
				list.shows "r1 r2 r3 r4 r5 r6 r7 r8 r9"
				expect((Support.required(list.controls.offsetOf))(7, "start", 20)):toBe(50)
				list.scroll(23, 20)
				list.asks(28)
				list.holds(5, anchor)
				list.scroll(28, 20)
				list.asks(nil)
				list.holds(5, anchor)
			end
		)
		it("tracks a layout body and combines successive reflows before scroll acknowledgement", function(own)
			local size = Compose.cell(10)
			local list = mount(world, own, {
				count = 30,
				window = at(42, 20),
				status = true,
				layout = function(use)
					return { itemSize = use(size) }
				end,
			})
			local anchor = list.children()[1]
			for _, step in { { 20, 82 }, { 30, 122 } } do
				size:set(step[1])
				world.settle()
				list.asks(step[2])
				list.holds(1, anchor)
			end
			list.scroll(122, 20)
			list.asks(nil)
		end)
		it("honors an explicit scroll in the same batch as a reflow", function(own)
			local list =
				mount(world, own, { count = 30, window = at(42, 20), status = true, reflow = { itemSize = 10 } })
			world.batch(function()
				list.layout:set { itemSize = 20 }
				list.viewport:set(at(100, 20))
			end)
			world.settle()
			list.shows "r6"
			list.asks(nil)
		end)
		it("follows the end through reflow and clamps a shortened population", function(own)
			local list = mount(
				world,
				own,
				{ count = 10, window = at(80, 20), status = true, reflow = { itemSize = 10 }, follow = "end" }
			)
			list.reflow(grid(2, 30))
			list.follows(true, 130)
			list.shows "r9 r10"
			list.scroll(130, 20)
			list.items:set(rows(1))
			list.reflow { itemSize = 10 }
			list.asks(0)
			list.shows "r1"
		end)
		it("reapplies measured sizes to new grid rows and restores the new estimate", function(own)
			local list = mount(
				world,
				own,
				{ count = 6, mode = "all", reflow = grid(2, 10), measured = { r1 = 40, r3 = 30 }, status = true }
			)
			expect(list.now().extent):toBe(80)
			list.reflow(grid(3, 20, nil, 5))
			expect({ list.now().extent, list.now().measured }):toEqual { 65, 2 }
			list.measure {}
			expect({ list.now().extent, list.now().measured }):toEqual { 45, 0 }
		end)
		it("rejects invalid reactive layout output without losing mounted rows and recovers", function(own)
			local list = mount(world, own, { count = 3, mode = "all", reflow = { itemSize = 10 } })
			local before = table.clone(list.children())
			expect(function()
				Support.invokeMethod(list.layout, "set", { kind = "unknown" })
				world.settle()
			end):toThrow "collection/unknown-layout"
			expect(list.children()):toEqual(before)
			list.reflow { itemSize = 20 }
			expect(list.children()):toEqual(before)
			expect(world.host.propertyOf(before[2], "Offset")):toBe(20)
		end)
	end)
	describe("measurement", function()
		it("moves the retained range when a row turns out to be taller", function(own)
			local list = mount(world, own, { count = 50, window = at(0, 30), measured = {}, status = true })
			local function retains(ids: string, measured: number)
				list.shows(ids)
				expect(list.now().measured):toBe(measured)
			end
			retains("r1 r2 r3", 0)
			list.measure { r1 = 25 }
			retains("r1 r2", 1)
			list.measure { r1 = 25, r2 = 30 }
			retains("r1 r2", 2)
			list.measure {}
			retains("r1 r2 r3", 0)
		end)
		it("drops measurements for keys that leave the population", function(own)
			local list = mount(world, own, { count = 2, mode = "all", measured = { r1 = 25 }, status = true })
			expect(list.now().measured):toBe(1)
			list.update { rows(2)[2] }
			expect({ list.now().measured, list.now().extent }):toEqual { 0, 10 }
		end)
	end)
	describe("following the end", function()
		it("asks to move to the end while the viewport is at it", function(own)
			local list = mount(world, own, { count = 10, window = at(70, 30), follow = "end", status = true })
			expect(list.now().following):toBe(true)
			list.update(rows(20))
			list.follows(true, 170)
			list.scroll(10, 30)
			list.follows(false, nil)
			list.scroll(170, 30)
			expect(list.now().following):toBe(true)
		end)
	end)
	describe("holding position", function()
		it("asks to shift the view by exactly what was inserted above it", function(own)
			local list = mount(world, own, { count = 20, window = at(40, 30), status = true })
			expect(list.now().first):toBe(5)
			list.update(table.move(rows(20), 1, 20, 6, rows(5, "older")))
			list.asks(90)
		end)
	end)
end)

return nil
