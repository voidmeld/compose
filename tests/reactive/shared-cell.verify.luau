--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local sharedCell, readOf, track = Compose.sharedCell, Support.readOf, Spec.track
describe("shared cells", function()
	it("reads, writes, and updates exactly as a cell does", function()
		expect(Compose.currentOwner()):toBe(nil)
		local presses = sharedCell(0)
		expect({ Compose.isValue(presses), presses:peek() }):toEqual { true, 0 }
		presses:set(7)
		expect(presses:peek()):toBe(7)
		presses:update(function(previous: number): number
			return previous * 3
		end)
		expect(presses:peek()):toBe(21)
	end)
	Spec.domainIt(
		"takes the single-subscriber fast path: one watch, one write, one immediate run",
		function(reactor, owner)
			local value = sharedCell(0)
			local seen = track(owner, readOf(value))
			expect(seen):toEqual { 0 }
			value:set(1)
			expect(seen):toEqual { 0, 1 }
			Compose.reactor.settle(reactor)
			expect(seen):toEqual { 0, 1 }
		end
	)
	it("drives a formula exactly as a cell does", function()
		local level, runs = sharedCell(100), 0
		local percent = Compose.formula(function(use)
			runs += 1
			return use(level) / 100
		end)
		expect(percent:peek()):toBe(1)
		level:set(50)
		expect(percent:peek()):toBe(0.5)
		level:set(50)
		expect({ percent:peek(), runs }):toEqual { 0.5, 2 }
	end)
	Spec.domainIt("outlives any owner that read it, because disposal is not expected", function(reactor, owner, own)
		local value = sharedCell(0)
		local first = track(owner, readOf(value))
		Compose.owner.dispose(owner)
		value:set(1)
		expect({ #first, value:peek() }):toEqual { 1, 1 }
		local _, second = Spec.ownedDomain(own)
		local seen = track(second, readOf(value))
		value:set(2)
		expect(seen):toEqual { 1, 2 }
		Compose.reactor.settle(reactor)
	end)
end)
return nil
