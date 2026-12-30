--!strict
--!native

local Entries = require "./entries"
local Evaluation = require "../reactive/evaluation"
local watchModule = require "../reactive/watch"
local inspecting = Evaluation.inspecting
local own = Entries.own
local start = watchModule.start
local WATCH, GUARDED = watchModule.WATCH, watchModule.GUARDED
local terminalModule: typeof(require "../reactive/terminal")? = nil

local function terminal(): typeof(require "../reactive/terminal")
	local loaded = terminalModule or require "../reactive/terminal"
	terminalModule = loaded
	return loaded
end
local reactorOf = Entries.reactorOf
local holdSubject = Entries.holdSubject
local releaseReactive = Evaluation.nodes.releaseReactive

type Dispose = Evaluation.Dispose
type Owner = Evaluation.Owner

local function guarded(boundary: { report: (unknown) -> () }?, body: (Evaluation.Use) -> ()): (Evaluation.Use) -> ()
	if boundary == nil then
		return body
	end
	return function(use: Evaluation.Use)
		local ok, failure: unknown = pcall(body, use)
		if not ok then
			boundary.report(failure)
		end
	end
end

local function held(owner: Owner, after: Dispose?, ok: boolean, dispose: Dispose): Dispose
	if not ok then
		if after ~= nil then
			after()
		end
		error(dispose, 0)
	end
	return own(owner, dispose, after)
end

local function noteWatch(owner: Owner)
	if inspecting.active then
		(require "./inspect").watch(owner)
	end
end

local function watch(owner: Owner, body: (use: Evaluation.Use) -> (), label: string?, after: Dispose?): Dispose
	noteWatch(owner)
	local boundary = owner.boundary
	local class = if boundary ~= nil then GUARDED else WATCH
	return held(owner, after, pcall(start, reactorOf(owner), guarded(boundary, body), class, label, owner, nil))
end

local function watchHeld(owner: Owner, body: (use: Evaluation.Use) -> ()): Dispose
	noteWatch(owner)
	local boundary = owner.boundary
	local class = if boundary ~= nil then GUARDED else WATCH
	local run = guarded(boundary, body)
	return held(owner, nil, pcall(start, reactorOf(owner), run, class, nil, owner, true))
end

local function watchTerminal(owner: Owner, body: (use: Evaluation.Use) -> (), after: Dispose?): Dispose
	noteWatch(owner)
	return held(
		owner,
		after,
		pcall(start, reactorOf(owner), guarded(owner.boundary, body), terminal().TERMINAL, nil, nil, nil)
	)
end

local function watchStatic<T>(
	owner: Owner,
	producer: Evaluation.ReadOnlyValue<T>,
	body: (value: T) -> (),
	after: Dispose?
): Dispose
	noteWatch(owner)
	local boundary = owner.boundary
	if boundary == nil then
		return held(owner, after, pcall(watchModule.watchStatic, reactorOf(owner), producer, body))
	end
	local run = guarded(boundary, function(use: Evaluation.Use)
		body(use(producer))
	end)
	return held(owner, after, pcall(start, reactorOf(owner), run, GUARDED, nil, nil, nil))
end

local function propEffectHeld(
	owner: Owner,
	source: (use: Evaluation.Use) -> ...unknown,
	write: (subject: {}, key: string, value: unknown) -> (),
	liveRead: ((subject: {}, key: string) -> unknown)?,
	subject: {},
	key: string,
	unwritten: unknown
): Evaluation.Node?
	noteWatch(owner)
	local node = terminal().propEffectNode(reactorOf(owner), source, write, liveRead, subject, key, unwritten)
	if node == nil then
		return nil
	end
	holdSubject(owner, releaseReactive, node)
	return node
end

local function effectHeld(owner: Owner, body: (use: Evaluation.Use) -> ()): Evaluation.Node?
	noteWatch(owner)
	local boundary = owner.boundary
	local run = guarded(boundary, body)
	local node = watchModule.begin(reactorOf(owner), run, if boundary ~= nil then GUARDED else terminal().TERMINAL)
	if node.effect == nil then
		return nil
	end
	holdSubject(owner, releaseReactive, node)
	return node
end

return {
	watch = watch,
	watchHeld = watchHeld,
	watchStatic = watchStatic,
	watchTerminal = watchTerminal,
	propEffectHeld = propEffectHeld,
	effectHeld = effectHeld,
}
