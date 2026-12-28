--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function reject(world: Support.World, message: string, directive: unknown, ...: unknown)
	local args = table.pack(...)
	expect(function()
		world.runtime.mount(function()
			return world.create "Frame" { Support.invoke(directive, table.unpack(args, 1, args.n)) }
		end, world.root)
	end):toThrow(message)
end

describe("structural arguments", function()
	it("takes a cell directly, not only a body", function()
		local world = Support.world()
		local rows = Compose.cell { { id = 1 }, { id = 2 } }
		local Label = world.create "Label"

		local dispose, root = world.runtime.mount(function()
			return (world.create "Frame") {
				Compose.keyed {
					from = rows,
					key = function(row: { id: number })
						return row.id
					end,
					render = function()
						return Label {}
					end,
				},
			}
		end, world.root)

		expect(#world.host.childrenOf(root)):toBe(2)
		dispose()
	end)

	it("names a source it cannot read", function()
		local world = Support.world()
		reject(world, "structure/source-not-readable", Compose.keyed, {
			from = 3,
			render = function() end,
		})
	end)

	it("names a render it cannot call", function()
		local world = Support.world()
		reject(world, "structure/builder-not-a-function", Compose.keyed, {
			from = Compose.cell {},
			render = "not a function",
		})
	end)

	it("names the positional call it no longer takes", function()
		local world = Support.world()
		local rows = Compose.cell {}
		reject(world, "structure/options-not-a-table", Compose.keyed, rows, function() end)
	end)

	it("names an option it does not have", function()
		local world = Support.world()
		reject(world, "structure/unknown-option", Compose.keyed, {
			from = Compose.cell {},
			render = function() end,
			keyOf = function() end,
		})
	end)

	it("names a condition it cannot read", function()
		local world = Support.world()
		reject(world, "structure/source-not-readable", Compose.show, 3, function()
			return world.create "Frame" {}
		end)
	end)

	it("names a builder that is not a function, rather than failing inside debug.info", function()
		local world = Support.world()
		reject(world, "structure/builder-not-a-function", Compose.show, Compose.cell(true), {})
	end)

	it("takes a cell as a condition", function()
		local world = Support.world()
		local open = Compose.cell(true)
		local Frame = world.create "Frame"

		local dispose, root = world.runtime.mount(function()
			return Frame {
				Compose.show(open, function()
					return Frame {}
				end),
			}
		end, world.root)

		expect(#world.host.childrenOf(root)):toBe(1)
		open:set(false)
		world.settle()
		expect(#world.host.childrenOf(root)):toBe(0)
		dispose()
	end)
end)

return nil
