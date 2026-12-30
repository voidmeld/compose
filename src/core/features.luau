--!strict

local sharedModule: typeof(require "./async/shared")? = nil
local contextModule: typeof(require "./context")? = nil
local rootScopeModule: typeof(require "./ownership/root-scope")? = nil
local poolModule: typeof(require "./pool")? = nil
local keyedCacheModule: typeof(require "./keyed-cache")? = nil
local slotModule: typeof(require "./slot")? = nil
local accumulatorModule: typeof(require "./accumulator")? = nil
local selectorModule: typeof(require "./selector")? = nil
local boundaryModule: typeof(require "./async/boundary")? = nil
local focusScopeModule: typeof(require "./focus-scope")? = nil
local focusNeighborModule: typeof(require "./focus-neighbor")? = nil
local presenceModule: typeof(require "./structure/presence")? = nil
local showModule: typeof(require "./structure/show")? = nil
local switchModule: typeof(require "./structure/switch")? = nil
local keyedModule: typeof(require "./structure/keyed")? = nil
local indexesModule: typeof(require "./structure/indexes")? = nil
local orderedCollectionModule: typeof(require "./structure/ordered-collection")? = nil
local spatialCollectionModule: typeof(require "./structure/spatial-collection")? = nil
local tileCollectionModule: typeof(require "./structure/tile-collection")? = nil
local layerStackModule: typeof(require "./structure/layer-stack")? = nil
local mountBudgetModule: typeof(require "./structure/mount-budget")? = nil
local fragmentModule: typeof(require "./structure/fragment")? = nil
local portalModule: typeof(require "./structure/portal")? = nil
local geometryModule: typeof(require "./geometry")? = nil
local cubicBezierModule: typeof(require "./animation/cubic-bezier")? = nil
local springModule: typeof(require "./animation/spring")? = nil
local reportModule: typeof(require "./ownership/report")? = nil
local inspectModule: typeof(require "./ownership/inspect")? = nil
local profileModule: typeof(require "./reactive/profile")? = nil

local CoreTypes = require "./types"
local Evaluation = require "./reactive/evaluation"
local Types = require "./reactive/types"

type Builder = () -> Types.HostNode | Directive
type NodesBuilder = () -> { read [number]: Types.HostNode }
type Directive = Types.Directive

export type SharedResourceFactory<T> = () -> (T, (() -> ())?)
type AcquireSharedResource<T> = CoreTypes.AcquireSharedResource<T>

local function createSharedResource<T>(factory: SharedResourceFactory<T>): AcquireSharedResource<T>
	local loaded = sharedModule or require "./async/shared"
	sharedModule = loaded
	return loaded(factory)
end

local function createContext<T>(default: T): CoreTypes.Context<T>
	local loaded = contextModule or require "./context"
	contextModule = loaded
	return loaded(default)
end

local function withRootOwner<T...>(body: (owner: Types.Owner) -> T..., reactor: Types.Reactor?): T...
	local loaded = rootScopeModule or require "./ownership/root-scope"
	rootScopeModule = loaded
	return loaded.withRootOwner(body, reactor)
end

local function createRootOwner(body: (owner: Types.Owner) -> (), reactor: Types.Reactor?): CoreTypes.RootScope
	local loaded = rootScopeModule or require "./ownership/root-scope"
	rootScopeModule = loaded
	return loaded.createRootOwner(body, reactor)
end

local function createPool<T>(options: CoreTypes.PoolOptions<T>): CoreTypes.Pool<T>
	local loaded = poolModule or require "./pool"
	poolModule = loaded
	return loaded(options)
end

local function createKeyedCache<K, T>(options: CoreTypes.KeyedCacheOptions<K, T>): CoreTypes.KeyedCache<K, T>
	local loaded = keyedCacheModule or require "./keyed-cache"
	keyedCacheModule = loaded
	return loaded(options)
end

local function createSlot(explicit: Types.Owner?): CoreTypes.Slot
	local loaded = slotModule or require "./slot"
	slotModule = loaded
	return loaded(explicit)
end

local function accumulator<T, E>(options: Types.AccumulatorOptions<T, E>): Types.ReadOnlyValue<T>
	local loaded = accumulatorModule or require "./accumulator"
	accumulatorModule = loaded
	return loaded(options)
end

local function selector<K>(source: Types.ReadOnlyValue<K>): (K) -> Types.ReadOnlyValue<boolean>
	local loaded = selectorModule or require "./selector"
	selectorModule = loaded
	return loaded(source)
end

local function boundary(
	builder: Builder,
	fallback: (failure: unknown, retry: () -> ()) -> Types.HostNode | Directive
): Directive
	local loaded = boundaryModule or require "./async/boundary"
	boundaryModule = loaded
	return loaded(builder, fallback)
end

local function createFocusScope<V, K>(options: CoreTypes.FocusScopeOptions<V, K>): CoreTypes.FocusScope<K>
	local loaded = focusScopeModule or require "./focus-scope"
	focusScopeModule = loaded
	return loaded(options)
end

local function focusNeighbor(
	from: CoreTypes.FocusRect,
	candidates: { CoreTypes.FocusRect },
	direction: CoreTypes.FocusDirection
): number?
	local loaded = focusNeighborModule or require "./focus-neighbor"
	focusNeighborModule = loaded
	return loaded(from, candidates, direction)
end

local function presence<T>(
	condition: Types.Source<T>,
	builder: CoreTypes.PresenceBuilder,
	options: CoreTypes.PresenceOptions?
): Directive
	local loaded = presenceModule or require "./structure/presence"
	presenceModule = loaded
	return loaded(condition, builder, options)
end

local function show<T>(condition: Types.Source<T>, builder: Builder, fallback: Builder?): Directive
	local loaded = showModule or require "./structure/show"
	showModule = loaded
	return loaded(condition, builder, fallback)
end

local function switch<K>(source: Types.Source<K>, branches: { [K]: Builder }, fallback: Builder?): Directive
	local loaded = switchModule or require "./structure/switch"
	switchModule = loaded
	return loaded(source, branches, fallback)
end

local function keyed<V, K>(options: CoreTypes.KeyedOptions<V, K>): Directive
	local loaded = keyedModule or require "./structure/keyed"
	keyedModule = loaded
	return loaded(options)
end

local function indexes<V>(source: Types.Source<{ V }>, render: CoreTypes.IndexedRender<V>): Directive
	local loaded = indexesModule or require "./structure/indexes"
	indexesModule = loaded
	return loaded(source, render)
end

local function orderedCollection<V, K>(options: CoreTypes.OrderedCollectionOptions<V, K>): Directive
	local loaded = orderedCollectionModule or require "./structure/ordered-collection"
	orderedCollectionModule = loaded
	return loaded(options)
end

local function spatialCollection<V, K>(options: CoreTypes.SpatialCollectionOptions<V, K>): Directive
	local loaded = spatialCollectionModule or require "./structure/spatial-collection"
	spatialCollectionModule = loaded
	return loaded(options)
end

local function tileCollection<V>(options: CoreTypes.TileCollectionOptions<V>): Directive
	local loaded = tileCollectionModule or require "./structure/tile-collection"
	tileCollectionModule = loaded
	return loaded(options)
end

local function layerStack<V, K>(options: CoreTypes.LayerStackOptions<V, K>): Directive
	local loaded = layerStackModule or require "./structure/layer-stack"
	layerStackModule = loaded
	return loaded(options)
end

local function mountBudget<V, K>(options: CoreTypes.MountBudgetOptions<V, K>): Directive
	local loaded = mountBudgetModule or require "./structure/mount-budget"
	mountBudgetModule = loaded
	return loaded(options)
end

local function fragment(builder: NodesBuilder): Directive
	local loaded = fragmentModule or require "./structure/fragment"
	fragmentModule = loaded
	return loaded(builder)
end

local function portal(target: Types.HostNode, builder: NodesBuilder): Directive
	local loaded = portalModule or require "./structure/portal"
	portalModule = loaded
	return loaded(target, builder)
end

local geometry = table.freeze {
	safeArea = function(
		viewport: Types.GeometrySize,
		insets: Types.GeometryInsets?,
		margin: number?
	): Types.GeometryFrame
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.safeArea(viewport, insets, margin)
	end,
	fit = function(
		available: Types.GeometryBounds,
		desired: Types.GeometrySize,
		options: Types.GeometryFitOptions?
	): Types.GeometryFrame
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.fit(available, desired, options)
	end,
	overlaps = function(a: Types.GeometryBounds, b: Types.GeometryBounds): boolean
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.overlaps(a, b)
	end,
	contains = function(outer: Types.GeometryBounds, inner: Types.GeometryBounds): boolean
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.contains(outer, inner)
	end,
	firstClear = function<T, R>(candidates: { T }, options: Types.GeometryClearOptions<R>?): (T?, number?)
		local loaded = geometryModule or require "./geometry"
		geometryModule = loaded
		return loaded.firstClear(candidates, options)
	end,
}

local function cubicBezier(x1: number, y1: number, x2: number, y2: number): CoreTypes.Easing
	local loaded = cubicBezierModule or require "./animation/cubic-bezier"
	cubicBezierModule = loaded
	return loaded(x1, y1, x2, y2)
end

local function createSpringState(position: { number }, arity: number): CoreTypes.SpringState
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.createState(position, arity)
end

local function stepSpring(
	state: CoreTypes.SpringState,
	target: { number },
	delta: number,
	period: number,
	damping: number
): number
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.step(state, target, delta, period, damping)
end

local function springAtRest(
	state: CoreTypes.SpringState,
	target: { number },
	reference: { number },
	tolerance: number
): boolean
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.atRest(state, target, reference, tolerance)
end

local function springCoefficients(period: number, damping: number): (number, number)
	local loaded = springModule or require "./animation/spring"
	springModule = loaded
	return loaded.coefficients(period, damping)
end

local function inspectSnapshot(): Types.InspectReport
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.snapshot()
end

local function inspectOwner(subject: Types.Owner): Types.InspectOwnerReport?
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.owner(subject)
end

local function inspectOwned(subject: Types.Owner): Types.OwnedCounts?
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.owned(subject)
end

local function inspectNode(subject: Types.HostNode): Types.InspectNodeReport
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.node(subject)
end

local function inspectFormat(report: Types.InspectReport): string
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.format(report)
end

local function inspectData(report: Types.InspectReport): Types.InspectData
	local loaded = reportModule or require "./ownership/report"
	reportModule = loaded
	return loaded.data(report)
end

local inspect = {
	start = function(options: Types.InspectOptions?)
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.start(options)
	end,
	stop = function()
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.stop()
	end,
	active = function(): boolean
		return Evaluation.inspecting.active
	end,
	label = function(owner: Types.Owner, name: string)
		local loaded = inspectModule or require "./ownership/inspect"
		inspectModule = loaded
		loaded.label(owner, name)
	end,
	snapshot = inspectSnapshot,
	owner = inspectOwner,
	owned = inspectOwned,
	node = inspectNode,
	format = inspectFormat,
	data = inspectData,
}

local profile = {
	start = function(now: () -> number, options: Types.ProfileOptions?)
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		loaded.start(now, options)
	end,
	stop = function(): Types.ProfileReport
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.stop()
	end,
	label = function(node: unknown, name: string)
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		loaded.label(node, name)
	end,
	active = function(): boolean
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.isActive()
	end,
	format = function(report: Types.ProfileReport, limit: number?): string
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.format(report, limit)
	end,
	data = function(report: Types.ProfileReport): Types.ProfileData
		local loaded = profileModule or require "./reactive/profile"
		profileModule = loaded
		return loaded.data(report)
	end,
}

return {
	createSharedResource = createSharedResource,
	createContext = createContext,
	withRootOwner = withRootOwner,
	createRootOwner = createRootOwner,
	createPool = createPool,
	createKeyedCache = createKeyedCache,
	createSlot = createSlot,
	accumulator = accumulator,
	selector = selector,
	boundary = boundary,
	createFocusScope = createFocusScope,
	focusNeighbor = focusNeighbor,
	presence = presence,
	show = show,
	switch = switch,
	keyed = keyed,
	indexes = indexes,
	orderedCollection = orderedCollection,
	spatialCollection = spatialCollection,
	tileCollection = tileCollection,
	layerStack = layerStack,
	mountBudget = mountBudget,
	fragment = fragment,
	portal = portal,
	geometry = geometry,
	cubicBezier = cubicBezier,
	createSpringState = createSpringState,
	stepSpring = stepSpring,
	springAtRest = springAtRest,
	springCoefficients = springCoefficients,
	inspect = inspect,
	profile = profile,
}
