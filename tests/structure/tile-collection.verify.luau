--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local world: Support.World

local function view(x: number, y: number, width: number, height: number): Compose.Value<Compose.TileCollectionViewport>
	return Compose.cell<<Compose.TileCollectionViewport>> { x = x, y = y, width = width, height = height }
end
local function ground(): string
	return "ground"
end
local function mount(
	viewport: Compose.Value<Compose.TileCollectionViewport>,
	read: (Compose.Use, number, number) -> string?,
	overscan: number?
)
	local dispose, root = List.frame(world, function()
		return Compose.TileCollection {
			viewport = viewport,
			tileSize = { width = 10, height = 20 },
			overscan = overscan,
			read = read,
			render = function(value: Compose.ReadOnlyValue<string>, placement: Compose.TileCollectionPlacement)
				return world.create "Tile" {
					Id = placement.column .. ":" .. placement.row,
					X = placement.x,
					Y = placement.y,
					Image = value,
				}
			end,
		}
	end)
	local function tile(id: string): Compose.Node?
		return Support.nodesByKey(world, root)[id]
	end
	local function count(): number
		return #world.host.childrenOf(root)
	end
	local function move(x: number, y: number, width: number, height: number)
		viewport:set { x = x, y = y, width = width, height = height }
	end
	return { dispose = dispose, root = root, tile = tile, count = count, move = move }
end
local function directive<V>(
	size: { width: number, height: number },
	read: (Compose.Use, number, number) -> V?,
	render: (Compose.ReadOnlyValue<V>, Compose.TileCollectionPlacement) -> Compose.Node
): Compose.Directive
	return Compose.TileCollection { viewport = view(0, 0, 20, 10), tileSize = size, read = read, render = render }
end
local SQUARE = { width = 10, height = 10 }
local function finish(dispose: () -> ())
	dispose()
	expect(world.host.liveNodes()):toBe(1)
end

describe("TileCollection", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("queries only intersecting coordinates including negative positions and exact edges", function()
		local queried: { string } = {}
		local tiles = mount(view(-10, -20, 20, 40), function(_use, column, row)
			table.insert(queried, column .. ":" .. row)
			return "ground"
		end)
		expect(queried):toEqual { "-1:-1", "0:-1", "-1:0", "0:0" }
		expect(List.props(world, assert(tiles.tile "-1:-1"), "X", "Y")):toEqual { -10, -20 }
		finish(tiles.dispose)
	end)
	it("includes partially intersecting tiles and expands overscan on both axes", function()
		local reads = 0
		local tiles = mount(view(1, 1, 10, 20), function()
			reads += 1
			return "ground"
		end, 1)
		expect({ reads, tiles.count() }):toEqual { 16, 16 }
		expect({ tiles.tile "-1:-1" ~= nil, tiles.tile "2:2" ~= nil }):toEqual { true, true }
		tiles.move(0, 0, 0, 20)
		expect({ tiles.count(), reads }):toEqual { 0, 16 }
		tiles.dispose()
	end)
	it("preserves intersecting nodes and changes only the entering and leaving strip", function()
		local tiles = mount(view(0, 0, 30, 40), ground)
		local before = Support.nodesByKey(world, tiles.root)
		world.host.resetCounts()
		tiles.move(10, 0, 30, 40)
		expect(List.kept(before, Support.nodesByKey(world, tiles.root), "1:0", "2:1")):toBe(true)
		expect({ world.host.isAlive(before["0:0"]), tiles.count() }):toEqual { false, 6 }
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 2, 2 }
		tiles.dispose()
	end)
	it("performs no host work while a camera stays within the same covered coordinates", function()
		local tiles = mount(view(1, 1, 10, 20), ground)
		world.host.resetCounts()
		tiles.move(2, 2, 10, 20)
		expect(List.counts(world, "createNode", "destroyNode", "setProperty")):toEqual { 0, 0, 0 }
		expect(List.counts(world, "moveChild", "insertChild", "removeChild")):toEqual { 0, 0, 0 }
		tiles.dispose()
	end)
	it("edits one tile in place, observes empty cells and ignores offscreen changes", function()
		local values =
			{ Compose.cell<<string?>> "grass", Compose.cell<<string?>>(nil), Compose.cell<<string?>> "water" }
		local reads = 0
		local tiles = mount(view(0, 0, 20, 20), function(use, column)
			reads += 1
			return use(values[column + 1])
		end)
		local function ignores(column: number, value: string)
			local before = reads
			values[column]:set(value)
			expect(reads):toBe(before)
		end
		local original = assert(tiles.tile "0:0")
		world.host.resetCounts()
		values[1]:set "sand"
		expect({ tiles.tile "0:0" == original, world.host.propertyOf(original, "Image") }):toEqual { true, "sand" }
		expect(List.counts(world, "setProperty", "createNode")):toEqual { 1, 0 }
		values[2]:set "stone"
		expect(tiles.count()):toBe(2)
		values[1]:set(nil)
		expect(world.host.isAlive(original)):toBe(false)
		ignores(3, "lava")
		tiles.move(20, 0, 10, 20)
		expect(world.host.propertyOf(assert(tiles.tile "2:0"), "Image")):toBe "lava"
		ignores(2, "ice")
		tiles.dispose()
		ignores(3, "water")
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("mounts false as data and leaves nil coordinates empty", function()
		local dispose, root = List.frame(world, function()
			return directive(SQUARE, function(_use: Compose.Use, column: number): boolean?
				return if column == 0 then false else nil
			end, function(value, placement)
				expect(table.isfrozen(placement)):toBe(true)
				return world.create "Tile" { Flag = value }
			end)
		end)
		local children = world.host.childrenOf(root)
		expect({ #children, world.host.propertyOf(children[1], "Flag") }):toEqual { 1, false }
		dispose()
	end)
	it("retains bounded nodes through long two dimensional movement on an unordered host", function()
		world = Support.world { ordersChildren = false }
		local reads = 0
		local tiles = mount(view(0, 0, 30, 40), function()
			reads += 1
			return "ground"
		end)
		for step = 1, 100 do
			tiles.move(step * 10000, -step * 20000, 30, 40)
			expect({ tiles.count(), world.host.liveNodes() }):toEqual { 6, 8 }
		end
		expect(reads):toBe(606)
		finish(tiles.dispose)
	end)
	it("unwinds a failed tile build and releases owned resources exactly once", function()
		local released = 0
		expect(function()
			List.frame(world, function()
				return directive(SQUARE, ground, function(_value, placement)
					Compose.cleanup(function()
						released += 1
					end)
					local node = world.create "Tile" {}
					if placement.column == 1 then
						error("tile build failed", 0)
					end
					return node
				end)
			end)
		end):toThrow "tile build failed"
		expect({ released, world.host.liveNodes() }):toEqual { 2, 1 }
	end)
	it("keeps survivors after a failed admission and retries without rebuilding them", function()
		local tiles = mount(view(0, 0, 10, 20), ground)
		local survivor = tiles.tile "0:0"
		world.host.failNext "createNode"
		expect(function()
			tiles.move(0, 0, 20, 20)
		end):toThrow()
		world.host.clearFailures()
		expect(tiles.tile "0:0"):toBe(survivor)
		tiles.move(0, 0, 20, 20)
		expect({ tiles.count(), tiles.tile "0:0" == survivor }):toEqual { 2, true }
		tiles.dispose()
		finish(tiles.dispose)
	end)
	it("preserves borrowed tile nodes and clears their owned bindings", function()
		local borrowed = world.host.makeNode "Tile"
		local dispose = List.frame(world, function()
			return Compose.TileCollection {
				viewport = view(0, 0, 10, 10),
				tileSize = { width = 10, height = 10 },
				read = function()
					return "grass"
				end,
				render = function(value)
					world.runtime.decorate(borrowed, { Image = value })
					return borrowed
				end,
			}
		end)
		dispose()
		expect({ world.host.isAlive(borrowed), world.host.liveNodes() }):toEqual { true, 2 }
		expect(world.host.propertyOf(borrowed, "Image")):toBeNil()
	end)
	it("leaves prior tiles intact when a data read fails and applies the next successful snapshot", function()
		local revision, failing = Compose.cell(0), false
		local tiles = mount(view(0, 0, 20, 20), function(use, column)
			use(revision)
			if failing and column == 1 then
				error("tile read failed", 0)
			end
			return if column == 0 then nil else "ground"
		end)
		local original = assert(tiles.tile "1:0")
		failing = true
		expect(function()
			revision:set(1)
		end):toThrow "tile read failed"
		expect(tiles.tile "1:0"):toBe(original)
		failing = false
		revision:set(2)
		expect(tiles.tile "1:0"):toBe(original)
		finish(tiles.dispose)
	end)
	it("keeps independent layer identities and surrounding siblings through sparse edits", function()
		local filled = Compose.cell(false)
		local tiles = Compose.TileCollection {
			viewport = view(0, 0, 20, 20),
			tileSize = { width = 10, height = 20 },
			read = function(use: Compose.Use, column: number): string?
				return if use(filled) or column == 1 then "ground" else nil
			end,
			render = function(_value, placement: Compose.TileCollectionPlacement)
				return world.create "Tile" { Id = placement.column }
			end,
		}
		local dispose, root = List.frame(world, function()
			local Marker = world.create "Marker"
			return Marker { Id = "before" }, tiles, Marker { Id = "between" }, tiles, Marker { Id = "after" }
		end)
		local original = world.host.childrenOf(root)
		filled:set(true)
		local children, ids: { unknown } = world.host.childrenOf(root), {}
		for index, node in children do
			ids[index] = world.host.propertyOf(node, "Id")
		end
		local expectedIds: { unknown } = { "before", 0, 1, "between", 0, 1, "after" }
		expect(ids):toEqual(expectedIds)
		expect(children[3]):toBe(original[2])
		expect(children[6]):toBe(original[4])
		expect(children[3]).never:toBe(children[6])
		filled:set(false)
		expect(#world.host.childrenOf(root)):toBe(5)
		finish(dispose)
	end)
	it("uses the same coordinate identity for positive and negative zero", function()
		local tiles = mount(view(0, 0, 10, 20), ground)
		local original = world.host.childrenOf(tiles.root)[1]
		world.host.resetCounts()
		tiles.move(-0, -0, 10, 20)
		expect(world.host.childrenOf(tiles.root)[1]):toBe(original)
		expect(List.counts(world, "createNode", "destroyNode")):toEqual { 0, 0 }
		tiles.dispose()
	end)
	it("rejects fractional overscan and unsafe coordinate ranges before mounting", function()
		local reads = 0
		local function read(): string
			reads += 1
			return "ground"
		end
		for _, overscan in { -1, 0.5, math.huge } do
			Support.invalidCall("tile-collection/invalid-overscan", mount, view(0, 0, 10, 20), read, overscan)
		end
		Support.invalidCall("tile-collection/invalid-viewport", mount, view(1e20, 0, 10, 20), read)
		expect({ reads, world.host.liveNodes() }):toEqual { 0, 1 }
	end)
	it("rejects invalid dimensions before reading tiles and recovers from an invalid viewport", function()
		for _, width in { 0, -1, math.huge, math.sqrt(-1) } do
			expect(function()
				directive({ width = width, height = 10 }, ground, function()
					return world.create "Tile" {}
				end)
			end):toThrow "tile-collection/invalid-size"
		end
		local tiles = mount(view(0, 0, 10, 20), ground)
		local original = assert(tiles.tile "0:0")
		Support.invalidCall("tile-collection/invalid-viewport", tiles.move, math.huge, 0, 10, 20)
		expect(tiles.tile "0:0"):toBe(original)
		tiles.move(0, 0, 10, 20)
		expect(tiles.tile "0:0"):toBe(original)
		tiles.dispose()
	end)
end)

return nil
