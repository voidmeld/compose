--!strict

local Compose = require "../src/core"
local TestScene = require "../test-scene"

return function()
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	return test, runtime, runtime.constructors
end
