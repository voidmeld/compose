--!strict

local Codec = require "./codec"
local CoreTypes = require "../types"
local Host = require "../host"
local Nodes = require("../reactive/evaluation").nodes
local Spring = require "./spring"
local Types = require "../reactive/types"
local cellModule = require "../reactive/cell"
local watchModule = require "../reactive/watch"
local diagnostics = Codec.diagnostics

type Duration = CoreTypes.Duration
type ReducedMotion = CoreTypes.ReducedMotion
type SpringOptions = CoreTypes.SpringOptions
type TweenOptions = CoreTypes.TweenOptions

local DEFAULT_PERIOD = 0.5
local DEFAULT_DAMPING = 1
local DEFAULT_TOLERANCE = 1e-4
local DEFAULT_SECONDS = 0.25

local function running<V>(value: Types.ReadOnlyValue<V>): Types.ReadOnlyValue<boolean>
	local node = Nodes.asValueNode(value)
	local activity = if node ~= nil then node.activity else nil
	if activity == nil then
		return diagnostics().raise("animation/not-animated", "running needs an animated value", {
			expected = "a spring, tween or ramp value",
		})
	end
	local signal = activity.value
	if signal == nil then
		local created = cellModule.cell(activity.active)
		activity.value = created
		return created
	end
	return signal
end

local function framesOf(host: Host.Host, primitive: string): Host.Frames
	local frames = host.frames
	if frames == nil then
		return diagnostics().raise("animation/no-frames", ("host %q cannot drive %s"):format(host.name, primitive), {
			contract = "animation needs a frame loop, which is the host frames capability",
			fix = "implement host.frames.onFrame and host.frames.now, or animate outside Compose",
		})
	end
	return frames
end

local function policyOf(value: ReducedMotion?, primitive: string): Types.Body<boolean>?
	if value == nil or type(value) == "function" then
		return value
	end
	if cellModule.isValue(value) then
		local readable = value
		return function(use: Types.Use): boolean
			return use(readable)
		end
	end
	return diagnostics().raise(
		"animation/bad-reduced-motion",
		("%s cannot read this reduced motion policy"):format(primitive),
		{
			key = "reducedMotion",
			actual = diagnostics().describe(value),
			expected = "a cell, a formula or a body returning a boolean",
			contract = "the policy is read reactively, because the setting changes while the application runs",
		}
	)
end

local function typeChanged(primitive: string, expected: string, actual: string): ()
	return diagnostics().raise(
		"animation/type-changed",
		("%s was given a different type mid-flight"):format(primitive),
		{
			expected = expected,
			actual = actual,
			contract = "an animated value keeps one type for its lifetime",
			fix = "use show or switch to swap between differently-typed values",
		}
	)
end

local function badSeconds(seconds: unknown): never
	return diagnostics().raise("animation/bad-duration", "a tween's duration source produced a bad length", {
		actual = tostring(seconds),
		expected = "positive seconds, e.g. 0.25",
		contract = "a duration source yields positive seconds at every retarget",
	})
end

local function springSettings(options: SpringOptions?): (number, number, number)
	local period = if options ~= nil and options.period ~= nil then options.period else DEFAULT_PERIOD
	local damping = if options ~= nil and options.damping ~= nil then options.damping else DEFAULT_DAMPING
	if period <= 0 then
		return diagnostics().raise("animation/bad-period", "a spring needs a positive period", {
			actual = tostring(period),
			expected = "seconds for one undamped oscillation, e.g. 0.4",
		})
	end
	local stiffness, drag = Spring.coefficients(period, damping)
	return stiffness, drag, if options ~= nil and options.tolerance ~= nil then options.tolerance else DEFAULT_TOLERANCE
end

local function tweenDuration(options: TweenOptions?): (number, (() -> number)?)
	local wanted: Duration = if options ~= nil and options.seconds ~= nil then options.seconds else DEFAULT_SECONDS
	if type(wanted) == "number" then
		if wanted <= 0 then
			return diagnostics().raise("animation/bad-duration", "a tween needs a positive duration", {
				actual = tostring(wanted),
				expected = "seconds, e.g. 0.25",
			})
		end
		return wanted, nil
	elseif type(wanted) == "function" then
		return DEFAULT_SECONDS,
			function(): number
				return watchModule.sample(function()
					return wanted(function<S>(value: Types.ReadOnlyValue<S>): S
						return value:peek()
					end)
				end)
			end
	elseif cellModule.isValue(wanted) then
		return DEFAULT_SECONDS, function(): number
			return wanted:peek()
		end
	end
	return diagnostics().raise("animation/bad-duration", "a tween duration must be seconds or a source of seconds", {
		actual = type(wanted),
		expected = "a number, a cell, a formula, or a body, e.g. 0.25",
		contract = "TweenOptions.seconds is a number or a source of one",
	})
end

local function secondsOf(duration: () -> number): number
	local seconds = duration()
	if type(seconds) ~= "number" or seconds <= 0 then
		return badSeconds(seconds)
	end
	return seconds
end

return {
	running = running,
	framesOf = framesOf,
	policyOf = policyOf,
	typeChanged = typeChanged,
	secondsOf = secondsOf,
	springSettings = springSettings,
	tweenDuration = tweenDuration,
}
