--!strict

local codecsModule: typeof(require "@self/codecs")? = nil
local cleanupModule: typeof(require "@self/cleanup")? = nil
local viewportModule: typeof(require "@self/viewport")? = nil
local inputModule: typeof(require "@self/input")? = nil

local Compose = require "./core"
local Engine = require "@self/engine"
local buildHost = require "@self/host"

local readAnyMember = Engine.readMember

export type Codecs = Engine.Codecs
export type CodecSource = Engine.Source
export type Engine = Engine.Engine
export type Signal<A... = ...unknown> = Engine.Signal<A...>
export type Connection = Engine.Connection
export type Viewport = Engine.Viewport
export type ViewportOptions = Engine.ViewportOptions
export type PreferredInputClass = Engine.PreferredInputClass
export type PreferredInputSpec = Engine.PreferredInputSpec

local sharedHost: Compose.Host? = nil

local function createHost(engine: Engine.Engine?): Compose.Host
	if engine ~= nil then
		local host = buildHost(engine)
		return host
	end

	local existing = sharedHost
	if existing ~= nil then
		return existing
	end
	local ambient = Engine.ambient()
	local host = buildHost(ambient)
	sharedHost = host
	return host
end

export type RuntimeOptions = { reducedMotion: (boolean | Compose.ReducedMotion)?, guiService: unknown? }

local function createRuntime(engine: Engine.Engine?, options: RuntimeOptions?): Compose.Runtime
	local wanted = if options ~= nil then options.reducedMotion else nil
	if wanted == nil or wanted == false then
		return Compose.createRuntime(createHost(engine))
	end
	local loaded = inputModule or require "@self/input"
	inputModule = loaded
	return loaded.createRuntime(createHost(engine), wanted, if options ~= nil then options.guiService else nil, engine)
end

local function designEnvironment(options: {
	values: typeof(Engine.designEnvironment(readAnyMember).values),
	service: (string) -> unknown,
	read: ((unknown, string) -> unknown)?,
}?): typeof(Engine.designEnvironment(readAnyMember))
	if options then
		local read = options.read or readAnyMember
		return {
			read = read,
			values = options.values,
			service = options.service,
			descendants = Engine.descendants,
			invoke = function(object: unknown, method: string, ...: unknown): ...unknown
				return Engine.invoke(read, object, method, ...)
			end,
		}
	end
	return Engine.designEnvironment(readAnyMember)
end

local function codecs(engine: CodecSource?): Codecs
	local loaded = codecsModule or require "@self/codecs"
	codecsModule = loaded
	return loaded.create(if engine ~= nil then engine else Engine.ambient())
end

local function animatableTypes(engine: Engine.Engine?): { string }
	local supplied = codecs(engine)
	local names: { string } = {}
	local function include(name: string, codec: unknown)
		if codec ~= nil then
			table.insert(names, name)
		end
	end
	include("CFrame", supplied.CFrame)
	include("Color3", supplied.Color3)
	include("UDim", supplied.UDim)
	include("UDim2", supplied.UDim2)
	include("Vector2", supplied.Vector2)
	include("Vector3", supplied.Vector3)
	return names
end

local function cleanup(value: unknown): Compose.Dispose
	local loaded = cleanupModule or require "@self/cleanup"
	cleanupModule = loaded
	return loaded.cleanup(value)
end

local function createCleanup(typeName: ((value: unknown) -> string)?): (value: unknown) -> Compose.Dispose
	local loaded = cleanupModule or require "@self/cleanup"
	cleanupModule = loaded
	return loaded.createCleanup(typeName)
end

local function createViewport(
	camera: unknown,
	engine: Engine.Engine?,
	options: Engine.ViewportOptions?
): (Compose.ReadOnlyValue<Engine.Viewport>, Compose.ReadOnlyValue<boolean>)
	local loaded = viewportModule or require "@self/viewport"
	viewportModule = loaded
	return loaded.createViewport(camera, engine, options)
end

local function usableViewportSize(size: Engine.Vector2?, minimum: number?): boolean
	local loaded = viewportModule or require "@self/viewport"
	viewportModule = loaded
	return loaded.usableViewportSize(size, minimum)
end

local function preferredInput(inputService: unknown, engine: Engine.Engine?): Compose.Value<Engine.PreferredInputClass>
	local loaded = inputModule or require "@self/input"
	inputModule = loaded
	return loaded.preferredInput(inputService, engine)
end

local function reducedMotion(guiService: unknown, engine: Engine.Engine?): Compose.Value<boolean>
	local loaded = inputModule or require "@self/input"
	inputModule = loaded
	return loaded.reducedMotion(guiService, engine)
end

local function preferredInputSpec(value: unknown): Engine.PreferredInputSpec
	local loaded = inputModule or require "@self/input"
	inputModule = loaded
	return loaded.preferredInputSpec(value)
end

local function __resetForTests()
	sharedHost = nil
end

return {
	createHost = createHost,
	createRuntime = createRuntime,
	designEnvironment = designEnvironment,
	codecs = codecs,
	animatableTypes = animatableTypes,
	cleanup = cleanup,
	createCleanup = createCleanup,
	createViewport = createViewport,
	usableViewportSize = usableViewportSize,
	preferredInput = preferredInput,
	reducedMotion = reducedMotion,
	preferredInputSpec = preferredInputSpec,
	__resetForTests = __resetForTests,
}
