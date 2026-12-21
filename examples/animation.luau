--!strict

local Compose = require "../src/core"
local TestScene = require "../test-scene"

local FRAME = 1 / 60

local function numberValue(value: unknown): number
	assert(type(value) == "number")
	return value
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors

	local open = Compose.cell(false)
	local calm = Compose.cell(false)
	local revealed = Compose.cell(0)
	local announced = Compose.cell(false)

	local cue: Compose.Sequence? = nil
	local dispose, panel = runtime.mount(function()
		local height = runtime.spring(function(use): number
			return if use(open) then 200 else 0
		end, { period = 0.3, reducedMotion = calm })
		local opacity = runtime.tween(function(use): number
			return if use(open) then 1 else 0
		end, { seconds = 0.2, ease = Compose.easing.outQuad, reducedMotion = calm })
		cue = runtime.sequence {
			autoplay = false,
			reducedMotion = calm,
			steps = {
				{ wait = 0.1 },
				{
					tween = { seconds = 0.2 },
					sample = function(progress: number)
						revealed:set(progress)
					end,
				},
				{
					run = function()
						announced:set(true)
					end,
				},
			},
		}
		return Host.Panel {
			Height = height,
			Opacity = opacity,
			Revealed = revealed,
			Announced = announced,
		}
	end, test.root)
	local sequence = assert(cue)

	local function frames(count: number)
		for _ = 1, count do
			test.step(FRAME)
		end
	end
	local function read(property: string): number
		return numberValue(test.propertyOf(panel, property))
	end

	open:set(true)
	sequence.play()
	frames(6)
	local midHeight, midOpacity = read "Height", read "Opacity"
	assert(midHeight > 0 and midHeight < 200, "a spring moves towards its target over frames")
	assert(midOpacity > 0 and midOpacity < 1, "a tween follows its easing curve over its seconds")
	assert(test.propertyOf(panel, "Announced") == false, "a sequence runs its steps in order")

	frames(120)
	assert(read "Height" == 200 and read "Opacity" == 1, "both values land exactly on their target")
	assert(test.propertyOf(panel, "Announced") == true and read "Revealed" == 1, "the sequence completed")
	assert(test.counts().frameListeners == 0, "settled animations hold no frame listener")

	calm:set(true)
	announced:set(false)
	open:set(false)
	sequence.play()
	runtime:settle()
	local snapped = read "Height" == 0 and read "Opacity" == 0 and test.propertyOf(panel, "Announced") == true
	assert(snapped, "reduced motion reaches each target without interpolating")
	assert(test.counts().frameListeners == 0, "reduced motion holds no frame listener")

	dispose()
	return ("moving %s, settled, snapped %s"):format(tostring(midHeight < 200), tostring(snapped))
end

return {
	name = "animation",
	what = "a spring, a tween and a sequence over frames, then all three under reduced motion",
	expected = "moving true, settled, snapped true",
	run = run,
}
