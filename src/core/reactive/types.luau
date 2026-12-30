--!strict

export type Subject = typeof((function(value: unknown)
	if type(value) == "function" then
		error "a held subject cannot be a function"
	end
	return value
end)(nil))

export type Release = (subject: unknown) -> ()

export type Slot = Subject | Release

export type Owner = {
	parent: Owner?,
	nodeToken: number?,
	reactor: Reactor?,
	boundary: { report: (unknown) -> () }?,
	head: Owner?,
	previous: Owner?,
	following: Owner?,
	release: (() -> ())?,
	after: (() -> ())?,
	batchRelease: Release?,
	[number]: Slot,
}

export type Custody = "owned" | "adopted" | "borrowed"

export type OwnedCounts = { ownedNodes: number, borrowedNodes: number }

export type Dispose = () -> ()

export type Cache<T> = { read cache: { read value: T }? }

export type ReadOnlyValue<T> = Cache<T> & {
	read cache: { read value: T }?,
	read peek: <S>(self: Cache<S>) -> S,
}

export type Value<T> = Cache<T> & {
	read cache: { read value: T }?,
	read peek: <S>(self: Cache<S>) -> S,
	read coalescing: number?,
	read set: (self: Value<T>, value: T) -> (),
	read update: (self: Value<T>, change: (previous: T) -> T) -> (),
	read dispose: (self: Value<T>) -> (),
}

export type Use = <T>(ReadOnlyValue<T>) -> T

export type Body<T> = (use: Use) -> T

export type Source<T> = ReadOnlyValue<T> | Body<T>

export type Input<T> = T | Source<T>

export type Equals<T> = (current: T, incoming: T) -> boolean

export type AccumulatorOptions<T, E> = {
	read from: ReadOnlyValue<E>,
	read reduce: (previous: T, event: E) -> T,
	read initial: T,
	read equals: Equals<T>?,
}

export type ProfileOptions = {
	read maxNodes: number?,
	read maxDrains: number?,
}

export type ProfileNodeRow = {
	id: number,
	kind: string,
	label: string?,
	writes: number,
	writesSuppressed: number,
	recomputations: number,
	recomputationsSuppressed: number,
	runs: number,
	schedules: number,
	schedulesCoalesced: number,
	hostWrites: number,
	peakFanOut: number,

	wakes: { [number]: number },
}

export type ProfileDrainRow = {
	runs: number,
	seconds: number,
	cause: string?,
}

export type ProfileReport = {
	active: boolean,
	seconds: number,
	nodes: { ProfileNodeRow },
	drains: { ProfileDrainRow },

	droppedRecords: number,
	totals: { [string]: number },
}

export type ProfileWakeData = {
	to: number,
	count: number,
}

export type ProfileNodeData = {
	id: number,
	kind: string,
	label: string?,
	name: string,
	writes: number,
	writesSuppressed: number,
	recomputations: number,
	recomputationsPublished: number,
	runs: number,
	schedules: number,
	schedulesCoalesced: number,
	hostWrites: number,
	peakFanOut: number,
	wakes: { ProfileWakeData },
}

export type ProfileDrainData = {
	runs: number,
	seconds: number,
	cause: string?,
}

export type ProfileData = {
	schemaVersion: number,
	active: boolean,
	seconds: number,
	droppedRecords: number,
	totals: { [string]: number },
	nodes: { ProfileNodeData },
	drains: { ProfileDrainData },
}

export type Reactor = {
	queue: { Node },
	count: number,
	cursor: number,
	batching: boolean,
	errors: { string }?,
	abandoned: boolean,
}

export type Versioned<T> = ReadOnlyValue<T> & { read version: number? }

export type NodeUse = <T>(Versioned<T>) -> T

export type Node = {
	read peek: (<S>(Cache<S>) -> S)?,
	kind: number?,
	[number]: Node,
	version: number,
	value: unknown,
	first: Node?,
	refresh: ((Node) -> ())?,
	body: (use: NodeUse) -> ...unknown,
	initial: (() -> unknown)?,
	activity: { active: boolean, value: Value<boolean>? }?,
	equals: unknown,
	state: number,
	run: ((Node, ...Frame) -> ())?,
	runIn: ((Node, Frame) -> ())?,
	effect: ((use: Use, consumer: Node?) -> ())?,
	listener: ((unknown, ...Node) -> ())?,
	listenerGroup: boolean?,
	groupReactor: (Reactor | false)?,
	subject: {},
	transform: ((unknown) -> unknown)?,
	written: unknown,
	queued: boolean?,
	reactor: Reactor,
	coalescing: number?,
	coalesced: Node?,
	group: boolean?,
	source: Node?,
	fastKey: string,
	fastNext: Node?,
	write: (({}, string, unknown) -> ())?,
	liveRead: (({}, string) -> unknown)?,
	unwritten: unknown,
	cellWrite: ((({}, string, unknown) -> ()) | false)?,
	mappedWrite: (({}, string, unknown) -> ())?,
	invalidate: ((Node) -> ())?,
	onStale: (() -> ())?,
	cutoff: ((Node) -> ())?,
	drop: ((Node) -> ())?,
	owner: Owner?,
	ver1: number,
	vers: { number },
	links: { Node }?,
	inherited: Owner?,
	child: Owner?,
}

export type Frame = { consumer: Node, order: number, reads: number }

export type Mapping = { source: Node & ReadOnlyValue<unknown>, transform: (unknown) -> unknown }

export type InspectOptions = {
	maxOwners: number?,
	maxNodes: number?,
}

export type InspectOwnerReport = {
	id: number,
	label: string?,
	holding: number,
	disposed: boolean,
	owned: number,
	adopted: number,
	borrowed: number,
	watches: number,
	cleanups: number,
	children: { InspectOwnerReport },
	totalHolding: number,
	totalOwned: number,
	totalAdopted: number,
	totalBorrowed: number,
	totalWatches: number,
	totalCleanups: number,
	descendants: number,
	unclassified: number,
}

export type InspectNodeReport = {
	custody: string,
	label: string?,
	ownerId: number?,
	ownerLabel: string?,
	because: string,
}

export type InspectReport = {
	active: boolean,
	mounts: { InspectOwnerReport },
	detached: { InspectOwnerReport },
	outstandingMounts: number,

	trackedNodes: number,
	pending: number,
	droppedOwners: number,
	droppedNodes: number,
}

export type InspectData = {
	schemaVersion: number,
	active: boolean,
	outstandingMounts: number,
	trackedNodes: number,
	pending: number,
	droppedOwners: number,
	droppedNodes: number,
	mounts: { InspectOwnerReport },
	detached: { InspectOwnerReport },
}

export type GeometrySize = { width: number, height: number }
export type GeometryInsets = { left: number?, top: number?, right: number?, bottom: number? }
export type GeometryAnchor = { x: number, y: number }
export type GeometryFrame = { left: number, top: number, right: number, bottom: number, width: number, height: number }
export type GeometryBounds = { left: number, top: number, right: number, bottom: number }
export type GeometryFitOptions = { min: GeometrySize?, max: GeometrySize?, anchor: GeometryAnchor? }
export type GeometryClearOptions<R> = { within: unknown?, reserved: { R }? }

export type HostNode = typeof((function(value: unknown)
	if type(value) == "table" or type(value) == "userdata" then
		return value
	end
	error "a host node must be a table or userdata"
end)(nil))

export type Plain = typeof((function(value: unknown)
	if type(value) == "table" or type(value) == "function" then
		error "a plain value is neither a table nor a function"
	end
	return value
end)(nil))

export type EventKey = {
	composeKey: "event",
	name: string,
}

export type PropertyKey = {
	composeKey: "property",
	name: string,
}

export type GroupKey = {
	composeKey: "group",
	names: { string },
}

export type StaticValue = {
	composeValue: "static",
	value: unknown,
}

export type PropFunction = (use: Use) -> ...unknown

export type PropMarker = { names: { string }? }

export type PropValue = StaticValue | ReadOnlyValue<unknown> | PropFunction | Plain

export type PropKey = string | number | PropMarker

export type PropTable = { [PropKey]: PropValue }

export type Unsubscribe = () -> ()

export type KeyKind = "property" | "event"

export type Renderer = {
	createNode: (kind: string) -> HostNode,
	setProperty: (node: HostNode, key: string, value: unknown) -> (),
	clearProperty: (node: HostNode, key: string) -> (),

	setAttribute: ((node: HostNode, name: string, value: unknown) -> (boolean, string?))?,

	insertChild: (parent: HostNode, child: HostNode, position: number?) -> (),

	moveChild: ((parent: HostNode, child: HostNode, position: number) -> ())?,

	removeChild: (parent: HostNode, child: HostNode) -> (),

	destroyNode: (node: HostNode) -> (),
}

export type Events = {
	connectEvent: <Args...>(node: HostNode, event: string, handler: (Args...) -> ()) -> Unsubscribe,
	attachEvent: (<Args...>(node: HostNode, event: string, handler: (Args...) -> ()) -> unknown)?,
	detachEvent: ((connection: unknown) -> ())?,

	classifyKey: ((node: HostNode, key: string) -> KeyKind)?,
}

export type Observation = {
	readProperty: (node: HostNode, key: string) -> unknown,
	observeProperty: (node: HostNode, key: string, listener: () -> ()) -> Unsubscribe,
	readStyledProperty: ((node: HostNode, key: string) -> unknown)?,
	observeStyledProperty: ((node: HostNode, key: string, listener: () -> ()) -> Unsubscribe)?,
}

export type Naming = {

	setName: (node: HostNode, label: string) -> (),
}

export type Frames = {
	onFrame: (listener: (delta: number) -> ()) -> Unsubscribe,
	now: () -> number,
	onPhase: ((phase: string, listener: (delta: number) -> (), priority: number?) -> Unsubscribe)?,
}

export type Host = {
	name: string,
	render: Renderer,
	events: Events?,
	observation: Observation?,
	frames: Frames?,
	reducedMotion: (ReadOnlyValue<boolean> | Body<boolean>)?,
	naming: Naming?,
	describeNode: ((node: HostNode) -> string)?,
	typeNameOf: ((value: unknown) -> string)?,
}

export type MountPoint = {
	parent: HostNode,
	insert: (node: HostNode, at: number?) -> (),
	moveTo: (node: HostNode, at: number) -> (),

	ordersChildren: boolean,
	remove: (node: HostNode) -> (),
	count: () -> number,
	host: Host,
}

export type Directive = (MountPoint) -> ()

export type Child = HostNode | Directive

return {}
