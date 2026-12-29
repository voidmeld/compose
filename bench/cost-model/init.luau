--!strict

local Dynamic = require "./dynamic"
local Engine = require "../src/roblox/engine"

export type Counters = { [string]: number }
export type Connection = Engine.Connection
type StoredConnection = Connection & {
	Connected: boolean,
	__handler: Handler,
	__datatype: string,
}
export type Signal<A... = ...unknown> = Engine.Signal<A...>
type StoredSignal = Signal & {
	__fire: (unknown, ...unknown) -> (),
	__sever: (unknown) -> (),
	__datatype: string,
}
export type Instance = {
	[string]: unknown,
	ClassName: string,
	Name: string,
	Parent: unknown,
	Destroy: (Engine.Instance) -> (),
	GetPropertyChangedSignal: (Engine.Instance, string) -> Signal<()>,
	SetAttribute: (Engine.Instance, string, unknown) -> (),
}
export type InstanceFactory = { new: (string) -> Instance }
type Vector3 = { X: number, Y: number, Z: number, Magnitude: number }
export type Environment = {
	Instance: InstanceFactory,
	heartbeat: Signal,
	clock: () -> number,
	typeName: (unknown) -> string,
	container: () -> Instance,
	step: (number) -> (),
	defer: (() -> ()) -> (),
	drain: () -> (),
	record: (string) -> (),
	diagnostics: () -> { string },
	counters: () -> Counters,
	resetCounters: () -> (),
	liveInstances: () -> number,
	liveConnections: () -> number,
	snapshot: (Instance, { string }, string?) -> string,
	fire: (Instance, string, ...unknown) -> (),
	children: (Instance) -> { Instance },
	instance: (unknown) -> Instance,
	signal: (Instance, string) -> Signal,
}
type State = {
	className: string,
	properties: { [string]: unknown },
	children: { Instance },
	parent: Instance?,
	events: { [string]: StoredSignal },
	changed: { [string]: StoredSignal },
	attributes: { [string]: unknown },
	destroyed: boolean,
}
type Handler = (...unknown) -> ()
type Datatype = { name: string, __eq: unknown, __tostring: unknown }

local function sameFields(left: { [string]: unknown }, right: { [string]: unknown }): boolean
	for key, value in left do
		if key ~= "__datatype" and right[key] ~= value then
			return false
		end
	end
	return true
end

local function datatype(name: string): Datatype
	return {
		name = name,
		__eq = sameFields,
		__tostring = function(): string
			return name
		end,
	}
end

local function decorate(meta: Datatype, fields: { __datatype: string? })
	fields.__datatype = meta.name
	setmetatable(fields, meta)
end

local function tagged<T>(meta: Datatype, fields: T & { __datatype: string? }): T
	decorate(meta, fields)
	return fields
end

local VECTOR2, VECTOR3, COLOR3 = datatype "Vector2", datatype "Vector3", datatype "Color3"
local UDIM, UDIM2, CFRAME = datatype "UDim", datatype "UDim2", datatype "CFrame"

local function vector2(x: number, y: number): { X: number, Y: number, Magnitude: number }
	return tagged(VECTOR2, { X = x, Y = y, Magnitude = math.sqrt(x * x + y * y) })
end

local function vector3(x: number, y: number, z: number): Vector3
	return tagged(VECTOR3, { X = x, Y = y, Z = z, Magnitude = math.sqrt(x * x + y * y + z * z) })
end

local function color3(r: number, g: number, b: number): { R: number, G: number, B: number }
	return tagged(COLOR3, { R = r, G = g, B = b })
end

local function udim(scale: number, offset: number): { Scale: number, Offset: number }
	return tagged(UDIM, { Scale = scale, Offset = offset })
end

local function udim2(xScale: number, xOffset: number, yScale: number, yOffset: number)
	return tagged(UDIM2, { X = udim(xScale, xOffset), Y = udim(yScale, yOffset) })
end

local function cframe(position: Engine.Vector3): Engine.CFrame
	local x, y, z = position.X, position.Y, position.Z
	return tagged(CFRAME, {
		Position = vector3(x, y, z),
		GetComponents = function(_self: Engine.CFrame): ...number
			return x, y, z, 1, 0, 0, 0, 1, 0, 0, 0, 1
		end,
	})
end

local ORIGIN = vector3(0, 0, 0)

local CLASSES: { [string]: { properties: { [string]: unknown }, events: { string } } } = {}

local function class(name: string, properties: { [string]: unknown }, ...: string)
	properties.Name = name
	CLASSES[name] = { properties = properties, events = { "ChildAdded", "ChildRemoved", ... } }
end

local function guiClass(name: string, properties: { [string]: unknown }, ...: string)
	properties.Visible = true
	properties.BackgroundTransparency = 0
	properties.BorderSizePixel = 0
	properties.LayoutOrder = 0
	properties.ZIndex = 1
	class(name, properties, ...)
end

local function partClass(name: string)
	local properties = { Transparency = 0, Anchored = false, CanCollide = true, Position = ORIGIN }
	class(name, properties, "Touched", "TouchEnded")
end

class("Folder", {})
class("Model", { Transparency = 0 })
class("Attachment", { Visible = false, Position = ORIGIN })
class("Highlight", { Enabled = true, FillTransparency = 0, OutlineTransparency = 0 })
class("ParticleEmitter", { Enabled = false, Rate = 0, Lifetime = 1 })
class("BillboardGui", {
	Enabled = true,
	AlwaysOnTop = false,
	LightInfluence = 0,
	MaxDistance = math.huge,
	ResetOnSpawn = true,
})
partClass "Part"
partClass "MeshPart"
guiClass("Frame", { Active = false, ClipsDescendants = false }, "InputBegan", "InputEnded", "MouseEnter", "MouseLeave")
guiClass("TextLabel", { Text = "", TextTransparency = 0, RichText = false }, "InputBegan")
guiClass("TextButton", { Text = "", AutoButtonColor = true }, "Activated", "MouseButton1Click", "InputBegan")
guiClass("ImageLabel", { Image = "" }, "InputBegan")

local function removeFirst<T>(values: { T }, wanted: T)
	local index = table.find(values, wanted)
	if index ~= nil then
		table.remove(values, index)
	end
end

local function zeroCounters(): Counters
	return {
		instancesCreated = 0,
		instancesDestroyed = 0,
		propertyWrites = 0,
		propertyReads = 0,
		parentChanges = 0,
		connectionsMade = 0,
		connectionsBroken = 0,
		eventsFired = 0,
		tasksDeferred = 0,
	}
end

local function renderValue(value: unknown, depth: number): string
	if type(value) == "string" then
		return ("%q"):format(value)
	end
	if type(value) ~= "table" or depth > 3 then
		return tostring(value)
	end
	local name = Dynamic.invoke(rawget, value, "__datatype")
	if name == nil then
		return tostring(value)
	end
	local fields: { string } = {}
	for key in value do
		if type(key) == "string" and key ~= "__datatype" then
			table.insert(fields, key)
		end
	end
	table.sort(fields)
	local parts: { string } = {}
	for _, key in fields do
		local field = Dynamic.read(value, key)
		if type(field) ~= "function" then
			table.insert(parts, ("%s=%s"):format(key, renderValue(field, depth + 1)))
		end
	end
	return ("%s(%s)"):format(tostring(name), table.concat(parts, ","))
end

local function create(): Environment
	local counters = zeroCounters()
	local liveInstanceCount, liveConnectionCount = 0, 0
	local deferred: { () -> () } = {}
	local diagnostics: { string } = {}
	local clock, clockReads = 0, 0

	local function makeSignal(): StoredSignal
		local handlers: { Handler } = {}
		local connections: { StoredConnection } = {}

		local function release(connection: StoredConnection)
			if not connection.Connected then
				return
			end
			connection.Connected = false
			counters.connectionsBroken += 1
			liveConnectionCount -= 1
			removeFirst(handlers, connection.__handler)
			removeFirst(connections, connection)
		end

		return {
			__datatype = "RBXScriptSignal",
			Connect = function(_self: Signal, handler: Handler): Connection
				table.insert(handlers, handler)
				counters.connectionsMade += 1
				liveConnectionCount += 1
				local connection: StoredConnection
				connection = {
					Connected = true,
					__handler = handler,
					__datatype = "RBXScriptConnection",
					Disconnect = function(_self: Connection)
						release(connection)
					end,
				}
				table.insert(connections, connection)
				return connection
			end,
			__fire = function(_self: unknown, ...: unknown)
				counters.eventsFired += 1
				for _, handler in table.clone(handlers) do
					handler(...)
				end
			end,
			__sever = function(_self: unknown)
				for _, connection in table.clone(connections) do
					release(connection)
				end
			end,
		}
	end

	local states: { [unknown]: State } = {}
	setmetatable(states, { __mode = "ks" })
	local instances: { [unknown]: Instance } = {}
	setmetatable(instances, { __mode = "kvs" })

	local function detach(object: Instance)
		local state = states[object]
		if state.parent ~= nil then
			removeFirst(states[state.parent].children, object)
			state.parent = nil
		end
	end

	local function destroyInstance(object: Instance)
		local state = states[object]
		if state.destroyed then
			return
		end
		state.destroyed = true
		counters.instancesDestroyed += 1
		liveInstanceCount -= 1

		state.events.Destroying:__fire(object)
		detach(object)
		for _, child in table.clone(state.children) do
			destroyInstance(child)
		end
		state.children = {}
		for _, signals in { state.events, state.changed } do
			for _, signal in signals do
				signal:__sever()
			end
		end
	end

	local INSTANCE_METHODS: { [string]: unknown } = {
		Destroy = destroyInstance,
		GetPropertyChangedSignal = function(self: Instance, property: string): Signal
			local changed = states[self].changed
			local signal = changed[property] or makeSignal()
			changed[property] = signal
			return signal
		end,
		SetAttribute = function(self: Instance, name: string, value: unknown)
			states[self].attributes[name] = value
		end,
	}

	local function instanceIndex(object: Instance, key: string): unknown
		local state = states[object]
		if key == "ClassName" then
			return state.className
		elseif key == "Parent" then
			return state.parent
		end
		local member = INSTANCE_METHODS[key] or state.events[key]
		if member ~= nil then
			return member
		end
		counters.propertyReads += 1
		return state.properties[key]
	end

	local function ancestryChanged(object: Instance)
		local state = states[object]
		state.events.AncestryChanged:__fire(object, state.parent)
		for _, child in state.children do
			ancestryChanged(child)
		end
	end

	local function setParent(object: Instance, state: State, value: unknown)
		if state.destroyed then
			if value == nil then
				return
			end
			error("The Parent property of a destroyed Instance is locked", 0)
		end
		counters.parentChanges += 1
		local parent = instances[value]
		if state.parent == parent then
			return
		end
		detach(object)
		state.parent = parent
		if value ~= nil then
			table.insert(states[parent].children, object)
		end
		ancestryChanged(object)
	end

	local function instanceNewIndex(object: Instance, key: string, value: unknown)
		local state = states[object]
		if key == "Parent" then
			setParent(object, state, value)
			return
		end
		if state.events[key] ~= nil then
			error(("%s.%s is an event and cannot be assigned"):format(state.className, key), 0)
		end
		counters.propertyWrites += 1
		local previous = state.properties[key]
		state.properties[key] = value
		local signal = state.changed[key]
		if signal ~= nil and previous ~= value and not state.destroyed then
			signal:__fire()
		end
	end

	local function instanceName(object: Instance): string
		return tostring(states[object].properties.Name)
	end

	local function newInstance(className: string): Instance
		local definition = CLASSES[className]
		if definition == nil then
			error(("Unable to create an Instance of type %q"):format(className), 0)
		end
		counters.instancesCreated += 1
		liveInstanceCount += 1

		local events: { [string]: StoredSignal } = { Destroying = makeSignal(), AncestryChanged = makeSignal() }
		for _, event in definition.events do
			events[event] = makeSignal()
		end

		local proxy = newproxy(true)
		local object: Instance = proxy
		instances[object] = object
		states[object] = {
			className = className,
			properties = table.clone(definition.properties),
			children = {},
			parent = nil,
			events = events,
			changed = {},
			attributes = {},
			destroyed = false,
		}
		local meta = getmetatable(proxy)
		meta.__index = instanceIndex
		meta.__newindex = instanceNewIndex
		meta.__tostring = instanceName
		return object
	end

	local function sortedChildren(children: { Instance }, sortKey: string): { Instance }
		local ordered = table.clone(children)
		table.sort(ordered, function(left: Instance, right: Instance): boolean
			local leftKey = states[left].properties[sortKey]
			local rightKey = states[right].properties[sortKey]
			if leftKey == rightKey then
				return instanceName(left) < instanceName(right)
			end
			local leftOrder, rightOrder = leftKey or 0, rightKey or 0
			if type(leftOrder) == "string" and type(rightOrder) == "string" then
				return leftOrder < rightOrder
			elseif type(leftOrder) == "number" and type(rightOrder) == "number" then
				return leftOrder < rightOrder
			end
			error("benchmark environment: snapshot keys must both be numbers or strings", 0)
		end)
		return ordered
	end

	local function snapshot(root: Instance, keys: { string }, sortBy: string?): string
		local wanted = table.clone(keys)
		table.sort(wanted)
		local lines: { string } = {}
		local function walk(object: Instance, depth: number)
			local state = states[object]
			local rendered: { string } = {}
			for _, key in wanted do
				local value = state.properties[key]
				if value ~= nil then
					table.insert(rendered, ("%s=%s"):format(key, renderValue(value, 0)))
				end
			end
			local fields = table.concat(rendered, ",")
			table.insert(lines, ("%s%s{%s}"):format(string.rep(" ", depth), state.className, fields))
			local children = state.children
			if sortBy ~= nil then
				children = sortedChildren(children, sortBy)
			end
			for _, child in children do
				walk(child, depth + 1)
			end
		end
		walk(root, 0)
		return table.concat(lines, "\n")
	end

	local function drain()
		local passes = 0
		while #deferred > 0 do
			passes += 1
			if passes > 10000 then
				error("benchmark environment: deferred work did not settle", 0)
			end
			local batch = deferred
			deferred = {}
			for _, run in batch do
				run()
			end
		end
	end

	local heartbeat, renderStepped = makeSignal(), makeSignal()
	newInstance "Folder"

	return {
		Instance = { new = newInstance },
		heartbeat = heartbeat,
		clock = function(): number
			clockReads += 1
			return clock + clockReads * 1e-9
		end,
		typeName = function(value: unknown): string
			local kind = typeof(value)
			if kind == "userdata" and states[value] ~= nil then
				return "Instance"
			elseif kind ~= "table" then
				return kind
			end
			local name = Dynamic.invoke(rawget, value, "__datatype")
			return if name ~= nil then tostring(name) else "table"
		end,
		container = function(): Instance
			return newInstance "Folder"
		end,
		step = function(delta: number)
			clock += delta
			renderStepped:__fire(delta)
			heartbeat:__fire(delta)
			drain()
		end,
		defer = function(run: () -> ())
			counters.tasksDeferred += 1
			table.insert(deferred, run)
		end,
		drain = drain,
		record = function(message: string)
			table.insert(diagnostics, message)
		end,
		diagnostics = function(): { string }
			return table.clone(diagnostics)
		end,
		counters = function(): Counters
			return table.clone(counters)
		end,
		resetCounters = function()
			counters = zeroCounters()
		end,
		liveInstances = function(): number
			return liveInstanceCount
		end,
		liveConnections = function(): number
			return liveConnectionCount
		end,
		snapshot = snapshot,
		fire = function(object: Instance, event: string, ...: unknown)
			local signal = states[object].events[event]
			if signal == nil then
				error(("%s has no event %q"):format(states[object].className, event), 0)
			end
			signal:__fire(...)
		end,
		children = function(object: Instance): { Instance }
			return table.clone(states[object].children)
		end,
		instance = function(value: unknown): Instance
			return assert(instances[value])
		end,
		signal = function(object: Instance, event: string): Signal
			return states[object].events[event]
		end,
	}
end

return {
	create = create,
	vector2 = vector2,
	vector3 = vector3,
	color3 = color3,
	udim = udim,
	udim2 = udim2,
	cframe = cframe,
}
