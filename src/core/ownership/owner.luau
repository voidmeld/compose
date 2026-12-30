--!strict
--!native

local Types = require "../reactive/types"
local Nodes = require "./nodes"
local Reactor = require "../reactive/reactor"
local watchModule = require "../reactive/watch"
local Graph = require "../reactive/graph"
local Dynamic = require "../dynamic"
local Entries = require "./entries"
local raiseAll = Entries.raiseAll
local link = Entries.link
local unlink = Entries.unlink
local holdSubject = Entries.holdSubject
local releaseEntry = Entries.releaseEntry
local disposeOwner = Entries.dispose
local size = Entries.size
local DISPOSED = Entries.DISPOSED
local releaseReactive = watchModule.releaseReactive

local inspecting = Nodes.inspecting

local inspectModule: typeof(require "./inspect")? = nil

local function inspector(): typeof(require "./inspect")
	local loaded = inspectModule or require "./inspect"
	inspectModule = loaded
	return loaded
end

type Dispose = Types.Dispose

export type Boundary = {
	report: (failure: unknown) -> (),
}

export type Owner = Types.Owner

export type Entry = Owner

local currentOwner: () -> Owner? = function(): Owner?
	return nil
end

local detached: Reactor.Reactor? = nil

local function noop() end

local function reactorOf(owner: Owner): Reactor.Reactor
	local current: Owner? = owner
	while current ~= nil do
		local reactor = current.reactor
		if reactor ~= nil then
			return reactor
		end
		current = current.parent
	end
	local fallback = detached or Reactor.create()
	detached = fallback
	return fallback
end

local function isOwner(candidate: unknown): boolean
	if type(candidate) ~= "table" then
		return false
	end
	return Dynamic.read(candidate, "release") == nil
		and (
			Dynamic.read(candidate, "reactor") ~= nil
			or Dynamic.read(candidate, "parent") ~= nil
			or Dynamic.read(candidate, "nodeToken") ~= nil
		)
end

export type RunScope = { child: Owner?, inherited: Owner? }

local function installCurrentOwner(current: () -> Owner?)
	currentOwner = current
end

local function runScopeOf(consumer: Types.Node): RunScope?
	if consumer.inherited ~= nil then
		return consumer
	end
	return nil
end

local function createOwner(inherited: Reactor.Reactor?, parent: Owner?): Owner
	return {
		parent = parent or currentOwner(),
		reactor = inherited or Reactor.create(),
		head = nil,
		nodeToken = nil,
	}
end

local function own(owner: Owner, dispose: Dispose, after: Dispose?): Dispose
	if owner.nodeToken == DISPOSED then
		dispose()
		if after ~= nil then
			after()
		end
		return noop
	end
	local entry = link(owner, dispose, after)
	return function()
		if owner.nodeToken == DISPOSED or entry.release == nil then
			return
		end
		unlink(owner, entry)
		if entry.after == nil then
			local target = entry.release
			entry.release = nil
			if target ~= nil then
				target()
			end
			return
		end
		local failures: { unknown } = {}
		releaseEntry(entry, failures)
		raiseAll(failures)
	end
end

local function adopt(owner: Owner, dispose: Dispose)
	if owner.nodeToken == DISPOSED then
		dispose()
		return
	end
	link(owner, dispose, nil)
end

local function checkpoint(owner: Owner): Entry?
	return owner.head
end

local function isDisposed(owner: Owner): boolean
	return owner.nodeToken == DISPOSED
end

local function guardWith(owner: Owner, boundary: Boundary)
	owner.boundary = boundary
end

local function createChild(owner: Owner): Owner
	local child: Owner = {
		nil,
		nil,
		parent = owner,
		previous = nil,
		following = nil,
		nodeToken = nil,
	}
	if owner.nodeToken == DISPOSED then
		disposeOwner(child)
	else
		Entries.attach(owner, child)
	end
	if inspecting.active then
		inspector().child(owner, child)
	end
	local boundary = owner.boundary
	if boundary ~= nil then
		child.boundary = boundary
	end
	return child
end

local function startWatch<A, B>(
	owner: Owner,
	factory: (reactor: Reactor.Reactor, first: A, second: B) -> Dispose,
	first: A,
	second: B,
	after: Dispose?
): Dispose
	if after == nil then
		return own(owner, factory(reactorOf(owner), first, second))
	end
	local ok, dispose = pcall(factory, reactorOf(owner), first, second)
	if not ok then
		after()
		error(dispose, 0)
	end
	return own(owner, dispose, after)
end

local function guarded(boundary: Boundary?, body: (Types.Use) -> ()): (Types.Use) -> ()
	if boundary == nil then
		return body
	end
	return function(use: Types.Use)
		local ok, failure: unknown = pcall(body, use)
		if not ok then
			boundary.report(failure)
		end
	end
end

local function watchStatic<T>(
	owner: Owner,
	producer: Types.ReadOnlyValue<T>,
	body: (value: T) -> (),
	after: Dispose?
): Dispose
	if inspecting.active then
		inspector().watch(owner)
	end
	local boundary = owner.boundary
	if boundary == nil then
		return startWatch(owner, watchModule.watchStatic, producer, body, after)
	end
	return startWatch(
		owner,
		watchModule.watchGuarded,
		guarded(boundary, function(use: Types.Use)
			body(use(producer))
		end),
		nil,
		after
	)
end

local function listenPropHeld(
	owner: Owner,
	producer: Types.Node,
	write: (subject: {}, key: string, value: unknown) -> (),
	subject: {},
	key: string
): Types.Node
	if inspecting.active then
		inspector().watch(owner)
	end
	local edge = Graph.listenProp(reactorOf(owner), producer, write, subject, key)
	holdSubject(owner, releaseReactive, edge)
	return edge
end

local function listenMappedHeld(
	owner: Owner,
	producer: Types.Node,
	write: (subject: {}, key: string, value: unknown) -> (),
	liveRead: ((subject: {}, key: string) -> unknown)?,
	subject: {},
	key: string,
	transform: (unknown) -> unknown,
	unwritten: unknown
): Types.Node
	if inspecting.active then
		inspector().watch(owner)
	end
	local edge = Graph.listenMapped(reactorOf(owner), producer, write, liveRead, subject, key, transform, unwritten)
	holdSubject(owner, releaseReactive, edge)
	return edge
end

local function propEffectHeld(
	owner: Owner,
	source: (use: Types.Use) -> ...unknown,
	write: (subject: {}, key: string, value: unknown) -> (),
	liveRead: ((subject: {}, key: string) -> unknown)?,
	subject: {},
	key: string,
	unwritten: unknown
): Types.Node?
	if inspecting.active then
		inspector().watch(owner)
	end
	local node = watchModule.propEffectNode(reactorOf(owner), source, write, liveRead, subject, key, unwritten)
	if node == nil then
		return nil
	end
	holdSubject(owner, releaseReactive, node)
	return node
end

local function effectHeld(owner: Owner, body: (use: Types.Use) -> ()): Types.Node?
	if inspecting.active then
		inspector().watch(owner)
	end
	local boundary = owner.boundary
	local run = guarded(boundary, body)
	local node = watchModule.terminalNode(reactorOf(owner), run, boundary ~= nil)
	if node.effect == nil then
		return nil
	end
	holdSubject(owner, releaseReactive, node)
	return node
end

local function watchTerminal(owner: Owner, body: (use: Types.Use) -> (), after: Dispose?): Dispose
	if inspecting.active then
		inspector().watch(owner)
	end
	return startWatch(owner, watchModule.watchTerminal, guarded(owner.boundary, body), nil, after)
end

local function releaseScope(node: Types.Node)
	local child = node.child
	if child ~= nil then
		node.child = nil
		disposeOwner(child)
	end
end

watchModule.installScope(releaseScope, releaseScope)

local function watch(owner: Owner, body: (use: Types.Use) -> (), label: string?, after: Dispose?): Dispose
	if inspecting.active then
		inspector().watch(owner)
	end
	local boundary = owner.boundary
	local run = guarded(boundary, body)
	if after == nil then
		return own(owner, watchModule.watchScoped(reactorOf(owner), run, label, owner, boundary ~= nil))
	end
	local ok, dispose = pcall(watchModule.watchScoped, reactorOf(owner), run, label, owner, boundary ~= nil)
	if not ok then
		after()
		error(dispose, 0)
	end
	return own(owner, dispose, after)
end

local function disposer(owner: Owner): Dispose
	return function()
		disposeOwner(owner)
	end
end

local function scopeOwner(record: RunScope): Owner
	local child = record.child
	if child then
		return child
	end
	local created = createChild(assert(record.inherited))
	record.child = created
	return created
end

local roots = createOwner()

local function holdRoot(dispose: Dispose): Dispose
	return own(roots, dispose)
end

local function rootSize(): number
	return size(roots)
end

local function disposeRoots()
	disposeOwner(roots)
	roots = createOwner()
end

return {
	createOwner = createOwner,
	holdRoot = holdRoot,
	rootSize = rootSize,
	disposeRoots = disposeRoots,
	reactorOf = reactorOf,
	isOwner = isOwner,
	raiseAll = raiseAll,
	installCurrentOwner = installCurrentOwner,
	runScopeOf = runScopeOf,
	scopeOwner = scopeOwner,
	disposer = disposer,
	api = {
		own = own,
		adopt = adopt,
		watch = watch,
		watchStatic = watchStatic,
		watchTerminal = watchTerminal,
		createChild = createChild,
		dispose = disposeOwner,
		isDisposed = isDisposed,
		size = size,
		checkpoint = checkpoint,
		rollbackTo = Entries.rollbackTo,
		guardWith = guardWith,
	},
	own = own,
	adopt = adopt,
	holdSubject = holdSubject,
	unholdSubject = Entries.unholdSubject,
	listenPropHeld = listenPropHeld,
	listenMappedHeld = listenMappedHeld,
	propEffectHeld = propEffectHeld,
	effectHeld = effectHeld,
	heldCount = Entries.heldCount,
	rollbackHeld = Entries.rollbackHeld,
	watch = watch,
	watchStatic = watchStatic,
	watchTerminal = watchTerminal,
	createChild = createChild,
	dispose = disposeOwner,
	isDisposed = isDisposed,
	size = size,
	rollbackTo = Entries.rollbackTo,
	guardWith = guardWith,
}
