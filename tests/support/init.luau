--!strict
local Test = require "./harness"
local Compose = require "../src/core"
local RobloxEmulator = require "../test-scene/roblox"
local TestScene = require "../test-scene"
local VerifyRoblox = require "@verify/src/roblox"
local Records = require "../tools/lib/records"
local ReactiveNodes = require("../src/core/reactive/evaluation").nodes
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

local function emulator(options: VerifyRoblox.EnvironmentOptions?): Emulator
	local environment = VerifyRoblox.testEnvironment(options)
	return RobloxEmulator.create(environment, VerifyRoblox.environmentEngine(environment))
end

local function record(value: unknown): { [unknown]: unknown }
	return assert(Records.read(ReactiveNodes.asNode(value) or value))
end

return {
	read = Dynamic.read,
	invoke = Dynamic.invoke,
	invokeMethod = function(object: unknown, name: string, ...: unknown): ...unknown
		return Dynamic.invoke(Dynamic.read(object, name), object, ...)
	end,
	datatypes = VerifyRoblox.datatypes,
	numberValue = function(value: unknown, ...: unknown): number
		assert(type(value) == "number")
		return value
	end,
	required = function<T>(value: T?): T
		assert(value ~= nil)
		return value
	end,
	weakValues = function<K, V>(values: { [K]: V })
		setmetatable(values, { __mode = "v" })
	end,
	record = record,
	fieldCount = function<K, V>(value: { [K]: V }): number
		local count = 0
		for _ in value do
			count += 1
		end
		return count
	end,
	node = function(value: unknown): Compose.Node
		assert(type(value) == "table" or type(value) == "userdata")
		return value
	end,
	instance = VerifyRoblox.assertInstance,
	emulator = emulator,
	emulatedRuntime = function(): (Emulator, Compose.Runtime)
		Compose.__resetForTests()
		local host = emulator()
		return host, Compose.createRuntime(host.adapter)
	end,
	readOf = function<T>(cell: Compose.ReadOnlyValue<T>): (Compose.Use) -> T
		return function(use: Compose.Use): T
			return use(cell)
		end
	end,
	recordCleanup = function(order: { string }, name: string)
		Compose.cleanup(function()
			table.insert(order, name)
		end)
	end,
	tally = function(): ({ count: number }, (...unknown) -> ())
		local total = { count = 0 }
		return total, function(...: unknown)
			total.count += 1
		end
	end,
	listeners = function(world: World): number
		return world.host.counts().frameListeners
	end,
	advance = function(world: World, dt: number, count: number)
		for _ = 1, count do
			world.host.step(dt)
		end
	end,
	stepSeconds = function(scene: World, seconds: number)
		for _ = 1, math.round(seconds * 60) do
			scene.host.step(1 / 60)
		end
		scene.settle()
	end,
	stepFrames = function(scene: World, count: number?)
		for _ = 1, count or 1 do
			scene.host.step(1 / 60)
			scene.settle()
		end
	end,
	idsOf = function(scene: World, parent: Compose.Node): { string }
		local names: { string } = {}
		for _, child in scene.host.childrenOf(parent) do
			table.insert(names, tostring(scene.host.propertyOf(child, "Id")))
		end
		return names
	end,
	nodesByKey = function(scene: World, parent: Compose.Node): { [string]: Compose.Node }
		local map: { [string]: Compose.Node } = {}
		for _, child in scene.host.childrenOf(parent) do
			map[tostring(scene.host.propertyOf(child, "Id"))] = child
		end
		return map
	end,
	worldWithOwner = function(own: (() -> ()) -> ())
		local scene = world()
		local owner = Compose.createOwner(scene.runtime.reactor)
		own(function()
			Compose.owner.dispose(owner)
		end)
		return scene, owner
	end,
	invalidCall = function(message: string, target: unknown, ...: unknown)
		local arguments = table.pack(...)
		Test.expect(function()
			Dynamic.invoke(target, table.unpack(arguments, 1, arguments.n))
		end):toThrow(message)
	end,
	world = world,
	owned = function<T>(body: () -> T): (T, Compose.Owner)
		local owner = Compose.createOwner()
		return Compose.withOwner(owner, body), owner
	end,
	orderedStatus = function(): Compose.Value<Compose.OrderedCollectionStatus>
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
	end,
	spatialStatus = function(): Compose.Value<Compose.SpatialCollectionStatus>
		return Compose.cell<<Compose.SpatialCollectionStatus>> {
			total = 0,
			retained = 0,
			queried = 0,
			pending = 0,
			perTier = {},
			cells = 0,
		}
	end,
}
