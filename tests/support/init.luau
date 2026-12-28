--!strict
local Test = require "./harness"
local Compose = require "../src/core"
local RobloxEmulator = require "../test-scene/roblox"
local TestScene = require "../test-scene"
local VerifyRoblox = require "@verify/src/roblox"
local Records = require "../tools/lib/records"
local ReactiveNodes = require "../src/core/reactive/node"
local Dynamic = require "../src/core/dynamic"

export type Instance = VerifyRoblox.Instance
export type Emulator = RobloxEmulator.Emulator<Instance, VerifyRoblox.Environment>
export type World = {
	host: TestScene.TestScene,
	runtime: Compose.Runtime,
	create: (kind: string) -> Compose.Constructor,
	root: Compose.Node,
	settle: () -> (),
	batch: <T...>(body: () -> T...) -> T...,
	pending: () -> number,
}

local function world(options: TestScene.Options?): World
	Compose.__resetForTests()
	local host = TestScene.create(options)
	local runtime = Compose.createRuntime(host.adapter)
	return {
		host = host,
		runtime = runtime,
		create = runtime.create,
		root = host.root,
		settle = function()
			runtime:settle()
		end,
		batch = function<T...>(body: () -> T...): T...
			return runtime:batch(body)
		end,
		pending = function(): number
			return runtime:pending()
		end,
	}
end

local function idsOf(world: World, parent: Compose.Node): { string }
	local names: { string } = {}
	for _, child in world.host.childrenOf(parent) do
		table.insert(names, tostring(world.host.propertyOf(child, "Id")))
	end
	return names
end

local function nodesByKey(world: World, parent: Compose.Node): { [string]: Compose.Node }
	local map: { [string]: Compose.Node } = {}
	for _, child in world.host.childrenOf(parent) do
		map[tostring(world.host.propertyOf(child, "Id"))] = child
	end
	return map
end

local function worldWithOwner(own: (() -> ()) -> ())
	local scene = world()
	local owner = Compose.createOwner(scene.runtime.reactor)
	own(function()
		Compose.owner.dispose(owner)
	end)
	return scene, owner
end

local function invalidCall(message: string, target: unknown, ...: unknown)
	local arguments = table.pack(...)
	Test.expect(function()
		Dynamic.invoke(target, table.unpack(arguments, 1, arguments.n))
	end):toThrow(message)
end

local function readOf<T>(cell: Compose.ReadOnlyValue<T>): (Compose.Use) -> T
	return function(use: Compose.Use): T
		return use(cell)
	end
end

local function recordCleanup(order: { string }, name: string)
	Compose.cleanup(function()
		table.insert(order, name)
	end)
end

local function stepFrames(scene: World, count: number?)
	for _ = 1, count or 1 do
		scene.host.step(1 / 60)
		scene.settle()
	end
end

local function owned<T>(body: () -> T): (T, Compose.Owner)
	local owner = Compose.createOwner()
	local result = Compose.withOwner(owner, body)
	return result, owner
end

local function emulator(options: VerifyRoblox.EnvironmentOptions?): Emulator
	local environment = VerifyRoblox.testEnvironment(options)
	return RobloxEmulator.create(environment, VerifyRoblox.environmentEngine(environment))
end

local function emulatedRuntime(): (Emulator, Compose.Runtime)
	Compose.__resetForTests()
	local host = emulator()
	return host, Compose.createRuntime(host.adapter)
end

local function node(value: unknown): Compose.Node
	assert(type(value) == "table" or type(value) == "userdata")
	return value
end

local function instance(value: unknown): Instance
	return VerifyRoblox.assertInstance(value)
end

local function weakValues<K, V>(values: { [K]: V })
	setmetatable(values, { __mode = "v" })
end

local function record(value: unknown): { [unknown]: unknown }
	local fields = Records.read(ReactiveNodes.asNode(value) or value)
	assert(fields ~= nil)
	return fields
end

local function fieldCount(value: { [unknown]: unknown }): number
	local count = 0
	for _ in value do
		count += 1
	end
	return count
end

local function numberValue(value: unknown, ...: unknown): number
	assert(type(value) == "number")
	return value
end

local function required<T>(value: T?): T
	assert(value ~= nil)
	return value
end

local function invokeMethod(object: unknown, name: string, ...: unknown): ...unknown
	return Dynamic.invoke(Dynamic.read(object, name), object, ...)
end

local function orderedStatus(): Compose.Value<Compose.OrderedCollectionStatus>
	return Compose.cell<<Compose.OrderedCollectionStatus>> {
		mode = "all",
		direction = "vertical",
		total = 0,
		retained = 0,
		first = 0,
		last = 0,
		firstRow = 0,
		lastRow = 0,
		rowCount = 0,
		extent = 0,
		following = false,
		measured = 0,
	}
end

local function spatialStatus(): Compose.Value<Compose.SpatialCollectionStatus>
	return Compose.cell<<Compose.SpatialCollectionStatus>> {
		total = 0,
		retained = 0,
		queried = 0,
		pending = 0,
		perTier = {},
		cells = 0,
	}
end

return {
	read = Dynamic.read,
	invoke = Dynamic.invoke,
	invokeMethod = invokeMethod,
	datatypes = VerifyRoblox.datatypes,
	numberValue = numberValue,
	required = required,
	weakValues = weakValues,
	record = record,
	fieldCount = fieldCount,
	node = node,
	instance = instance,
	emulatedRuntime = emulatedRuntime,
	emulator = emulator,
	readOf = readOf,
	recordCleanup = recordCleanup,
	stepFrames = stepFrames,
	idsOf = idsOf,
	nodesByKey = nodesByKey,
	worldWithOwner = worldWithOwner,
	invalidCall = invalidCall,
	world = world,
	owned = owned,
	orderedStatus = orderedStatus,
	spatialStatus = spatialStatus,
}
