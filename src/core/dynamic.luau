--!strict
--!native

local Types = require "./reactive/types"

export type Views = {
	cell: (make: unknown) -> <T>(initial: T, equals: Types.Equals<T>?) -> Types.Value<T>,
	classify: (set: unknown) -> (node: {}, class: {}) -> Types.Node,
	diagnostics: () -> typeof(require "./diagnostics"),
	easing: (proxy: unknown) -> typeof(require "./animation/easing"),
	entries: (props: unknown) -> { [number]: Types.Child? },
	formula: (
		make: unknown
	) -> <T>(body: Types.Body<T>, equals: Types.Equals<T>?, owner: Types.Owner?) -> Types.Value<T>,
	handler: (callback: Types.PropFunction) -> (...unknown) -> (),
	lazyCell: (make: unknown) -> <T>(initial: () -> T, equals: Types.Equals<T>?) -> Types.Value<T>,
	invoke: (target: unknown, ...unknown) -> ...unknown,
	listener: (callback: unknown) -> (unknown, ...Types.Node) -> (),
	mapping: (entry: unknown) -> Types.Mapping,
	node: (subject: unknown) -> Types.Node,
	nodeCell: (make: unknown) -> <T>(initial: T) -> Types.Node & Types.Value<T>,
	nodeList: (produced: unknown) -> { Types.HostNode },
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
	props: (source: unknown) -> Types.PropTable,
	raw: (object: unknown, key: unknown) -> unknown,
	read: (object: unknown, key: unknown) -> unknown,
	secondIndex: <S>(index: number) -> S,
	record: (make: unknown) -> (producer: Types.Node, consumer: Types.Node) -> Types.Node,
	selector: (make: unknown) -> <K>(source: Types.ReadOnlyValue<K>) -> (K) -> Types.ReadOnlyValue<boolean>,
	teardown: (callback: unknown) -> () -> (),
	use: (run: unknown) -> Types.Use,
	valueNode: (subject: unknown) -> Types.Node & Types.ReadOnlyValue<unknown>,
	write: (object: unknown, key: unknown, value: unknown) -> (),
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

local diagnosticsModule: typeof(require "./diagnostics")? = nil

local function diagnostics(): typeof(require "./diagnostics")
	local loaded = diagnosticsModule or require "./diagnostics"
	diagnosticsModule = loaded
	return loaded
end

return erase<<Views>> {
	cell = identity,
	classify = identity,
	diagnostics = diagnostics,
	easing = identity,
	entries = identity,
	formula = identity,
	handler = identity,
	invoke = invoke,
	lazyCell = identity,
	listener = identity,
	mapping = identity,
	node = identity,
	nodeCell = identity,
	nodeList = identity,
	propEffect = identity,
	props = identity,
	raw = rawget,
	read = read,
	record = identity,
	secondIndex = identity,
	selector = identity,
	teardown = identity,
	use = identity,
	valueNode = identity,
	write = write,
}
