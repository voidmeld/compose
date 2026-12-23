--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local FRAME = 1 / 60

local function step(world: Support.World, seconds: number)
	for _ = 1, math.round(seconds / FRAME) do
		world.host.step(FRAME)
	end
	world.settle()
end

local function childCount(world: Support.World, node: Compose.Node): number
	return #world.host.childrenOf(node)
end

local function mountPresence(
	world: Support.World,
	open: Compose.Value<boolean>,
	render: ((Compose.PresencePhase) -> Compose.Node | { Compose.Node })?,
	exit: (({ Compose.Node }) -> Compose.Exiting)?
): (() -> (), Compose.Node)
	local Frame = world.create "Frame"
	local body: (Compose.PresencePhase) -> Compose.Node | { Compose.Node } = render or function()
		return Frame {}
	end
	return world.runtime.mount(function()
		return Frame {
			Compose.presence(open, body, if exit then { exit = exit } else nil),
		}
	end, world.root)
end

local function timedExit(world: Support.World, duration: number): ({ Compose.Node }) -> Compose.Exiting
	return function()
		return world.runtime.timeline { duration = duration }
	end
end

describe("presence", function()
	it("retains a strict table-backed host node without reading an array member", function()
		local emulator = Support.emulator { undeclaredReads = "raise" }
		local runtime = Compose.createRuntime(emulator.adapter)
		local Frame = runtime.create "Frame"
		local open, completed, before = Compose.cell(true), Compose.cell(false), emulator.environment.liveObjects()
		local dispose = runtime.mount(function()
			return Frame {
				Compose.presence(open, function()
					return Frame {}
				end, {
					exit = function()
						return { completed = completed }
					end,
				}),
			}
		end, emulator.root)
		local root = emulator.environment.childrenOf(emulator.root)[1]
		expect(#emulator.environment.childrenOf(root)):toBe(1)
		open:set(false)
		runtime:settle()
		expect(#emulator.environment.childrenOf(root)):toBe(1)
		completed:set(true)
		runtime:settle()
		expect(#emulator.environment.childrenOf(root)):toBe(0)
		dispose()
		expect(emulator.environment.liveObjects()):toBe(before)
	end)

	it("is show when no exit is given", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = mountPresence(world, open)
		expect(childCount(world, root)):toBe(1)
		open:set(false)
		world.settle()
		expect(childCount(world, root)):toBe(0)
		dispose()
	end)

	it("retains the subtree until the exit completes", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = mountPresence(world, open, nil, timedExit(world, 0.2))
		open:set(false)
		world.settle()
		expect(childCount(world, root)):toBe(1)
		step(world, 0.1)
		expect(childCount(world, root)):toBe(1)
		step(world, 0.15)
		expect(childCount(world, root)):toBe(0)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("releases the exit watch when the exit is already complete", function()
		local world, open, completed = Support.world(), Compose.cell(true), Compose.cell(true)
		local dispose, root = mountPresence(world, open, nil, function()
			return { completed = completed }
		end)
		open:set(false)
		world.settle()
		expect(childCount(world, root)):toBe(0)
		expect(Support.record(completed).subscribers):toBe(nil)
		dispose()
	end)

	it("reclaims a leaving subtree on re-entry, without rebuilding it", function()
		local world, open, builds = Support.world(), Compose.cell(true), 0
		local dispose, root = mountPresence(world, open, function()
			builds += 1
			return world.create "Frame" {}
		end, timedExit(world, 0.5))
		expect(builds):toBe(1)
		local first = world.host.childrenOf(root)[1]
		open:set(false)
		world.settle()
		step(world, 0.1)
		open:set(true)
		world.settle()
		expect({ builds, world.host.childrenOf(root)[1] == first }):toEqual { 1, true }
		step(world, 1)
		expect({ childCount(world, root), world.host.childrenOf(root)[1] == first }):toEqual { 1, true }
		dispose()
	end)

	it("releases a leaving subtree when its owner is disposed", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose = mountPresence(world, open, nil, timedExit(world, 100))
		open:set(false)
		world.settle()
		dispose()
		expect({ world.host.liveNodes(), world.host.counts().frameListeners }):toEqual { 1, 0 }
	end)

	it("releases the subtree and reports when the exit raises", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = mountPresence(world, open, nil, function(): Compose.Exiting
			error "no"
		end)
		expect(childCount(world, root)):toBe(1)
		pcall(function()
			open:set(false)
			world.settle()
		end)
		expect(childCount(world, root)):toBe(0)
		dispose()
	end)

	it("releases the subtree when the exit returns something that cannot complete", function()
		local world, open = Support.world(), Compose.cell(true)
		local Frame = world.create "Frame"
		local dispose, root = world.runtime.mount(function()
			return Frame {
				Support.invoke(Compose.presence, open, function()
					return Frame {}
				end, {
					exit = function()
						return 3
					end,
				}),
			}
		end, world.root)
		pcall(function()
			open:set(false)
			world.settle()
		end)
		expect(childCount(world, root)):toBe(0)
		dispose()
	end)

	it("builds a run of nodes, not only one", function()
		local world, open = Support.world(), Compose.cell(true)
		local Label = world.create "Label"
		local dispose, root = mountPresence(world, open, function()
			return { Label "A" {}, Label "B" {}, Label "C" {} }
		end, timedExit(world, 0.1))
		expect(childCount(world, root)):toBe(3)
		open:set(false)
		world.settle()
		expect(childCount(world, root)):toBe(3)
		step(world, 0.15)
		expect(childCount(world, root)):toBe(0)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("lets the subtree read that it is leaving", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = mountPresence(world, open, function(phase)
			return world.create "Frame" {
				Alpha = function(use)
					return if use(phase.exiting) then 0 else 1
				end,
			}
		end, timedExit(world, 0.2))
		local node = world.host.childrenOf(root)[1]
		expect(world.host.propertyOf(node, "Alpha")):toBe(1)
		open:set(false)
		world.settle()
		expect(world.host.propertyOf(node, "Alpha")):toBe(0)
		open:set(true)
		world.settle()
		expect({ world.host.childrenOf(root)[1] == node, world.host.propertyOf(node, "Alpha") }):toEqual { true, 1 }
		step(world, 0.5)
		expect(childCount(world, root)):toBe(1)
		dispose()
	end)

	it("leaves nothing behind across many enter and exit cycles", function()
		local world, open = Support.world(), Compose.cell(false)
		local before = world.host.liveNodes()
		local dispose = mountPresence(world, open, nil, timedExit(world, 0.05))
		for _ = 1, 10 do
			open:set(true)
			world.settle()
			open:set(false)
			world.settle()
			step(world, 0.1)
		end
		dispose()
		expect({ world.host.liveNodes(), world.host.counts().frameListeners }):toEqual { before, 0 }
	end)
end)

return nil
