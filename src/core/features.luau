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

local CoreTypes = require "./types"
local HostProtocol = require "./host"
local OwnerModule = require "./ownership/owner"
local Types = require "./reactive/types"

type Builder = () -> HostProtocol.Node | Directive
type NodesBuilder = () -> { read [number]: HostProtocol.Node }
type Directive = HostProtocol.Directive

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

local function withRootOwner<T...>(body: (owner: OwnerModule.Owner) -> T..., reactor: Types.Reactor?): T...
	local loaded = rootScopeModule or require "./ownership/root-scope"
	rootScopeModule = loaded
	return loaded.withRootOwner(body, reactor)
end

local function createRootOwner(body: (owner: OwnerModule.Owner) -> (), reactor: Types.Reactor?): CoreTypes.RootScope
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

local function createSlot(explicit: OwnerModule.Owner?): CoreTypes.Slot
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
	fallback: (failure: unknown, retry: () -> ()) -> HostProtocol.Node | Directive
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

local function portal(target: HostProtocol.Node, builder: NodesBuilder): Directive
	local loaded = portalModule or require "./structure/portal"
	portalModule = loaded
	return loaded(target, builder)
end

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
}
