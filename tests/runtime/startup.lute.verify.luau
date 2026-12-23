--!strict

local Test = require "../harness"
local Support = require "../support"
local Work = require "../support/work"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("start-up work", function()
	it("loads only the modules that a first screen uses", function()
		local work = Work.create "src"
		local loadAdapter: (string) -> typeof(require "../../src/roblox") = work.load
		local emulator = Support.emulator()
		local runtime = loadAdapter("src/roblox").createRuntime(emulator.engine)
		local dispose = runtime.mount(function()
			return runtime.create "Frame" {}
		end, emulator.createInstance "Folder")
		expect(work.modules()):toEqual {
			"src/core/dynamic.luau",
			"src/core/host.luau",
			"src/core/init.luau",
			"src/core/ownership/active.luau",
			"src/core/ownership/nodes.luau",
			"src/core/ownership/owner.luau",
			"src/core/ownership/types.luau",
			"src/core/reactive/cell.luau",
			"src/core/reactive/evaluation.luau",
			"src/core/reactive/formula.luau",
			"src/core/reactive/graph.luau",
			"src/core/reactive/reactor.luau",
			"src/core/reactive/types.luau",
			"src/core/reactive/watch.luau",
			"src/core/runtime/children.luau",
			"src/core/runtime/init.luau",
			"src/core/runtime/props.luau",
			"src/core/types.luau",
			"src/roblox/engine.luau",
			"src/roblox/init.luau",
		}
		dispose()
		runtime:dispose()
	end)
end)

return nil
