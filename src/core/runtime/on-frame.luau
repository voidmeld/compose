--!strict

local CoreTypes = require "../types"
local Diagnostics = require "../diagnostics"
local Host = require "../host"
local Owner = require "../ownership/owner"
local Types = require "../reactive/types"
local ownedFrame = require "../ownership/frame"

export type Options = CoreTypes.FrameOptions

return function(host: Host.Host, ownerOf: (string) -> Owner.Owner)
	return function(listener: (delta: number) -> (), options: Options?): Types.Dispose
		local owner = ownerOf "onFrame"
		local frames = host.frames
		if frames == nil then
			return Diagnostics.raise("frames/no-frames", ("host %q cannot run per-frame work"):format(host.name), {
				contract = "a per-frame binding needs the host frames capability",
				fix = "implement host.frames.onFrame and host.frames.now",
			})
		end
		if type(listener) ~= "function" then
			return Diagnostics.raise("frames/not-a-listener", "onFrame needs a function that receives the delta", {
				actual = Diagnostics.describe(listener),
				expected = "a function (delta: number) -> ()",
			})
		end
		local phase = if options ~= nil then options.phase else nil
		local priority = if options ~= nil then options.priority else nil
		local subscribe = frames.onFrame
		if phase ~= nil then
			local phased = frames.onPhase
			if phased == nil then
				return Diagnostics.raise("frames/no-phases", ("host %q has one frame phase"):format(host.name), {
					key = "phase",
					actual = Diagnostics.describe(phase),
					contract = "a named phase needs host.frames.onPhase",
					fix = "omit phase to run on the shared frame clock",
				})
			end
			subscribe = function(body: (number) -> ()): Host.Unsubscribe
				return phased(phase, body, priority)
			end
		elseif priority ~= nil then
			return Diagnostics.raise("frames/priority-without-phase", "onFrame priority orders a named phase", {
				key = "priority",
				fix = "name the phase that the priority orders, or omit priority",
			})
		end
		local pump = ownedFrame(owner, subscribe, listener)
		pump.start()
		return pump.stop
	end
end
