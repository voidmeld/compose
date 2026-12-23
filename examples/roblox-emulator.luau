--!strict
local Compose = require "../src/core"
local Engine = require "../src/roblox/engine"
local RobloxEmulator = require "../test-scene/roblox"
local Verify = require "@verify/src/roblox"

local function run(): string
	local inst = Verify.assertInstance
	local env = Verify.testEnvironment()
	local emu = RobloxEmulator.create(env, Verify.environmentEngine(env))
	local runtime = Compose.createRuntime(emu.adapter)
	local Host = runtime.constructors
	local rig = emu.createInstance("Model", {
		Name = "Rig",
		emu.createInstance("Humanoid", { emu.createInstance "Animator" }),
		Parent = emu.root,
	})
	local animator = inst(rig:FindFirstChildOfClass "Humanoid"):FindFirstChildOfClass "Animator"
	local clip, tier = emu.createInstance "Animation", Compose.cell(1)
	local track: Verify.Instance?, arm: Verify.Instance? = nil, nil

	local dispose, mounted = runtime.mount(function()
		return Host.ScreenGui {
			Name = "Hud",
			Host.Frame {
				Name = "Bar",
				Host.TextButton {
					Name = "Arm",
					Text = "Arm",
					Attributes = {
						Tier = function(use: Compose.Use)
							return use(tier)
						end,
					},
					Activated = function()
						inst(arm):SetAttribute("State", "armed")
						tier:set(tier:peek() + 1)
						local loaded = inst(Engine.invoke(Engine.readMember, animator, "LoadAnimation", clip))
						track = loaded
						Engine.invoke(Engine.readMember, loaded, "Play")
					end,
				},
			},
		}
	end, emu.root)

	local gui = inst(mounted)
	local button = inst(gui:FindFirstChild("Arm", true))
	arm = button
	assert(button:IsA "GuiObject" and button:GetAttribute "Tier" == 1, "mounted button mismatch")
	env.fire(button, "Activated")
	runtime:settle()
	local playing = inst(track)
	assert(
		button:GetAttribute "State" == "armed" and playing.IsPlaying and playing.ClassName == "AnimationTrack",
		"activation mismatch"
	)

	local before = env.liveObjects()
	emu.failNext "setProperty"
	assert(not pcall(function()
		runtime.mount(function()
			return Host.Frame { Name = "Doomed" }
		end, emu.root)
	end) and env.liveObjects() == before, "fault injection mismatch")

	local state, reached = tostring(button:GetAttribute "State"), tier:peek()
	dispose()
	assert(gui.Parent == nil and rig.Parent == emu.root, "disposal mismatch")
	return ("%s tier %d"):format(state, reached)
end

return {
	name = "roblox-emulator",
	what = "an Instance-shaped headless emulator: refs, methods, signals, animation, fault injection",
	expected = "armed tier 2",
	run = run,
}
