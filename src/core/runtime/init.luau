--!strict
--!native

local Active = require "./ownership/active"
local Constructors = require "@self/constructors"
local CoreTypes = require "./types"
local Evaluation = require "./reactive/evaluation"
local Host = require "./host"
local Owner = require "./ownership/owner"
local Reactor = require "./reactive/reactor"
local diagnostics = Evaluation.diagnostics
local inspector = Constructors.inspector

local extensionsModule: typeof(require "@self/extensions")? = nil
local motionModule: typeof(require "./animation/motion")? = nil

type Node = Host.Node
type Dispose = Evaluation.Dispose
type Runtime = CoreTypes.Runtime
type Constructor = CoreTypes.Constructor

local function createRuntime(host: Host.Host): Runtime
	local reactor = Reactor.create()

	local rootOwner = Owner.createOwner(reactor)
	Host.validate(host)
	local targets: Constructors.Targets = {}
	local supplied = host
	local frameSource: Host.Frames? = nil
	local shared: Host.Frames? = nil
	local scoped: Host.Host = table.clone(supplied)
	scoped.frames = nil
	setmetatable(scoped, {
		__index = function(_, key: string): Host.Frames?
			if key ~= "frames" then
				return nil
			end
			if supplied.frames ~= frameSource then
				frameSource = supplied.frames
				shared = if frameSource then (require "./frames")(frameSource, reactor) else nil
			end
			return shared
		end,
	})
	host = scoped

	local function requireOwner(operation: string): Owner.Owner
		local owner = Active.current()
		if owner == nil then
			return diagnostics().raise(
				"owner/no-active-owner",
				("%s ran with no owner to register with"):format(operation),
				{
					contract = "nodes and bindings must belong to something that can release them",
					fix = "call it inside runtime.mount(component, target), or inside Compose.withOwner(owner, fn)",
				}
			)
		end
		return owner
	end

	local registry = Constructors.createConstructors(host, supplied, targets, requireOwner)
	local constructors, constructorKinds, pendingLabel = registry.constructors, registry.kinds, registry.pendingLabels
	local destroyOwnedNode = registry.destroyOwnedNode

	local function create(kind: string): Constructor
		return constructors[kind]
	end

	local mount, mounting = Constructors.createMounting(host, reactor)

	local fragmentMount: ((CoreTypes.Fragment, Node) -> (Dispose, { Node }))? = nil
	local function mountFragment(fragment: CoreTypes.Fragment, target: Node): (Dispose, { Node })
		local mounted = fragmentMount
		if mounted == nil then
			local loaded = extensionsModule or require "@self/extensions"
			extensionsModule = loaded
			local created = loaded.createFragmentMount(
				host,
				reactor,
				constructorKinds,
				pendingLabel,
				mounting.refuseAfterDispose,
				mounting.claimTarget,
				mounting.releaseInOrder,
				mounting.orderAgainstTarget,
				inspector
			)
			fragmentMount = created
			return created(fragment, target)
		end
		return mounted(fragment, target)
	end

	local function decorate(node: Node, props: unknown): Node
		local loaded = extensionsModule or require "@self/extensions"
		extensionsModule = loaded
		return loaded.decorate(supplied, targets, requireOwner, node, props)
	end

	local function connect<Args...>(node: Node, event: string, handler: (Args...) -> ()): () -> ()
		local loaded = extensionsModule or require "@self/extensions"
		extensionsModule = loaded
		return loaded.connect(host, requireOwner, node, event, handler)
	end

	local adopt: CoreTypes.Adopt = function(node)
		local loaded = extensionsModule or require "@self/extensions"
		extensionsModule = loaded
		return loaded.adopt(host, requireOwner, destroyOwnedNode, inspector, node)
	end

	local function borrow(node: Node): Node
		local loaded = extensionsModule or require "@self/extensions"
		extensionsModule = loaded
		return loaded.borrow(inspector, node)
	end

	local defaultReduced = supplied.reducedMotion
	if defaultReduced ~= nil then
		local loaded = motionModule or require "./animation/motion"
		motionModule = loaded
		loaded.policyOf(defaultReduced, "host")
	end
	local motion: CoreTypes.Motion<number>? = nil
	local function typedMotion<T>(codec: CoreTypes.Codec<T>): CoreTypes.Motion<T>
		local loaded = motionModule or require "./animation/motion"
		motionModule = loaded
		return loaded.createMotion(host, requireOwner, codec, reactor, loaded.policyOf(defaultReduced, "host"))
	end
	local function motionOf(): CoreTypes.Motion<number>
		local made = motion
		if made ~= nil then
			return made
		end
		local loaded = motionModule or require "./animation/motion"
		motionModule = loaded
		local created = loaded.createScalarMotion(host, requireOwner, reactor, loaded.policyOf(defaultReduced, "host"))
		motion = created
		return created
	end

	local timelines: ((options: CoreTypes.TimelineOptions?) -> CoreTypes.Timeline)? = nil
	local function timeline(options: CoreTypes.TimelineOptions?): CoreTypes.Timeline
		local made = timelines
		if made ~= nil then
			return made(options)
		end
		local created = (require "./animation/timeline").createTimelines(host, requireOwner).timeline
		timelines = created
		return created(options)
	end

	local function ramp(initial: number, options: CoreTypes.RampOptions?): CoreTypes.Ramp<number>
		return motionOf().ramp(initial, options)
	end

	local schedulers: ((owner: Owner.Owner?) -> CoreTypes.Scheduler)? = nil
	local function scheduler(owner: Owner.Owner?): CoreTypes.Scheduler
		local made = schedulers
		if made ~= nil then
			return made(owner)
		end
		local created = (require "./scheduler").createSchedulers(host, requireOwner)
		schedulers = created
		return created(owner)
	end

	local observers: ((node: Node, property: string, options: CoreTypes.ObserveOptions?) -> Evaluation.ReadOnlyValue<unknown>)? =
		nil
	local function observe(
		node: Node,
		property: string,
		options: CoreTypes.ObserveOptions?
	): Evaluation.ReadOnlyValue<unknown>
		local made = observers
		if made ~= nil then
			return made(node, property, options)
		end
		local created = (require "@self/observe")(host, requireOwner, reactor)
		observers = created
		return created(node, property, options)
	end

	local settles: (<T, R>(options: CoreTypes.SettledOptions<T, R>) -> Evaluation.ReadOnlyValue<boolean>)? = nil
	local function settled<T, R>(options: CoreTypes.SettledOptions<T, R>): Evaluation.ReadOnlyValue<boolean>
		local made = settles
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/settled")(host, requireOwner)
		settles = created
		return created(options)
	end

	local clocks: ((options: CoreTypes.ClockOptions?) -> Evaluation.ReadOnlyValue<number>)? = nil
	local function clock(options: CoreTypes.ClockOptions?): Evaluation.ReadOnlyValue<number>
		local made = clocks
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/clock")(host, requireOwner)
		clocks = created
		return created(options)
	end

	local frameBindings: ((listener: (delta: number) -> (), options: CoreTypes.FrameOptions?) -> Dispose)? = nil
	local function onFrame(listener: (delta: number) -> (), options: CoreTypes.FrameOptions?): Dispose
		local made = frameBindings
		if made ~= nil then
			return made(listener, options)
		end
		local created = (require "@self/on-frame")(host, requireOwner)
		frameBindings = created
		return created(listener, options)
	end

	local sequences: ((options: CoreTypes.SequenceOptions) -> CoreTypes.Sequence)? = nil
	local function sequence(options: CoreTypes.SequenceOptions): CoreTypes.Sequence
		local made = sequences
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/sequence")(timeline, requireOwner, defaultReduced)
		sequences = created
		return created(options)
	end

	local function spring(
		source: Evaluation.Body<number>,
		options: CoreTypes.SpringOptions?
	): Evaluation.ReadOnlyValue<number>
		return motionOf().spring(source, options)
	end

	local function tween(
		source: Evaluation.Body<number>,
		options: CoreTypes.TweenOptions?
	): Evaluation.ReadOnlyValue<number>
		return motionOf().tween(source, options)
	end

	local function running<T>(value: Evaluation.ReadOnlyValue<T>): Evaluation.ReadOnlyValue<boolean>
		return motionOf().running(value)
	end

	local function watch(_self: Runtime, body: (use: Evaluation.Use) -> (), label: string?): Evaluation.Dispose
		local active = Active.current()
		local owner = active or rootOwner
		return Owner.watch(owner, body, label)
	end

	return {
		host = supplied,
		reactor = reactor,
		watch = watch,
		batch = Reactor.batchMethod(reactor),
		settle = function(_self: Runtime)
			Reactor.settle(reactor)
		end,
		pending = function(_self: Runtime): number
			return Reactor.pending(reactor)
		end,
		dispose = function(_self: Runtime)
			mounting.state.disposed = true
			Owner.dispose(rootOwner)
		end,
		connect = connect,
		create = create,
		constructors = constructors,
		decorate = decorate,
		mount = mount,
		mountFragment = mountFragment,
		adopt = adopt,
		borrow = borrow,
		motion = typedMotion,
		spring = spring,
		tween = tween,
		running = running,
		timeline = timeline,
		ramp = ramp,
		scheduler = scheduler,
		observe = observe,
		settled = settled,
		clock = clock,
		onFrame = onFrame,
		sequence = sequence,
	}
end

return {
	createRuntime = createRuntime,
}
