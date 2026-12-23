--!strict
--!native

local CoreTypes = require "../types"
local Reactors = require "../reactive/reactor"
local Diagnostics = require "../diagnostics"
local Host = require "../host"
local Owner = require "../ownership/owner"
local ownedFrame = require "../ownership/frame"
local cellModule = require "../reactive/cell"

export type Direction = CoreTypes.TimelineDirection

export type Options = CoreTypes.TimelineOptions

export type Timeline = CoreTypes.Timeline

local function positive(name: string, value: number)
	local infinite = value == math.huge
	if value ~= value or value <= 0 or (infinite and name ~= "repeats") then
		return Diagnostics.raise("animation/timeline-option", ("timeline %s must be greater than zero"):format(name), {
			option = name,
			actual = tostring(value),
			expected = "a number greater than zero",
		})
	end
end

local function createTimelines(host: Host.Host, ownerOf: (primitive: string) -> Owner.Owner)
	local function timeline(options: Options?): Timeline
		local frames = host.frames
		if frames == nil then
			return Diagnostics.raise("animation/no-frames", ("host %q cannot drive a timeline"):format(host.name), {
				contract = "a timeline needs a frame loop, which is the host frames capability",
				fix = "implement host.frames.onFrame and host.frames.now, or drive time outside Compose",
			})
		end
		local loop = frames
		local owner = ownerOf "timeline"

		local settings: Options = if options ~= nil then options else {}
		local duration = if settings.duration ~= nil then settings.duration else 1
		local delay = if settings.delay ~= nil then settings.delay else 0
		local repeats = if settings.repeats ~= nil then settings.repeats else 1
		local direction: Direction = if settings.direction ~= nil then settings.direction else "normal"
		local scale = if settings.scale ~= nil then settings.scale else 1
		positive("duration", duration)
		positive("repeats", repeats)
		positive("scale", scale)
		if delay < 0 or delay ~= delay then
			return Diagnostics.raise("animation/timeline-option", "timeline delay must not be negative", {
				option = "delay",
				actual = tostring(delay),
				expected = "zero or more seconds",
			})
		end

		local progress = cellModule.cell(0)
		local elapsed = cellModule.cell(0)
		local moving = cellModule.cell(false)
		local completed = cellModule.cell(false)

		local clock = 0

		local function publish(): boolean
			local since = clock - delay
			if since < 0 then
				progress:set(0)
				elapsed:set(0)
				return false
			end
			elapsed:set(since)

			local run = since / duration
			local finished = run >= repeats
			local index: number
			local fraction: number
			if finished then
				local whole = math.floor(repeats)
				if repeats == whole then
					index = whole - 1
					fraction = 1
				else
					index = whole
					fraction = repeats - whole
				end
			else
				index = math.floor(run)
				fraction = run - index
			end
			if direction == "alternate" and index % 2 == 1 then
				fraction = 1 - fraction
			end
			progress:set(fraction)
			return finished
		end

		local pump: ownedFrame.Pump
		local function stop()
			pump.stop()
			if moving:peek() then
				moving:set(false)
			end
		end

		local reactor = Owner.reactorOf(owner)
		local pendingDelta = 0
		local function stepFrame()
			clock += pendingDelta * scale
			if publish() then
				completed:set(true)
				stop()
			end
		end
		local function onFrame(delta: number)
			pendingDelta = delta
			Reactors.batch(reactor, stepFrame)
		end

		local function start()
			if Owner.isDisposed(owner) or moving:peek() or completed:peek() then
				return
			end
			pump.start()
			moving:set(true)
		end

		pump = ownedFrame(owner, loop.onFrame, onFrame)
		Owner.own(owner, stop)

		local function play()
			Reactors.batch(reactor, start)
		end

		local function pause()
			Reactors.batch(reactor, stop)
		end

		local seekSeconds = 0
		local function applySeek()
			clock = math.max(0, seekSeconds) + delay
			local finished = publish()
			completed:set(finished)
			if finished then
				stop()
			end
		end
		local function seek(_self: Timeline, seconds: number)
			if Owner.isDisposed(owner) then
				return
			end
			seekSeconds = seconds
			Reactors.batch(reactor, applySeek)
		end

		local function applyRestart()
			clock = 0
			completed:set(false)
			publish()
			start()
		end
		local function restart()
			if Owner.isDisposed(owner) then
				return
			end
			Reactors.batch(reactor, applyRestart)
		end

		local function setScale(_self: Timeline, next: number)
			positive("scale", next)
			scale = next
		end

		Reactors.batch(reactor, function()
			publish()
			if settings.autoplay ~= false then
				start()
			end
		end)
		local self: Timeline = {
			progress = progress,
			elapsed = elapsed,
			moving = moving,
			completed = completed,
			play = play,
			pause = pause,
			seek = seek,
			restart = restart,
			setScale = setScale,
		}
		return self
	end

	return { timeline = timeline }
end

return {
	createTimelines = createTimelines,
}
