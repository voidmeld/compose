--!strict
--!native

local Dynamic = require "../dynamic"
local Types = require "./types"

type Node = Types.Node

export type PropWrite = (subject: {}, key: string, value: unknown) -> ()
export type PropRead = (subject: {}, key: string) -> unknown

type PropClassRecord = { liveRead: PropRead?, unwritten: unknown }
type PropClassFactory = (Types.Reactor, PropWrite, PropRead?, unknown) -> PropClassRecord

local WEAK_KEYS = table.freeze { __mode = "ks" }
local WEAK_ENTRIES = table.freeze { __mode = "kvs" }

local classes: { [unknown]: boolean } = {}
setmetatable(classes, WEAK_KEYS)

local metatableOf: (subject: unknown) -> unknown = getmetatable

local function isReactive(subject: unknown): boolean
	return classes[metatableOf(subject)] ~= nil
end

local function asNode(subject: unknown): Node?
	if classes[metatableOf(subject)] ~= nil then
		return Dynamic.node(subject)
	end
	return nil
end

local function adopt(class: {})
	classes[class] = Dynamic.read(class, "peek") ~= nil
end

local classify = Dynamic.classify(function(node: {}, class: {})
	return setmetatable(node, class)
end)

local nodeOf: <T>(value: Types.Cache<T>) -> Node = Dynamic.node

local function isNode(subject: unknown): boolean
	return classes[metatableOf(subject)] == true
end

local function asValueNode(subject: unknown): Node?
	if classes[metatableOf(subject)] == true then
		return Dynamic.valueNode(subject)
	end
	return nil
end

local function asValue(subject: unknown): Types.ReadOnlyValue<unknown>?
	if classes[metatableOf(subject)] == true then
		return Dynamic.valueNode(subject)
	end
	return nil
end

local function identityKey<V>(value: V, _index: number): V
	return value
end

local function propClassCached(make: PropClassFactory): PropClassFactory
	local cachedClasses: { [Types.Reactor]: { [PropWrite]: PropClassRecord } } = {}
	setmetatable(cachedClasses, WEAK_KEYS)
	return function(reactor, write, liveRead, unwritten)
		local writers = cachedClasses[reactor]
		if writers == nil then
			local fresh: { [PropWrite]: PropClassRecord } = {}
			setmetatable(fresh, WEAK_ENTRIES)
			cachedClasses[reactor] = fresh
			writers = fresh
		end
		local class = writers[write]
		if class == nil or class.liveRead ~= liveRead or class.unwritten ~= unwritten then
			class = make(reactor, write, liveRead, unwritten)
			class.liveRead = liveRead
			class.unwritten = unwritten
			writers[write] = class
		end
		return class
	end
end

local function propUnchanged(
	written: unknown,
	current: unknown,
	unwritten: unknown,
	liveRead: PropRead?,
	node: {},
	key: string
): boolean
	if written ~= unwritten and current == written and liveRead ~= nil then
		local ok, live = pcall(liveRead, node, key)
		return ok and live == current
	end
	return false
end

return {
	isNode = isNode,
	isReactive = isReactive,
	adopt = adopt,
	classify = classify,
	asNode = asNode,
	nodeOf = nodeOf,
	asValue = asValue,
	asValueNode = asValueNode,
	identityKey = identityKey,
	propClassCached = propClassCached,
	propUnchanged = propUnchanged,
}
