--!strict

local Compose = require "../src/core"
local TestScene = require "../test-scene"

local FRAME = 1 / 60

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors

	local speed = 120
	local order: { string } = {}

	local function Marker(): Compose.Node
		local distance = Compose.cell(0)
		local sampled = Compose.cell(0)
		runtime.onFrame(function(delta)
			distance:set(distance:peek() + speed * delta)
			table.insert(order, "move")
		end)
		runtime.onFrame(function()
			sampled:set(distance:peek())
			table.insert(order, "sample")
		end, { phase = "late", priority = 1 })
		return Host.Marker { Distance = distance, Sampled = sampled }
	end

	local dispose, marker = runtime.mount(Marker, test.root)
	assert(test.counts().frameListeners == 2, "the shared clock and the named phase each hold one listener")

	for _ = 1, 30 do
		test.step(FRAME)
		test.stepPhase("late", FRAME)
	end
	local distance = test.propertyOf(marker, "Distance")
	assert(type(distance) == "number")
	assert(test.propertyOf(marker, "Sampled") == distance, "the later phase reads what the shared clock wrote")
	assert(order[1] == "move" and order[2] == "sample", "phases run in the order the host steps them")

	dispose()
	assert(test.counts().frameListeners == 0, "disposing the mount releases both frame bindings")
	test.step(FRAME)
	return ("moved %d studs in %d frames, then stopped"):format(math.round(distance), #order / 2)
end

return {
	name = "frame-binding",
	what = "owned per-frame work on the shared clock and in a named phase, released with its owner",
	expected = "moved 60 studs in 30 frames, then stopped",
	run = run,
}
