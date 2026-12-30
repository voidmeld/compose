--!strict

local Test = require "../harness"
local Support = require "../support"
local Work = require "../support/work"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FIRST_SCREEN: { [string]: string } = {
	["core/"] = "dynamic features host init types",
	["core/ownership/"] = "active entries nodes owner",
	["core/reactive/"] = "cell evaluation graph listeners reactor tracking types",
	["core/runtime/"] = "children constructors init props",
	["roblox/"] = "engine init",
}
describe("start-up work", function()
	it("loads only the modules that a first screen uses", function()
		local work = Work.create "src"
		local loadAdapter: (string) -> typeof(require "../../src/roblox") = work.load
		local emulator = Support.emulator()
		local runtime = loadAdapter("src/roblox").createRuntime(emulator.engine)
		local dispose = runtime.mount(function()
			return runtime.create "Frame" {}
		end, emulator.createInstance "Folder")
		local expected: { string } = {}
		for directory, names in FIRST_SCREEN do
			for name in string.gmatch(names, "%S+") do
				table.insert(expected, `src/{directory}{name}.luau`)
			end
		end
		table.sort(expected)
		expect(work.modules()):toEqual(expected)
		dispose()
		runtime:dispose()
	end)
end)

return nil
