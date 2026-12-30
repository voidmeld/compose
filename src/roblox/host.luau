--!strict

local Compose = require "../core"
local Engine = require "./engine"
local Signals = require "./signals"
local createStyledObservation = require "./styled"
local connectNative = Signals.connectNative
local connectSignal = Signals.connectSignal

local readAnyMember = Engine.readMember

type Node = Compose.Node
type DefaultCache = { [string]: unknown }

return function(engine: Engine.Engine): Compose.Host
	local readMember: (unknown, string) -> unknown = engine.readProperty or readAnyMember
	local writeMember: (unknown, string, unknown) -> () = engine.writeProperty or Engine.writeMember
	local defaults: DefaultCache = {}
	local unsampleable: { [string]: true } = {}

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

	local function defaultFor(node: Node, key: string): unknown
		local class = classNameOf(node)
		local cacheKey = class .. "." .. key
		local cached = defaults[cacheKey]
		if cached ~= nil then
			return cached
		end
		if unsampleable[class] then
			return nil
		end

		local ok, sample = pcall(engine.new, class)
		if not ok then
			unsampleable[class] = true
			return nil
		end
		local readOk, value = pcall(readMember, sample, key)
		pcall(engine.destroy, sample)
		if not readOk then
			return nil
		end
		defaults[cacheKey] = value
		return value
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
		local default = defaultFor(node, key)
		if default == nil then
			return
		end
		writeMember(node, key, default)
	end

	local function nameOf(node: Node): string
		local ok, name = pcall(readMember, node, "Name")
		return if ok and type(name) == "string" then name else classNameOf(node)
	end

	local function insertChild(parent: Node, child: Node, _position: number?)
		local ok, failure = pcall(writeMember, child, "Parent", parent)
		if ok then
			return
		end
		if string.find(tostring(failure), "Parent property", 1, true) == nil then
			error(failure, 0)
		end
		error(
			Compose.formatDiagnostic(
				"host/node-destroyed",
				("%s was placed in %s after it was destroyed"):format(nameOf(child), nameOf(parent)),
				{
					node = nameOf(child),
					parent = nameOf(parent),
					cause = tostring(failure),
					contract = "a node lives in one place; destroying the branch that holds it destroys the node",
					fix = "build the node inside the builder, page or component that places it, so each "
						.. "branch makes its own; a node made once outside a show, switch or page and placed "
						.. "in two branches is gone after the first branch closes",
				}
			),
			0
		)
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
			error(
				Compose.formatDiagnostic(
					"host/not-an-event",
					("%s has no event named %s"):format(classNameOf(node), event),
					{
						event = event,
						node = classNameOf(node),
						contract = "an event key must name something the object can be subscribed to",
						fix = "check the spelling, or use Compose.property(name) if it is a property",
					}
				),
				0
			)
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

	local observeStyledProperty = createStyledObservation(readMember, observeProperty)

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
			local ok, name = pcall(function()
				local label = readMember(node, "Name")
				assert(type(label) == "string")
				return ("%s %q"):format(readClassName(node), label)
			end)
			return if ok then name else tostring(node)
		end,
		typeNameOf = function(value: unknown): string
			return engine.typeName(value)
		end,
	}
end
