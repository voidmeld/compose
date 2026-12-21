--!strict
local Examples = require "../../examples/build-time"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("build-time examples", function()
	for _, example in Examples.all do
		it(("%s: %s"):format(example.name, example.what), function()
			expect(example.run()):toBe(example.expected)
		end)
	end
end)

return nil
