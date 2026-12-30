--!strict
--!native

local Entries = require "./entries"
local Evaluation = require "../reactive/evaluation"
local Listeners = require "../reactive/listeners"
local Reactor = require "../reactive/reactor"
local Dynamic = Evaluation.dynamic
local raiseAll = Entries.raiseAll
local link = Entries.link
local own = Entries.own
local reactorOf = Entries.reactorOf
local holdSubject = Entries.holdSubject
local disposeOwner = Entries.dispose
local size = Entries.size
local DISPOSED = Entries.DISPOSED
local releaseReactive = Evaluation.nodes.releaseReactive

local inspecting = Evaluation.inspecting

local inspectModule: typeof(require "./inspect")? = nil

local function inspector(): typeof(require "./inspect")
	local loaded = inspectModule or require "./inspect"
	inspectModule = loaded
	return loaded
end

type Dispose = Evaluation.Dispose

export type Boundary = {
	report: (failure: unknown) -> (),
}

export type Owner = Evaluation.Owner

export type Entry = Owner

local currentOwner: () -> Owner? = function(): Owner?
	return nil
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

local function runScopeOf(consumer: Evaluation.Node): RunScope?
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

local function listenPropHeld(
	owner: Owner,
	producer: Evaluation.Node,
	write: (subject: {}, key: string, value: unknown) -> (),
	subject: {},
	key: string
): Evaluation.Node
	if inspecting.active then
		inspector().watch(owner)
	end
	local edge = Listeners.listenProp(reactorOf(owner), producer, write, subject, key)
	holdSubject(owner, releaseReactive, edge)
	return edge
end

local function listenMappedHeld(
	owner: Owner,
	producer: Evaluation.Node,
	write: (subject: {}, key: string, value: unknown) -> (),
	liveRead: ((subject: {}, key: string) -> unknown)?,
	subject: {},
	key: string,
	transform: (unknown) -> unknown,
	unwritten: unknown
): Evaluation.Node
	if inspecting.active then
		inspector().watch(owner)
	end
	local edge = Listeners.listenMapped(reactorOf(owner), producer, write, liveRead, subject, key, transform, unwritten)
	holdSubject(owner, releaseReactive, edge)
	return edge
end

local watchingModule: typeof(require "./watching")? = nil

local function watching(): typeof(require "./watching")
	local loaded = watchingModule or require "./watching"
	watchingModule = loaded
	return loaded
end

local function watch(owner: Owner, body: (use: Evaluation.Use) -> (), label: string?, after: Dispose?): Dispose
	return watching().watch(owner, body, label, after)
end

local function watchStatic<T>(
	owner: Owner,
	producer: Evaluation.ReadOnlyValue<T>,
	body: (value: T) -> (),
	after: Dispose?
): Dispose
	return watching().watchStatic(owner, producer, body, after)
end

local function watchTerminal(owner: Owner, body: (use: Evaluation.Use) -> (), after: Dispose?): Dispose
	return watching().watchTerminal(owner, body, after)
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
	watching = watching,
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
