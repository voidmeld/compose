--!strict
--!native

local Codec = require "./codec"
local CoreTypes = require "../types"
local Easing = require "./easing"
local Host = require "../host"
local MotionSet = require "./motion-set"
local Options = require "./motion-options"
local Owner = require "../ownership/owner"
local Ramp = require "./ramp"
local Types = require "../reactive/types"
local cellModule = require "../reactive/cell"

type Motion<T> = CoreTypes.Motion<T>
type SpringOptions = CoreTypes.SpringOptions
type TweenOptions = CoreTypes.TweenOptions
type State = {
	[number]: number,
	ease: Easing.Easing?,
	duration: (() -> number)?,
	output: (Types.Node & Types.Value<number>)?,
	active: boolean,
	value: Types.Value<boolean>?,
	slot: number,
	source: Types.Body<number>,
	policy: Types.Body<boolean>?,
}

local FIXED_STEP = 1 / 120
local MAX_DELTA = 0.25

local function requireNumber(wanted: unknown): number
	if type(wanted) ~= "number" then
		return Codec.notANumber(wanted)
	end
	return wanted
end

local function createScalarMotion(
	host: Host.Host,
	ownerOf: (primitive: string) -> Owner.Owner,
	reactor: Types.Reactor?,
	defaultPolicy: Types.Body<boolean>?
): Motion<number>
	local set: MotionSet.Set<State> = MotionSet.create<<State>>()

	local function stop(state: State)
		MotionSet.stop(set, state, state)
	end
	local release = MotionSet.releaser(set, stop)

	local function sweep(delta: number)
		local members = set.members
		local simulated = if delta > 0 then (if delta > MAX_DELTA then MAX_DELTA else delta) else 0
		local cursor, limit = set.cursor, set.limit
		while cursor < limit do
			cursor += 1
			set.cursor = cursor
			local state = members[cursor]
			local output = if state ~= nil then state.output else nil
			if state == nil or output == nil then
				continue
			end
			local ease = state.ease
			local position, target = state[1], state[3]
			local arrived: boolean
			if ease == nil then
				local velocity = state[2]
				local stiffness, drag = state[5], state[6]
				local remaining = simulated
				while remaining > 0 do
					local step = if remaining > FIXED_STEP then FIXED_STEP else remaining
					remaining -= step
					velocity += (-stiffness * (position - target) - drag * velocity) * step
					position += velocity * step
				end
				local epsilon = state[4]
				arrived = math.abs(position - target) <= epsilon and math.abs(velocity) * FIXED_STEP <= epsilon
				state[2] = if arrived then 0 else velocity
			else
				local duration = state[6]
				local elapsed = math.min(state[5] + delta, duration)
				state[5] = elapsed
				arrived = elapsed >= duration
				if not arrived then
					local reference = state[4]
					position = reference + (target - reference) * ease(elapsed / duration)
				end
			end
			if arrived then
				position = target
			end
			state[1] = position
			output:set(position)
			if arrived then
				stop(state)
			end
		end
	end

	local onFrame = MotionSet.dispatcher(set, reactor, sweep)

	local function retarget(state: State, owner: Owner.Owner, frames: Host.Frames, use: Types.Use)
		local wanted: unknown = state.source(use)
		local policy = state.policy
		local reduced = policy ~= nil and policy(use) == true
		local output = state.output
		local ease = state.ease
		if output == nil then
			local initial = requireNumber(wanted)
			local created = cellModule.nodeCell(initial)
			state[1], state[3] = initial, initial
			if ease ~= nil then
				state[4] = initial
			end
			created.activity = state
			state.output = created
			Owner.holdSubject(owner, release, state)
			return
		end
		if type(wanted) ~= "number" then
			local primitive = if ease == nil then "spring" else "tween"
			return Options.typeChanged(primitive, Host.typeNameOf(host, state[3]), Host.typeNameOf(host, wanted))
		end
		if ease == nil then
			local tolerance = state[7]
			local travelled = math.abs(state[1] - wanted) * tolerance
			state[4] = if travelled > tolerance then travelled else tolerance
		else
			state[4] = state[1]
		end
		state[3] = wanted
		if reduced then
			stop(state)
			state[1] = wanted
			state[2] = 0
			state[4] = if ease == nil then state[7] else wanted
			output:set(wanted)
			return
		end
		local duration = state.duration
		if duration then
			state[6] = Options.secondsOf(duration)
		end
		if ease then
			state[5] = 0
		end
		if state.slot == 0 and not Owner.isDisposed(owner) then
			MotionSet.start(set, state, state, frames, onFrame)
		end
	end

	local function animate(
		primitive: string,
		source: Types.Body<number>,
		a: number,
		b: number,
		c: number,
		ease: Easing.Easing?,
		duration: (() -> number)?,
		policy: Types.Body<boolean>?
	): Types.ReadOnlyValue<number>
		local frames = Options.framesOf(host, primitive)
		local owner = ownerOf(primitive)
		local state: State = {
			0,
			0,
			0,
			c,
			a,
			b,
			c,
			ease = ease,
			duration = duration,
			output = nil,
			active = false,
			value = nil,
			slot = 0,
			source = source,
			policy = policy,
		}
		Owner.watching().effectHeld(owner, function(use)
			retarget(state, owner, frames, use)
		end)
		local created = state.output
		local output: Types.ReadOnlyValue<number>
		if created ~= nil then
			output = created
		end
		return output
	end

	local function spring(source: Types.Body<number>, options: SpringOptions?): Types.ReadOnlyValue<number>
		local stiffness, drag, tolerance = Options.springSettings(options)
		local policy = Options.policyOf(if options ~= nil then options.reducedMotion else nil, "spring")
		return animate("spring", source, stiffness, drag, tolerance, nil, nil, policy or defaultPolicy)
	end

	local function tween(source: Types.Body<number>, options: TweenOptions?): Types.ReadOnlyValue<number>
		local seconds, duration = Options.tweenDuration(options)
		local ease = if options and options.ease then options.ease else Easing.linear
		local policy = Options.policyOf(if options ~= nil then options.reducedMotion else nil, "tween")
		return animate("tween", source, 0, seconds, 0, ease, duration, policy or defaultPolicy)
	end

	return {
		spring = spring,
		tween = tween,
		running = Options.running,
		ramp = Ramp.createRamps(tween, ownerOf, defaultPolicy),
	}
end

return createScalarMotion
