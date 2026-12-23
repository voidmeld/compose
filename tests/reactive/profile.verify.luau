--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Profile = Compose.profile

local function numberValue(value: unknown, ...: unknown): number
	assert(type(value) == "number")
	return value
end

local function ticking(step: number)
	local at = 0
	return function(): number
		at += step
		return at
	end
end

local function rowNamed(report: Compose.ProfileReport, name: string): Compose.ProfileNode?
	for _, row in report.nodes do
		if row.label == name then
			return row
		end
	end
	return nil
end

local function runProfile(fn: () -> (), step: number?, opts: Compose.ProfileOptions?): Compose.ProfileReport
	Compose.__resetForTests()
	Profile.start(ticking(step or 0.001), opts)
	fn()
	local report = Profile.stop()
	Compose.setWorkCounters(false)
	return report
end

describe("profiler activation", function()
	it("is off until started and off again after stopping", function()
		Compose.__resetForTests()
		expect(Profile.active()):toBe(false)
		Profile.start(ticking(0.001))
		expect(Profile.active()):toBe(true)
		Profile.stop()
		expect(Profile.active()):toBe(false)
	end)

	it("reports inactive rather than raising when stopped twice", function()
		Compose.__resetForTests()
		local report = Profile.stop()
		expect({ report.active, #report.nodes, Profile.format(report) }):toEqual {
			false,
			0,
			"compose profile: not running\n",
		}
	end)

	it("restores the work counters to whatever they were", function()
		Compose.__resetForTests()
		Compose.setWorkCounters(false)
		Profile.start(ticking(0.001))
		Profile.stop()
		local before = Compose.readWorkCounters().cellWrites
		Compose.cell(0):set(1)
		expect(Compose.readWorkCounters().cellWrites):toBe(before)

		Compose.setWorkCounters(true)
		Profile.start(ticking(0.001))
		Profile.stop()
		Compose.resetWorkCounters()
		Compose.cell(0):set(1)
		expect(Compose.readWorkCounters().cellWrites):toBe(1)
		Compose.setWorkCounters(false)
	end)

	it("ignores a label when it is not running", function()
		Compose.__resetForTests()
		local level = Compose.cell(100)
		Profile.label(level, "item.level")
		Profile.start(ticking(0.001))
		level:set(90)
		local report = Profile.stop()
		expect(rowNamed(report, "item.level")):toBe(nil)
		expect({ #report.nodes, report.nodes[1].kind }):toEqual { 1, "cell" }
	end)
end)

describe("profiler attribution", function()
	it("names explicit watches at every public ownership entry point", function()
		local world = Support.world()
		local owner = Compose.createOwner()
		Profile.start(ticking(0.001))
		Compose.owner.watch(owner, function() end, "owner.projection")
		world.runtime:watch(function() end, "runtime.projection")
		Compose.withOwner(owner, function()
			Compose.watch(function() end, "ambient.projection")
		end)
		local report = Profile.stop()
		Compose.owner.dispose(owner)
		world.runtime:dispose()
		for _, name in { "owner.projection", "runtime.projection", "ambient.projection" } do
			expect(assert(rowNamed(report, name)).kind):toBe "watch"
		end
		Compose.setWorkCounters(false)
	end)

	it("records the chain from a write to a host property", function()
		local world = Support.world()
		Compose.setWorkCounters(false)
		Profile.start(ticking(0.0005))
		local level = Compose.cell(100)
		Profile.label(level, "item.level")
		local percent = Compose.formula(function(use)
			return use(level) // 10
		end)
		Profile.label(percent, "levelPercent")
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { Size = percent }
		end, world.root)
		for value = 99, 90, -1 do
			level:set(value)
			world.settle()
		end
		local report = Profile.stop()
		dispose()
		local cellRow = assert(rowNamed(report, "item.level"))
		local formulaRow = assert(rowNamed(report, "levelPercent"))
		expect({ cellRow.kind, cellRow.writes, cellRow.wakes[formulaRow.id] ~= nil, cellRow.peakFanOut >= 1 }):toEqual {
			"cell",
			10,
			true,
			true,
		}
		expect({
			formulaRow.kind,
			formulaRow.recomputations,
			formulaRow.recomputations - formulaRow.recomputationsSuppressed,
		}):toEqual {
			"formula",
			11,
			2,
		}
		local binding: Compose.ProfileNode? = nil
		for _, row in report.nodes do
			if row.kind == "watch" and row.hostWrites > 0 then
				binding = row
			end
		end
		expect(assert(binding).label or ""):toContain "Size"
		Compose.setWorkCounters(false)
	end)

	it("separates a suppressed write from one that propagates", function()
		local report = runProfile(function()
			local score = Compose.cell(0)
			Profile.label(score, "score")
			score:set(1)
			score:set(1)
			score:set(2)
		end)
		local row = assert(rowNamed(report, "score"))
		expect({ row.writes, row.writesSuppressed }):toEqual { 2, 1 }
	end)

	it("shows a batch of writes collapsing into one run", function()
		local ran = 0
		local report = runProfile(function()
			local reactor = Compose.reactor.create()
			local owner = Compose.createOwner(reactor)
			local left, right = Compose.cell(0), Compose.cell(0)
			Profile.label(left, "left")
			Profile.label(right, "right")
			Compose.owner.watch(owner, function(use)
				use(left)
				use(right)
				ran += 1
			end)
			Compose.reactor.batch(reactor, function()
				left:set(1)
				left:set(2)
				right:set(1)
			end)
			Compose.owner.dispose(owner)
		end)
		expect(ran):toBe(2)
		local watchRow: Compose.ProfileNode? = nil
		for _, row in report.nodes do
			if row.kind == "watch" then
				watchRow = row
			end
		end
		local found = assert(watchRow)
		expect({ found.runs, found.schedules, found.schedulesCoalesced }):toEqual { 2, 1, 0 }
		expect({
			assert(rowNamed(report, "left")).writes,
			assert(rowNamed(report, "right")).writes,
			report.totals.writes,
			report.totals.schedules,
		}):toEqual { 2, 1, 3, 1 }
	end)

	it("times a drain and names the write that opened it", function()
		local report = runProfile(function()
			local reactor = Compose.reactor.create()
			local owner = Compose.createOwner(reactor)
			local trigger = Compose.cell(0)
			Profile.label(trigger, "trigger")
			Compose.owner.watch(owner, function(use)
				use(trigger)
			end)
			trigger:set(1)
			Compose.owner.dispose(owner)
		end, 0.25)
		expect(#report.drains >= 1):toBe(true)
		local last = report.drains[#report.drains]
		expect({ last.runs >= 1, last.seconds > 0, last.cause }):toEqual { true, true, "trigger" }
	end)
end)

describe("profiler bounds", function()
	it("does not grow with the number of writes", function()
		local report = runProfile(function()
			local value = Compose.cell(0)
			for index = 1, 5_000 do
				value:set(index)
			end
		end)
		expect({ #report.nodes, report.nodes[1].writes }):toEqual { 1, 5_000 }
	end)

	it("stops adding rows at the node cap and says how many it dropped", function()
		local report = runProfile(function()
			local cells = {}
			for index = 1, 20 do
				cells[index] = Compose.cell(0)
				cells[index]:set(index)
			end
		end, 0.001, { maxNodes = 8 })
		expect({ #report.nodes, report.droppedRecords >= 12 }):toEqual { 8, true }
		expect(Profile.format(report)):toContain "capture dropped"
	end)

	it("keeps only the most recent drains", function()
		local report = runProfile(function()
			local reactor = Compose.reactor.create()
			local owner = Compose.createOwner(reactor)
			local trigger = Compose.cell(0)
			Compose.owner.watch(owner, function(use)
				use(trigger)
			end)
			for index = 1, 30 do
				trigger:set(index)
			end
			Compose.owner.dispose(owner)
		end, 0.001, { maxDrains = 4 })
		expect(#report.drains):toBe(4)
	end)
end)

describe("profiler disposal", function()
	it("holds nothing after stopping, and a second session starts from zero", function()
		Compose.__resetForTests()
		Profile.start(ticking(0.001))
		local first = Compose.cell(0)
		Profile.label(first, "first")
		first:set(1)
		expect(#Profile.stop().nodes):toBe(1)
		Profile.start(ticking(0.001))
		first:set(2)
		local two = Profile.stop()
		expect({ #two.nodes, two.nodes[1].label == nil, two.nodes[1].id }):toEqual { 1, true, 1 }
		Compose.setWorkCounters(false)
	end)

	it("leaves no live instances, connections or owners behind", function()
		local world = Support.world()
		Compose.setWorkCounters(false)
		local baselineInstances, baselineConnections = world.host.liveNodes(), world.host.liveSubscriptions()
		Profile.start(ticking(0.001))
		local label = Compose.cell "a"
		Profile.label(label, "label")
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { Text = label, Activated = function() end }
		end, world.root)
		label:set "b"
		world.settle()
		dispose()
		local report = Profile.stop()
		expect({
			#report.nodes > 0,
			world.host.liveNodes(),
			world.host.liveSubscriptions(),
			Compose.outstandingMounts(),
		}):toEqual {
			true,
			baselineInstances,
			baselineConnections,
			0,
		}
		Compose.setWorkCounters(false)
	end)

	it("adds no field to any node, profiled or not", function()
		Compose.__resetForTests()
		local function keyCount(subject: unknown): number
			local count = 0
			for _ in Support.record(subject) do
				count += 1
			end
			return count
		end
		local value = Compose.cell(0)
		value:set(1)
		local before = keyCount(value)
		Profile.start(ticking(0.001))
		Profile.label(value, "value")
		value:set(2)
		local during = keyCount(value)
		Profile.stop()
		value:set(3)
		expect({ during, keyCount(value) }):toEqual { before, before }
		Compose.setWorkCounters(false)
	end)

	it("hands back a report that outlives the recorder", function()
		local report = runProfile(function()
			Compose.cell(0):set(1)
		end)
		expect({ #report.nodes, Profile.active() }):toEqual { 1, false }
		for _, row in report.nodes do
			expect({ type(row.id), type(row.kind) }):toEqual { "number", "string" }
		end
	end)
end)

describe("profiler failure", function()
	it("cannot break the application, and says so in the report", function()
		Compose.__resetForTests()
		Profile.start(ticking(0.001))
		local value = Compose.cell(0)
		value:set(1)
		local hostile = setmetatable({}, {
			__index = function()
				error "hostile node"
			end,
		})
		Profile.label(hostile, "hostile")
		local seen = 0
		local owner = Compose.createOwner(Compose.reactor.create())
		Compose.owner.watch(owner, function(use)
			seen = numberValue(use(value))
		end)
		value:set(7)
		expect(seen):toBe(7)
		local report = Profile.stop()
		Compose.owner.dispose(owner)
		expect(report.totals.broken):toBe(1)
		expect(Profile.format(report)):toContain "recorder failed"
		Profile.start(ticking(0.001))
		value:set(8)
		local after = Profile.stop()
		expect({ after.totals.broken, after.totals.writes }):toEqual { 0, 1 }
		Compose.setWorkCounters(false)
	end)
end)

describe("profiler output", function()
	it("is deterministic for the same session", function()
		local report = runProfile(function()
			local a, b = Compose.cell(0), Compose.cell(0)
			Profile.label(a, "a")
			Profile.label(b, "b")
			for index = 1, 5 do
				a:set(index)
				b:set(index)
			end
		end)
		expect(Profile.format(report)):toBe(Profile.format(report))
	end)

	it("produces JSON-ready data with no application value in it", function()
		local report = runProfile(function()
			local secret = Compose.cell "a-value-that-must-not-appear"
			Profile.label(secret, "secret")
			secret:set "another-value-that-must-not-appear"
		end)
		local shaped = Profile.data(report)
		expect({ shaped.schemaVersion, #shaped.nodes, shaped.nodes[1].name, shaped.nodes[1].writes }):toEqual {
			1,
			1,
			"secret",
			1,
		}
		expect(string.find(Profile.format(report), "must-not-appear", 1, true)):toBeNil()
	end)
end)

return nil
