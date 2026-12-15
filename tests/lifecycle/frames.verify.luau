--!strict

local Compose = require "../../src/core"
local Host = require "../../src/core/host"
local Test = require "../harness"
local share = require "../../src/core/frames"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function source(): (Host.Frames, (number) -> ())
	local listener: ((number) -> ())? = nil
	local frames: Host.Frames = {
		now = function(): number
			return 0
		end,
		onFrame = function(body: (number) -> ()): Host.Unsubscribe
			listener = body
			return function()
				listener = nil
			end
		end,
	}
	return frames, function(delta: number)
		local body = listener
		if body then
			body(delta)
		end
	end
end

describe("shared frames", function()
	it("finishes each frame over its own listeners when a listener yields and a later frame runs meanwhile", function()
		local frames, fire = source()
		local shared = share(frames, Compose.reactor.create())
		local seen: { [string]: number } = {}
		local calls: { [string]: number } = {}
		local frame = 0
		local function listen(name: string, yieldOn: number?, once: boolean?)
			local stop: Host.Unsubscribe? = nil
			stop = shared.onFrame(function()
				calls[name] = (calls[name] or 0) + 1
				local current = frame
				if calls[name] == yieldOn then
					coroutine.yield()
				end
				seen[`{name}@{current}`] = (seen[`{name}@{current}`] or 0) + 1
				local release = stop
				if once and release then
					release()
				end
			end)
		end
		listen("first", 1)
		for index = 1, 8 do
			listen(`once{index}`, nil, true)
		end
		listen("last", 1)
		frame = 1
		local early = coroutine.create(fire)
		expect((coroutine.resume(early, 1 / 60))):toBe(true)
		frame = 2
		local late = coroutine.create(fire)
		expect((coroutine.resume(late, 1 / 60))):toBe(true)
		local earlyRan, earlyProblem = coroutine.resume(early)
		expect(earlyProblem):toBe(nil)
		expect(earlyRan):toBe(true)
		local lateRan, lateProblem = coroutine.resume(late)
		expect(lateProblem):toBe(nil)
		expect(lateRan):toBe(true)
		expect(calls.last):toBe(2)
		expect(calls.first):toBe(2)
		for index = 1, 8 do
			expect(calls[`once{index}`]):toBe(1)
		end
	end)
end)

return nil
