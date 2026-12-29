--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

describe("grouped bindings", function()
	it("writes every declared property from one body", function()
		local runs, pose = 0, Compose.cell { x = 1, alpha = 0.5 }
		Spec.withMount(function(world)
			return world.create "Part" {
				[Compose.group { "Position", "Transparency" }] = function(use)
					runs += 1
					local current = use(pose)
					return current.x, current.alpha
				end,
			}
		end, function(world, node)
			local propertyOf = world.host.propertyOf
			expect({ propertyOf(node, "Position"), propertyOf(node, "Transparency"), runs }):toEqual { 1, 0.5, 1 }
			pose:set { x = 7, alpha = 0.25 }
			world.settle()
			expect({ propertyOf(node, "Position"), propertyOf(node, "Transparency"), runs }):toEqual { 7, 0.25, 2 }
		end)
	end)
	it("writes a property only when its own value changed", function()
		local pose = Compose.cell { x = 1, alpha = 0.5 }
		Spec.withMount(function(world)
			return world.create "Part" {
				[Compose.group { "Position", "Transparency" }] = function(use)
					local current = use(pose)
					return current.x, current.alpha
				end,
			}
		end, function(world, node)
			world.host.resetCounts()
			pose:set { x = 9, alpha = 0.5 }
			world.settle()
			expect({ world.host.propertyOf(node, "Position"), world.host.counts().setProperty }):toEqual { 9, 1 }
		end)
	end)
	it("refuses a body that returns the wrong number of values", function()
		Spec.expectDiag(function()
			Spec.withMount(function(world)
				return world.create "Part" {
					[Compose.group { "Position", "Transparency" }] = function()
						return 1
					end,
				}
			end, function() end)
		end, "props/group-arity")
	end)
	it("refuses something that is not a body", function()
		Spec.expectDiag(function()
			Spec.withMount(function(world)
				return world.create "Part" { [Compose.group { "Position" }] = 3 }
			end, function() end)
		end, "props/group-needs-a-body")
	end)
	it("refuses an empty name list", function()
		expect(function()
			Compose.group {}
		end):toThrow "at least one property name"
	end)
	it("clears exactly its declared names from a borrowed node", function()
		local pose, borrowed: Compose.Node? = Compose.cell(4), nil
		Spec.withMount(function(world)
			local external = world.host.makeNode "External"
			borrowed = external
			world.runtime.decorate(external, {
				[Compose.group { "Position", "Transparency" }] = function(use)
					return use(pose), 0.5
				end,
			})
			return world.create "Frame" {}
		end, function(world, _, close)
			local external, propertyOf = Support.required(borrowed), world.host.propertyOf
			expect(propertyOf(external, "Position")):toBe(4)
			close()
			expect({
				world.host.isAlive(external),
				propertyOf(external, "Position"),
				propertyOf(external, "Transparency"),
			}):toEqual { true, nil, nil }
		end)
	end)
	it("reaches the host on the first run even when the value is nil", function()
		local world, pose = Support.world(), Compose.cell<<{ a: number?, b: number }>> { a = nil, b = 1 }
		world.host.resetCounts()
		local grouped, groupedNode = world.runtime.mount(function()
			return world.create "Part" {
				[Compose.group { "A", "B" }] = function(use)
					local current = use(pose)
					return current.a, current.b
				end,
			}
		end, world.root)
		local groupedValue, groupedOther, groupedWrites =
			world.host.propertyOf(groupedNode, "A"),
			world.host.propertyOf(groupedNode, "B"),
			world.host.counts().setProperty
		grouped()
		world.host.resetCounts()
		local separate, separateNode = world.runtime.mount(function()
			return world.create "Part" {
				A = function(use)
					return use(pose).a
				end,
				B = function(use)
					return use(pose).b
				end,
			}
		end, world.root)
		local separateValue, separateWrites = world.host.propertyOf(separateNode, "A"), world.host.counts().setProperty
		separate()
		expect({ groupedValue, groupedOther, groupedValue == separateValue, groupedWrites }):toEqual {
			nil,
			1,
			true,
			separateWrites,
		}
	end)
	it("writes a change from a value to nil", function()
		local pose = Compose.cell<<{ a: number? }>> { a = 5 }
		Spec.withMount(function(world)
			return world.create "Part" {
				[Compose.group { "A", "B" }] = function(use)
					return use(pose).a, 0
				end,
			}
		end, function(world, node)
			local propertyOf = world.host.propertyOf
			local first = propertyOf(node, "A")
			pose:set { a = nil }
			world.settle()
			local second = propertyOf(node, "A")
			pose:set { a = 7 }
			world.settle()
			expect({ first, second, propertyOf(node, "A") }):toEqual { 5, nil, 7 }
		end)
	end)
	it("handles several nil positions at once", function()
		local source = Compose.cell(false)
		Spec.withMount(function(world)
			return world.create "Part" {
				[Compose.group { "A", "B", "C" }] = function(use): (number?, number?, number?)
					if use(source) then
						return 1, 2, 3
					end
					return nil, nil, nil
				end,
			}
		end, function(world, node)
			local propertyOf = world.host.propertyOf
			expect({ propertyOf(node, "A"), propertyOf(node, "C") }):toEqual { nil, nil }
			source:set(true)
			world.settle()
			expect({ propertyOf(node, "A"), propertyOf(node, "C") }):toEqual { 1, 3 }
			source:set(false)
			world.settle()
			expect(propertyOf(node, "B")):toBe(nil)
		end)
	end)
	it("unwinds without leaving the node behind when a host write raises", function()
		local world, pose = Support.world(), Compose.cell(1)
		local before = world.host.liveNodes()
		world.host.failNext("setProperty", 1)
		local ok = pcall(world.runtime.mount, function()
			return world.create "Part" {
				[Compose.group { "A", "B" }] = function(use)
					return use(pose), 0
				end,
			}
		end, world.root)
		expect({ ok, world.host.liveNodes() }):toEqual { false, before }
	end)
	it("releases its watch exactly once with its owner", function()
		local pose = Compose.cell(1)
		Spec.withMount(function(world)
			return world.create "Part" { [Compose.group { "Position" }] = Support.readOf(pose) }
		end, function(world, _, close)
			close()
			pose:set(2)
			world.settle()
			expect(world.pending()):toBe(0)
		end)
	end)
end)

return nil
