--!strict

local Active = require "./ownership/active"
local Owner = require "./ownership/owner"
local Diagnostics = require "./diagnostics"
local Dynamic = require "./dynamic"
local Graph = require "./reactive/graph"
local Nodes = require("./reactive/evaluation").nodes
local Tracking = require "./reactive/tracking"
local evaluate = require("./reactive/watch").evaluate
local Types = require "./reactive/types"
type Projection = Types.Node

local CLEAN = 0
local DIRTY = 2

local PROJECTION = {}
PROJECTION.__index = PROJECTION

function PROJECTION.peek(self: Types.Node): unknown
	local refresh = self.refresh
	if refresh ~= nil then
		refresh(self)
	end
	return self.value
end

Nodes.adopt(PROJECTION)

local function selector<K>(source: Types.ReadOnlyValue<K>): (K) -> Projection
	local owner = Active.current()
	if owner == nil then
		return Diagnostics.raise("selector/no-active-owner", "selector ran with no owner to hold it", {
			contract = "a selector and its projections live exactly as long as their creating owner",
			fix = "create the selector inside a component or Compose.withOwner(owner, ...)",
		})
	end
	local router = Dynamic.node { state = DIRTY, ver1 = -1 }
	local released = false
	local readable: Types.ReadOnlyValue<K>? = source
	local projections: { [K]: Projection } = {}
	local nilProjection: Projection? = nil
	local current: K? = nil
	local failure: unknown = nil
	local failed = false
	local function requireLive()
		if released then
			return Diagnostics.raise("reactive/disposed-selector", "a disposed selector cannot be read", {
				contract = "selector disposal permanently releases its source and projections",
				fix = "keep reads within the selector owner's lifetime",
			})
		end
	end
	local function projectionOf(key: K?): Projection?
		return if key == nil then nilProjection else projections[key]
	end
	local function publish(node: Projection?, value: boolean)
		if node ~= nil and node.value ~= value then
			node.value = value
			node.version = Graph.nextVersion()
			Graph.markStale(node, DIRTY)
		end
	end
	local function markProjections()
		for _, node in projections do
			Graph.markStale(node, DIRTY)
		end
		if nilProjection then
			Graph.markStale(nilProjection, DIRTY)
		end
	end
	local function readSource(use: Types.Use): K
		return use(assert(readable))
	end
	local routerMarked = false
	local function markRouterDirty()
		if not routerMarked then
			routerMarked = true
			Tracking.markRouterDirty()
		end
	end
	local function markRouterClean()
		if routerMarked then
			routerMarked = false
			Tracking.markRouterClean()
		end
	end
	local function update()
		requireLive()
		if router.state == CLEAN then
			return
		end
		router.state = CLEAN
		local ok, incoming = pcall(evaluate, router, readSource, Tracking.use)
		if not ok then
			failure, failed = incoming, true
			if not released then
				router.state = CLEAN
			end
			markRouterDirty()
			markProjections()
			return
		end
		local recovering = failed
		if released then
			markRouterClean()
			return
		end
		failure, failed = nil, false
		markRouterClean()
		local previous = current
		current = incoming
		publish(projectionOf(previous), rawequal(previous, current))
		publish(projectionOf(current), true)
		if recovering then
			markProjections()
		end
	end
	router.onStale = markRouterDirty
	router.invalidate = update
	local release = Owner.own(owner, function()
		released = true
		markRouterClean()
		Tracking.release(router)
		table.clear(projections)
		readable = nil
		nilProjection = nil
		current = nil
		failure = nil
	end)
	local function refreshProjection(_node: Types.Node)
		update()
		if failed then
			error(failure, 0)
		end
	end
	update()
	if failed then
		local initialFailure = failure
		release()
		error(initialFailure, 0)
	end
	return function(key: K): Projection
		requireLive()
		local existing = projectionOf(key)
		if existing ~= nil then
			return existing
		end
		local node = Nodes.classify({
			version = Graph.nextVersion(),
			value = rawequal(current, key),
			refresh = refreshProjection,
		}, PROJECTION)
		if key == nil then
			nilProjection = node
		else
			projections[key] = node
		end
		return node
	end
end

return Dynamic.selector(selector)
