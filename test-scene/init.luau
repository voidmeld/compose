--!strict

local Compose = require "./src/core"
local Dynamic = require "./src/core/dynamic"
local Failures = require "@self/failures"

type Node = Compose.Node

export type Operation =
	"createNode"
	| "setProperty"
	| "setAttribute"
	| "clearProperty"
	| "insertChild"
	| "moveChild"
	| "removeChild"
	| "destroyNode"
	| "connectEvent"
	| "setName"
export type Counts = {
	createNode: number,
	setProperty: number,
	setAttribute: number,
	setName: number,
	clearProperty: number,
	insertChild: number,
	moveChild: number,
	removeChild: number,
	destroyNode: number,
	connectEvent: number,
	disconnectEvent: number,
	dispatchEvent: number,
	observeProperty: number,
	frameListeners: number,
}
export type Options = { ordersChildren: boolean?, namesNodes: boolean? }
export type TestScene = {
	adapter: Compose.Host,
	root: Node,
	makeNode: (kind: string) -> Node,
	kindOf: (node: Node) -> string?,
	propertyOf: (node: Node, key: string) -> unknown,
	attributeOf: (node: Node, name: string) -> unknown,
	nameOf: (node: Node) -> string?,
	childrenOf: (node: Node) -> { Node },
	parentOf: (node: Node) -> Node?,
	isAlive: (node: Node) -> boolean,
	handlerCount: (node: Node, event: string) -> number,
	declareEvent: (kind: string, event: string) -> (),
	dispatch: (node: Node, event: string, ...unknown) -> (),
	poke: (node: Node, key: string, value: unknown) -> (),
	step: (delta: number) -> (),
	stepPhase: (phase: string, delta: number) -> (),
	now: () -> number,
	failNext: (operation: Operation, times: number?) -> (),
	clearFailures: () -> (),
	counts: () -> Counts,
	resetCounts: () -> (),
	liveNodes: () -> number,
	liveSubscriptions: () -> number,
	leaked: () -> { string },
	serialize: (node: Node) -> string,
}

type Handler = (...unknown) -> ()
type PhaseEntry = { body: (number) -> (), priority: number, order: number, live: boolean }
type Record = {
	kind: string,
	sequence: number,
	name: string?,
	properties: { [string]: unknown },
	attributes: { [string]: unknown },
	children: { Node },
	parent: Node?,
	handlers: { [string]: { Handler } },
	observers: { [string]: { () -> () } },
}

local ATTRIBUTE_TYPES: { [string]: true } = { string = true, number = true, boolean = true, ["nil"] = true }
local ZERO_COUNTS: Counts = {
	createNode = 0,
	setProperty = 0,
	setAttribute = 0,
	setName = 0,
	clearProperty = 0,
	insertChild = 0,
	moveChild = 0,
	removeChild = 0,
	destroyNode = 0,
	connectEvent = 0,
	disconnectEvent = 0,
	dispatchEvent = 0,
	observeProperty = 0,
	frameListeners = 0,
}

local function detach<T>(entries: { T }, entry: T)
	local at = table.find(entries, entry)
	if at ~= nil then
		table.remove(entries, at)
	end
end

local function subscribe<T>(entries: { T }, entry: T, released: (() -> ())?): () -> ()
	table.insert(entries, entry)
	local removed = false
	return function()
		if removed then
			return
		end
		removed = true
		if released then
			released()
		end
		detach(entries, entry)
	end
end

local function bucketOf<T>(map: { [string]: { T } }, key: string): { T }
	local bucket = map[key]
	if bucket == nil then
		bucket = {}
		map[key] = bucket
	end
	return bucket
end

local function fire<A...>(listeners: { (A...) -> () }?, ...: A...)
	if listeners ~= nil then
		for _, listener in table.clone(listeners) do
			listener(...)
		end
	end
end

local function describe(record: Record): string
	return ("%s#%d"):format(record.kind, record.sequence)
end

local function create(options: Options?): TestScene
	local records: { [Node]: Record } = {}
	local sequence, clock, phaseOrder = 0, 0, 0
	local counts = table.clone(ZERO_COUNTS)
	local failures = Failures.create "TestScene"
	local checkFailure = failures.check
	local frameListeners: { (number) -> () } = {}
	local phaseListeners: { [string]: { PhaseEntry } } = {}
	local eventKinds: { [string]: true } = {}

	local function recordOf(node: Node, operation: string): Record
		local record = records[node]
		if record == nil then
			error(
				("TestScene.%s: node is not alive (either never created here, or already destroyed)"):format(operation),
				0
			)
		end
		return record
	end

	local function newNode(kind: string): Node
		sequence += 1
		local node = table.freeze {}
		records[node] = {
			kind = kind,
			sequence = sequence,
			name = nil,
			properties = {},
			attributes = {},
			children = {},
			parent = nil,
			handlers = {},
			observers = {},
		}
		return node
	end

	local function releaseFrameListener()
		counts.frameListeners -= 1
	end

	local function writeProperty(node: Node, operation: string, key: string, value: unknown)
		local record = recordOf(node, operation)
		record.properties[key] = value
		fire(record.observers[key])
	end

	local function destroyNode(node: Node)
		checkFailure "destroyNode"
		local record = records[node]
		if record == nil then
			return
		end
		counts.destroyNode += 1
		local parent = record.parent
		if parent ~= nil and records[parent] ~= nil then
			detach(records[parent].children, node)
		end
		for _, child in table.clone(record.children) do
			destroyNode(child)
		end
		records[node] = nil
	end

	local host: Compose.Host = {
		name = "test",
		render = {
			createNode = function(kind: string): Node
				checkFailure "createNode"
				counts.createNode += 1
				return newNode(kind)
			end,
			setProperty = function(node: Node, key: string, value: unknown)
				checkFailure "setProperty"
				counts.setProperty += 1
				writeProperty(node, "setProperty", key, value)
			end,
			setAttribute = function(node: Node, name: string, value: unknown): (boolean, string?)
				counts.setAttribute += 1
				if failures.refuses "setAttribute" then
					return false, "TestScene: injected refusal in setAttribute"
				end
				local kind = type(value)
				if not ATTRIBUTE_TYPES[kind] then
					return false, ("TestScene: attributes hold string, number, boolean or nil, not %s"):format(kind)
				end
				recordOf(node, "setAttribute").attributes[name] = value
				return true, nil
			end,
			clearProperty = function(node: Node, key: string)
				checkFailure "clearProperty"
				counts.clearProperty += 1
				writeProperty(node, "clearProperty", key, nil)
			end,
			insertChild = function(parent: Node, child: Node, position: number?)
				checkFailure "insertChild"
				counts.insertChild += 1
				local parentRecord, childRecord = recordOf(parent, "insertChild"), recordOf(child, "insertChild")
				if childRecord.parent ~= nil then
					detach(recordOf(childRecord.parent, "insertChild").children, child)
				end
				local at = math.clamp(
					if position ~= nil then position else #parentRecord.children + 1,
					1,
					#parentRecord.children + 1
				)
				table.insert(parentRecord.children, at, child)
				childRecord.parent = parent
			end,
			moveChild = if options ~= nil and options.ordersChildren == false
				then nil
				else function(parent: Node, child: Node, position: number)
					checkFailure "moveChild"
					counts.moveChild += 1
					local parentRecord = recordOf(parent, "moveChild")
					local at = table.find(parentRecord.children, child)
					if at == nil then
						error("TestScene.moveChild: the node is not a child of that parent", 0)
					end
					table.remove(parentRecord.children, at)
					table.insert(parentRecord.children, math.clamp(position, 1, #parentRecord.children + 1), child)
				end,
			removeChild = function(parent: Node, child: Node)
				checkFailure "removeChild"
				counts.removeChild += 1
				local parentRecord, childRecord = records[parent], records[child]
				if parentRecord == nil or childRecord == nil or childRecord.parent ~= parent then
					return
				end
				detach(parentRecord.children, child)
				childRecord.parent = nil
			end,
			destroyNode = destroyNode,
		},
		events = {
			connectEvent = function<Args...>(node: Node, event: string, handler: (Args...) -> ()): () -> ()
				checkFailure "connectEvent"
				counts.connectEvent += 1
				return subscribe(bucketOf(recordOf(node, "connectEvent").handlers, event), function(...: unknown)
					Dynamic.invoke(handler, ...)
				end, function()
					counts.disconnectEvent += 1
				end)
			end,
			classifyKey = function(node: Node, key: string): Compose.KeyKind
				local record = records[node]
				return if record ~= nil and eventKinds[record.kind .. "." .. key] then "event" else "property"
			end,
		},
		observation = {
			readProperty = function(node: Node, key: string): unknown
				return recordOf(node, "readProperty").properties[key]
			end,
			observeProperty = function(node: Node, key: string, listener: () -> ()): () -> ()
				counts.observeProperty += 1
				return subscribe(bucketOf(recordOf(node, "observeProperty").observers, key), listener)
			end,
		},
		naming = if options ~= nil and options.namesNodes == false
			then nil
			else {
				setName = function(node: Node, label: string)
					checkFailure "setName"
					counts.setName += 1
					local record = records[node]
					if record ~= nil then
						record.name = label
					end
				end,
			},
		frames = {
			onFrame = function(listener: (number) -> ()): () -> ()
				counts.frameListeners += 1
				return subscribe(frameListeners, listener, releaseFrameListener)
			end,
			now = function(): number
				return clock
			end,
			onPhase = function(phase: string, listener: (number) -> (), priority: number?): () -> ()
				phaseOrder += 1
				local entry: PhaseEntry = { body = listener, priority = priority or 0, order = phaseOrder, live = true }
				counts.frameListeners += 1
				return subscribe(bucketOf(phaseListeners, phase), entry, function()
					entry.live = false
					releaseFrameListener()
				end)
			end,
		},
		describeNode = function(node: Node): string
			local record = records[node]
			return if record == nil then "<destroyed node>" else describe(record)
		end,
	}

	return {
		adapter = host,
		root = newNode "Root",
		makeNode = newNode,
		kindOf = function(node: Node): string?
			local record = records[node]
			return if record ~= nil then record.kind else nil
		end,
		nameOf = function(node: Node): string?
			local record = records[node]
			return if record ~= nil then record.name else nil
		end,
		propertyOf = function(node: Node, key: string): unknown
			return recordOf(node, "propertyOf").properties[key]
		end,
		attributeOf = function(node: Node, name: string): unknown
			return recordOf(node, "attributeOf").attributes[name]
		end,
		childrenOf = function(node: Node): { Node }
			return table.clone(recordOf(node, "childrenOf").children)
		end,
		parentOf = function(node: Node): Node?
			return recordOf(node, "parentOf").parent
		end,
		isAlive = function(node: Node): boolean
			return records[node] ~= nil
		end,
		handlerCount = function(node: Node, event: string): number
			local handlers = recordOf(node, "handlerCount").handlers[event]
			return if handlers ~= nil then #handlers else 0
		end,
		declareEvent = function(kind: string, event: string)
			eventKinds[kind .. "." .. event] = true
		end,
		dispatch = function(node: Node, event: string, ...: unknown)
			counts.dispatchEvent += 1
			fire(recordOf(node, "dispatch").handlers[event], ...)
		end,
		poke = function(node: Node, key: string, value: unknown)
			writeProperty(node, "poke", key, value)
		end,
		step = function(delta: number)
			clock += delta
			fire(frameListeners, delta)
		end,
		stepPhase = function(phase: string, delta: number)
			local ordered = table.clone(phaseListeners[phase] or {})
			table.sort(ordered, function(a: PhaseEntry, b: PhaseEntry): boolean
				return if a.priority ~= b.priority then a.priority < b.priority else a.order < b.order
			end)
			local reported: { string } = {}
			for _, entry in ordered do
				if entry.live then
					local ok, failure: unknown = pcall(entry.body, delta)
					if not ok then
						table.insert(reported, tostring(failure))
					end
				end
			end
			if #reported > 0 then
				error(table.concat(reported, "\n"), 0)
			end
		end,
		now = function(): number
			return clock
		end,
		failNext = failures.next,
		clearFailures = failures.clear,
		counts = function(): Counts
			return table.clone(counts)
		end,
		resetCounts = function()
			counts = table.clone(ZERO_COUNTS)
		end,
		liveNodes = function(): number
			local total = 0
			for _ in records do
				total += 1
			end
			return total
		end,
		liveSubscriptions = function(): number
			local total = 0
			for _, record in records do
				for _, handlers in record.handlers do
					total += #handlers
				end
				for _, observers in record.observers do
					total += #observers
				end
			end
			return total
		end,
		leaked = function(): { string }
			local live: { Record } = {}
			for _, record in records do
				table.insert(live, record)
			end
			table.sort(live, function(left: Record, right: Record): boolean
				return left.sequence < right.sequence
			end)
			local described: { string } = {}
			for _, record in live do
				table.insert(described, describe(record))
			end
			return described
		end,
		serialize = function(node: Node): string
			local lines: { string } = {}
			local function walk(current: Node, depth: number)
				local record, indent = records[current], string.rep("  ", depth)
				if record == nil then
					table.insert(lines, indent .. "<destroyed>")
					return
				end
				local keys: { string } = {}
				for key in record.properties do
					table.insert(keys, key)
				end
				table.sort(keys)
				local rendered: { string }, events: { string } = {}, {}
				for _, key in keys do
					local value = record.properties[key]
					table.insert(
						rendered,
						("%s=%s"):format(key, if type(value) == "string" then ("%q"):format(value) else tostring(value))
					)
				end
				for event, handlers in record.handlers do
					if #handlers > 0 then
						table.insert(events, ("%s x%d"):format(event, #handlers))
					end
				end
				table.sort(events)
				local props = if #rendered > 0 then " { " .. table.concat(rendered, ", ") .. " }" else ""
				local on = if #events > 0 then " on[" .. table.concat(events, ", ") .. "]" else ""
				table.insert(lines, ("%s%s%s%s"):format(indent, record.kind, props, on))
				for _, child in record.children do
					walk(child, depth + 1)
				end
			end
			walk(node, 0)
			return table.concat(lines, "\n")
		end,
	}
end

return { create = create }
