--!strict
--!native

local StructureTypes = require "../types"
local Block = require("../runtime/children").block
local Children = require "../runtime/children"
local Owners = require "../ownership/owner"
local State = require "./keyed-state"
local Support = require "./support"
local Types = require "../reactive/types"
local reconcileDiff = require "./keyed-diff"
local reconcileSteady = require "./keyed-steady"

export type Render<V, K, S> = State.Render<V, K, S>
export type Collect<V, K, S> = State.Collect<V, K, S>
export type Source<V> = StructureTypes.KeyedSource<V>

local function releaseAll<V, K, S>(rows: State.Rows<V, K, S>)
	local order, base = rows.order, rows.base
	for at = base + 1, base + rows.count do
		local existing = order[at]
		Block.releaseNode(rows.mountPoint, existing.node)
		Owners.dispose(existing.owner)
		order[at] = nil
	end
	State.clear(rows)
	rows.base, rows.count, rows.aliased = 0, 0, false
end

local function keyedRows<V, K, S>(
	from: Source<V>,
	render: Render<V, K, S>,
	collect: Collect<V, K, S>,
	shared: (Types.Node & Types.Value<S>)?,
	equals: Types.Equals<S>?,
	keyOf: ((V, number) -> K)?,
	indexSecond: boolean?
): Children.Directive
	local source: Types.Body<{ V }> = Support.sourceOf(from, "keyed", "from")

	return function(mountPoint: Children.MountPoint)
		local owner = Support.ownerFor "keyed"
		Support.mountPointOf(mountPoint, "keyed")
		local scratch: { S } = {}
		local rows: State.Rows<V, K, S> = {
			mountPoint = mountPoint,
			owner = owner,
			render = render,
			collect = collect,
			shared = shared,
			equals = equals,
			keyOf = keyOf,
			tracks = shared == nil,
			tracksIndex = indexSecond == true,
			ordersChildren = mountPoint.ordersChildren,
			entries = {},
			order = {},
			matched = {},
			keys = {},
			scratch = scratch,
			seconds = scratch,
			stale = {},
			diffIndices = {},
			diffKeys = {},
			retainedPositions = {},
			retainedTargets = {},
			base = 0,
			count = 0,
			epoch = 0,
			passes = 0,
			failed = false,
			aliased = false,
		}

		Owners.own(owner, function()
			for _, entry in rows.entries do
				Block.releaseNode(mountPoint, entry.node)
			end
			table.clear(rows.order)
			State.clear(rows)
		end)

		local function reconcile(use: Types.Use)
			rows.passes += 1
			local list = source(use)
			local wanted = #list
			if wanted == 0 then
				if rows.count > 0 then
					releaseAll(rows)
				end
				rows.failed = false
			elseif not reconcileSteady(rows, list, wanted) then
				reconcileDiff(rows, list, wanted)
			end
		end

		local running = false
		local function reconcileNested(use: Types.Use)
			local keys, matched, held = rows.keys, rows.matched, rows.scratch
			rows.keys, rows.matched, rows.scratch = {}, {}, {}
			local seconds = rows.seconds
			local ok, failure: unknown = pcall(reconcile, use)
			rows.keys, rows.matched, rows.scratch, rows.seconds = keys, matched, held, seconds
			if not ok then
				error(failure, 0)
			end
		end
		Owners.watch(owner, function(use)
			if running then
				reconcileNested(use)
				return
			end
			running = true
			local ok, failure: unknown = pcall(reconcile, use)
			running = false
			rows.seconds = rows.scratch
			if not ok then
				error(failure, 0)
			end
		end)
	end
end

return keyedRows
