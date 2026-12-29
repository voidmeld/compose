--!strict

local Compose = require "../../src/core"
local TestScene = require "../../test-scene"
local Test = require "../harness"
local Support = require "../support"

export type Row = { id: string, label: string }

local function runProtected(cleanup: () -> (), ok: boolean, err: unknown)
	cleanup()
	if not ok then
		error(err, 0)
	end
end

local function withDomain(body: (Compose.Reactor, Compose.Owner) -> ())
	local reactor = Compose.reactor.create()
	local owner = Compose.createOwner(reactor)
	local ok, err: unknown = pcall(body, reactor, owner)
	runProtected(function()
		Compose.owner.dispose(owner)
	end, ok, err)
end

local function withOwner(body: (Compose.Owner) -> ())
	local owner = Compose.createOwner()
	local ok, err: unknown = pcall(function()
		Compose.withOwner(owner, function()
			body(owner)
		end)
	end)
	runProtected(function()
		Compose.owner.dispose(owner)
	end, ok, err)
end

local function withMount(
	build: (Support.World) -> Compose.Node,
	body: (Support.World, Compose.Node, () -> ()) -> (),
	options: TestScene.Options?
)
	local world = Support.world(options)
	local open = true
	local dispose, root = world.runtime.mount(function()
		return build(world)
	end, world.root)
	local function close()
		open = false
		dispose()
	end
	local ok, err: unknown = pcall(body, world, root, close)
	runProtected(function()
		if open then
			dispose()
		end
	end, ok, err)
end

local function expectClean(world: Support.World)
	Test.expect({ world.host.leaked(), world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual {
		{ "Root#1" },
		0,
		0,
	}
end

local function expectDiag(body: () -> (), code: string, summaryFragment: string?): Compose.Diagnostic
	local ok, err: unknown = pcall(body)
	Test.expect(ok):toBe(false)
	local parsed = assert(Compose.parseDiagnostic(tostring(err)), tostring(err))
	Test.expect(parsed.code):toBe(code)
	if summaryFragment ~= nil then
		Test.expect(parsed.summary):toContain(summaryFragment)
	end
	return parsed
end

local function cells<T>(values: { T }): { Compose.Value<T> }
	local out: { Compose.Value<T> } = {}
	for index, value in values do
		out[index] = Compose.cell(value)
	end
	return out
end

local function rows(count: number, prefix: string?): { Row }
	local tag = prefix or "r"
	local out: { Row } = {}
	for index = 1, count do
		out[index] = { id = tag .. index, label = "row " .. index }
	end
	return out
end

local function idOf(row: Row): string
	return row.id
end

local function resume(co: thread)
	local ok, failure = coroutine.resume(co)
	assert(ok, tostring(failure))
end

local function ownedDomain(own: (() -> ()) -> (), reactor: Compose.Reactor?): (Compose.Reactor, Compose.Owner)
	local active = reactor or Compose.reactor.create()
	local owner = Compose.createOwner(active)
	own(function()
		Compose.owner.dispose(owner)
	end)
	return active, owner
end

local function track<T>(owner: Compose.Owner, read: (Compose.Use) -> T, terminal: boolean?): ({ T }, Compose.Dispose)
	local seen: { T } = {}
	local watch = if terminal then Compose.owner.watchTerminal else Compose.owner.watch
	return seen, watch(owner, function(use)
		table.insert(seen, read(use))
	end)
end

local function listen<T>(owner: Compose.Owner, source: Compose.ReadOnlyValue<T>): ({ T }, Compose.Dispose)
	local seen: { T } = {}
	return seen, Compose.owner.watchStatic(owner, source, function(value)
		table.insert(seen, value)
	end)
end

local function scaled(source: Compose.ReadOnlyValue<number>, factor: number, offset: number?): Compose.Value<number>
	return Compose.formula(function(use)
		return use(source) * factor + (offset or 0)
	end)
end

local function commit<T>(reactor: Compose.Reactor, target: Compose.Value<T>, value: T)
	target:set(value)
	Compose.reactor.settle(reactor)
end

local function expectAfter<T, S>(reactor: Compose.Reactor, target: Compose.Value<T>, value: T, seen: S, expected: S)
	commit(reactor, target, value)
	Test.expect(seen):toEqual(expected)
end

local function domainIt(name: string, body: (Compose.Reactor, Compose.Owner, (() -> ()) -> ()) -> ())
	Test.it(name, function(own)
		Support.world()
		local reactor, owner = ownedDomain(own)
		body(reactor, owner, own)
	end)
end

local function mountKind(world: Support.World, kind: string, props: Compose.Props?): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create(kind)(props or {})
	end, world.root)
end

local function mountNode(world: Support.World, own: (() -> ()) -> (), kind: string, props: Compose.Props): Compose.Node
	local dispose, node = mountKind(world, kind, props)
	own(dispose)
	return node
end

local function publish<T>(world: Support.World, cell: Compose.Value<T>, value: T)
	cell:set(value)
	world.settle()
end

local function worldWith(kind: string, event: string?): (Support.World, Compose.Node)
	local world = Support.world()
	if event ~= nil then
		world.host.declareEvent(kind, event)
	end
	return world, world.host.makeNode(kind)
end

local function disposeIdle(world: Support.World, owner: Compose.Owner)
	Compose.owner.dispose(owner)
	Test.expect({ Support.listeners(world), world.host.liveSubscriptions() }):toEqual { 0, 0 }
end

local function variable<T>(value: T): ({ value: T }, (...unknown) -> T)
	local held = { value = value }
	return held, function(...: unknown): T
		return held.value
	end
end

local function churnGarbage(rounds: number?)
	for _ = 1, rounds or 200 do
		local garbage = table.create(4000)
		for index = 1, 4000 do
			garbage[index] = { index, index + 1 }
		end
	end
end

local function decorate(world: Support.World, owner: Compose.Owner, node: Compose.Node, props: Compose.Props)
	Compose.withOwner(owner, function()
		world.runtime.decorate(node, props)
	end)
end

local function created(world: Support.World, owner: Compose.Owner, props: Compose.Props, replacement: Compose.Props?)
	return Compose.withOwner(owner, function()
		local node = world.create "Frame"(props)
		if replacement ~= nil then
			world.runtime.decorate(node, replacement)
		end
		return node
	end)
end

return {
	decorate = decorate,
	created = created,
	mountKind = mountKind,
	worldWith = worldWith,
	variable = variable,
	disposeIdle = disposeIdle,
	churnGarbage = churnGarbage,
	ownedDomain = ownedDomain,
	track = track,
	listen = listen,
	scaled = scaled,
	commit = commit,
	expectAfter = expectAfter,
	domainIt = domainIt,
	mountNode = mountNode,
	withDomain = withDomain,
	withOwner = withOwner,
	withMount = withMount,
	expectClean = expectClean,
	expectDiag = expectDiag,
	cells = cells,
	rows = rows,
	idOf = idOf,
	resume = resume,
	publish = publish,
}
