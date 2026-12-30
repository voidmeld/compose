--!strict
--!native

local CoreTypes = require "../types"
local Ramp = require "./ramp"
local Codec = require "./codec"
local Easing = require "./easing"
local Host = require "../host"
local Owner = require "../ownership/owner"
local Spring = require "./spring"
local Types = require "../reactive/types"
local cellModule = require "../reactive/cell"
local MotionSet = require "./motion-set"
local Options = require "./motion-options"
local createScalarMotion = require "./motion-scalar"

export type ReducedMotion = CoreTypes.ReducedMotion
export type SpringOptions = CoreTypes.SpringOptions
export type Duration = CoreTypes.Duration
export type TweenOptions = CoreTypes.TweenOptions
export type Motion<T> = CoreTypes.Motion<T>

type Settings = {
	[number]: number,
	ease: Easing.Easing?,
	duration: (() -> number)?,
}

type State<T> = Spring.State & {
	slot: number,
	current: { number },
	target: { number },
	reference: { number },
	output: Types.Node & Types.Value<T>,
	activity: { active: boolean, value: Types.Value<boolean>? },
	settings: Settings,
}

local function advance<T>(state: State<T>, delta: number, codec: Codec.Codec<T>): boolean
	local current, target, reference = state.current, state.target, state.reference
	local settings = state.settings
	local arrived: boolean
	if settings.ease == nil then
		Spring.advance(state, target, delta, settings[1], settings[2])
		arrived = Spring.atRest(state, target, reference, settings[3])
		if arrived then
			Spring.settle(state, target)
		end
		if state.position ~= current then
			for index = 1, codec.arity do
				current[index] = state.position[index]
			end
		end
	else
		settings[1] = math.min(settings[1] + delta, settings[2])
		arrived = settings[1] >= settings[2]
		local t = (settings.ease or Easing.linear)(settings[1] / settings[2])
		for index = 1, codec.arity do
			current[index] = if arrived
				then target[index]
				else reference[index] + (target[index] - reference[index]) * t
		end
	end
	local normalise = codec.normalise
	if normalise ~= nil then
		normalise(current)
	end
	state.output:set(codec.decode(current))
	return arrived
end

local function createMotion<T>(
	host: Host.Host,
	ownerOf: (primitive: string) -> Owner.Owner,
	codec: Codec.Codec<T>,
	reactor: Types.Reactor?,
	defaultPolicy: Types.Body<boolean>?
): Motion<T>
	Codec.validate(codec)
	local set: MotionSet.Set<State<T>> = MotionSet.create<<State<T>>>()

	local function stop(state: State<T>)
		MotionSet.stop(set, state, state.activity)
	end
	local release = MotionSet.releaser(set, stop)

	local function sweep(delta: number)
		while set.cursor < set.limit do
			set.cursor += 1
			local state = set.members[set.cursor]
			if state and advance(state, delta, codec) then
				stop(state)
			end
		end
	end

	local onFrame = MotionSet.dispatcher(set, reactor, sweep)

	local function animate(
		primitive: string,
		source: Types.Body<T>,
		settings: Settings,
		reducedMotion: Types.Body<boolean>?
	): Types.ReadOnlyValue<T>
		local frames = Options.framesOf(host, primitive)
		local owner = ownerOf(primitive)
		local state: State<T>? = nil
		local typeName = ""
		Owner.watching().effectHeld(owner, function(use)
			local wanted = source(use)
			local reduced = reducedMotion ~= nil and reducedMotion(use) == true
			local currentState = state
			if currentState == nil then
				typeName = Host.typeNameOf(host, wanted)
				local current = table.create(codec.arity, 0)
				local target = table.create(codec.arity, 0)
				local reference = table.create(codec.arity, 0)
				codec.encode(wanted, current)
				codec.encode(wanted, target)
				codec.encode(wanted, reference)
				local created: State<T> = {
					slot = 0,
					current = current,
					target = target,
					reference = reference,
					position = if settings.ease == nil and codec.normalise then table.clone(current) else current,
					velocity = if settings.ease then reference else table.create(codec.arity, 0),
					arity = codec.arity,
					output = cellModule.nodeCell(wanted),
					activity = { active = false },
					settings = settings,
				}
				state = created
				created.output.activity = created.activity
				Owner.holdSubject(owner, release, created)
				return
			end
			if Host.typeNameOf(host, wanted) ~= typeName then
				return Options.typeChanged(primitive, typeName, Host.typeNameOf(host, wanted))
			end
			local current, target, reference = currentState.current, currentState.target, currentState.reference
			for index = 1, codec.arity do
				reference[index] = current[index]
			end
			codec.encode(wanted, target)
			if reduced then
				stop(currentState)
				if settings.ease == nil then
					Spring.settle(currentState, target)
				end
				for index = 1, codec.arity do
					current[index], reference[index] = target[index], target[index]
				end
				local normalise = codec.normalise
				if normalise then
					normalise(current)
				end
				currentState.output:set(codec.decode(current))
				return
			end
			local duration = settings.duration
			if duration then
				settings[2] = Options.secondsOf(duration)
			end
			if settings.ease then
				settings[1] = 0
			end
			if currentState.slot == 0 and not Owner.isDisposed(owner) then
				MotionSet.start(set, currentState, currentState.activity, frames, onFrame)
			end
		end)
		local output: Types.ReadOnlyValue<T>
		if state ~= nil then
			output = state.output
		end
		return output
	end

	local function spring(source: Types.Body<T>, options: SpringOptions?): Types.ReadOnlyValue<T>
		local stiffness, drag, tolerance = Options.springSettings(options)
		local policy = Options.policyOf(if options ~= nil then options.reducedMotion else nil, "spring")
			or defaultPolicy
		return animate("spring", source, { stiffness, drag, tolerance }, policy)
	end

	local function tween(source: Types.Body<T>, options: TweenOptions?): Types.ReadOnlyValue<T>
		local seconds, duration = Options.tweenDuration(options)
		local ease = if options and options.ease then options.ease else Easing.linear
		local policy = Options.policyOf(if options ~= nil then options.reducedMotion else nil, "tween") or defaultPolicy
		return animate("tween", source, { 0, seconds, ease = ease, duration = duration }, policy)
	end

	return {
		spring = spring,
		tween = tween,
		running = Options.running,
		ramp = Ramp.createRamps(tween, ownerOf, defaultPolicy),
	}
end

return {
	policyOf = Options.policyOf,
	createMotion = createMotion,
	createScalarMotion = createScalarMotion,
}
