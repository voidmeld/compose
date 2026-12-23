--!strict
local Compose = require "../src/core"
local TestScene = require "../test-scene"
local FRAME = 1 / 60

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors
	local open, calm, revealed, announced =
		Compose.cell(false), Compose.cell(false), Compose.cell(0), Compose.cell(false)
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
					sample = function(p: number)
						revealed:set(p)
					end,
				},
				{
					run = function()
						announced:set(true)
					end,
				},
			},
		}
		return Host.Panel { Height = height, Opacity = opacity, Revealed = revealed, Announced = announced }
	end, test.root)
	local sequence = assert(cue)
	local function frames(n: number)
		for _ = 1, n do
			test.step(FRAME)
		end
	end
	local function read(prop: string): number
		local v = test.propertyOf(panel, prop)
		assert(type(v) == "number")
		return v
	end

	open:set(true)
	sequence.play()
	frames(6)
	local midHeight, midOpacity = read "Height", read "Opacity"
	assert(
		midHeight > 0
			and midHeight < 200
			and midOpacity > 0
			and midOpacity < 1
			and test.propertyOf(panel, "Announced") == false,
		"mid-motion mismatch"
	)
	frames(120)
	assert(
		read "Height" == 200
			and read "Opacity" == 1
			and test.propertyOf(panel, "Announced") == true
			and read "Revealed" == 1
			and test.counts().frameListeners == 0,
		"settled mismatch"
	)

	calm:set(true)
	announced:set(false)
	open:set(false)
	sequence.play()
	runtime:settle()
	local snapped = read "Height" == 0 and read "Opacity" == 0 and test.propertyOf(panel, "Announced") == true
	assert(snapped and test.counts().frameListeners == 0, "reduced motion mismatch")
	dispose()
	return ("moving %s, settled, snapped %s"):format(tostring(midHeight < 200), tostring(snapped))
end

return {
	name = "animation",
	what = "a spring, a tween and a sequence over frames, then all three under reduced motion",
	expected = "moving true, settled, snapped true",
	run = run,
}
