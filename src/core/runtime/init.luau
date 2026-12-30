--!strict
--!native

local Active = require "./ownership/active"
local diagnostics = require "./raise"
local Host = require "./host"
local Owner = require "./ownership/owner"
local Reactor = require "./reactive/reactor"
local Props = require "@self/props"
local CoreTypes = require "./types"
local RuntimeTypes = require "@self/types"
local createConstructors = require "@self/constructors"
local createMounting = require "@self/mounting"
local Types = require "./reactive/types"

local extensionsModule: typeof(require "@self/extensions")? = nil
local motionModule: typeof(require "./animation/motion")? = nil

export type Node = RuntimeTypes.Node
export type Child = RuntimeTypes.Child
export type Directive = RuntimeTypes.Directive
export type MountPoint = RuntimeTypes.MountPoint
export type Props = RuntimeTypes.Props
export type SpringOptions = RuntimeTypes.SpringOptions
export type TimelineOptions = RuntimeTypes.TimelineOptions
export type Timeline = RuntimeTypes.Timeline
export type TweenOptions = RuntimeTypes.TweenOptions
export type RampOptions = RuntimeTypes.RampOptions
export type Ramp<T> = RuntimeTypes.Ramp<T>
export type Scheduler = RuntimeTypes.Scheduler
export type ObserveOptions = RuntimeTypes.ObserveOptions
export type ClockOptions = RuntimeTypes.ClockOptions
export type FrameOptions = RuntimeTypes.FrameOptions
export type SettledOptions<T, R = unknown> = RuntimeTypes.SettledOptions<T, R>
export type SequenceOptions = RuntimeTypes.SequenceOptions
export type SequenceStep = RuntimeTypes.SequenceStep
export type Sequence = RuntimeTypes.Sequence
export type Component = RuntimeTypes.Component
export type Fragment = RuntimeTypes.Fragment
export type Constructor = RuntimeTypes.Constructor
export type Runtime = RuntimeTypes.Runtime
type Dispose = Types.Dispose

local inspectModule: typeof(require "./ownership/inspect")? = nil

local function inspector(): typeof(require "./ownership/inspect")
	local loaded = inspectModule or require "./ownership/inspect"
	inspectModule = loaded
	return loaded
end

local function createRuntime(host: Host.Host): Runtime
	local reactor = Reactor.create()

	local rootOwner = Owner.createOwner(reactor)
	Host.validate(host)
	local targets: Props.Targets = {}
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

	local registry = createConstructors(host, supplied, targets, requireOwner)
	local constructors, constructorKinds, pendingLabel = registry.constructors, registry.kinds, registry.pendingLabels
	local destroyOwnedNode = registry.destroyOwnedNode

	local function create(kind: string): Constructor
		return constructors[kind]
	end

	local mounting = createMounting(host, reactor)
	local mount = mounting.mount

	local fragmentMount: ((Fragment, Node) -> (Dispose, { Node }))? = nil
	local function mountFragment(fragment: Fragment, target: Node): (Dispose, { Node })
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

	local adopt: RuntimeTypes.Adopt = function(node)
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

	local timelines: ((options: TimelineOptions?) -> Timeline)? = nil
	local function timeline(options: TimelineOptions?): Timeline
		local made = timelines
		if made ~= nil then
			return made(options)
		end
		local created = (require "./animation/timeline").createTimelines(host, requireOwner).timeline
		timelines = created
		return created(options)
	end

	local function ramp(initial: number, options: RampOptions?): Ramp<number>
		return motionOf().ramp(initial, options)
	end

	local schedulers: ((owner: Owner.Owner?) -> Scheduler)? = nil
	local function scheduler(owner: Owner.Owner?): Scheduler
		local made = schedulers
		if made ~= nil then
			return made(owner)
		end
		local created = (require "./scheduler").createSchedulers(host, requireOwner)
		schedulers = created
		return created(owner)
	end

	local observers: ((node: Node, property: string, options: ObserveOptions?) -> Types.ReadOnlyValue<unknown>)? = nil
	local function observe(node: Node, property: string, options: ObserveOptions?): Types.ReadOnlyValue<unknown>
		local made = observers
		if made ~= nil then
			return made(node, property, options)
		end
		local created = (require "@self/observe")(host, requireOwner, reactor)
		observers = created
		return created(node, property, options)
	end

	local settles: (<T, R>(options: SettledOptions<T, R>) -> Types.ReadOnlyValue<boolean>)? = nil
	local function settled<T, R>(options: SettledOptions<T, R>): Types.ReadOnlyValue<boolean>
		local made = settles
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/settled")(host, requireOwner)
		settles = created
		return created(options)
	end

	local clocks: ((options: ClockOptions?) -> Types.ReadOnlyValue<number>)? = nil
	local function clock(options: ClockOptions?): Types.ReadOnlyValue<number>
		local made = clocks
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/clock")(host, requireOwner)
		clocks = created
		return created(options)
	end

	local frameBindings: ((listener: (delta: number) -> (), options: FrameOptions?) -> Dispose)? = nil
	local function onFrame(listener: (delta: number) -> (), options: FrameOptions?): Dispose
		local made = frameBindings
		if made ~= nil then
			return made(listener, options)
		end
		local created = (require "@self/on-frame")(host, requireOwner)
		frameBindings = created
		return created(listener, options)
	end

	local sequences: ((options: SequenceOptions) -> Sequence)? = nil
	local function sequence(options: SequenceOptions): Sequence
		local made = sequences
		if made ~= nil then
			return made(options)
		end
		local created = (require "@self/sequence")(timeline, requireOwner, defaultReduced)
		sequences = created
		return created(options)
	end

	local function spring(source: Types.Body<number>, options: SpringOptions?): Types.ReadOnlyValue<number>
		return motionOf().spring(source, options)
	end

	local function tween(source: Types.Body<number>, options: TweenOptions?): Types.ReadOnlyValue<number>
		return motionOf().tween(source, options)
	end

	local function running<T>(value: Types.ReadOnlyValue<T>): Types.ReadOnlyValue<boolean>
		return motionOf().running(value)
	end

	local function watch(_self: Runtime, body: (use: Types.Use) -> (), label: string?): Types.Dispose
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
