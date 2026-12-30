--!strict

local inspectModule: typeof(require "@self/ownership/inspect")? = nil

local loadDiagnostics = require "@self/raise"
local Active = require "@self/ownership/active"
local Dynamic = require "@self/dynamic"
local Features = require "@self/features"
local Tooling = require "@self/tooling"
local Graph = require "@self/reactive/graph"
local HostProtocol = require "@self/host"
local Props = require "@self/runtime/props"
local OwnerModule = require "@self/ownership/owner"
local CoreTypes = require "@self/types"
local RuntimeModule = require "@self/runtime"
local Types = require "@self/reactive/types"
local cellModule = require "@self/reactive/cell"
local nodes = require "@self/ownership/nodes"
local formulaModule = require "@self/reactive/formula"
local reactorModule = require "@self/reactive/reactor"
local watchModule = require "@self/reactive/watch"
local Evaluation = require "@self/reactive/evaluation"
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
export type Reactor = reactorModule.Reactor
export type AccumulatorOptions<T, E> = Types.AccumulatorOptions<T, E>

export type Owner = OwnerModule.Owner
export type Context<T> = CoreTypes.Context<T>
export type RootScope = CoreTypes.RootScope
export type Custody = nodes.Custody

export type Node = HostProtocol.Node
export type Host = HostProtocol.Host
export type Renderer = HostProtocol.Renderer
export type Events = HostProtocol.Events
export type Observation = HostProtocol.Observation
export type Frames = HostProtocol.Frames
export type Naming = HostProtocol.Naming
export type KeyKind = HostProtocol.KeyKind
export type Unsubscribe = HostProtocol.Unsubscribe

export type Runtime = RuntimeModule.Runtime
export type Constructor = RuntimeModule.Constructor
export type Component = RuntimeModule.Component
export type Fragment = RuntimeModule.Fragment
export type Child = RuntimeModule.Child
export type Props = RuntimeModule.Props
export type Directive = RuntimeModule.Directive
export type PresenceOptions = CoreTypes.PresenceOptions
export type PresencePhase = CoreTypes.PresencePhase
export type Exiting = CoreTypes.Exiting
export type MountPoint = RuntimeModule.MountPoint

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
export type SpringOptions = RuntimeModule.SpringOptions
export type ReducedMotion = CoreTypes.ReducedMotion
export type TweenOptions = RuntimeModule.TweenOptions
export type RampOptions = RuntimeModule.RampOptions
export type Ramp<T> = RuntimeModule.Ramp<T>
export type Scheduler = RuntimeModule.Scheduler
export type ObserveOptions = RuntimeModule.ObserveOptions
export type ClockOptions = RuntimeModule.ClockOptions
export type FrameOptions = RuntimeModule.FrameOptions
export type SettledOptions<T, R = unknown> = RuntimeModule.SettledOptions<T, R>
export type SequenceOptions = RuntimeModule.SequenceOptions
export type SequenceStep = RuntimeModule.SequenceStep
export type Sequence = RuntimeModule.Sequence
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
export type InspectOwnedCounts = nodes.OwnedCounts
export type InspectData = Types.InspectData

export type AcquireSharedResource<T> = CoreTypes.AcquireSharedResource<T>

local function formula<T>(body: Types.Body<T>, equals: Types.Equals<T>?): Types.Value<T>
	return formulaModule(body, equals, Active.current())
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

local function cleanup(value: unknown): Types.Dispose
	local teardown: Types.Dispose
	if type(value) == "function" then
		teardown = Dynamic.teardown(value)
	elseif type(value) == "table" then
		local object = value
		if type(Dynamic.read(object, "destroy")) == "function" then
			teardown = function()
				Dynamic.invoke(Dynamic.read(object, "destroy"), object)
			end
		elseif type(Dynamic.read(object, "dispose")) == "function" then
			teardown = function()
				Dynamic.invoke(Dynamic.read(object, "dispose"), object)
			end
		else
			return loadDiagnostics().raise("owner/uncleanable", "cleanup was given a table it cannot tear down", {
				actual = "table with neither destroy nor dispose",
				expected = "a function, or a table with a destroy or dispose method",
			})
		end
	else
		local diag = loadDiagnostics()
		return diag.raise("owner/uncleanable", "cleanup was given something it cannot tear down", {
			actual = diag.describe(value),
			expected = "a function, or a table with a destroy or dispose method",
		})
	end
	local holder = Active.current()
	if holder ~= nil and nodes.inspecting.active then
		local loaded = inspectModule or require "@self/ownership/inspect"
		inspectModule = loaded
		loaded.cleanup(holder)
	end
	return Active.own(teardown, "cleanup")
end

local function sampleRead<T>(node: Types.ReadOnlyValue<T>): T
	if cellModule.isValue(node) then
		return node:peek()
	end
	return Graph.notANode("the reader Compose.sample passes to a body", node)
end

local function sample<T>(source: Types.Source<T>): T
	if type(source) ~= "function" then
		if cellModule.isValue(source) then
			return source:peek()
		end
		local diag = loadDiagnostics()
		local actual = diag.describe(source)
		return diag.raise("reactive/not-a-source", ("Compose.sample was given a %s it cannot read"):format(actual), {
			actual = actual,
			expected = "a cell, a formula, or a function taking `use`",
			contract = "sample reads a source's current value once, without recording a dependency",
			fix = "pass the cell or formula itself, or a body that reads one",
		})
	end
	local body = source
	return watchModule.sample(function(): T
		return body(sampleRead)
	end)
end

local withOwner = Active.withOwner

local function bindOwner<Args..., Rets...>(body: (Args...) -> Rets...): (Args...) -> Rets...
	if type(body) ~= "function" then
		local diag = loadDiagnostics()
		return diag.raise("owner/bind-body-not-a-function", "bindOwner expects the function to bind", {
			actual = diag.describe(body),
			expected = "a function to run later under the owner active now",
			contract = "bindOwner exists to carry one callback back into its owner; there is nothing else to bind",
		})
	end
	local owner = Active.current()
	if owner == nil then
		return loadDiagnostics().raise("owner/no-active-owner", "bindOwner has no owner to bind to", {
			contract = "a bound callback re-enters the owner that created it, so there has to be one to capture",
			fix = "call Compose.bindOwner inside the component or mount whose owner the callback belongs to",
		})
	end
	return Active.bind(owner, body)
end

local function resetForTests()
	Active.resetForTests()
	OwnerModule.disposeRoots()
	nodes.resetForTests()
	Graph.clock.now = 0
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
	map = Props.map,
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
	withOwner = withOwner,
	bindOwner = bindOwner,
	withRootOwner = Features.withRootOwner,
	createRootOwner = Features.createRootOwner,
	currentOwner = Active.current,
	cleanup = cleanup,
	custodyOf = nodes.custodyOf,
	labelOf = nodes.labelOf,

	createRuntime = RuntimeModule.createRuntime,
	version = "0.15.0",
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
	geometry = Tooling.geometry,

	easing = easing,
	cubicBezier = Tooling.cubicBezier,
	numberCodec = numberCodec,
	createSpringState = Tooling.createSpringState,
	stepSpring = Tooling.stepSpring,
	springAtRest = Tooling.springAtRest,
	springCoefficients = Tooling.springCoefficients,

	createSharedResource = Features.createSharedResource,
	createContext = Features.createContext,
	boundary = Features.boundary,

	formatDiagnostic = formatDiagnostic,
	parseDiagnostic = parseDiagnostic,
	setWorkCounters = stats.setEnabled,
	readWorkCounters = stats.read,
	resetWorkCounters = stats.reset,
	setYieldChecking = Evaluation.setValidating,
	profile = Tooling.profile,
	inspect = Tooling.inspect,
	outstandingMounts = OwnerModule.rootSize,

	__resetForTests = resetForTests,
}
