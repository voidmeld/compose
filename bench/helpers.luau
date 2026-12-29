--!strict

local Compose = require "../src/core"
local Environment = require "./cost-model"

export type Use = Compose.Use
export type Cell<T> = Compose.Value<T>
export type Readable<T> = Compose.ReadOnlyValue<T>
export type Instance = Environment.Instance

type Frame<R> = {
	env: Environment.Environment,
	runtime: R,
	container: Instance,
	observe: (() -> ())?,
}
export type Context = Frame<Compose.Runtime?>
export type ComposeContext = Frame<Compose.Runtime>

export type WorkloadState = {
	run: () -> (),
	settle: (() -> ())?,
	release: (() -> ())?,
}
export type WorkloadCase = (context: Context) -> WorkloadState
export type Workload = {
	id: string,
	title: string,
	what: string,
	samples: number,
	iterations: number,
	warmup: number,
	keys: { string },
	sortBy: string?,
	cases: { [string]: WorkloadCase },
	unsupported: { [string]: string }?,
}

export type Scale = {
	name: string,
	size: number,
	[string]: number,
}
export type ScenarioState = {
	steady: (tick: number) -> (),
	burst: (round: number) -> (),
	settle: (() -> ())?,
	teardown: () -> (),
	probe: (() -> { [string]: number })?,
}
export type ScenarioCase = (context: Context, scale: Scale) -> ScenarioState
export type Scenario = {
	id: string,
	title: string,
	what: string,
	lane: string,
	steadyBudgetSeconds: number,
	scales: { Scale },
	steadyFrames: number,
	burstRounds: number,
	warmup: number,
	keys: { string },
	sortBy: string?,
	cases: { [string]: ScenarioCase },
}

local function compose<R, A...>(build: (ComposeContext, A...) -> R): (Context, A...) -> R
	return function(context: Context, ...: A...): R
		return build({
			env = context.env,
			runtime = assert(context.runtime, "the Compose case requires a runtime"),
			container = context.container,
			observe = context.observe,
		}, ...)
	end
end

local function sequence(seed: number): () -> number
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function(): number
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

local function cached<K, V>(build: (K) -> V): (K) -> V
	local held: { [K]: V } = {}
	return function(key: K): V
		local value = held[key]
		if value == nil then
			value = build(key)
			held[key] = value
		end
		return value
	end
end

local function cellArray<T>(count: number, initial: T): { Cell<T> }
	local cells = table.create<<Cell<T>>>(count)
	for index = 1, count do
		cells[index] = Compose.cell(initial)
	end
	return cells
end

local function namedGroup(name: string, children: { unknown }): Compose.Props
	local props: Compose.Props = {}
	for key, value in children do
		props[key] = value
	end
	props.Name = name
	return props
end

local function plainNodes(environment: Environment.Environment, made: { Instance })
	return function(class: string, parent: Instance, properties: { [string]: unknown }): Instance
		local node = environment.Instance.new(class)
		for key, value in properties do
			node[key] = value
		end
		node.Parent = parent
		table.insert(made, node)
		return node
	end
end

local function mountList(context: ComposeContext, count: number, child: (index: number) -> Compose.Node): () -> ()
	local dispose = context.runtime.mount(function(): Compose.Node
		local children = table.create<<Compose.Node>>(count)
		for index = 1, count do
			children[index] = child(index)
		end
		return context.runtime.constructors.Frame(children)
	end, context.container)
	return dispose
end

local function buildList(context: Context, count: number, text: (index: number) -> string): (Instance, { Instance })
	local Instance = context.env.Instance
	local made = table.create<<Instance>>(count + 1)
	local frame = Instance.new "Frame"
	made[1] = frame
	for index = 1, count do
		local label = Instance.new "TextLabel"
		label.Text = text(index)
		label.Parent = frame
		made[index + 1] = label
	end
	frame.Parent = context.container
	return frame, made
end

local function destroyList(nodes: { Instance })
	for index = #nodes, 1, -1 do
		nodes[index]:Destroy()
		nodes[index] = nil
	end
end

local function destroyMap(nodes: { [number]: Instance })
	for id, node in nodes do
		node:Destroy()
		nodes[id] = nil
	end
end

local FREQUENCY = 2 * math.pi / 0.3
local STIFFNESS = FREQUENCY * FREQUENCY
local DRAG = 2 * FREQUENCY
local FIXED = 1 / 120

local function stepSprings(position: { number }, velocity: { number }, target: { number })
	local remaining = 1 / 60
	while remaining > 0 do
		local h = if remaining > FIXED then FIXED else remaining
		remaining -= h
		for index = 1, #position do
			local offset = position[index] - target[index]
			local acceleration = -STIFFNESS * offset - DRAG * velocity[index]
			velocity[index] += acceleration * h
			position[index] += velocity[index] * h
		end
	end
end

return {
	compose = compose,
	sequence = sequence,
	cached = cached,
	cellArray = cellArray,
	namedGroup = namedGroup,
	plainNodes = plainNodes,
	mountList = mountList,
	buildList = buildList,
	destroyList = destroyList,
	destroyMap = destroyMap,
	stepSprings = stepSprings,
}
