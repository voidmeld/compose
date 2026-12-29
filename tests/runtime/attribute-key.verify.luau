--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local function mountWith(attributes: unknown, body: (Support.World, Compose.Node, () -> ()) -> ())
	Spec.withMount(function(world)
		return world.create "Frame" { Attributes = attributes }
	end, body)
end
local function mountAttributes(world: Support.World, attributes: unknown)
	world.runtime.mount(function()
		return world.create "Frame" { Attributes = attributes }
	end, world.root)
end
local function refused(world: Support.World, attributes: unknown, code: string): Compose.Diagnostic
	return Spec.expectDiag(function()
		mountAttributes(world, attributes)
	end, code)
end

describe("attribute writer lifetime", function()
	it("uses the current host writer for new bindings while preserving earlier bindings", function(own)
		local world, owner = Support.worldWithOwner(own)
		local render, source, replacementWrites = world.host.adapter.render, Compose.cell(1), 0
		local original = assert(render.setAttribute)
		local function bound(): Compose.Node
			return Compose.withOwner(owner, function()
				return world.create "Frame" { Attributes = { Value = source } }
			end)
		end
		local first = bound()
		render.setAttribute = function(node, name, value)
			replacementWrites += 1
			return original(node, name, value)
		end
		local second = bound()
		expect(replacementWrites):toBe(1)
		Spec.publish(world, source, 2)
		expect({
			replacementWrites,
			world.host.attributeOf(first, "Value"),
			world.host.attributeOf(second, "Value"),
		}):toEqual { 2, 2, 2 }
		render.setAttribute = original
		local third = bound()
		Spec.publish(world, source, 3)
		expect({ replacementWrites, world.host.attributeOf(third, "Value") }):toEqual { 3, 3 }
	end)
end)

describe("the Attributes key", function()
	it("writes a static attribute", function()
		mountWith({ Tier = 3, Label = "elite", Hidden = false }, function(world, node)
			local attributeOf = world.host.attributeOf
			expect({ attributeOf(node, "Tier"), attributeOf(node, "Label"), attributeOf(node, "Hidden") }):toEqual {
				3,
				"elite",
				false,
			}
			expect(world.host.propertyOf(node, "Attributes")):toBe(nil)
		end)
	end)
	it("still writes a real property under a wrapped key", function()
		local literal = { Tier = 3 }
		Spec.withMount(function(world)
			return world.create "Frame" { [Compose.property "Attributes"] = literal }
		end, function(world, node)
			expect(world.host.propertyOf(node, "Attributes")):toBe(literal)
			expect(world.host.attributeOf(node, "Tier")):toBe(nil)
		end)
	end)
	it("updates a reactive attribute when its source changes", function()
		local tier = Compose.cell<<number?>>(1)
		mountWith({
			Tier = tier,
			Rank = function(use: Compose.Use)
				return ("rank-%d"):format(use(tier) or 0)
			end,
		}, function(world, node, close)
			local attributeOf = world.host.attributeOf
			expect({ attributeOf(node, "Tier"), attributeOf(node, "Rank") }):toEqual { 1, "rank-1" }
			Spec.publish(world, tier, 7)
			expect({ attributeOf(node, "Tier"), attributeOf(node, "Rank") }):toEqual { 7, "rank-7" }
			Spec.publish(world, tier, nil)
			expect(attributeOf(node, "Tier")):toBe(nil)
			close()
			world.host.resetCounts()
			Spec.publish(world, tier, 9)
			expect(world.host.counts().setAttribute):toBe(0)
		end)
	end)
	it("writes a function value under static rather than calling it", function()
		mountWith({ Tier = Compose.static "literal" }, function(world, node)
			expect(world.host.attributeOf(node, "Tier")):toBe "literal"
		end)
	end)
	it("does not write again when the value is unchanged", function()
		local revision = Compose.cell(1)
		mountWith({
			Tier = function(use: Compose.Use)
				use(revision)
				return 3
			end,
		}, function(world, node)
			expect(world.host.attributeOf(node, "Tier")):toBe(3)
			world.host.resetCounts()
			Spec.publish(world, revision, 2)
			expect(world.host.counts().setAttribute):toBe(0)
		end)
	end)
	it("clears its attributes off a borrowed node on disposal", function()
		local world = Support.world()
		local external = world.host.makeNode "External"
		local dispose = world.runtime.mount(function()
			world.runtime.decorate(external, { Attributes = { Tier = 3 } })
			return world.create "Frame" {}
		end, world.root)
		expect(world.host.attributeOf(external, "Tier")):toBe(3)
		dispose()
		expect(world.host.attributeOf(external, "Tier")):toBe(nil)
	end)
	it("refuses a non-string attribute name", function()
		for _, key in { 1, "" } do
			local world = Support.world()
			local report = refused(world, { Tier = 3, [key] = "invalid" }, "props/attribute-name")
			expect(report.fields.key):toBe "Attributes"
			expect(world.host.counts().setAttribute):toBe(0)
		end
	end)
	it("refuses something that is not a table", function()
		refused(Support.world(), 3, "props/attributes-not-a-table")
	end)
	it("refuses a node given as an attribute value", function()
		local world = Support.world()
		local report = Spec.expectDiag(function()
			world.runtime.mount(function()
				return world.create "Frame" { Attributes = { Corner = world.create "UICorner" {} } }
			end, world.root)
		end, "props/child-under-attribute")
		expect(report.fields.key):toBe "Attributes.Corner"
		expect(report.fields.fix):toContain "positional child"
	end)
	it("refuses a value the host will not store, and says why", function()
		local report = refused(Support.world(), { Tier = { deep = true } }, "props/attribute-value")
		expect(report.fields.key):toBe "Attributes.Tier"
		expect(report.fields.detail):toContain "TestScene"
	end)
	it("surfaces an injected host refusal", function()
		local world = Support.world()
		world.host.failNext "setAttribute"
		local report = refused(world, { Tier = 3 }, "props/attribute-value")
		expect(report.fields.detail):toContain "injected refusal"
	end)
	it("unwinds the node when an attribute is refused", function()
		local world = Support.world()
		world.host.failNext "setAttribute"
		pcall(mountAttributes, world, { Tier = 3 })
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)
	it("refuses on a host with no attribute store", function()
		local world = Support.world()
		local bare = table.clone(world.host.adapter.render)
		bare.setAttribute = nil
		local runtime = Compose.createRuntime { name = "no-attributes", render = bare }
		expect(function()
			runtime.mount(function()
				return runtime.create "Frame" { Attributes = { Tier = 3 } }
			end, world.root)
		end):toThrow "host/no-attributes"
	end)
end)

return nil
