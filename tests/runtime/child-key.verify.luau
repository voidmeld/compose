--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

describe("a node under a string key", function()
	local function refuse(name: string, build: (Support.World) -> Compose.Node, checkDetails: boolean?)
		it(name, function()
			local world = Support.world()
			local report = Spec.expectDiag(function()
				world.runtime.mount(function()
					return build(world)
				end, world.root)
			end, "props/child-under-string-key")
			if checkDetails then
				expect({ world.host.counts().setProperty, report.fields.key }):toEqual { 0, "Corner" }
				expect(report.fields.fix):toContain "positional child"
			end
		end)
	end
	local function accept(name: string, key: string, make: (Support.World) -> (unknown, unknown))
		it(name, function()
			local expected: unknown = nil
			Spec.withMount(function(world)
				local value: unknown
				value, expected = make(world)
				return world.create "Frame" { [key] = value }
			end, function(world, node)
				expect(world.host.propertyOf(node, key)):toBe(expected)
			end)
		end)
	end
	local function withOpaque(name: string, body: (Support.Instance) -> ())
		it(name, function()
			local emulator = Support.emulator { undeclaredReads = "raise" }
			local external = emulator.createInstance "Frame"
			body(external)
			expect(emulator.environment.isAlive(external)):toBe(true)
			external:Destroy()
		end)
	end
	refuse("names the key and the fix", function(world)
		return world.create "Frame" { Corner = world.create "UICorner" {} }
	end, true)
	refuse("refuses a node under a wrapped property key", function(world)
		return world.create "Frame" { [Compose.property "Corner"] = world.create "UICorner" {} }
	end)
	refuse("refuses a node under a string key on decorate", function(world)
		world.runtime.decorate(world.host.makeNode "External", { Corner = world.create "UICorner" {} })
		return world.create "Frame" {}
	end)
	refuse("refuses a node this runtime adopted", function(world)
		local external = world.host.makeNode "Adopted"
		world.runtime.adopt(external)
		return world.create "Frame" { Value = external }
	end)
	it("leaves the positional child shape alone", function()
		Spec.withMount(function(world)
			return world.create "Frame" { world.create "UICorner" {} }
		end, function(world, node)
			local children = world.host.childrenOf(node)
			expect({ #children, world.host.kindOf(children[1]) }):toEqual { 1, "UICorner" }
		end)
	end)
	accept("still writes an ordinary table value", "Size", function()
		local size = { width = 3, height = 4 }
		return size, size
	end)
	accept("still writes a host node Compose never took custody of", "CurrentCamera", function(world)
		local external = world.host.makeNode "Camera"
		return external, external
	end)
	withOpaque("writes a strict opaque table value without reading wrapper markers", function(external)
		Spec.withMount(function(world)
			return world.create "Frame" { Reference = external }
		end, function(world, node)
			expect(world.host.propertyOf(node, "Reference")):toBe(external)
		end)
	end)
	withOpaque("reports a strict opaque table key through the props diagnostic", function(external)
		local world = Support.world()
		Spec.expectDiag(function()
			world.runtime.mount(function()
				return world.create "Frame" { [external] = "value" }
			end, world.root)
		end, "props/unsupported-key")
		expect(world.host.liveNodes()):toBe(1)
	end)
	accept("still writes a node this runtime borrowed", "CurrentCamera", function(world)
		local external = world.host.makeNode "Camera"
		return world.runtime.borrow(external), external
	end)
	accept("writes an owned node under static", "Corner", function(world)
		local corner = world.create "UICorner" {}
		return Compose.static(corner), corner
	end)
	accept("does not check a node that arrives through a binding", "Corner", function(world)
		local corner = world.create "UICorner" {}
		return function()
			return corner
		end, corner
	end)
end)

return nil
