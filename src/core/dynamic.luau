--!strict
--!native

local Host = require "./host"
local Types = require "./reactive/types"

export type Views = {
	class: (methods: {}) -> Types.Class,
	classify: (set: unknown) -> (node: {}, class: {}) -> Types.Node,
	easing: (proxy: unknown) -> typeof(require "./animation/easing"),
	entries: (props: unknown) -> { [number]: Host.Child? },
	formula: (
		make: unknown
	) -> <T>(body: Types.Body<T>, equals: Types.Equals<T>?, owner: Types.Owner?) -> Types.Value<T>,
	handler: (callback: Host.PropFunction) -> (...unknown) -> (),
	invoke: (target: unknown, ...unknown) -> ...unknown,
	listener: (callback: unknown) -> (unknown, ...Types.Node) -> (),
	mapping: (entry: unknown) -> Types.Mapping,
	node: (subject: unknown) -> Types.Node,
	nodeCell: (make: unknown) -> <T>(initial: T) -> Types.Node & Types.Value<T>,
	nodeList: (produced: unknown) -> { Host.Node },
	propEffect: (
		make: unknown
	) -> (
		reactor: Types.Reactor,
		source: (use: Types.Use) -> ...unknown,
		write: (subject: {}, key: string, value: unknown) -> (),
		liveRead: ((subject: {}, key: string) -> unknown)?,
		subject: {},
		key: string,
		unwritten: unknown
	) -> Types.Node?,
	props: (source: unknown) -> Host.PropTable,
	raw: (object: unknown, key: unknown) -> unknown,
	read: (object: unknown, key: unknown) -> unknown,
	secondIndex: <S>(index: number) -> S,
	selector: (make: unknown) -> <K>(source: Types.ReadOnlyValue<K>) -> (K) -> Types.ReadOnlyValue<boolean>,
	teardown: (callback: unknown) -> () -> (),
	use: (run: unknown) -> Types.Use,
	valueNode: (subject: unknown) -> Types.Node & Types.ReadOnlyValue<unknown>,
	write: (object: unknown, key: unknown, value: unknown) -> (),
	cache: (target: Types.Node, value: unknown) -> (),
}

local function identity<T>(value: T): T
	return value
end

local erasure: { [string]: <T>(unknown) -> T } = {}
setmetatable(erasure, {
	__index = function()
		return identity
	end,
})
local erase = erasure.value

local function invoke(target: (...unknown) -> ...unknown, ...: unknown): ...unknown
	return target(...)
end

local function read(object: { [unknown]: unknown }, key: unknown): unknown
	return object[key]
end

local function write(object: { [unknown]: unknown }, key: unknown, value: unknown)
	object[key] = value
end

local function cache(target: Types.Node, value: unknown)
	target.value = value
	if target.cache == nil then
		target.cache = target
	end
end

return erase<<Views>> {
	class = identity,
	classify = identity,
	easing = identity,
	entries = identity,
	formula = identity,
	handler = identity,
	invoke = invoke,
	listener = identity,
	mapping = identity,
	node = identity,
	nodeCell = identity,
	nodeList = identity,
	propEffect = identity,
	props = identity,
	raw = rawget,
	read = read,
	secondIndex = identity,
	selector = identity,
	teardown = identity,
	use = identity,
	valueNode = identity,
	write = write,
	cache = cache,
}
