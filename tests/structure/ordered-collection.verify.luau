--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Spec = require "../support/spec"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local rows, idOf = Spec.rows, Spec.idOf

type Row = Spec.Row
type Own = (() -> ()) -> ()
type Layout = Compose.OrderedCollectionLayout
type Options = {
	count: number?,
	from: Compose.Body<{ Row }>?,
	mode: Compose.OrderedCollectionMode?,
	window: Compose.OrderedCollectionViewport?,
	layout: (Layout | Compose.ReadOnlyValue<Layout> | Compose.Body<Layout>)?,
	reflow: Layout?,
	overscan: number?,
	follow: ("end" | "none")?,
	measured: { [string]: number }?,
	status: boolean?,
	controls: boolean?,
	render: ((Compose.ReadOnlyValue<Row>, Compose.ReadOnlyValue<Compose.Placement>, string) -> Compose.Node)?,
	recycle: ((
		Compose.ReadOnlyValue<Row>,
		Compose.ReadOnlyValue<Compose.Placement>,
		Compose.ReadOnlyValue<string>
	) -> Compose.Node)?,
}

local world: Support.World

local function at(offset: number, size: number, offsetRevision: number?): Compose.OrderedCollectionViewport
	return { offset = offset, size = size, offsetRevision = offsetRevision }
end
local function grid(columns: number, itemSize: number, crossSize: number?, gap: number?): Layout
	return { kind = "grid", columns = columns, itemSize = itemSize, crossSize = crossSize, gap = gap }
end
local function offsetFrom(placement: Compose.ReadOnlyValue<Compose.Placement>): (Compose.Use) -> number
	return function(use)
		return use(placement).offset
	end
end
local function emptyRow(): Compose.Node
	return world.create "Row" {}
end
local function finish(dispose: () -> ())
	dispose()
	expect(world.host.liveNodes()):toBe(1)
end

local function mount(own: Own, options: Options)
	local items = Compose.cell(rows(options.count or 0))
	local viewport = Compose.cell(options.window or at(0, 0))
	local defaultLayout: Layout = { itemSize = 10 }
	local layout = Compose.cell(options.reflow or defaultLayout)
	local measured = Compose.cell<<{ [string]: number }>>(options.measured or {})
	local status = Support.orderedStatus()
	local controls: Compose.OrderedCollectionControls<string> = {}
	local dispose, root = List.frame(world, function()
		return Compose.OrderedCollection {
			from = options.from or items,
			key = idOf,
			mode = if options.window then "windowed" else options.mode,
			viewport = if options.window then viewport else nil,
			layout = options.layout or (if options.reflow then layout else defaultLayout),
			overscan = options.overscan,
			follow = options.follow,
			measured = if options.measured then measured else nil,
			status = if options.status then status else nil,
			controls = if options.controls then controls else nil,
			render = if options.recycle
				then nil
				else options.render or function(value, placement)
					return world.create "Row" { Id = List.idFrom(value), Offset = offsetFrom(placement) }
				end,
			recycle = options.recycle,
		}
	end)
	own(dispose)
	local function children(): { Compose.Node }
		return world.host.childrenOf(root)
	end
	return {
		dispose = dispose,
		items = items,
		viewport = viewport,
		layout = layout,
		controls = controls,
		status = status,
		children = children,
		now = function()
			return status:peek()
		end,
		update = List.setter(world, items),
		reflow = List.setter(world, layout),
		measure = List.setter(world, measured),
		scroll = function(offset: number, size: number, revision: number?)
			viewport:set(at(offset, size, revision))
			world.settle()
		end,
		shows = function(ids: string)
			expect(List.order(world, root)):toBe(ids)
		end,
		asks = function(offset: number?)
			expect(status:peek().desiredOffset):toBe(offset)
		end,
		follows = function(following: boolean, offset: number?)
			expect(status:peek().following):toBe(following)
			expect(status:peek().desiredOffset):toBe(offset)
		end,
		holds = function(index: number, node: Compose.Node)
			expect(children()[index]):toBe(node)
		end,
		byKey = function(): { [string]: Compose.Node }
			return Support.nodesByKey(world, root)
		end,
	}
end
type Scene = typeof(mount(function() end, {}))

local function rejects(name: string, problem: string, given: { [string]: unknown })
	it(name, function()
		local options = table.clone(given)
		options.from = Compose.cell(rows(3))
		options.render = emptyRow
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
		local directive =
			Compose.OrderedCollection { from = items, key = idOf, controls = controls, mode = "all", render = emptyRow }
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
		local list = mount(own, {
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
		finish(list.dispose)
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
		finish(list.dispose)
	end)
	it("releases spare row resources when their key leaves the source", function(own)
		local released: { string } = {}
		local list = mount(own, {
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
		finish(list.dispose)
	end)
	it("reuses every row when the order reverses", function(own)
		local list, renders = recycled(3, 30, own)
		local original = list.items:peek()
		list.items:set { original[3], original[2], original[1] }
		list.shows "r3 r2 r1"
		expect(renders()):toBe(3)
	end)
	rejects("needs exactly one of render and recycle", "collection/render-or-recycle", { recycle = emptyRow })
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
		expect({ #items:peek(), world.host.counts().frameListeners, world.host.liveNodes() }):toEqual { 2, 0, 1 }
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
		finish(disposeThird)
	end)
	describe("mode", function()
		it("mounts every item in all mode", function(own)
			local list = mount(own, { count = 6, mode = "all" })
			expect(#list.children()):toBe(6)
		end)
		it("mounts only what the viewport covers in windowed mode", function(own)
			local list = mount(own, { count = 500, window = at(0, 30) })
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
			local list = mount(own, { count = 100, window = at(0, 30) })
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
			local list = mount(own, { count = 100, window = at(0, 30) })
			world.host.resetCounts()
			list.scroll(0, 30)
			expect(world.host.counts().createNode):toBe(0)
		end)
		it("retains overscan rows on both sides", function(own)
			local list = mount(own, { count = 100, window = at(50, 30), overscan = 2 })
			list.shows "r4 r5 r6 r7 r8 r9 r10"
		end)
	end)
	describe("grids", function()
		it("wraps into rows and retains whole rows", function(own)
			local list = mount(own, { count = 40, window = at(0, 20), layout = grid(4, 10, 10) })
			expect(#list.children()):toBe(8)
		end)
	end)
	describe("reactive layout", function()
		local function permuted(): { Row }
			local reordered = rows(10)
			table.insert(reordered, 6, assert(table.remove(reordered, 1)))
			return reordered
		end
		local function permutes(name: string, revision: number?, offset: number?, shorter: string, longer: string)
			it(name, function(own)
				local list = mount(own, { count = 10, window = at(0, 20), status = true })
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
			local list = mount(own, { count = 10, window = at(0, 20, 1), status = true })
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
			local list = mount(own, { count = 30, window = at(22, 10), status = true, layout = layout })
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
			local list = mount(own, { count = 20, window = at(82, 10), status = true, reflow = { itemSize = 10 } })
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
			finish(list.dispose)
		end)
		it("cancels an unacknowledged end request when reflow restores the reported end", function(own)
			local list = mount(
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
			local list = mount(own, { count = 6, layout = grid(2, 10, 20), controls = true, render = emptyRow })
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
			local list = mount(own, {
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
			local list = mount(own, {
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
				local list = mount(own, {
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
			local list = mount(own, {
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
			local list = mount(own, { count = 30, window = at(42, 20), status = true, reflow = { itemSize = 10 } })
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
			local list = mount(own, { count = 3, mode = "all", reflow = { itemSize = 10 } })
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
			local list = mount(own, { count = 50, window = at(0, 30), measured = {}, status = true })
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
			local list = mount(own, { count = 2, mode = "all", measured = { r1 = 25 }, status = true })
			expect(list.now().measured):toBe(1)
			list.update { rows(2)[2] }
			expect({ list.now().measured, list.now().extent }):toEqual { 0, 10 }
		end)
	end)
	describe("following the end", function()
		it("asks to move to the end while the viewport is at it", function(own)
			local list = mount(own, { count = 10, window = at(70, 30), follow = "end", status = true })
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
			local list = mount(own, { count = 20, window = at(40, 30), status = true })
			expect(list.now().first):toBe(5)
			list.update(table.move(rows(20), 1, 20, 6, rows(5, "older")))
			list.asks(90)
		end)
	end)
	describe("status and controls", function()
		it("publishes the retained range and the full extent", function(own)
			local list = mount(own, { count = 50, window = at(0, 30), status = true })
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
					render = emptyRow,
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
			local list = mount(own, { count = 50, window = at(0, 30), controls = true })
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
			local list = mount(own, { count = 10000, window = at(0, 100), controls = true })
			local placementOf = Support.required(list.controls.placementOf)
			local held = placementOf(5)
			expect(table.isfrozen(held)):toBe(true)
			for offset = 0, 9 do
				list.scroll(offset, 100)
				expect(placementOf(5)):toBe(held)
			end
		end)
		it("touches the host no further once the retained range settles", function(own)
			local list = mount(own, { count = 10000, window = at(0, 100) })
			list.scroll(1, 100)
			world.host.resetCounts()
			for offset = 1, 9 do
				list.scroll(offset, 100)
			end
			expect(List.counts(world, "createNode", "destroyNode", "setProperty")):toEqual { 0, 0, 0 }
			expect(List.counts(world, "insertChild", "moveChild", "removeChild")):toEqual { 0, 0, 0 }
		end)
		it("leaves the status alone while every published field stays the same", function(own)
			local list = mount(own, { count = 10000, window = at(0, 100), status = true })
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
			local list = mount(own, { count = 10000, window = at(0, 100), measured = {}, controls = true })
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
			local list = mount(own, {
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
			local list = mount(own, { count = 500, window = at(0, 30) })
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
				mount(own, { count = 50, window = at(0, 30) })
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
