--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function noop() end
local function rejects(name: string, message: string, directive: unknown, ...: unknown)
	local arguments = table.pack(...)
	it(name, function()
		local world = Support.world()
		expect(function()
			List.frame(world, function()
				return Support.invoke(directive, table.unpack(arguments, 1, arguments.n))
			end)
		end):toThrow("structure/" .. message)
	end)
end

describe("structural arguments", function()
	local keyed, show, empty = Compose.keyed, Compose.show, Compose.cell {}
	it("takes a cell directly, not only a body", function()
		local world, rows = Support.world(), Compose.cell { { id = 1 }, { id = 2 } }
		local dispose, root = List.frame(world, function()
			return Compose.keyed {
				from = rows,
				key = function(row: { id: number })
					return row.id
				end,
				render = function()
					return world.create "Label" {}
				end,
			}
		end)
		expect(#world.host.childrenOf(root)):toBe(2)
		dispose()
	end)
	rejects("names a source it cannot read", "source-not-readable", keyed, { from = 3, render = noop })
	rejects(
		"names a render it cannot call",
		"builder-not-a-function",
		keyed,
		{ from = empty, render = "not a function" }
	)
	rejects("names the positional call it no longer takes", "options-not-a-table", keyed, empty, noop)
	rejects("names an option it does not have", "unknown-option", keyed, { from = empty, render = noop, keyOf = noop })
	rejects("names a condition it cannot read", "source-not-readable", show, 3, noop)
	rejects(
		"names a builder that is not a function, rather than failing inside debug.info",
		"builder-not-a-function",
		show,
		Compose.cell(true),
		{}
	)
	it("takes a cell as a condition", function()
		local world, open = Support.world(), Compose.cell(true)
		local dispose, root = List.frame(world, function()
			return Compose.show(open, function()
				return world.create "Frame" {}
			end)
		end)
		expect(#world.host.childrenOf(root)):toBe(1)
		List.setter(world, open)(false)
		expect(#world.host.childrenOf(root)):toBe(0)
		dispose()
	end)
end)

return nil
