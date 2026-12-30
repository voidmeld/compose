--!strict

local Types = require "./reactive/types"

export type Node = Types.HostNode
export type Plain = Types.Plain
export type EventKey = Types.EventKey
export type PropertyKey = Types.PropertyKey
export type GroupKey = Types.GroupKey
export type StaticValue = Types.StaticValue
export type PropFunction = Types.PropFunction
export type PropMarker = Types.PropMarker
export type PropValue = Types.PropValue
export type PropKey = Types.PropKey
export type PropTable = Types.PropTable
export type Unsubscribe = Types.Unsubscribe
export type KeyKind = Types.KeyKind
export type Renderer = Types.Renderer
export type Events = Types.Events
export type Observation = Types.Observation
export type Naming = Types.Naming
export type Frames = Types.Frames
export type Host = Types.Host
export type MountPoint = Types.MountPoint
export type Directive = Types.Directive
export type Child = Types.Child

local errorsModule: typeof(require "./host-validation")? = nil

local function fail(code: string, name: string?, actual: unknown?, method: string?)
	local loaded = errorsModule or require "./host-validation"
	errorsModule = loaded
	return loaded(code, name, actual, method)
end

local function validate(host: Host)
	if type(host) ~= "table" then
		return fail("not-a-host", nil, host)
	end
	if type(host.name) ~= "string" or host.name == "" then
		return fail "unnamed"
	end

	if type(host.render) ~= "table" then
		return fail("no-renderer", host.name)
	end
	local renderer = host.render
	if type(renderer.createNode) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.createNode, "createNode")
	end
	if type(renderer.setProperty) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.setProperty, "setProperty")
	end
	if type(renderer.clearProperty) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.clearProperty, "clearProperty")
	end
	if type(renderer.insertChild) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.insertChild, "insertChild")
	end
	if type(renderer.removeChild) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.removeChild, "removeChild")
	end
	if type(renderer.destroyNode) ~= "function" then
		return fail("incomplete-renderer", host.name, renderer.destroyNode, "destroyNode")
	end

	local events = host.events
	if events ~= nil and type(events.connectEvent) ~= "function" then
		return fail("incomplete-events", host.name)
	end

	local observation = host.observation
	if observation ~= nil then
		if type(observation.readProperty) ~= "function" or type(observation.observeProperty) ~= "function" then
			return fail("incomplete-observation", host.name)
		end
		if observation.readStyledProperty ~= nil or observation.observeStyledProperty ~= nil then
			if
				type(observation.readStyledProperty) ~= "function"
				or type(observation.observeStyledProperty) ~= "function"
			then
				return fail "incomplete-styled-observation"
			end
		end
	end

	local naming = host.naming
	if naming ~= nil then
		if type(naming.setName) ~= "function" then
			return fail("incomplete-naming", host.name)
		end
	end

	local frames = host.frames
	if frames ~= nil then
		if
			type(frames.onFrame) ~= "function"
			or type(frames.now) ~= "function"
			or (frames.onPhase ~= nil and type(frames.onPhase) ~= "function")
		then
			return fail("incomplete-frames", host.name)
		end
	end
end

local function typeNameOf(host: Host, value: unknown): string
	local name = host.typeNameOf
	if name ~= nil then
		return name(value)
	end
	return typeof(value)
end

local function classifyKey(host: Host, node: Node, key: string): KeyKind
	local events = host.events
	if events == nil then
		return "property"
	end
	local classify = events.classifyKey
	if classify == nil then
		return "property"
	end
	return classify(node, key)
end

local function describeNode(host: Host, node: unknown): string
	local describe = host.describeNode
	if describe ~= nil and (type(node) == "table" or type(node) == "userdata") then
		local ok, label = pcall(describe, node)
		if ok and type(label) == "string" then
			return label
		end
	end
	return tostring(node)
end

return {
	validate = validate,
	describeNode = describeNode,
	typeNameOf = typeNameOf,
	classifyKey = classifyKey,
}
