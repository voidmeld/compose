--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local world: Support.World

local function mountPresence(
	initial: boolean,
	exit: (({ Compose.Node }) -> Compose.Exiting)?,
	render: ((Compose.PresencePhase) -> Compose.Node | { Compose.Node })?
)
	local open = Compose.cell(initial)
	local body: (Compose.PresencePhase) -> Compose.Node | { Compose.Node } = render
		or function()
			return world.create "Frame" {}
		end
	local dispose, root = List.frame(world, function()
		return Compose.presence(open, body, if exit then { exit = exit } else nil)
	end)
	return List.setter(world, open), dispose, function(): { Compose.Node }
		return world.host.childrenOf(root)
	end
end
local function timedExit(duration: number): ({ Compose.Node }) -> Compose.Exiting
	return function()
		return world.runtime.timeline { duration = duration }
	end
end

describe("presence", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("retains a strict table-backed host node without reading an array member", function()
		local emulator = Support.emulator { undeclaredReads = "raise" }
		local runtime, environment = Compose.createRuntime(emulator.adapter), emulator.environment
		local Frame = runtime.create "Frame"
		local open, completed, before = Compose.cell(true), Compose.cell(false), environment.liveObjects()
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
		local root = environment.childrenOf(emulator.root)[1]
		expect(#environment.childrenOf(root)):toBe(1)
		open:set(false)
		runtime:settle()
		expect(#environment.childrenOf(root)):toBe(1)
		completed:set(true)
		runtime:settle()
		expect(#environment.childrenOf(root)):toBe(0)
		dispose()
		expect(environment.liveObjects()):toBe(before)
	end)
	it("is show when no exit is given", function()
		local set, dispose, children = mountPresence(true)
		expect(#children()):toBe(1)
		set(false)
		expect(#children()):toBe(0)
		dispose()
	end)
	it("retains the subtree until the exit completes", function()
		local set, dispose, children = mountPresence(true, timedExit(0.2))
		set(false)
		expect(#children()):toBe(1)
		Support.stepSeconds(world, 0.1)
		expect(#children()):toBe(1)
		Support.stepSeconds(world, 0.15)
		expect(#children()):toBe(0)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("releases the exit watch when the exit is already complete", function()
		local completed = Compose.cell(true)
		local set, dispose, children = mountPresence(true, function()
			return { completed = completed }
		end)
		set(false)
		expect(#children()):toBe(0)
		expect(Support.record(completed).subscribers):toBeNil()
		dispose()
	end)
	it("reclaims a leaving subtree on re-entry, without rebuilding it", function()
		local builds = 0
		local set, dispose, children = mountPresence(true, timedExit(0.5), function()
			builds += 1
			return world.create "Frame" {}
		end)
		expect(builds):toBe(1)
		local first = children()[1]
		set(false)
		Support.stepSeconds(world, 0.1)
		set(true)
		expect({ builds, children()[1] == first }):toEqual { 1, true }
		Support.stepSeconds(world, 1)
		expect({ #children(), children()[1] == first }):toEqual { 1, true }
		dispose()
	end)
	it("releases a leaving subtree when its owner is disposed", function()
		local set, dispose = mountPresence(true, timedExit(100))
		set(false)
		dispose()
		expect({ world.host.liveNodes(), Support.listeners(world) }):toEqual { 1, 0 }
	end)
	it("releases the subtree and reports when the exit raises", function()
		local set, dispose, children = mountPresence(true, function(): Compose.Exiting
			error "no"
		end)
		expect(#children()):toBe(1)
		pcall(set, false)
		expect(#children()):toBe(0)
		dispose()
	end)
	it("releases the subtree when the exit returns something that cannot complete", function()
		local open = Compose.cell(true)
		local dispose, root = List.frame(world, function()
			return Support.invoke(Compose.presence, open, function()
				return world.create "Frame" {}
			end, {
				exit = function()
					return 3
				end,
			})
		end)
		pcall(List.setter(world, open), false)
		expect(#world.host.childrenOf(root)):toBe(0)
		dispose()
	end)
	it("builds a run of nodes, not only one", function()
		local set, dispose, children = mountPresence(true, timedExit(0.1), function()
			local Label = world.create "Label"
			return { Label "A" {}, Label "B" {}, Label "C" {} }
		end)
		expect(#children()):toBe(3)
		set(false)
		expect(#children()):toBe(3)
		Support.stepSeconds(world, 0.15)
		expect(#children()):toBe(0)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("lets the subtree read that it is leaving", function()
		local set, dispose, children = mountPresence(true, timedExit(0.2), function(phase)
			return world.create "Frame" {
				Alpha = function(use)
					return if use(phase.exiting) then 0 else 1
				end,
			}
		end)
		local node = children()[1]
		expect(world.host.propertyOf(node, "Alpha")):toBe(1)
		set(false)
		expect(world.host.propertyOf(node, "Alpha")):toBe(0)
		set(true)
		expect({ children()[1] == node, world.host.propertyOf(node, "Alpha") }):toEqual { true, 1 }
		Support.stepSeconds(world, 0.5)
		expect(#children()):toBe(1)
		dispose()
	end)
	it("leaves nothing behind across many enter and exit cycles", function()
		local before = world.host.liveNodes()
		local set, dispose = mountPresence(false, timedExit(0.05))
		for _ = 1, 10 do
			set(true)
			set(false)
			Support.stepSeconds(world, 0.1)
		end
		dispose()
		expect({ world.host.liveNodes(), Support.listeners(world) }):toEqual { before, 0 }
	end)
end)

return nil
