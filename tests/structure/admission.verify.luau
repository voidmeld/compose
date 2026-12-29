--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Budget = require "./budget"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Unit = { id: string, x: number, y: number, z: number }
local world: Support.World

local function sortedIds(root: Compose.Node): { number }
	local mounted = Budget.ids(world, root)
	table.sort(mounted)
	return mounted
end
local function listeners(): number
	return world.host.counts().frameListeners
end

describe("frame-driven admission", function()
	beforeEach(function()
		world = Support.world()
	end)
	describe("starvation", function()
		it("eventually mounts the lowest-priority item under a fixed adversarial backlog", function()
			local backlog = Budget.sequence(20)
			for index, item in backlog do
				item.priority = index
			end
			local dispose, root = Budget.mount(world, backlog, 1, true)
			Support.stepFrames(world, 19)
			expect({ #Budget.ids(world, root), listeners() }):toEqual { 20, 0 }
			dispose()
		end)
		it("still drains a low-priority item while higher-priority work keeps arriving", function()
			local status = Budget.statusCell()
			local population: { Budget.Item } =
				{ { id = 1, priority = 0 }, { id = 2, priority = 5 }, { id = 3, priority = 5 } }
			local dispose, root, set = Budget.mount(world, population, 2, true, status)
			for arrival = 1, 6 do
				population = table.clone(population)
				table.insert(population, { id = 100 + arrival, priority = 10 + arrival })
				set(population)
				Support.stepFrames(world)
			end
			Support.stepFrames(world, 6)
			local mounted = sortedIds(root)
			expect({ #mounted, mounted[1], status:peek().pending, listeners() }):toEqual { #population, 1, 0, 0 }
			dispose()
		end)
	end)
	describe("teardown mid-drain", function()
		it("releases the frame subscription and every admitted node when disposed with a backlog", function()
			local dispose, root = Budget.mount(world, Budget.sequence(12), 2, true)
			Support.stepFrames(world)
			expect({ #Budget.ids(world, root), listeners() }):toEqual { 4, 1 }
			dispose()
			expect({ listeners(), world.host.liveNodes() }):toEqual { 0, 1 }
			Support.stepFrames(world)
			expect(world.host.liveNodes()):toBe(1)
		end)
		it("releases a spatial collection disposed in the middle of filling in", function()
			local units: { Unit } = {}
			for index = 1, 30 do
				units[index] = { id = "u" .. index, x = (index - 1) * 5, y = 0, z = 0 }
			end
			local origin = Compose.cell<<Compose.SpatialCollectionPoint>> { x = 10000, y = 0, z = 0 }
			local dispose = List.frame(world, function()
				return Compose.SpatialCollection {
					from = Compose.cell(units),
					key = List.idOf,
					position = function(unit: Unit)
						return unit.x, unit.y, unit.z
					end,
					origin = origin,
					tiers = { { name = "full", radius = 300 } },
					budget = { mountsPerFrame = 4 },
					render = function()
						return world.create "Unit" {}
					end,
				}
			end)
			List.setter(world, origin) { x = 0, y = 0, z = 0 }
			Support.stepFrames(world)
			expect(listeners()):toBe(1)
			dispose()
			expect({ listeners(), world.host.liveNodes() }):toEqual { 0, 1 }
		end)
	end)
	describe("failure during a pump step", function()
		it("keeps independent admissions and retries failed rows on later frames", function()
			local dispose, root = Budget.mount(world, Budget.sequence(8), 2, true)
			expect(#Budget.ids(world, root)):toBe(2)
			world.host.failNext("createNode", 1)
			Support.invalidCall("createNode", Support.stepFrames, world)
			world.host.clearFailures()
			expect({ Budget.ids(world, root), world.host.liveNodes(), listeners() }):toEqual { { 1, 2, 4 }, 5, 1 }
			Support.stepFrames(world, 3)
			expect({ #Budget.ids(world, root), listeners() }):toEqual { 8, 0 }
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
		it("survives a render body that raises mid-drain and disposes cleanly after", function()
			local poisoned = true
			local dispose, root, set = Budget.mount(world, {}, 1, false, nil, function(value)
				if poisoned and value:peek().id == 2 then
					error "row 2 refused to build"
				end
				return world.create "Item" {
					Id = function(use)
						return use(value).id
					end,
				}
			end)
			set(Budget.sequence(3))
			expect(Budget.ids(world, root)):toEqual { 1 }
			Support.invalidCall("row 2 refused to build", Support.stepFrames, world)
			poisoned = false
			Support.stepFrames(world, 3)
			expect({ sortedIds(root), listeners() }):toEqual { { 1, 2, 3 }, 0 }
			dispose()
			expect(world.host.liveNodes()):toBe(1)
		end)
	end)
	describe("hosts without frames", function()
		it("refuses an admission budget where the host cannot supply frames", function()
			local frameless = table.clone(world.host.adapter)
			frameless.frames = nil
			local runtime = Compose.createRuntime(frameless)
			expect(function()
				runtime.mount(function()
					return runtime.create "Root" {
						Compose.MountBudget {
							from = Compose.cell(Budget.sequence(3)),
							key = Budget.idOf,
							mountsPerFrame = 1,
							render = function()
								return runtime.create "Item" {}
							end,
						},
					}
				end, world.root)
			end):toThrow "collection/no-frames"
			expect(listeners()):toBe(0)
		end)
	end)
end)

return nil
