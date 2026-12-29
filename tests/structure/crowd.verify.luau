--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local world: Support.World

describe("crowd tier under churn", function()
	beforeEach(function()
		world = Support.world()
	end)
	describe("SpatialCollection membership churn", function()
		type Unit = { id: string, x: number, y: number, z: number }
		local function unitsAt(count: number, prefix: string, base: number, spacing: number): { Unit }
			local units: { Unit } = {}
			for index = 1, count do
				units[index] = { id = prefix .. index, x = base + index * spacing, y = 0, z = 0 }
			end
			return units
		end
		local function mountSpatial(
			initial: { Unit },
			tiers: { Compose.SpatialCollectionTier },
			extra: (() -> Compose.Directive)?
		)
			local units = Compose.cell(initial)
			local origin = Compose.cell<<Compose.SpatialCollectionPoint>> { x = 0, y = 0, z = 0 }
			local dispose, root = List.frame(world, function()
				return Compose.SpatialCollection {
					from = units,
					key = List.idOf,
					position = function(unit: Unit)
						return unit.x, unit.y, unit.z
					end,
					origin = origin,
					tiers = tiers,
					render = function(value)
						return world.create "Unit" { Id = List.idFrom(value), if extra then extra() else nil }
					end,
				}
			end)
			return dispose, root, List.setter(world, units), List.setter(world, origin)
		end
		local TIERS: { Compose.SpatialCollectionTier } =
			{ { name = "near", radius = 100 }, { name = "far", radius = 200 } }

		it("does not leak membership under rapid enter and leave", function()
			local before = world.host.liveNodes()
			local dispose, root, set = mountSpatial({}, TIERS)
			local inside, outside = unitsAt(5, "s", 0, 10), unitsAt(5, "s", 10000, 1)
			for _ = 1, 20 do
				set(inside)
				expect(#Support.idsOf(world, root)):toBe(5)
				set(outside)
				expect(#Support.idsOf(world, root)):toBe(0)
			end
			set(inside)
			expect(world.host.liveNodes()):toBe(before + 1 + 5)
			dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)
		it("follows a source permutation with identity intact and no rebuilds", function()
			local ordered = unitsAt(6, "p", 0, 10)
			local dispose, root, set = mountSpatial(ordered, TIERS)
			expect(List.order(world, root)):toBe "p1 p2 p3 p4 p5 p6"
			local before = Support.nodesByKey(world, root)
			world.host.resetCounts()
			set { ordered[4], ordered[1], ordered[6], ordered[2], ordered[5], ordered[3] }
			expect(List.order(world, root)):toBe "p4 p1 p6 p2 p5 p3"
			expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
			expect(List.keptAll(before, Support.nodesByKey(world, root))):toBe(true)
			dispose()
		end)
		it("hosts a keyed sublist inside each retained entity and tears it all down", function()
			local before, parts = world.host.liveNodes(), Compose.cell(List.words "arm leg")
			local dispose, root, _, move = mountSpatial(
				unitsAt(2, "w", 0, 10),
				{ { name = "near", radius = 100 } },
				function()
					return Compose.keyed { from = parts, key = List.idOf, render = List.idRow(world, "Part") }
				end
			)
			local unit = world.host.childrenOf(root)[1]
			expect(#world.host.childrenOf(unit)):toBe(2)
			List.setter(world, parts)(List.words "leg arm tail")
			expect(#world.host.childrenOf(unit)):toBe(3)
			move { x = 10000, y = 0, z = 0 }
			expect(#Support.idsOf(world, root)):toBe(0)
			move { x = 0, y = 0, z = 0 }
			expect(#Support.idsOf(world, root)):toBe(2)
			dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)
	describe("LayerStack push and pop churn", function()
		local function mountStack(initial: string)
			local layers = Compose.cell(List.words(initial))
			local dispose, root = List.frame(world, function()
				return Compose.LayerStack {
					from = layers,
					key = List.idOf,
					render = function(
						layer: Compose.ReadOnlyValue<List.Item>,
						state: Compose.ReadOnlyValue<Compose.LayerStackState>
					)
						return world.create "Layer" {
							Id = List.idFrom(layer),
							Top = function(use)
								return use(state).top
							end,
							Covered = function(use)
								return use(state).covered
							end,
							DepthFromTop = function(use)
								return use(state).depthFromTop
							end,
						}
					end,
				}
			end)
			return dispose, root, List.setter(world, layers)
		end
		it("keeps the world layer's node through twenty modal cycles", function()
			local dispose, root, set = mountStack "world"
			local worldNode = world.host.childrenOf(root)[1]
			for cycle = 1, 20 do
				for _, covered in { true, false } do
					set(List.words(if covered then "world modal" .. cycle else "world"))
					expect(world.host.childrenOf(root)[1]):toBe(worldNode)
					expect(List.props(world, worldNode, "Covered", "Top")):toEqual { covered, not covered }
				end
			end
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
		it("gives every layer of a deep stack its depth from the top", function()
			local dispose, root = mountStack "a b c"
			local layers = world.host.childrenOf(root)
			for index, depth in { 2, 1, 0 } do
				expect(world.host.propertyOf(layers[index], "DepthFromTop")):toBe(depth)
			end
			expect(List.props(world, layers[3], "Top", "Covered")):toEqual { true, false }
			dispose()
		end)
	end)
	describe("OrderedCollection adversarial updates", function()
		local function mountWindowed(
			initial: { List.Item },
			render: (Compose.ReadOnlyValue<List.Item>, unknown, unknown) -> Compose.Node
		)
			local list = Compose.cell(initial)
			local viewport = Compose.cell<<Compose.OrderedCollectionViewport>> { offset = 0, size = 30 }
			local layout: Compose.OrderedCollectionLayout = { itemSize = 10 }
			local dispose, root = List.frame(world, function()
				return Compose.OrderedCollection {
					from = list,
					key = List.idOf,
					mode = "windowed",
					viewport = viewport,
					layout = layout,
					render = function(value)
						return render(value, nil, nil)
					end,
				}
			end)
			return dispose, root, list, viewport
		end
		it("absorbs a reorder and a viewport move landing in one batch", function()
			local items = List.numbered(40, "r")
			local dispose, root, list, viewport = mountWindowed(items, List.idRow(world, "Row"))
			expect(List.order(world, root)):toBe "r1 r2 r3"
			world.batch(function()
				local reversed: { List.Item } = {}
				for index = 40, 1, -1 do
					table.insert(reversed, items[index])
				end
				list:set(reversed)
				viewport:set { offset = 100, size = 30 }
			end)
			world.settle()
			expect(List.order(world, root)):toBe "r30 r29 r28"
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
		it("comes back to baseline after a churn-and-scroll marathon", function()
			local dispose, _, list, viewport = mountWindowed(List.numbered(50, "gen0-"), function()
				return world.create "Row" {}
			end)
			local set, scroll = List.setter(world, list), List.setter(world, viewport)
			for round = 1, 10 do
				scroll { offset = round * 40, size = 30 }
				set(List.numbered(50, "gen" .. round .. "-"))
			end
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end)
end)

return nil
