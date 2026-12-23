--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Row = { id: string, label: string }

local function rows(count: number): { Row }
	local allocateList: (number, Row?) -> { Row } = table.create
	local list: { Row } = allocateList(count)
	for index = 1, count do
		list[index] = { id = "r" .. index, label = "row " .. index }
	end
	return list
end

local function idOf(row: Row): string
	return row.id
end

local world: Support.World

local function view(offset: number, size: number, offsetRevision: number?)
	return Compose.cell<<Compose.OrderedCollectionViewport>> {
		offset = offset,
		size = size,
		offsetRevision = offsetRevision,
	}
end

local function layoutCell(value: Compose.OrderedCollectionLayout)
	return Compose.cell<<Compose.OrderedCollectionLayout>>(value)
end

local function measuredCell(value: { [string]: number }?)
	return Compose.cell<<{ [string]: number }>>(value or {})
end

local function mount(options: {
	count: number?,
	from: (Compose.ReadOnlyValue<{ Row }> | Compose.Body<{ Row }>)?,
	mode: Compose.OrderedCollectionMode?,
	viewport: Compose.Value<Compose.OrderedCollectionViewport>?,
	layout: (
		Compose.OrderedCollectionLayout
		| Compose.ReadOnlyValue<Compose.OrderedCollectionLayout>
		| Compose.Body<Compose.OrderedCollectionLayout>
	)?,
	overscan: number?,
	follow: ("end" | "none")?,
	measured: Compose.Value<{ [string]: number }>?,
	status: Compose.Value<Compose.OrderedCollectionStatus>?,
	controls: Compose.OrderedCollectionControls<string>?,
	render: ((Compose.ReadOnlyValue<Row>, Compose.ReadOnlyValue<Compose.Placement>, string) -> Compose.Node)?,
	recycle: ((
		Compose.ReadOnlyValue<Row>,
		Compose.ReadOnlyValue<Compose.Placement>,
		Compose.ReadOnlyValue<string>
	) -> Compose.Node)?,
})
	local items = Compose.cell(rows(options.count or 0))
	local defaultLayout: Compose.OrderedCollectionLayout = { itemSize = 10 }
	local dispose, root = world.runtime.mount(function()
		return world.create "Frame" {
			Compose.OrderedCollection {
				from = options.from or items,
				key = idOf,
				mode = options.mode,
				viewport = options.viewport,
				layout = options.layout or defaultLayout,
				overscan = options.overscan,
				follow = options.follow,
				measured = options.measured,
				status = options.status,
				controls = options.controls,
				render = if options.recycle
					then nil
					else options.render or function(value, placement)
						return world.create "Row" {
							Id = function(use)
								return use(value).id
							end,
							Offset = function(use)
								return use(placement).offset
							end,
						}
					end,
				recycle = options.recycle,
			},
		}
	end, world.root)
	return dispose, root, items
end

local function idsOf(root: Compose.Node): { string }
	local names: { string } = {}
	for _, child in world.host.childrenOf(root) do
		table.insert(names, tostring(world.host.propertyOf(child, "Id")))
	end
	return names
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
			render = function()
				return world.create "Row" {}
			end,
		}
		local function build()
			return world.create "Frame" { directive }
		end
		local release = world.runtime.mount(build, world.root)
		local first = assert(controls.indexOfKey)
		expect(first "r3"):toBe(3)
		release()
		items:set(rows(1))
		local finish = world.runtime.mount(build, world.root)
		expect(assert(controls.indexOfKey) "r3"):toBeNil()
		expect(first "r3"):toBe(3)
		finish()
	end)

	local function mountRecycled(count: number, offset: number, size: number)
		local renders = 0
		local viewport = view(offset, size)
		local dispose, root, items = mount {
			count = count,
			mode = "windowed",
			viewport = viewport,
			overscan = 0,
			recycle = function(value, placement, key)
				renders += 1
				return world.create "Row" {
					Id = function(use)
						return use(value).id
					end,
					Key = function(use)
						return use(key)
					end,
					Offset = function(use)
						return use(placement).offset
					end,
				}
			end,
		}
		return dispose, root, items, viewport, function(): number
			return renders
		end
	end

	it("reuses mounted rows when the window scrolls to new keys", function()
		local dispose, root, _, viewport, renders = mountRecycled(500, 0, 30)
		local before = world.host.childrenOf(root)
		expect(idsOf(root)):toEqual { "r1", "r2", "r3" }
		expect(renders()):toBe(3)
		viewport:set { offset = 2000, size = 30 }
		expect(idsOf(root)):toEqual { "r201", "r202", "r203" }
		expect(renders()):toBe(3)
		for _, node in world.host.childrenOf(root) do
			expect(table.find(before, node) ~= nil):toBe(true)
			expect(world.host.propertyOf(node, "Key")):toBe(world.host.propertyOf(node, "Id"))
		end
		dispose()
	end)

	it("reuses surplus rows when fractional scrolling alternates the visible count", function()
		local dispose, root, _, viewport, renders = mountRecycled(500, 0, 30)
		for offset = 5, 205, 5 do
			viewport:set { offset = offset, size = 30 }
			world.settle()
			expect(#world.host.childrenOf(root)):toBe(if offset % 10 == 0 then 3 else 4)
			expect(renders()):toBe(4)
			for _, node in world.host.childrenOf(root) do
				expect(Compose.custodyOf(node)):toBe "owned"
				expect(world.host.propertyOf(node, "Key")):toBe(world.host.propertyOf(node, "Id"))
			end
		end
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("bounds spare recycled rows by the retained count and releases them for an empty window", function()
		local dispose, root, items, viewport, renders = mountRecycled(500, 0, 100)
		expect(renders()):toBe(10)
		viewport:set { offset = 0, size = 20 }
		world.settle()
		expect({ #world.host.childrenOf(root), world.host.liveNodes() }):toEqual { 2, 6 }
		viewport:set { offset = 0, size = 40 }
		world.settle()
		expect({ #world.host.childrenOf(root), renders() }):toEqual { 4, 10 }
		items:set {}
		world.settle()
		expect(world.host.childrenOf(root)):toEqual {}
		expect(world.host.liveNodes()):toBe(2)
		viewport:set { offset = 0, size = 20 }
		items:set(rows(500))
		world.settle()
		expect(renders()):toBe(12)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("releases spare row resources when their key leaves the source", function()
		local viewport = view(0, 30)
		local released: { string } = {}
		local dispose, root, items = mount {
			count = 3,
			mode = "windowed",
			viewport = viewport,
			overscan = 0,
			recycle = function(value, _placement, key: Compose.ReadOnlyValue<string>)
				Compose.cleanup(function()
					table.insert(released, key:peek())
				end)
				return world.create "Row" { Id = Compose.map(value, idOf) }
			end,
		}
		local original = items:peek()
		viewport:set { offset = 0, size = 20 }
		expect(idsOf(root)):toEqual { "r1", "r2" }
		expect(released):toEqual {}
		items:set { original[1], original[2] }
		expect(released):toEqual { "r3" }
		items:set { original[2] }
		expect(idsOf(root)):toEqual { "r2" }
		expect(released):toEqual { "r3", "r1" }
		dispose()
		expect(released):toEqual { "r3", "r1", "r2" }
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("keeps a row for a key that stays in the window", function()
		local dispose, root, _, viewport, renders = mountRecycled(500, 0, 30)
		local second
		for _, node in world.host.childrenOf(root) do
			if world.host.propertyOf(node, "Id") == "r2" then
				second = node
			end
		end
		viewport:set { offset = 10, size = 30 }
		expect(idsOf(root)):toEqual { "r2", "r3", "r4" }
		for _, node in world.host.childrenOf(root) do
			if world.host.propertyOf(node, "Id") == "r2" then
				expect(node):toBe(second)
			end
		end
		expect(renders()):toBe(3)
		dispose()
	end)

	it("recycles the same bounded rows through repeated forward and backward scroll passes", function()
		local dispose, root, _, viewport, renders = mountRecycled(500, 0, 30)
		local before = table.clone(world.host.childrenOf(root))
		world.host.resetCounts()
		for _, direction in { 1, -1 } do
			for step = 0, 40 do
				viewport:set { offset = if direction == 1 then step * 10 else (40 - step) * 10, size = 30 }
				world.settle()
				expect(renders()):toBe(3)
				for _, node in world.host.childrenOf(root) do
					expect(table.find(before, node) ~= nil):toBe(true)
					expect(world.host.propertyOf(node, "Key")):toBe(world.host.propertyOf(node, "Id"))
				end
			end
		end
		expect({ world.host.counts().createNode, world.host.counts().destroyNode }):toEqual { 0, 0 }
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("reuses every row when the order reverses", function()
		local dispose, root, items, _, renders = mountRecycled(3, 0, 30)
		local reversed = table.clone(items:peek())
		table.sort(reversed, function(a: Row, b: Row): boolean
			return a.id > b.id
		end)
		items:set(reversed)
		expect(idsOf(root)):toEqual { "r3", "r2", "r1" }
		expect(renders()):toBe(3)
		dispose()
	end)

	it("needs exactly one of render and recycle", function()
		expect(function()
			world.runtime.mount(function()
				return world.create "Frame" {
					Compose.OrderedCollection {
						from = Compose.cell(rows(3)),
						render = function()
							return world.create "Row" {}
						end,
						recycle = function()
							return world.create "Row" {}
						end,
					},
				}
			end, world.root)
		end):toThrow "collection/render-or-recycle"
	end)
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
		local dispose, root = world.runtime.mount(function()
			return world.create "Frame" {
				Compose.OrderedCollection {
					from = items,
					key = idOf,
					render = function(_, placement, key)
						local progress = Compose.cell(0)
						opacity[key] = progress
						return world.create "Row" {
							Compose.presence(shown[key], function()
								world.runtime.sequence {
									steps = {
										{ wait = (placement:peek().index - 1) * 0.1 },
										{
											tween = { seconds = 0.2 },
											sample = function(value)
												progress:set(value)
											end,
										},
									},
								}
								local node = world.create "Content" {
									Opacity = function(use)
										return use(progress)
									end,
								}
								content[key] = node
								return node
							end, {
								exit = function()
									return world.runtime.sequence {
										steps = {
											{
												tween = { seconds = 0.2 },
												sample = function(value)
													progress:set(1 - value)
												end,
											},
											{
												run = function()
													items:update(function(previous)
														local nextRows: { Row } = {}
														for _, row in previous do
															if row.id ~= key then
																table.insert(nextRows, row)
															end
														end
														return nextRows
													end)
												end,
											},
										},
									}
								end,
							}),
						}
					end,
				},
			}
		end, world.root)
		world.host.step(0.1)
		world.settle()
		expect(opacity.r1:peek()):toBeCloseTo(0.5, 1e-9)
		expect(opacity.r2:peek()):toBe(0)
		expect(opacity.r3:peek()):toBe(0)
		world.host.step(0.3)
		world.settle()
		expect(opacity.r3:peek()):toBe(1)
		shown.r2:set(false)
		world.settle()
		world.host.step(0.1)
		world.settle()
		expect(opacity.r2:peek()):toBeCloseTo(0.5, 1e-9)
		expect(world.host.isAlive(content.r2)):toBe(true)
		expect(world.host.childrenOf(root)):toHaveLength(3)
		world.host.step(0.1)
		world.settle()
		expect(world.host.isAlive(content.r2)):toBe(false)
		expect(world.host.childrenOf(root)):toHaveLength(2)
		expect(world.host.isAlive(content.r1)):toBe(true)
		expect(world.host.isAlive(content.r3)):toBe(true)
		shown.r1:set(false)
		world.settle()
		dispose()
		world.host.step(1)
		world.settle()
		expect(items:peek()):toHaveLength(2)
		expect(world.host.counts().frameListeners):toBe(0)
		expect(world.host.liveNodes()):toBe(1)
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
		local function build(): Compose.Node
			return world.create "Frame" { collection }
		end
		local disposeFirst, first = world.runtime.mount(build, world.root)
		local disposeSecond, second = world.runtime.mount(build, world.root)
		expect(renders):toBe(4)
		for _, parent in { first, second } do
			for _, row in world.host.childrenOf(parent) do
				expect(world.host.childrenOf(row)):toHaveLength(1)
			end
		end
		disposeFirst()
		disposeSecond()
		local disposeThird, third = world.runtime.mount(build, world.root)
		expect(renders):toBe(6)
		for _, row in world.host.childrenOf(third) do
			expect(world.host.childrenOf(row)):toHaveLength(1)
		end
		disposeThird()
		expect(world.host.liveNodes()):toBe(1)
	end)

	describe("mode", function()
		it("mounts every item in all mode", function()
			local dispose, root = mount { count = 6, mode = "all" }
			expect(#idsOf(root)):toBe(6)
			dispose()
		end)

		it("mounts only what the viewport covers in windowed mode", function()
			local dispose, root = mount { count = 500, mode = "windowed", viewport = view(0, 30) }
			expect(idsOf(root)):toEqual { "r1", "r2", "r3" }
			dispose()
		end)

		for _, case in
			{
				{
					name = "refuses windowed mode without a viewport, where the mistake was made",
					options = { mode = "windowed" },
					problem = "collection/no-viewport",
				},
				{
					name = "names a mode it does not have rather than guessing one",
					options = { mode = "virtual" },
					problem = "collection/unknown-mode",
				},
			}
		do
			it(case.name, function()
				local options: { [string]: unknown } = table.clone(case.options)
				options.from = Compose.cell(rows(3))
				options.render = function()
					return world.create "Row" {}
				end
				expect(function()
					world.runtime.mount(function()
						return world.create "Frame" { Support.invoke(Compose.OrderedCollection, options) }
					end, world.root)
				end):toThrow(case.problem)
			end)
		end
	end)

	describe("scrolling", function()
		it("keeps the rows that stayed visible instead of rebuilding them", function()
			local viewport = view(0, 30)
			local dispose, root = mount { count = 100, mode = "windowed", viewport = viewport }
			expect(idsOf(root)):toEqual { "r1", "r2", "r3" }
			local second = world.host.childrenOf(root)[2]
			expect(world.host.propertyOf(second, "Offset")):toBe(10)
			world.host.resetCounts()
			viewport:set { offset = 10, size = 30 }
			world.settle()
			expect(idsOf(root)):toEqual { "r2", "r3", "r4" }
			expect(world.host.childrenOf(root)[1]):toBe(second)
			expect(world.host.propertyOf(second, "Offset")):toBe(10)
			expect({ world.host.counts().createNode, world.host.counts().destroyNode }):toEqual { 1, 1 }
			dispose()
		end)

		it("mounts nothing at all when the viewport does not move", function()
			local viewport = view(0, 30)
			local dispose = mount { count = 100, mode = "windowed", viewport = viewport }
			world.host.resetCounts()
			viewport:set { offset = 0, size = 30 }
			world.settle()
			expect(world.host.counts().createNode):toBe(0)
			dispose()
		end)

		it("retains overscan rows on both sides", function()
			local dispose, root = mount { count = 100, mode = "windowed", viewport = view(50, 30), overscan = 2 }
			expect(idsOf(root)):toEqual { "r4", "r5", "r6", "r7", "r8", "r9", "r10" }
			dispose()
		end)
	end)

	describe("grids", function()
		it("wraps into rows and retains whole rows", function()
			local grid: Compose.OrderedCollectionLayout = { kind = "grid", columns = 4, itemSize = 10, crossSize = 10 }
			local dispose, root = mount { count = 40, mode = "windowed", viewport = view(0, 20), layout = grid }
			expect(#idsOf(root)):toBe(8)
			dispose()
		end)
	end)

	describe("reactive layout", function()
		for _, explicit in { false, true } do
			it(
				if explicit
					then "rejects a pending permutation offset with an unchanged explicit report"
					else "keeps a pending permutation offset without an explicit report",
				function()
					local viewport, status = view(0, 20), Support.orderedStatus()
					local dispose, root, items =
						mount { count = 10, mode = "windowed", viewport = viewport, status = status }
					local reordered = rows(10)
					table.insert(reordered, 6, assert(table.remove(reordered, 1)))
					items:set(reordered)
					world.settle()
					expect(status:peek().desiredOffset):toBe(50)
					expect(idsOf(root)):toEqual { "r1", "r7" }
					local revision = if explicit then 1 else nil
					viewport:set { offset = 0, size = 20, offsetRevision = revision }
					world.settle()
					expect(viewport:peek().offset):toBe(0)
					expect(status:peek().desiredOffset):toBe(if explicit then nil else 50)
					expect(idsOf(root)):toEqual(if explicit then { "r2", "r3" } else { "r1", "r7" })
					viewport:set { offset = 0, size = 30, offsetRevision = revision }
					world.settle()
					expect(status:peek().desiredOffset):toBe(if explicit then nil else 50)
					expect(idsOf(root)):toEqual(if explicit then { "r2", "r3", "r4" } else { "r1", "r7", "r8" })
					if explicit then
						items:set(rows(10))
						world.settle()
						expect(status:peek().desiredOffset):toBe(10)
					end
					dispose()
				end
			)
		end

		it("honors an unchanged explicit offset in the same batch as a permutation", function()
			local viewport, status = view(0, 20, 1), Support.orderedStatus()
			local dispose, root, items = mount { count = 10, mode = "windowed", viewport = viewport, status = status }
			world.batch(function()
				local reordered = rows(10)
				table.insert(reordered, 6, assert(table.remove(reordered, 1)))
				items:set(reordered)
				viewport:set { offset = 0, size = 20, offsetRevision = 2 }
			end)
			world.settle()
			expect(status:peek().desiredOffset):toBeNil()
			expect(idsOf(root)):toEqual { "r2", "r3" }
			dispose()
		end)

		it("settles a formula-driven reflow with an adapter acknowledging the requested offset", function()
			local columns, viewport, status = Compose.cell(2), view(22, 10), Support.orderedStatus()
			local layout = Compose.formula(function(use): Compose.OrderedCollectionLayout
				return { kind = "grid", columns = use(columns), itemSize = 10 }
			end)
			local dispose, root =
				mount { count = 30, mode = "windowed", viewport = viewport, status = status, layout = layout }
			local anchor = world.host.childrenOf(root)[1]
			local adapterOwner = Compose.createOwner()
			Compose.owner.watch(adapterOwner, function(use)
				local requested = use(status).desiredOffset
				if requested ~= nil then
					viewport:set { offset = requested, size = 10 }
				end
			end)
			columns:set(3)
			world.settle()
			expect({ viewport:peek().offset, status:peek().desiredOffset, world.host.childrenOf(root)[2] }):toEqual {
				12,
				nil,
				anchor,
			}
			expect(idsOf(root)):toEqual { "r4", "r5", "r6", "r7", "r8", "r9" }
			Compose.owner.dispose(adapterOwner)
			dispose()
			layout:dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)

		it("clamps a removed anchor and clears an empty window", function()
			local layout, viewport, status = layoutCell { itemSize = 10 }, view(82, 10), Support.orderedStatus()
			local dispose, root, items =
				mount { count = 20, mode = "windowed", viewport = viewport, status = status, layout = layout }
			world.batch(function()
				layout:set { itemSize = 20 }
				items:set(rows(2))
			end)
			world.settle()
			expect(status:peek().desiredOffset):toBe(30)
			expect(idsOf(root)):toEqual { "r2" }
			items:set {}
			world.settle()
			expect({ status:peek().desiredOffset, status:peek().extent }):toEqual { 0, 0 }
			expect(idsOf(root)):toEqual {}
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)

		it("cancels an unacknowledged end request when reflow restores the reported end", function()
			local layout, viewport, status = layoutCell { itemSize = 10 }, view(80, 20), Support.orderedStatus()
			local dispose, root = mount {
				count = 10,
				mode = "windowed",
				viewport = viewport,
				status = status,
				layout = layout,
				follow = "end",
			}
			layout:set { itemSize = 20 }
			world.settle()
			expect(status:peek().desiredOffset):toBe(180)
			layout:set { itemSize = 10 }
			world.settle()
			expect({ status:peek().desiredOffset, status:peek().following }):toEqual { nil, true }
			expect(idsOf(root)):toEqual { "r9", "r10" }
			dispose()
		end)

		it("keeps the placements of a uniform layout when only the list changes", function()
			local controls: Compose.OrderedCollectionControls<string> = {}
			local grid: Compose.OrderedCollectionLayout = { kind = "grid", columns = 2, itemSize = 10, crossSize = 20 }
			local dispose, _, items = mount {
				count = 6,
				layout = grid,
				controls = controls,
				render = function()
					return world.runtime.constructors.Row {}
				end,
			}
			local placementOf = assert(controls.placementOf)
			local third = placementOf(3)
			items:set(rows(8))
			world.settle()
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
			dispose()
		end)

		it("leaves a row alone when a recomputed placement equals the one it holds", function()
			local layout = layoutCell { kind = "grid", columns = 2, itemSize = 10, crossSize = 20 }
			local held: { [string]: Compose.Placement } = {}
			local runs = 0
			local dispose = mount {
				count = 6,
				layout = layout,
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
			}
			local first = table.clone(held)
			expect(runs):toBe(6)
			layout:set { kind = "grid", columns = 2, itemSize = 10, crossSize = 20 }
			world.settle()
			expect({ runs, held.r5 }):toEqual { 6, first.r5 }
			layout:set { kind = "grid", columns = 2, itemSize = 10, crossSize = 24 }
			world.settle()
			expect({ runs, held.r5.crossSize }):toEqual { 12, 24 }
			dispose()
		end)

		it("reflows retained nodes and their component state from a layout cell", function()
			local layout = layoutCell { kind = "grid", columns = 2, itemSize = 10, crossSize = 20 }
			local status = Support.orderedStatus()
			local states: { [string]: Compose.Value<number> } = {}
			local dispose, root = mount {
				count = 6,
				layout = layout,
				status = status,
				render = function(_, placement, key)
					local state = Compose.cell(0)
					states[key] = state
					return world.runtime.constructors.Row {
						Placement = function(use)
							return use(placement)
						end,
						State = function(use)
							return use(state)
						end,
					}
				end,
			}
			local before = table.clone(world.host.childrenOf(root))
			states.r4:set(7)
			world.settle()
			world.host.resetCounts()
			layout:set { kind = "grid", columns = 3, itemSize = 15, gap = 4, crossSize = 30, crossGap = 5 }
			world.settle()
			expect(world.host.childrenOf(root)):toEqual(before)
			expect({
				world.host.counts().createNode,
				world.host.counts().destroyNode,
				world.host.propertyOf(before[4], "State"),
				status:peek().extent,
				status:peek().rowCount,
			}):toEqual { 0, 0, 7, 34, 2 }
			expect(world.host.propertyOf(before[5], "Placement")):toEqual {
				index = 5,
				row = 2,
				column = 2,
				offset = 19,
				size = 15,
				crossOffset = 35,
				crossSize = 30,
			}
			dispose()
			layout:set { itemSize = 100 }
			world.settle()
			expect({ world.host.liveNodes(), status:peek().extent }):toEqual { 1, 34 }
		end)

		it(
			"anchors the visible row rather than overscan and retains the requested window until acknowledged",
			function()
				local viewport, status = view(23, 20), Support.orderedStatus()
				local layout = layoutCell { kind = "grid", columns = 2, itemSize = 10 }
				local controls: Compose.OrderedCollectionControls<string> = {}
				local dispose, root = mount {
					count = 40,
					mode = "windowed",
					viewport = viewport,
					layout = layout,
					status = status,
					controls = controls,
					overscan = 1,
				}
				local anchor = world.host.childrenOf(root)[3]
				expect(world.host.propertyOf(anchor, "Id")):toBe "r5"
				layout:set { kind = "grid", columns = 3, itemSize = 20, gap = 5 }
				world.settle()
				expect({ status:peek().desiredOffset, status:peek().extent, world.host.childrenOf(root)[5] }):toEqual {
					28,
					345,
					anchor,
				}
				expect(idsOf(root)):toEqual { "r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8", "r9" }
				expect((Support.required(controls.offsetOf))(7, "start", 20)):toBe(50)
				viewport:set { offset = 23, size = 20 }
				world.settle()
				expect({ status:peek().desiredOffset, world.host.childrenOf(root)[5] }):toEqual { 28, anchor }
				viewport:set { offset = 28, size = 20 }
				world.settle()
				expect({ status:peek().desiredOffset, world.host.childrenOf(root)[5] }):toEqual { nil, anchor }
				dispose()
			end
		)

		it("tracks a layout body and combines successive reflows before scroll acknowledgement", function()
			local size, viewport, status = Compose.cell(10), view(42, 20), Support.orderedStatus()
			local dispose, root = mount {
				count = 30,
				mode = "windowed",
				viewport = viewport,
				status = status,
				layout = function(use)
					return { itemSize = use(size) }
				end,
			}
			local anchor = world.host.childrenOf(root)[1]
			for _, step in { { 20, 82 }, { 30, 122 } } do
				size:set(step[1])
				world.settle()
				expect({ status:peek().desiredOffset, world.host.childrenOf(root)[1] }):toEqual { step[2], anchor }
			end
			viewport:set { offset = 122, size = 20 }
			world.settle()
			expect(status:peek().desiredOffset):toBeNil()
			dispose()
		end)

		it("honors an explicit scroll in the same batch as a reflow", function()
			local layout, viewport, status = layoutCell { itemSize = 10 }, view(42, 20), Support.orderedStatus()
			local dispose, root =
				mount { count = 30, mode = "windowed", viewport = viewport, status = status, layout = layout }
			world.batch(function()
				layout:set { itemSize = 20 }
				viewport:set { offset = 100, size = 20 }
			end)
			world.settle()
			expect(idsOf(root)):toEqual { "r6" }
			expect(status:peek().desiredOffset):toBeNil()
			dispose()
		end)

		it("follows the end through reflow and clamps a shortened population", function()
			local layout, viewport, status = layoutCell { itemSize = 10 }, view(80, 20), Support.orderedStatus()
			local dispose, root, items = mount {
				count = 10,
				mode = "windowed",
				viewport = viewport,
				status = status,
				layout = layout,
				follow = "end",
			}
			layout:set { kind = "grid", columns = 2, itemSize = 30 }
			world.settle()
			expect({ status:peek().desiredOffset, status:peek().following }):toEqual { 130, true }
			expect(idsOf(root)):toEqual { "r9", "r10" }
			viewport:set { offset = 130, size = 20 }
			world.settle()
			items:set(rows(1))
			layout:set { itemSize = 10 }
			world.settle()
			expect(status:peek().desiredOffset):toBe(0)
			expect(idsOf(root)):toEqual { "r1" }
			dispose()
		end)

		it("reapplies measured sizes to new grid rows and restores the new estimate", function()
			local layout = layoutCell { kind = "grid", columns = 2, itemSize = 10 }
			local measured, status = measuredCell { r1 = 40, r3 = 30 }, Support.orderedStatus()
			local dispose = mount { count = 6, mode = "all", layout = layout, measured = measured, status = status }
			expect(status:peek().extent):toBe(80)
			layout:set { kind = "grid", columns = 3, itemSize = 20, gap = 5 }
			world.settle()
			expect({ status:peek().extent, status:peek().measured }):toEqual { 65, 2 }
			measured:set {}
			world.settle()
			expect({ status:peek().extent, status:peek().measured }):toEqual { 45, 0 }
			dispose()
		end)

		it("rejects invalid reactive layout output without losing mounted rows and recovers", function()
			local layout = layoutCell { itemSize = 10 }
			local dispose, root = mount { count = 3, mode = "all", layout = layout }
			local before = table.clone(world.host.childrenOf(root))
			expect(function()
				Support.invokeMethod(layout, "set", { kind = "unknown" })
				world.settle()
			end):toThrow "collection/unknown-layout"
			expect(world.host.childrenOf(root)):toEqual(before)
			layout:set { itemSize = 20 }
			world.settle()
			expect(world.host.childrenOf(root)):toEqual(before)
			expect(world.host.propertyOf(before[2], "Offset")):toBe(20)
			dispose()
		end)
	end)

	describe("measurement", function()
		it("moves the retained range when a row turns out to be taller", function()
			local viewport, measured, status = view(0, 30), measuredCell(), Support.orderedStatus()
			local dispose, root =
				mount { count = 50, mode = "windowed", viewport = viewport, measured = measured, status = status }
			expect(idsOf(root)):toEqual { "r1", "r2", "r3" }
			expect(status:peek().measured):toBe(0)
			measured:set { r1 = 25 }
			world.settle()
			expect(idsOf(root)):toEqual { "r1", "r2" }
			expect(status:peek().measured):toBe(1)
			measured:set { r1 = 25, r2 = 30 }
			world.settle()
			expect(status:peek().measured):toBe(2)
			measured:set {}
			world.settle()
			expect(idsOf(root)):toEqual { "r1", "r2", "r3" }
			expect(status:peek().measured):toBe(0)
			dispose()
		end)

		it("drops measurements for keys that leave the population", function()
			local measured, status = measuredCell { r1 = 25 }, Support.orderedStatus()
			local dispose, _, items = mount { count = 2, mode = "all", measured = measured, status = status }
			expect(status:peek().measured):toBe(1)
			items:set { { id = "r2", label = "row 2" } }
			world.settle()
			expect({ status:peek().measured, status:peek().extent }):toEqual { 0, 10 }
			dispose()
		end)
	end)

	describe("following the end", function()
		it("asks to move to the end while the viewport is at it", function()
			local viewport, status = view(70, 30), Support.orderedStatus()
			local dispose, _, items =
				mount { count = 10, mode = "windowed", viewport = viewport, follow = "end", status = status }
			expect(status:peek().following):toBe(true)
			items:set(rows(20))
			world.settle()
			expect({ status:peek().following, status:peek().desiredOffset }):toEqual { true, 170 }
			viewport:set { offset = 10, size = 30 }
			world.settle()
			expect({ status:peek().following, status:peek().desiredOffset }):toEqual { false, nil }
			viewport:set { offset = 170, size = 30 }
			world.settle()
			expect(status:peek().following):toBe(true)
			dispose()
		end)
	end)

	describe("holding position", function()
		it("asks to shift the view by exactly what was inserted above it", function()
			local viewport, status = view(40, 30), Support.orderedStatus()
			local dispose, _, items = mount { count = 20, mode = "windowed", viewport = viewport, status = status }
			expect(status:peek().first):toBe(5)
			local combined: { Row } = {}
			for index = 1, 5 do
				combined[index] = { id = "older" .. index, label = "older" }
			end
			table.move(rows(20), 1, 20, 6, combined)
			items:set(combined)
			world.settle()
			expect(status:peek().desiredOffset):toBe(90)
			dispose()
		end)
	end)

	describe("status and controls", function()
		it("publishes the retained range and the full extent", function()
			local status = Support.orderedStatus()
			local dispose = mount { count = 50, mode = "windowed", viewport = view(0, 30), status = status }
			local published = status:peek()
			expect({
				published.total,
				published.retained,
				published.first,
				published.last,
				published.extent,
				published.mode,
			}):toEqual { 50, 3, 1, 3, 500, "windowed" }
			dispose()
		end)

		it("answers no index for any key before the first layout", function()
			local controls: Compose.OrderedCollectionControls<string> = {}
			local before: { number? } = {}
			local dispose = world.runtime.mount(function()
				local layout: Compose.OrderedCollectionLayout = { itemSize = 10 }
				local collection = Compose.OrderedCollection {
					from = Compose.cell(rows(3)),
					key = idOf,
					mode = "all",
					layout = layout,
					controls = controls,
					render = function()
						return world.create "Row" {}
					end,
				}
				if controls.indexOfKey ~= nil then
					table.insert(before, controls.indexOfKey "r1")
				end
				return world.create "Frame" { collection }
			end, world.root)
			expect({ before[1], (Support.required(controls.indexOfKey)) "r1" }):toEqual { nil, 1 }
			dispose()
		end)

		it("computes the offset that brings an item to each alignment", function()
			local controls: Compose.OrderedCollectionControls<string> = {}
			local dispose = mount { count = 50, mode = "windowed", viewport = view(0, 30), controls = controls }
			local offsetOf, indexOfKey = Support.required(controls.offsetOf), Support.required(controls.indexOfKey)
			expect({
				offsetOf(11, "start", 30),
				offsetOf(11, "end", 30),
				offsetOf(11, "center", 30),
				offsetOf(50, "start", 30),
				indexOfKey "r11",
				indexOfKey "nope",
			}):toEqual { 100, 80, 90, 470, 11, nil }
			dispose()
		end)
	end)

	describe("scrolling inside one window", function()
		it("hands back the same placement for a row the window keeps", function()
			local viewport = view(0, 100)
			local controls: Compose.OrderedCollectionControls<string> = {}
			local dispose = mount { count = 10000, mode = "windowed", viewport = viewport, controls = controls }
			local placementOf = Support.required(controls.placementOf)
			local held = placementOf(5)
			expect(table.isfrozen(held)):toBe(true)
			for offset = 0, 9 do
				viewport:set { offset = offset, size = 100 }
				world.settle()
				expect(placementOf(5)):toBe(held)
			end
			dispose()
		end)

		it("touches the host no further once the retained range settles", function()
			local viewport = view(0, 100)
			local dispose = mount { count = 10000, mode = "windowed", viewport = viewport }
			viewport:set { offset = 1, size = 100 }
			world.settle()
			world.host.resetCounts()
			for offset = 1, 9 do
				viewport:set { offset = offset, size = 100 }
				world.settle()
			end
			local c = world.host.counts()
			expect({ c.createNode, c.destroyNode, c.setProperty, c.insertChild, c.moveChild, c.removeChild }):toEqual {
				0,
				0,
				0,
				0,
				0,
				0,
			}
			dispose()
		end)

		it("leaves the status alone while every published field stays the same", function()
			local viewport, status = view(0, 100), Support.orderedStatus()
			local dispose = mount { count = 10000, mode = "windowed", viewport = viewport, status = status }
			viewport:set { offset = 1, size = 100 }
			world.settle()
			local writes = 0
			local owner = Compose.createOwner(world.runtime.reactor)
			Compose.owner.watch(owner, function(use)
				use(status)
				writes += 1
			end)
			expect(writes):toBe(1)
			for offset = 1, 9 do
				viewport:set { offset = offset, size = 100 }
				world.settle()
			end
			expect(writes):toBe(1)
			viewport:set { offset = 40, size = 100 }
			world.settle()
			expect({ writes, status:peek().first }):toEqual { 2, 5 }
			Compose.owner.dispose(owner)
			dispose()
		end)

		it("drops the cached placements when a measurement moves a later row", function()
			local viewport, measured = view(0, 100), measuredCell()
			local controls: Compose.OrderedCollectionControls<string> = {}
			local dispose = mount {
				count = 10000,
				mode = "windowed",
				viewport = viewport,
				measured = measured,
				controls = controls,
			}
			local placementOf = Support.required(controls.placementOf)
			local before = placementOf(5)
			expect(before.offset):toBe(40)
			measured:set { r2 = 30 }
			world.settle()
			local after = placementOf(5)
			expect(after).never:toBe(before)
			expect(after.offset):toBe(60)
			dispose()
		end)

		it("re-reads a list a body hands back after changing it in place", function()
			local list, revision = rows(40), Compose.cell(0)
			local dispose, root = mount {
				mode = "windowed",
				viewport = view(0, 100),
				from = function(use)
					use(revision)
					return list
				end,
				render = function(value)
					return world.create "Row" {
						Id = function(use)
							return use(value).id
						end,
					}
				end,
			}
			expect(idsOf(root)[1]):toBe "r1"
			list[1] = { id = "moved", label = "row 1" }
			revision:set(1)
			world.settle()
			expect(idsOf(root)[1]):toBe "moved"
			dispose()
		end)
	end)

	describe("lifetime", function()
		it("returns every node after a long scroll, not only the last window", function()
			local viewport, before = view(0, 30), world.host.liveNodes()
			local dispose = mount { count = 500, mode = "windowed", viewport = viewport }
			for offset = 0, 400, 10 do
				viewport:set { offset = offset, size = 30 }
				world.settle()
			end
			dispose()
			expect(world.host.liveNodes()):toBe(before)
		end)

		it("unwinds completely when a row fails to build", function()
			local before = world.host.liveNodes()
			world.host.failNext("createNode", 1)
			expect(function()
				mount { count = 50, mode = "windowed", viewport = view(0, 30) }
			end):toThrow()
			world.host.clearFailures()
			expect(world.host.liveNodes()):toBe(before)
		end)
	end)

	describe("arguments", function()
		for _, case in
			{
				{
					name = "names an option it does not have",
					options = { renderer = function() end },
				},
				{
					name = "names a layout option it does not have",
					options = { layout = { rowHeight = 10 } },
				},
			}
		do
			it(case.name, function()
				local options: { [string]: unknown } = table.clone(case.options)
				options.from = Compose.cell(rows(3))
				options.render = function()
					return world.create "Row" {}
				end
				expect(function()
					world.runtime.mount(function()
						return world.create "Frame" { Support.invoke(Compose.OrderedCollection, options) }
					end, world.root)
				end):toThrow "structure/unknown-option"
			end)
		end
	end)
end)

return nil
