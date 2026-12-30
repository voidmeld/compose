--!strict

local codecsModule: typeof(require "@self/codecs")? = nil
local cleanupModule: typeof(require "@self/cleanup")? = nil
local viewportModule: typeof(require "@self/viewport")? = nil
local inputModule: typeof(require "@self/input")? = nil

local Compose = require "./core"
local Engine = require "@self/engine"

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

local function connectSignal<Args...>(signal: Engine.Signal<Args...>, handler: (Args...) -> ()): Compose.Unsubscribe
	local connection = signal:Connect(handler)
	local disconnected = false
	return function()
		if not disconnected then
			disconnected = true
			connection:Disconnect()
		end
	end
end

local function connectNative<Args...>(signal: unknown, handler: (Args...) -> ()): Compose.Unsubscribe
	local connection = Engine.invoke(readAnyMember, signal, "Connect", handler)
	local disconnected = false
	return function()
		if not disconnected then
			disconnected = true
			Engine.invoke(readAnyMember, connection, "Disconnect")
		end
	end
end

type Node = Compose.Node

local function buildHost(engine: Engine.Engine): Compose.Host
	local readMember: (unknown, string) -> unknown = engine.readProperty or readAnyMember
	local writeMember: (unknown, string, unknown) -> () = engine.writeProperty or Engine.writeMember

	local classified: { [string]: { [string]: Compose.KeyKind } } = {}

	local function readClassName(node: Node): string
		local name = readMember(node, "ClassName")
		assert(type(name) == "string")
		return name
	end

	local function hasConnectMethod(value: unknown): boolean
		return type(readAnyMember(value, "Connect")) == "function"
	end

	local function classNameOf(node: Node): string
		local ok, name = pcall(readClassName, node)
		if ok and type(name) == "string" then
			return name
		end
		return "<unknown class>"
	end

	local loadedExtras: typeof((require "@self/host-extras")(engine, readMember, writeMember))? = nil
	local function extras(): typeof((require "@self/host-extras")(engine, readMember, writeMember))
		local loaded = loadedExtras or (require "@self/host-extras")(engine, readMember, writeMember)
		loadedExtras = loaded
		return loaded
	end

	local function writeAttribute(node: Node, name: string, value: unknown): boolean
		Engine.invoke(readMember, node, "SetAttribute", name, value)
		return true
	end

	local function setAttribute(node: Node, name: string, value: unknown): (boolean, string?)
		local ok, result = pcall(writeAttribute, node, name, value)
		if ok then
			return true, nil
		end
		return false, tostring(result)
	end

	local function clearProperty(node: Node, key: string)
		extras().clearProperty(node, key)
	end

	local function insertChild(parent: Node, child: Node, _position: number?)
		local ok, failure = pcall(writeMember, child, "Parent", parent)
		if ok then
			return
		end
		extras().refuseInsert(parent, child, failure)
	end

	local function removeChild(parent: Node, child: Node)
		if readMember(child, "Parent") == parent then
			writeMember(child, "Parent", nil)
		end
	end

	local function signalOf(node: Node, event: string): unknown
		local read, found = pcall(readMember, node, event)
		local signal = (if read then found else nil)
		local inspected, connected = pcall(hasConnectMethod, signal)
		if signal == nil or not inspected or not connected then
			extras().refuseEvent(node, event)
		end

		return signal
	end

	local function connectEvent<Args...>(node: Node, event: string, handler: (Args...) -> ()): Compose.Unsubscribe
		return connectNative(signalOf(node, event), handler)
	end

	local function attachEvent<Args...>(node: Node, event: string, handler: (Args...) -> ()): unknown
		return (Engine.invoke(readAnyMember, signalOf(node, event), "Connect", handler))
	end

	local function detachEvent(connection: unknown)
		Engine.invoke(readAnyMember, connection, "Disconnect")
	end

	local function classifyKey(node: Node, key: string): Compose.KeyKind
		local class = classNameOf(node)
		local byKey = classified[class]
		if byKey ~= nil then
			local known: Compose.KeyKind? = byKey[key]
			if known ~= nil then
				return known
			end
		end

		local kind: Compose.KeyKind = "property"
		local ok, value = pcall(readMember, node, key)
		if ok and value ~= nil then
			local connectOk, hasConnect = pcall(hasConnectMethod, value)
			if connectOk and hasConnect then
				kind = "event"
			end
		end

		if class ~= "<unknown class>" then
			if byKey == nil then
				local created: { [string]: Compose.KeyKind } = {}
				classified[class] = created
				byKey = created
			end
			byKey[key] = kind
		end
		return kind
	end

	local function observeProperty(node: Node, key: string, listener: () -> ()): Compose.Unsubscribe
		return connectSignal(engine.propertyChanged(node, key), listener)
	end

	local observeStyled: typeof((require "@self/styled")(readMember, observeProperty, connectNative))? = nil
	local function observeStyledProperty(node: Node, key: string, listener: () -> ()): Compose.Unsubscribe
		local observe = observeStyled or (require "@self/styled")(readMember, observeProperty, connectNative)
		observeStyled = observe
		return observe(node, key, listener)
	end

	local function onFrame(listener: (delta: number) -> ()): Compose.Unsubscribe
		return connectSignal(engine.heartbeat, listener)
	end

	local phaseOf = engine.phase
	local onPhase = if phaseOf
		then function(phase: string, listener: (delta: number) -> (), priority: number?): Compose.Unsubscribe
			return connectSignal(phaseOf(phase, priority), listener)
		end
		else nil

	return {
		name = "roblox",
		render = {
			createNode = engine.new,
			setProperty = writeMember,
			setAttribute = setAttribute,
			clearProperty = clearProperty,
			insertChild = insertChild,
			removeChild = removeChild,
			destroyNode = engine.destroy,
		},
		events = {
			connectEvent = connectEvent,
			attachEvent = attachEvent,
			detachEvent = detachEvent,
			classifyKey = classifyKey,
		},
		observation = {
			readProperty = readMember,
			observeProperty = observeProperty,
			readStyledProperty = function(node: Node, key: string): unknown
				return (Engine.invoke(readMember, node, "GetStyled", key))
			end,
			observeStyledProperty = observeStyledProperty,
		},
		naming = {
			setName = function(node: Node, label: string)
				writeMember(node, "Name", label)
			end,
		},
		frames = {
			onFrame = onFrame,
			now = engine.clock,
			onPhase = onPhase,
		},
		describeNode = function(node: Node): string
			return extras().describeNode(node)
		end,
		typeNameOf = function(value: unknown): string
			return engine.typeName(value)
		end,
	}
end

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
	return (require "@self/codecs").namesOf(codecs(engine))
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
