--!strict

local CoreTypes = require "../types"
local Host = require "../host"
local Owner = require "../ownership/owner"
local Reactor = require "../reactive/reactor"
local Types = require "../reactive/types"

type Dispose = Types.Dispose

export type Node = Host.Node
export type Child = Host.Child

export type Directive = Host.Directive
export type MountPoint = Host.MountPoint
export type Props = { [unknown]: unknown }
export type SpringOptions = CoreTypes.SpringOptions
export type TimelineOptions = CoreTypes.TimelineOptions
export type Timeline = CoreTypes.Timeline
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

export type Component = () -> Node

export type Fragment = () -> { read [number]: Child? }

local function propsReference(value: unknown)
	assert(type(value) == "table")
	return value
end

type ConstructorProps = typeof(propsReference(nil))

export type Constructor =
	((props: ConstructorProps, label: string?) -> Node)
	& ((label: string) -> (props: unknown) -> Node)

export type Adopt = <T>(node: T & Node) -> T

export type Runtime = {
	host: Host.Host,
	create: (kind: string) -> Constructor,
	constructors: { [string]: Constructor },
	mount: (component: Component, target: Node) -> (Dispose, Node),
	mountFragment: (fragment: Fragment, target: Node) -> (Dispose, { Node }),

	decorate: (node: Node, props: {}) -> Node,

	connect: <Args...>(node: Node, event: string, handler: (Args...) -> ()) -> () -> (),

	adopt: Adopt,
	borrow: (node: Node) -> Node,

	motion: <T>(codec: CoreTypes.Codec<T>) -> CoreTypes.Motion<T>,
	spring: (source: Types.Body<number>, options: SpringOptions?) -> Types.ReadOnlyValue<number>,

	tween: (source: Types.Body<number>, options: TweenOptions?) -> Types.ReadOnlyValue<number>,
	running: <T>(value: Types.ReadOnlyValue<T>) -> Types.ReadOnlyValue<boolean>,
	timeline: (options: TimelineOptions?) -> Timeline,
	ramp: (initial: number, options: RampOptions?) -> Ramp<number>,
	scheduler: (owner: Owner.Owner?) -> Scheduler,
	observe: (node: Node, property: string, options: ObserveOptions?) -> Types.ReadOnlyValue<unknown>,
	settled: <T, R>(options: SettledOptions<T, R>) -> Types.ReadOnlyValue<boolean>,
	clock: (options: ClockOptions?) -> Types.ReadOnlyValue<number>,
	onFrame: (listener: (delta: number) -> (), options: FrameOptions?) -> Dispose,
	sequence: (options: SequenceOptions) -> Sequence,

	reactor: Reactor.Reactor,

	watch: (self: Runtime, body: (use: Types.Use) -> (), label: string?) -> Types.Dispose,
	batch: <T...>(self: Runtime, body: () -> T...) -> T...,
	settle: (self: Runtime) -> (),
	pending: (self: Runtime) -> number,
	dispose: (self: Runtime) -> (),
}

return {}
