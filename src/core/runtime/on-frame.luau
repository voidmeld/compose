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
		local supplied: unknown = options
		if supplied ~= nil and type(supplied) ~= "table" then
			return Diagnostics.raise("frames/bad-options", "onFrame options are a table", {
				actual = Diagnostics.describe(supplied),
				expected = "{ phase: string?, priority: number? }",
				fix = 'name a phase as onFrame(listener, { phase = "PreRender" })',
			})
		end
		local phase: unknown = if options ~= nil then options.phase else nil
		local priority: unknown = if options ~= nil then options.priority else nil
		if phase ~= nil and type(phase) ~= "string" then
			return Diagnostics.raise("frames/bad-options", "an onFrame phase is a name", {
				key = "phase",
				actual = Diagnostics.describe(phase),
				expected = "a string that the host names",
			})
		end
		if priority ~= nil and (type(priority) ~= "number" or priority ~= priority) then
			return Diagnostics.raise("frames/bad-options", "an onFrame priority is a number", {
				key = "priority",
				actual = Diagnostics.describe(priority),
				expected = "a number that orders the named phase",
			})
		end
		local subscribe = frames.onFrame
		local named: string? = if type(phase) == "string" then phase else nil
		local order: number? = if type(priority) == "number" then priority else nil
		if named ~= nil then
			local phased = frames.onPhase
			if phased == nil then
				return Diagnostics.raise("frames/no-phases", ("host %q has one frame phase"):format(host.name), {
					key = "phase",
					actual = Diagnostics.describe(named),
					contract = "a named phase needs host.frames.onPhase",
					fix = "omit phase to run on the shared frame clock",
				})
			end
			subscribe = function(body: (number) -> ()): Host.Unsubscribe
				return phased(named, body, order)
			end
		elseif order ~= nil then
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
