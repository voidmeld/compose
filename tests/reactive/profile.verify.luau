--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local Profile, cell = Compose.profile, Compose.cell

local function start(step: number?, options: Compose.ProfileOptions?)
	local at = 0
	Profile.start(function(): number
		at += step or 0.001
		return at
	end, options)
end
local function labeled<T>(initial: T, name: string): Compose.Value<T>
	local source = cell(initial)
	Profile.label(source, name)
	return source
end
local function rowWhere(report: Compose.ProfileReport, matches: (Compose.ProfileNode) -> boolean): Compose.ProfileNode?
	for _, row in report.nodes do
		if matches(row) then
			return row
		end
	end
	return nil
end
local function rowNamed(report: Compose.ProfileReport, name: string): Compose.ProfileNode?
	return rowWhere(report, function(row)
		return row.label == name
	end)
end
local function profileIt(name: string, body: () -> ())
	it(name, function()
		Compose.__resetForTests()
		body()
		Compose.setWorkCounters(false)
	end)
end
local function runProfile(body: () -> (), step: number?, options: Compose.ProfileOptions?): Compose.ProfileReport
	Compose.__resetForTests()
	start(step, options)
	body()
	local report = Profile.stop()
	Compose.setWorkCounters(false)
	return report
end
local function withOwner(body: (Compose.Reactor, Compose.Owner) -> ())
	local reactor = Compose.reactor.create()
	local owner = Compose.createOwner(reactor)
	body(reactor, owner)
	Compose.owner.dispose(owner)
end

describe("profiler activation", function()
	profileIt("is off until started and off again after stopping", function()
		expect(Profile.active()):toBe(false)
		start()
		expect(Profile.active()):toBe(true)
		Profile.stop()
		expect(Profile.active()):toBe(false)
	end)
	profileIt("reports inactive rather than raising when stopped twice", function()
		local report = Profile.stop()
		expect({ report.active, #report.nodes }):toEqual { false, 0 }
		expect(Profile.format(report)):toBe "compose profile: not running\n"
	end)
	profileIt("restores the work counters to whatever they were", function()
		Compose.setWorkCounters(false)
		start()
		Profile.stop()
		local before = Compose.readWorkCounters().cellWrites
		cell(0):set(1)
		expect(Compose.readWorkCounters().cellWrites):toBe(before)
		Compose.setWorkCounters(true)
		start()
		Profile.stop()
		Compose.resetWorkCounters()
		cell(0):set(1)
		expect(Compose.readWorkCounters().cellWrites):toBe(1)
	end)
	profileIt("ignores a label when it is not running", function()
		local level = labeled(100, "item.level")
		start()
		level:set(90)
		local report = Profile.stop()
		expect(rowNamed(report, "item.level")):toBe(nil)
		expect({ #report.nodes, report.nodes[1].kind }):toEqual { 1, "cell" }
	end)
end)

describe("profiler attribution", function()
	it("names explicit watches at every public ownership entry point", function()
		local world, owner = Support.world(), Compose.createOwner()
		start()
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
		start(0.0005)
		local level = labeled(100, "item.level")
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
		local source, derived = assert(rowNamed(report, "item.level")), assert(rowNamed(report, "levelPercent"))
		expect({ source.kind, derived.kind }):toEqual { "cell", "formula" }
		expect({ source.writes, derived.recomputations, derived.recomputationsSuppressed }):toEqual { 10, 11, 9 }
		expect({ source.wakes[derived.id] ~= nil, source.peakFanOut >= 1 }):toEqual { true, true }
		local binding = rowWhere(report, function(row)
			return row.kind == "watch" and row.hostWrites > 0
		end)
		expect(assert(binding).label or ""):toContain "Size"
		Compose.setWorkCounters(false)
	end)
	it("separates a suppressed write from one that propagates", function()
		local report = runProfile(function()
			local score = labeled(0, "score")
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
			withOwner(function(reactor, owner)
				local left, right = labeled(0, "left"), labeled(0, "right")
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
			end)
		end)
		local watching = assert(rowWhere(report, function(row)
			return row.kind == "watch"
		end))
		expect({ ran, watching.runs, watching.schedules, watching.schedulesCoalesced }):toEqual { 2, 2, 1, 0 }
		local left, right = assert(rowNamed(report, "left")), assert(rowNamed(report, "right"))
		expect({ left.writes, right.writes }):toEqual { 2, 1 }
		expect({ report.totals.writes, report.totals.schedules }):toEqual { 3, 1 }
	end)
	it("times a drain and names the write that opened it", function()
		local report = runProfile(function()
			withOwner(function(_, owner)
				local trigger = labeled(0, "trigger")
				Spec.track(owner, Support.readOf(trigger))
				trigger:set(1)
			end)
		end, 0.25)
		expect(#report.drains >= 1):toBe(true)
		local last = report.drains[#report.drains]
		expect({ last.runs >= 1, last.seconds > 0, last.cause }):toEqual { true, true, "trigger" }
	end)
end)

describe("profiler bounds", function()
	it("does not grow with the number of writes", function()
		local report = runProfile(function()
			local value = cell(0)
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
				cells[index] = cell(0)
				cells[index]:set(index)
			end
		end, 0.001, { maxNodes = 8 })
		expect({ #report.nodes, report.droppedRecords >= 12 }):toEqual { 8, true }
		expect(Profile.format(report)):toContain "capture dropped"
	end)
	it("keeps only the most recent drains", function()
		local report = runProfile(function()
			withOwner(function(_, owner)
				local trigger = cell(0)
				Spec.track(owner, Support.readOf(trigger))
				for index = 1, 30 do
					trigger:set(index)
				end
			end)
		end, 0.001, { maxDrains = 4 })
		expect(#report.drains):toBe(4)
	end)
end)

describe("profiler disposal", function()
	profileIt("holds nothing after stopping, and a second session starts from zero", function()
		start()
		local first = labeled(0, "first")
		first:set(1)
		expect(#Profile.stop().nodes):toBe(1)
		start()
		first:set(2)
		local two = Profile.stop()
		expect({ #two.nodes, two.nodes[1].label == nil, two.nodes[1].id }):toEqual { 1, true, 1 }
	end)
	it("leaves no live instances, connections or owners behind", function()
		local world = Support.world()
		Compose.setWorkCounters(false)
		local function held(): { number }
			return { world.host.liveNodes(), world.host.liveSubscriptions(), Compose.outstandingMounts() }
		end
		local baseline = held()
		start()
		local label = labeled("a", "label")
		local dispose = world.runtime.mount(function()
			return world.create "Frame" { Text = label, Activated = function() end }
		end, world.root)
		label:set "b"
		world.settle()
		dispose()
		expect(#Profile.stop().nodes > 0):toBe(true)
		expect({ held(), baseline[3] }):toEqual { baseline, 0 }
		Compose.setWorkCounters(false)
	end)
	profileIt("adds no field to any node, profiled or not", function()
		local value = cell(0)
		value:set(1)
		local before = Support.fieldCount(Support.record(value))
		start()
		Profile.label(value, "value")
		value:set(2)
		local during = Support.fieldCount(Support.record(value))
		Profile.stop()
		value:set(3)
		expect({ during, Support.fieldCount(Support.record(value)) }):toEqual { before, before }
	end)
	it("hands back a report that outlives the recorder", function()
		local report = runProfile(function()
			cell(0):set(1)
		end)
		expect({ #report.nodes, Profile.active() }):toEqual { 1, false }
		for _, row in report.nodes do
			expect({ type(row.id), type(row.kind) }):toEqual { "number", "string" }
		end
	end)
end)

describe("profiler failure", function()
	profileIt("cannot break the application, and says so in the report", function()
		start()
		local value = cell(0)
		value:set(1)
		local hostile = setmetatable({}, {
			__index = function()
				error "hostile node"
			end,
		})
		Profile.label(hostile, "hostile")
		withOwner(function(_, owner)
			local seen = Spec.track(owner, Support.readOf(value))
			value:set(7)
			expect(seen[#seen]):toBe(7)
			local report = Profile.stop()
			expect(report.totals.broken):toBe(1)
			expect(Profile.format(report)):toContain "recorder failed"
		end)
		start()
		value:set(8)
		local after = Profile.stop()
		expect({ after.totals.broken, after.totals.writes }):toEqual { 0, 1 }
	end)
end)

describe("profiler output", function()
	it("is deterministic for the same session", function()
		local report = runProfile(function()
			local a, b = labeled(0, "a"), labeled(0, "b")
			for index = 1, 5 do
				a:set(index)
				b:set(index)
			end
		end)
		expect(Profile.format(report)):toBe(Profile.format(report))
	end)
	it("produces JSON-ready data with no application value in it", function()
		local report = runProfile(function()
			labeled("a-value-that-must-not-appear", "secret"):set "another-value-that-must-not-appear"
		end)
		local shaped = Profile.data(report)
		local row = shaped.nodes[1]
		expect({ shaped.schemaVersion, #shaped.nodes, row.name, row.writes }):toEqual { 1, 1, "secret", 1 }
		expect(string.find(Profile.format(report), "must-not-appear", 1, true)):toBeNil()
	end)
end)
return nil
