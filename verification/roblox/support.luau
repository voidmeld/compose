--!strict

local Compose = require "../../src/core"

export type Check = {
	id: string,
	name: string,
	requires: { string }?,
	run: (container: Instance) -> string,
}

local FRAMES = 60

local function reserve<T>(count: number): { T }
	local create: (number, T?) -> { T } = table.create
	return create(count)
end

local function assertThat(condition: boolean, message: string)
	if not condition then
		error(message, 0)
	end
end

local function instance(value: unknown): Instance
	assert(typeof(value) == "Instance", "expected a native Instance")
	return value
end

local function gui(value: unknown): GuiObject
	local object = instance(value)
	assert(object:IsA "GuiObject", "expected a native GuiObject")
	return object
end

local function medianFrame(body: (number) -> ()): number
	local samples: { number } = reserve<<number>>(FRAMES)
	for tick = 1, FRAMES do
		local started = os.clock()
		body(tick)
		samples[tick] = os.clock() - started
	end
	table.sort(samples)
	return samples[(FRAMES // 2) + 1]
end

local function measure(
	runtime: Compose.Runtime,
	container: Instance,
	build: () -> Compose.Node,
	frame: (number) -> (),
	label: string,
	frameLabel: string?
): string
	local started = os.clock()
	local dispose = runtime.mount(build, container)
	local cold = os.clock() - started
	local median = medianFrame(frame)
	local released = os.clock()
	dispose()
	local teardown = os.clock() - released
	return ("%s cold %.2f ms, %s %.1f us, teardown %.2f ms"):format(
		label,
		cold * 1000,
		frameLabel or "frame",
		median * 1e6,
		teardown * 1000
	)
end

local function playerScreen(name: string): ScreenGui
	local player = assert(game:GetService("Players").LocalPlayer, "a client player")
	local screen = Instance.new "ScreenGui"
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.Parent = player:WaitForChild "PlayerGui"
	return screen
end

local function settleFrames()
	for _ = 1, 6 do
		game:GetService("RunService").RenderStepped:Wait()
	end
end

return {
	reserve = reserve,
	assertThat = assertThat,
	instance = instance,
	gui = gui,
	medianFrame = medianFrame,
	measure = measure,
	playerScreen = playerScreen,
	settleFrames = settleFrames,
}
