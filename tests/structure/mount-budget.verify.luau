--!strict

local Support = require "../support"
local Budget = require "./budget"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach
local world: Support.World

describe("MountBudget", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("admits priority work over frames and stops pumping when drained", function()
		local status = Budget.statusCell()
		local dispose, root, set = Budget.mount(world, {}, 2, true, status)
		set {
			{ id = 1, priority = 1 },
			{ id = 2, priority = 10 },
			{ id = 3, priority = 5 },
			{ id = 4, priority = 0 },
		}
		expect({ Budget.ids(world, root), status:peek().pending }):toEqual { { 2, 3 }, 2 }
		Support.stepFrames(world)
		expect({ #world.host.childrenOf(root), world.host.counts().frameListeners }):toEqual { 4, 0 }
		dispose()
	end)
	it("budgets a full replacement instead of mounting it in one spike", function()
		local status = Budget.statusCell()
		local dispose, root, set = Budget.mount(world, Budget.sequence(10), 2, false, status)
		Support.stepFrames(world, 5)
		set(Budget.sequence(10, 100))
		expect({ #world.host.childrenOf(root), status:peek().pending }):toEqual { 2, 8 }
		dispose()
	end)
	it("removes departed work immediately instead of budgeting correctness", function()
		local dispose, root, set = Budget.mount(world, Budget.sequence(2), 2, false, nil, function()
			return world.create "Item" {}
		end)
		expect(#world.host.childrenOf(root)):toBe(2)
		set {}
		expect(#world.host.childrenOf(root)):toBe(0)
		dispose()
	end)
	it("unsubscribes and unwinds admitted work when construction fails", function()
		expect(function()
			Budget.mount(world, Budget.sequence(2), 1, false, nil, function(value)
				if value:peek().id == 1 then
					error "mount failed"
				end
				return world.create "Item" {}
			end)
		end):toThrow "mount failed"
		expect({ world.host.liveNodes(), world.host.counts().frameListeners }):toEqual { 1, 0 }
	end)
end)

return nil
