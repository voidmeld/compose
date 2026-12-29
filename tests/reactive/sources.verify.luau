--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, sample = Compose.cell, Compose.sample
local function useInWatch(bad: unknown)
	return function()
		Spec.withDomain(function(_, owner)
			Compose.owner.watch(owner, function(use)
				Support.invoke(use, bad)
			end)
		end)
	end
end
describe("Compose.sample", function()
	it("reads a body through a reader, rather than handing it nothing", function()
		local count = cell(2)
		local squared = Compose.formula(function(use)
			return use(count) ^ 2
		end)
		local function doubled(use: Compose.Use)
			return use(count) * 2
		end
		local readSquared = Support.readOf(squared)
		expect({ sample(count), sample(doubled), sample(readSquared) }):toEqual { 2, 4, 4 }
		count:set(3)
		expect({ sample(doubled), sample(readSquared) }):toEqual { 6, 9 }
		squared:dispose()
	end)
	it("records no dependency for the body it samples", function()
		Spec.withDomain(function(reactor, owner)
			local sampled, tracked, runs = cell(0), cell(0), 0
			Compose.owner.watch(owner, function(use)
				use(tracked)
				sample(Support.readOf(sampled))
				runs += 1
			end)
			expect(runs):toBe(1)
			sampled:set(1)
			Compose.reactor.settle(reactor)
			expect(runs):toBe(1)
			tracked:set(1)
			Compose.reactor.settle(reactor)
			expect(runs):toBe(2)
		end)
	end)
	it("refuses a value that is neither a node nor a body", function()
		Support.invalidCall("Compose.sample", sample, { width = 1 })
	end)
	it("names itself when a body reads something that is not a node", function()
		Spec.expectDiag(function()
			sample(function(use)
				return (Support.invoke(use, sample))
			end)
		end, "reactive/not-a-node", "Compose.sample")
	end)
end)
describe("use", function()
	it("refuses a body where a cell or formula was expected", function()
		local diag = Spec.expectDiag(useInWatch(Support.readOf(cell(1))), "reactive/not-a-node", "function")
		expect({ diag.summary:sub(1, 4), #diag.fields.fix > 0 }):toEqual { "use ", true }
	end)
	it("refuses a plain table where a cell or formula was expected", function()
		expect(useInWatch { value = 1 }):toThrow "cell or formula"
	end)
end)
return nil
