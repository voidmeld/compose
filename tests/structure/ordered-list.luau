--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Spec = require "../support/spec"
local List = require "./keyed-list"
local Test = require "../harness"

local expect = Test.expect
local rows, idOf = Spec.rows, Spec.idOf

type Row = Spec.Row
export type Own = (() -> ()) -> ()
export type Layout = Compose.OrderedCollectionLayout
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
local function emptyRow(world: Support.World): (...unknown) -> Compose.Node
	return function(...)
		return world.create "Row" {}
	end
end

local function mount(world: Support.World, own: Own, options: Options)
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
		finish = function()
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end,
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

export type Scene = typeof(mount(Support.world(), function() end, {}))

return { at = at, grid = grid, offsetFrom = offsetFrom, emptyRow = emptyRow, mount = mount }
