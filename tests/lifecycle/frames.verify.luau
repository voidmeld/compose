--!strict

local Compose = require "../../src/core"
local TestScene = require "../../test-scene"
local Test = require "../harness"
local share = require "../../src/core/frames"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("shared frames", function()
	it("finishes each frame over its own listeners when a listener yields and a later frame runs meanwhile", function()
		local host = TestScene.create()
		local shared = share(assert(host.adapter.frames), Compose.reactor.create())
		local calls: { [string]: number }, expected: { [string]: number } = {}, { first = 2, last = 2 }
		local function listen(name: string, once: boolean?)
			local stop: (() -> ())? = nil
			stop = shared.onFrame(function()
				calls[name] = (calls[name] or 0) + 1
				if not once and calls[name] == 1 then
					coroutine.yield()
				elseif once and stop then
					stop()
				end
			end)
		end
		listen "first"
		for i = 1, 8 do
			listen(`once{i}`, true)
			expected[`once{i}`] = 1
		end
		listen "last"
		local early, late = coroutine.create(host.step), coroutine.create(host.step)
		expect({ (coroutine.resume(early, 1 / 60)), (coroutine.resume(late, 1 / 60)) }):toEqual { true, true }
		local earlyRan, earlyProblem = coroutine.resume(early)
		local lateRan, lateProblem = coroutine.resume(late)
		expect({ earlyRan, earlyProblem, lateRan, lateProblem }):toEqual { true, nil, true, nil }
		expect(calls):toEqual(expected)
	end)
end)

return nil
