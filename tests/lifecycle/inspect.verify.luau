--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Inspect = Compose.inspect

local function withInspect(fn: (Support.World) -> (), options: Compose.InspectOptions?)
	local world = Support.world()
	Inspect.start(options)
	fn(world)
	Inspect.stop()
end

describe("inspector activation", function()
	it("is off until started and off again after stopping", function()
		Compose.__resetForTests()
		expect(Inspect.active()):toBe(false)
		Inspect.start()
		expect(Inspect.active()):toBe(true)
		Inspect.stop()
		expect(Inspect.active()):toBe(false)
	end)

	it("reports inactive rather than raising when nothing is running", function()
		Compose.__resetForTests()
		local report = Inspect.snapshot()
		expect({ report.active, #report.mounts, Inspect.format(report) }):toEqual {
			false,
			0,
			"compose inspect: not running\n",
		}
		expect(Support.invoke(Inspect.owner, {})):toBe(nil)
	end)
end)

describe("inspector attribution", function()
	it("keeps live child holdings across collection and releases disposed children", function()
		Compose.__resetForTests()
		Inspect.start()
		local root = Compose.createOwner()
		Inspect.label(root, "root")
		local children: { Compose.Owner } = {}
		Support.weakValues(children)
		local released = 0
		for index = 1, 12 do
			local child = Compose.owner.createChild(root)
			Compose.owner.own(child, function()
				released += 1
			end)
			children[index] = child
		end
		local function allocate()
			for _ = 1, 40 do
				local garbage = table.create(4000)
				for index = 1, 4000 do
					garbage[index] = { index, index + 1 }
				end
			end
		end
		expect(assert(Inspect.owner(root)).totalHolding):toBe(24)
		allocate()
		expect({ assert(Inspect.owner(root)).totalHolding, Inspect.snapshot().detached[1].descendants, released }):toEqual {
			24,
			12,
			0,
		}
		Compose.owner.dispose(children[1])
		expect(assert(Inspect.owner(root)).totalHolding):toBe(22)
		Compose.owner.dispose(root)
		expect(released):toBe(12)
		for _ = 1, 8 do
			allocate()
			if next(children) == nil then
				break
			end
		end
		local surviving = 0
		for _ in children do
			surviving += 1
		end
		expect({ surviving, assert(Inspect.owner(root)).totalHolding }):toEqual { 0, 0 }
		Inspect.stop()
	end)

	it("reports a mount, its nodes, its watches and its child owners", function()
		withInspect(function(world)
			local title = Compose.cell "a"
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { Name = "Root", Text = title, world.create "Frame" { Name = "Child" } }
			end, world.root)
			local report = Inspect.snapshot()
			local mount = report.mounts[1]
			expect({ report.active, #report.mounts, mount.disposed }):toEqual { true, 1, false }
			expect({ mount.totalOwned >= 2, mount.totalWatches >= 1, mount.descendants >= 1, mount.holding > 0 }):toEqual {
				true,
				true,
				true,
				true,
			}
			local text = Inspect.format(report)
			expect(text):toContain "mounts:"
			expect(text):toContain "owned node"
			dispose()
		end)
	end)

	it("says why a node is alive, and which owner holds it", function()
		withInspect(function(world)
			local made: Compose.Node? = nil
			local dispose = world.runtime.mount(function()
				made = world.create "Frame" { Name = "Panel" }
				return made
			end, world.root)
			local answer = Inspect.node(assert(made))
			expect({ answer.custody, answer.ownerId ~= nil }):toEqual { "owned", true }
			expect(answer.because):toContain "disposed"
			local borrowed = Inspect.node(world.root)
			expect(borrowed.custody):toBe "borrowed"
			expect(borrowed.because):toContain "never destroy"
			dispose()
		end)
	end)

	it("admits when it was not running for the thing being asked about", function()
		local world = Support.world()
		local made: Compose.Node? = nil
		local dispose = world.runtime.mount(function()
			made = world.create "Frame" { Name = "Early" }
			return made
		end, world.root)
		Inspect.start()
		local answer = Inspect.node(assert(made))
		expect({ answer.custody, answer.ownerId == nil }):toEqual { "owned", true }
		expect(answer.because):toContain "not recorded"
		local report = Inspect.snapshot()
		expect({ #report.mounts, report.outstandingMounts }):toEqual { 0, 1 }
		dispose()
		Inspect.stop()
	end)

	it("names an owner when the caller labels it", function()
		Compose.__resetForTests()
		Inspect.start()
		local owner = Compose.createOwner()
		Inspect.label(owner, "session")
		Compose.withOwner(owner, function()
			Compose.cleanup(function() end)
		end)
		local report = Inspect.snapshot()
		expect({ #report.detached, report.detached[1].label, report.detached[1].cleanups }):toEqual { 1, "session", 1 }
		Compose.owner.dispose(owner)
		Inspect.stop()
	end)
end)

describe("inspector bounds", function()
	it("stops recording owners at the cap and says how many it dropped", function()
		Compose.__resetForTests()
		Inspect.start { maxOwners = 4 }
		local owners: { Compose.Owner } = {}
		for index = 1, 12 do
			owners[index] = Compose.createOwner()
			Inspect.label(owners[index], ("owner-%d"):format(index))
		end
		local report = Inspect.snapshot()
		expect({ #report.detached, report.droppedOwners }):toEqual { 4, 8 }
		expect(Inspect.format(report)):toContain "capture dropped"
		for _, owner in owners do
			Compose.owner.dispose(owner)
		end
		Inspect.stop()
	end)

	it("stops attributing nodes at the cap without losing the counts", function()
		withInspect(function(world)
			local dispose = world.runtime.mount(function()
				local children = table.create(20)
				for index = 1, 20 do
					children[index] = world.create "Frame" { Name = ("n%d"):format(index) }
				end
				return world.create "Frame"(children)
			end, world.root)
			local report = Inspect.snapshot()
			expect({ report.mounts[1].totalOwned, report.droppedNodes > 0 }):toEqual { 21, true }
			dispose()
		end, { maxNodes = 3 })
	end)
end)

describe("inspector disposal", function()
	it("holds nothing after stopping, and a second session starts from zero", function()
		local world = Support.world()
		Inspect.start()
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { Name = "One" }
		end, world.root)
		expect(#Inspect.snapshot().mounts):toBe(1)
		dispose()
		Inspect.stop()
		expect(Inspect.snapshot().active):toBe(false)
		Inspect.start()
		local report = Inspect.snapshot()
		expect({ #report.mounts, #report.detached }):toEqual { 0, 0 }
		Inspect.stop()
	end)

	it("stops reporting a tree that has been disposed", function()
		withInspect(function(world)
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { Name = "Temporary" }
			end, world.root)
			expect(#Inspect.snapshot().mounts):toBe(1)
			dispose()
			local after = Inspect.snapshot()
			expect({ after.outstandingMounts, after.mounts[1].disposed, after.mounts[1].holding }):toEqual { 0, true, 0 }
		end)
	end)

	it("leaves no live instances or connections behind", function()
		local world = Support.world()
		local baselineInstances, baselineConnections = world.host.liveNodes(), world.host.liveSubscriptions()
		Inspect.start()
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { Name = "Panel", Activated = function() end }
		end, world.root)
		Inspect.snapshot()
		dispose()
		Inspect.stop()
		expect({ world.host.liveNodes(), world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual {
			baselineInstances,
			baselineConnections,
			0,
		}
	end)

	it("adds no field to any owner or node", function()
		local world = Support.world()
		local function keyCount(subject: unknown): number
			local count = 0
			for _ in Support.record(subject) do
				count += 1
			end
			return count
		end
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			Compose.cleanup(function() end)
		end)
		local before = keyCount(owner)
		Inspect.start()
		Inspect.label(owner, "probe")
		Compose.withOwner(owner, function()
			Compose.cleanup(function() end)
		end)
		local during = keyCount(owner)
		Inspect.stop()
		expect({ during, keyCount(owner) }):toEqual { before, before }
		Compose.owner.dispose(owner)
		world.settle()
	end)
end)

describe("inspector per-owner counts", function()
	it("stays exact for one owner across churn, with stranded unreachable nodes elsewhere", function()
		withInspect(function(world)
			local target = Compose.createOwner()
			Compose.withOwner(target, function()
				world.create "Frame" { Name = "Kept1" }
				world.create "Frame" { Name = "Kept2" }
			end)
			expect(Inspect.owned(target)):toEqual { ownedNodes = 2, borrowedNodes = 0 }
			for index = 1, 200 do
				local strandedOwner = Compose.createOwner()
				Compose.withOwner(strandedOwner, function()
					world.create "Frame" { Name = ("stranded%d"):format(index) }
				end)
			end
			for index = 1, 200 do
				local churned = Compose.createOwner()
				Compose.withOwner(churned, function()
					world.create "Frame" { Name = ("churn%d"):format(index) }
				end)
				Compose.owner.dispose(churned)
			end
			expect(Inspect.owned(target)):toEqual { ownedNodes = 2, borrowedNodes = 0 }
			Compose.owner.dispose(target)
			expect(Inspect.owned(target)):toEqual { ownedNodes = 0, borrowedNodes = 0 }
		end)
	end)

	it("counts borrowed nodes separately from owned and adopted ones", function()
		withInspect(function(world)
			local target = Compose.createOwner()
			local external = world.host.makeNode "External"
			Compose.withOwner(target, function()
				world.create "Frame" { Name = "Owned" }
				world.runtime.borrow(external)
			end)
			expect(Inspect.owned(target)):toEqual { ownedNodes = 1, borrowedNodes = 1 }
			Compose.owner.dispose(target)
		end)
	end)

	it("returns nil while the inspector is not running, like inspect.owner", function()
		Compose.__resetForTests()
		local owner = Compose.createOwner()
		expect(Inspect.owned(owner)):toBe(nil)
		Compose.owner.dispose(owner)
	end)

	it("reports zero for an owner it never saw", function()
		Compose.__resetForTests()
		Inspect.start()
		expect(Support.invoke(Inspect.owned, {})):toEqual { ownedNodes = 0, borrowedNodes = 0 }
		Inspect.stop()
	end)
end)

describe("trackedNodes as a diagnostic", function()
	it("starts a fresh census after the test reset boundary", function()
		Compose.__resetForTests()
		local world = Support.world()
		local priorOwner = Compose.createOwner(world.runtime.reactor)
		local prior: Compose.Node? = nil
		Compose.withOwner(priorOwner, function()
			prior = world.create "Frame" { Name = "Prior" }
		end)
		expect({ Inspect.active(), Compose.custodyOf(assert(prior)) }):toEqual { false, "owned" }
		Compose.__resetForTests()
		Inspect.start()
		expect({ Inspect.snapshot().trackedNodes, Compose.custodyOf(assert(prior)) }):toEqual { 0, "borrowed" }
		local currentOwner = Compose.createOwner(world.runtime.reactor)
		Compose.withOwner(currentOwner, function()
			world.create "Frame" { Name = "Current" }
		end)
		expect({ Inspect.active(), Inspect.snapshot().trackedNodes }):toEqual { true, 1 }
		Compose.owner.dispose(currentOwner)
		Compose.owner.dispose(priorOwner)
		Inspect.stop()
	end)

	it("is a non-negative integer census, not a value a spec asserts a delta on", function()
		withInspect(function(world)
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { Name = "Root" }
			end, world.root)
			local report = Inspect.snapshot()
			expect({ math.floor(report.trackedNodes) == report.trackedNodes, report.trackedNodes >= 0 }):toEqual {
				true,
				true,
			}
			dispose()
		end)
	end)
end)

describe("inspector failure", function()
	it("cannot break the application", function()
		Compose.__resetForTests()
		Inspect.start()
		local hostile = setmetatable({}, {
			__index = function()
				error "hostile owner"
			end,
		})
		Support.invoke(Inspect.label, hostile, "hostile")
		local owner, ran = Compose.createOwner(), 0
		Compose.withOwner(owner, function()
			Compose.cleanup(function()
				ran += 1
			end)
		end)
		Compose.owner.dispose(owner)
		expect(ran):toBe(1)
		Inspect.stop()
		Inspect.start()
		local fresh = Compose.createOwner()
		Inspect.label(fresh, "fresh")
		expect(#Inspect.snapshot().detached):toBe(1)
		Compose.owner.dispose(fresh)
		Inspect.stop()
	end)
end)

describe("inspector output", function()
	it("is deterministic and carries no application value", function()
		withInspect(function(world)
			local secret = Compose.cell "a-value-that-must-not-appear"
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { Name = "Panel", Text = secret }
			end, world.root)
			local report = Inspect.snapshot()
			local first = Inspect.format(report)
			expect(Inspect.format(report)):toBe(first)
			expect(string.find(first, "must-not-appear", 1, true)):toBeNil()
			local shaped = Inspect.data(report)
			expect({ shaped.schemaVersion, #shaped.mounts, shaped.mounts[1].totalOwned >= 1 }):toEqual { 1, 1, true }
			dispose()
		end)
	end)
end)

return nil
