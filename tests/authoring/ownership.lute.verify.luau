--!strict
local Check = require "../../authoring/checks/ownership"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
describe("ownership checks", function()
	it("reports direct creation and accepts an adopted clone", function()
		local policy: Check.Policy = {
			scoped = function()
				return true
			end,
			rootCore = "Root",
			runtime = "Runtime",
			rootPrefix = "roots/",
			mounts = {},
			foreignAllowed = function()
				return false
			end,
		}
		expect(Check.lintFile("Panel", "Instance.new('Part')", policy)[1].rule):toBe "instance-new"
		expect(#Check.lintFile("Panel", "adopt(template:Clone())", policy)):toBe(0)
	end)
end)
return nil
