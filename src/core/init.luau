--!strict

local Active = require "@self/ownership/active"
local CoreTypes = require "@self/types"
local Evaluation = require "@self/reactive/evaluation"
local Features = require "@self/features"
local OwnerModule = require "@self/ownership/owner"
local Props = require "@self/runtime/props"
local RuntimeModule = require "@self/runtime"
local Tracking = require "@self/reactive/tracking"
local Types = require "@self/reactive/types"
local cellModule = require "@self/reactive/cell"
local nodes = require "@self/ownership/nodes"
local reactorModule = require "@self/reactive/reactor"
local Dynamic = Evaluation.dynamic
local loadDiagnostics = Evaluation.diagnostics
local stats = Evaluation.stats

local easingModule: typeof(require "@self/animation/easing")? = nil

local function loadEasing(): typeof(require "@self/animation/easing")
	local loaded = easingModule or require "@self/animation/easing"
	easingModule = loaded
	return loaded
end

export type Dispose = Types.Dispose
export type Use = Types.Use
export type Body<T> = Types.Body<T>
export type Source<T> = Types.Source<T>
export type Value<T> = Types.Value<T>
export type ReadOnlyValue<T> = Types.ReadOnlyValue<T>
export type Input<T> = Types.Input<T>
export type Equals<T> = Types.Equals<T>
export type Reactor = Types.Reactor
export type AccumulatorOptions<T, E> = Types.AccumulatorOptions<T, E>

export type Owner = OwnerModule.Owner
export type Context<T> = CoreTypes.Context<T>
export type RootScope = CoreTypes.RootScope
export type Custody = Types.Custody

export type Node = Types.HostNode
export type Host = Types.Host
export type Renderer = Types.Renderer
export type Events = Types.Events
export type Observation = Types.Observation
export type Frames = Types.Frames
export type Naming = Types.Naming
export type KeyKind = Types.KeyKind
export type Unsubscribe = Types.Unsubscribe

export type Runtime = CoreTypes.Runtime
export type Constructor = CoreTypes.Constructor
export type Component = CoreTypes.Component
export type Fragment = CoreTypes.Fragment
export type Child = Types.Child
export type Props = CoreTypes.Props
export type Directive = Types.Directive
export type PresenceOptions = CoreTypes.PresenceOptions
export type PresencePhase = CoreTypes.PresencePhase
export type Exiting = CoreTypes.Exiting
export type MountPoint = Types.MountPoint

export type FocusScope<K> = CoreTypes.FocusScope<K>
export type FocusScopeOptions<V, K> = CoreTypes.FocusScopeOptions<V, K>
export type FocusDirection = CoreTypes.FocusDirection
export type FocusRect = CoreTypes.FocusRect

export type Pool<T> = CoreTypes.Pool<T>
export type PoolLease<T> = CoreTypes.Lease<T>
export type PoolOptions<T> = CoreTypes.PoolOptions<T>

export type KeyedCache<K, T> = CoreTypes.KeyedCache<K, T>
export type KeyedCacheOptions<K, T> = CoreTypes.KeyedCacheOptions<K, T>

export type Easing = CoreTypes.Easing
export type Codec<T> = CoreTypes.Codec<T>
export type Motion<T> = CoreTypes.Motion<T>
export type SpringState = CoreTypes.SpringState
export type SpringOptions = CoreTypes.SpringOptions
export type ReducedMotion = CoreTypes.ReducedMotion
export type TweenOptions = CoreTypes.TweenOptions
export type RampOptions = CoreTypes.RampOptions
export type Ramp<T> = CoreTypes.Ramp<T>
export type Scheduler = CoreTypes.Scheduler
export type ObserveOptions = CoreTypes.ObserveOptions
export type ClockOptions = CoreTypes.ClockOptions
export type FrameOptions = CoreTypes.FrameOptions
export type SettledOptions<T, R = unknown> = CoreTypes.SettledOptions<T, R>
export type SequenceOptions = CoreTypes.SequenceOptions
export type SequenceStep = CoreTypes.SequenceStep
export type Sequence = CoreTypes.Sequence
export type Slot = CoreTypes.Slot

export type GeometrySize = Types.GeometrySize
export type GeometryInsets = Types.GeometryInsets
export type GeometryAnchor = Types.GeometryAnchor
export type GeometryFrame = Types.GeometryFrame
export type GeometryBounds = Types.GeometryBounds
export type GeometryFitOptions = Types.GeometryFitOptions
export type GeometryClearOptions<R> = Types.GeometryClearOptions<R>

export type SharedResourceFactory<T> = Features.SharedResourceFactory<T>

export type KeyedRender<V, K> = CoreTypes.KeyedRender<V, K>
export type IndexedRender<V> = CoreTypes.IndexedRender<V>

export type Placement = CoreTypes.Placement
export type OrderedCollectionMode = CoreTypes.OrderedCollectionMode
export type OrderedCollectionDirection = CoreTypes.OrderedCollectionDirection
export type OrderedCollectionLayoutKind = CoreTypes.OrderedCollectionLayoutKind
export type OrderedCollectionAlign = CoreTypes.OrderedCollectionAlign
export type OrderedCollectionLayout = CoreTypes.OrderedCollectionLayout
export type OrderedCollectionViewport = CoreTypes.OrderedCollectionViewport
export type OrderedCollectionStatus = CoreTypes.OrderedCollectionStatus
export type OrderedCollectionControls<K> = CoreTypes.OrderedCollectionControls<K>
export type OrderedCollectionOptions<V, K> = CoreTypes.OrderedCollectionOptions<V, K>
export type SpatialCollectionTier = CoreTypes.SpatialCollectionTier
export type SpatialCollectionPoint = CoreTypes.SpatialCollectionPoint
export type Representation = CoreTypes.Representation
export type SpatialCollectionBudget = CoreTypes.SpatialCollectionBudget
export type SpatialCollectionStatus = CoreTypes.SpatialCollectionStatus
export type SpatialCollectionOptions<V, K> = CoreTypes.SpatialCollectionOptions<V, K>
export type TileCollectionViewport = CoreTypes.TileCollectionViewport
export type TileCollectionSize = CoreTypes.TileCollectionSize
export type TileCollectionPlacement = CoreTypes.TileCollectionPlacement
export type TileCollectionOptions<V> = CoreTypes.TileCollectionOptions<V>
export type LayerStackRetention = CoreTypes.LayerStackRetention
export type LayerStackState = CoreTypes.LayerStackState
export type LayerStackOptions<V, K> = CoreTypes.LayerStackOptions<V, K>
export type MountBudgetStatus = CoreTypes.MountBudgetStatus
export type MountBudgetOptions<V, K> = CoreTypes.MountBudgetOptions<V, K>

export type WorkCounters = Evaluation.Counters
export type Diagnostic = {
	code: string,
	summary: string,
	fields: { [string]: string },
}
export type ProfileOptions = Types.ProfileOptions
export type ProfileReport = Types.ProfileReport
export type ProfileNode = Types.ProfileNodeRow
export type ProfileDrain = Types.ProfileDrainRow
export type ProfileData = Types.ProfileData
export type InspectOptions = Types.InspectOptions
export type InspectReport = Types.InspectReport
export type InspectOwner = Types.InspectOwnerReport
export type InspectNode = Types.InspectNodeReport
export type InspectOwnedCounts = Types.OwnedCounts
export type InspectData = Types.InspectData

export type AcquireSharedResource<T> = CoreTypes.AcquireSharedResource<T>

local function formula<T>(body: Types.Body<T>, equals: Types.Equals<T>?): Types.Value<T>
	return cellModule.formula(body, equals, Active.current())
end

local formatDiagnostic: typeof(require("@self/diagnostics").format) = function(code, summary, fields)
	return loadDiagnostics().format(code, summary, fields)
end

local parseDiagnostic: typeof(require("@self/diagnostics").parse) = function(message)
	return loadDiagnostics().parse(message)
end

local easing = Dynamic.easing(setmetatable({}, {
	__index = function(_self: unknown, key: string): unknown
		return Dynamic.read(loadEasing(), key)
	end,
	__iter = function()
		return next, loadEasing()
	end,
}))

local function watch(body: (use: Types.Use) -> (), label: string?): Types.Dispose
	local owner = Active.current()
	if owner == nil then
		return loadDiagnostics().raise("owner/no-active-owner", "watch ran with no owner to hold it", {
			contract = "a watch lives exactly as long as the owner that created it",
			fix = "call it inside a component, or use Compose.owner.watch(owner, ...) with an explicit owner",
		})
	end
	return OwnerModule.watch(owner, body, label)
end

local lifetimeModule: typeof(require "@self/lifetime")? = nil

local function lifetime(): typeof(require "@self/lifetime")
	local loaded = lifetimeModule or require "@self/lifetime"
	lifetimeModule = loaded
	return loaded
end

local function cleanup(value: unknown): Types.Dispose
	return lifetime().cleanup(value)
end

local function sample<T>(source: Types.Source<T>): T
	return lifetime().sample(source)
end

local function bindOwner<Args..., Rets...>(body: (Args...) -> Rets...): (Args...) -> Rets...
	return lifetime().bindOwner(body)
end

local function resetForTests()
	Active.resetForTests()
	OwnerModule.disposeRoots()
	nodes.resetForTests()
	Tracking.graph.clock.now = 0
	stats.reset()
end

local numberCodec: CoreTypes.Codec<number> = {
	arity = 1,
	encode = function(value: number, out: { number })
		if type(value) ~= "number" then
			local diag = loadDiagnostics()
			return diag.raise("animation/no-codec", "numeric motion requires a number", {
				actual = diag.describe(value),
				fix = "select runtime.motion(codec) for another value type",
			})
		end
		out[1] = value
	end,
	decode = function(components: { number }): number
		return components[1]
	end,
}

return {
	cell = cellModule.cell,
	lazyCell = cellModule.lazyCell,
	sharedCell = cellModule.cell,
	formula = formula,
	map = cellModule.map,
	accumulator = Features.accumulator,
	selector = Features.selector,
	watch = watch,
	sample = sample,
	isValue = cellModule.isValue,
	reactor = {
		create = reactorModule.create,
		batch = reactorModule.batch,
		settle = reactorModule.settle,
		pending = reactorModule.pending,
	},

	createOwner = OwnerModule.createOwner,
	owner = OwnerModule.api,
	withOwner = Active.withOwner,
	bindOwner = bindOwner,
	withRootOwner = Features.withRootOwner,
	createRootOwner = Features.createRootOwner,
	currentOwner = Active.current,
	cleanup = cleanup,
	custodyOf = nodes.custodyOf,
	labelOf = nodes.labelOf,

	createRuntime = RuntimeModule.createRuntime,
	version = "0.15.1",
	event = Props.event,
	group = Props.group,
	property = Props.property,
	static = Props.static,

	presence = Features.presence,
	show = Features.show,
	switch = Features.switch,
	keyed = Features.keyed,
	indexes = Features.indexes,
	OrderedCollection = Features.orderedCollection,
	SpatialCollection = Features.spatialCollection,
	TileCollection = Features.tileCollection,
	LayerStack = Features.layerStack,
	MountBudget = Features.mountBudget,
	fragment = Features.fragment,
	portal = Features.portal,

	createFocusScope = Features.createFocusScope,
	focusNeighbor = Features.focusNeighbor,
	createPool = Features.createPool,
	createKeyedCache = Features.createKeyedCache,
	createSlot = Features.createSlot,
	geometry = Features.geometry,

	easing = easing,
	cubicBezier = Features.cubicBezier,
	numberCodec = numberCodec,
	createSpringState = Features.createSpringState,
	stepSpring = Features.stepSpring,
	springAtRest = Features.springAtRest,
	springCoefficients = Features.springCoefficients,

	createSharedResource = Features.createSharedResource,
	createContext = Features.createContext,
	boundary = Features.boundary,

	formatDiagnostic = formatDiagnostic,
	parseDiagnostic = parseDiagnostic,
	setWorkCounters = stats.setEnabled,
	readWorkCounters = stats.read,
	resetWorkCounters = stats.reset,
	setYieldChecking = Evaluation.setValidating,
	profile = Features.profile,
	inspect = Features.inspect,
	outstandingMounts = OwnerModule.rootSize,

	__resetForTests = resetForTests,
}
