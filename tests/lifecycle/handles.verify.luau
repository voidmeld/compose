--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
type Counts = { torn: number, fired: number }
local function fixture()
	local world, counts: Counts = Support.world(), { torn = 0, fired = 0 }
	world.host.declareEvent("Frame", "Activated")
	local function tear()
		counts.torn += 1
	end
	local resource = Compose.createSharedResource(function()
		return 1, tear
	end)
	return world, counts, resource, tear
end
local function mountConnected(world: Support.World, counts: Counts, tear: () -> ())
	local handles: { () -> () } = {}
	local dispose, node = world.runtime.mount(function()
		Compose.cleanup(tear)
		local frame = world.create "Frame" {}
		handles[1] = world.runtime.connect(frame, "Activated", function()
			counts.fired += 1
		end)
		handles[2] = world.runtime:watch(function() end)
		return frame
	end, world.root)
	return dispose, node, handles
end
describe("lifetime handles", function()
	it("is safe to call twice, every one of them", function()
		local world, counts, resource, tear = fixture()
		local dispose, _, handles = mountConnected(world, counts, tear)
		local _value, release = resource.detached()
		for _ = 1, 3 do
			handles[1]()
			handles[2]()
			release()
		end
		dispose()
		dispose()
		expect({ counts.torn, world.host.liveNodes() }):toEqual { 2, 1 }
	end)
	it("releases what a partially constructed subtree already took", function()
		local world, counts, resource, tear = fixture()
		local before = world.host.liveNodes()
		local ok = pcall(world.runtime.mount, function(): Compose.Node
			resource()
			Compose.cleanup(tear)
			world.create "Frame" {}
			error "the component failed after taking things"
		end, world.root)
		expect({ ok, counts.torn, world.host.liveNodes() }):toEqual { false, 2, before }
	end)
	it("releases a connection exactly once when the subtree goes", function()
		local world, counts, _, tear = fixture()
		local dispose, node, handles = mountConnected(world, counts, tear)
		world.host.dispatch(node, "Activated")
		expect(counts.fired):toBe(1)
		dispose()
		expect({ pcall(handles[1]), counts.fired, world.host.isAlive(node), world.host.liveNodes() }):toEqual {
			true,
			1,
			false,
			1,
		}
	end)
end)
return nil
