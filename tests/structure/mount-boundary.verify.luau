--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Spec = require "../support/spec"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

local rows = Compose.cell(List.words "a b")
local MOUNT_POINT = "structure/directive-needs-a-mount-point"
local world: Support.World

local function render(): Compose.Node
	return world.create "Row" {}
end
local function keyedRows(): Compose.Directive
	return Compose.keyed { from = rows, key = List.idOf, render = render }
end
local function centre(): (number, number, number)
	return 0, 0, 0
end
local function refuses(code: string, summary: string, body: () -> ()): { [string]: string }
	local refusal = Spec.expectDiag(body, code)
	expect(refusal.summary):toBe(summary)
	return refusal.fields
end

describe("the mount boundary", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("names keyed when it is mounted as if it were a component", function()
		local fields = refuses(MOUNT_POINT, "keyed was called without a mount point", function()
			Support.invoke(world.runtime.mount, keyedRows(), world.root)
		end)
		expect(fields.actual):toBe "nil nil"
		expect(fields.expected):toBe "a mount point, which the parent holding the directive supplies"
		expect(fields.contract):toBe(
			"a structural directive is a child, not a component: it is placed in a parent's children "
				.. "and handed a window on that parent's slot"
		)
		expect(fields.fix):toBe(
			"use keyed as a child inside a constructor call -- Frame { ... } -- and pass the component "
				.. "that returns that node to runtime.mount(component, target)"
		)
	end)
	local function refusesArgument(name: string, argument: () -> unknown)
		it(name, function()
			local directive = keyedRows()
			refuses(MOUNT_POINT, "keyed was called without a mount point", function()
				Support.owned(function(): unknown?
					Support.invoke(directive, argument())
					return nil
				end)
			end)
		end)
	end
	refusesArgument("names keyed when the directive is called with nothing at all", function()
		return nil
	end)
	refusesArgument("names the primitive when it is handed the parent node instead of a mount point", function()
		return world.root
	end)
	it("names every structural primitive mounted as if it were a component", function()
		local function listRender()
			return { render() }
		end
		local open, idOf = Compose.cell(true), List.idOf
		local cases: { [string]: Compose.Directive } = {
			keyed = keyedRows(),
			indexes = Compose.indexes(rows, render),
			fragment = Compose.fragment(listRender),
			portal = Compose.portal(world.root, listRender),
			show = Compose.show(open, render),
			switch = Compose.switch(Compose.cell "a", { a = render }),
			presence = Compose.presence(open, render),
			MountBudget = Compose.MountBudget { from = rows, key = idOf, render = render, mountsPerFrame = 1 },
			OrderedCollection = Compose.OrderedCollection { from = rows, key = idOf, render = render },
			LayerStack = Compose.LayerStack { from = rows, key = idOf, render = render },
			SpatialCollection = Compose.SpatialCollection {
				from = rows,
				key = idOf,
				render = render,
				position = centre,
				origin = Compose.cell<<Compose.SpatialCollectionPoint>> { x = 0, y = 0, z = 0 },
				tiers = { { name = "full", radius = 100 } },
			},
		}
		for name, directive in cases do
			refuses(MOUNT_POINT, name .. " was called without a mount point", function()
				Support.invoke(world.runtime.mount, directive, world.root)
			end)
		end
	end)
	it("still mounts a directive written as a child", function()
		local dispose, root = List.frame(world, keyedRows)
		expect(#world.host.childrenOf(root)):toBe(2)
		dispose()
	end)
end)

describe("structural options that used to fail later", function()
	beforeEach(function()
		world = Support.world()
	end)
	local function mounting(directive: unknown, ...: unknown): () -> ()
		local arguments = table.pack(...)
		return function()
			List.frame(world, function()
				return Support.invoke(directive, table.unpack(arguments, 1, arguments.n))
			end)
		end
	end
	it("names a portal target that is not a node", function()
		local mount = mounting(Compose.portal, nil, function(): { Compose.Node }
			return {}
		end)
		local fields = refuses("mount/target-not-a-node", "portal expects a host node to mount into", mount)
		expect(fields.fix):toBe "pass the layer node itself, e.g. portal(screenLayer, function() ... end)"
	end)
	it("names a portal builder it cannot call", function()
		expect(mounting(Compose.portal, world.root, "not a function")):toThrow "structure/builder-not-a-function"
	end)
	local function rejects(name: string, code: string, directive: unknown, ...: unknown)
		local mount = mounting(directive, ...)
		it(name, function()
			expect(mount):toThrow("structure/" .. code)
		end)
	end
	local presence, open = Compose.presence, Compose.cell(true)
	rejects("names a fragment builder it cannot call", "builder-not-a-function", Compose.fragment, "not a function")
	rejects("names presence options that are not a table", "options-not-a-table", presence, open, render, "on-exit")
	rejects("names a presence option it does not have", "unknown-option", presence, open, render, { onExit = render })
	rejects("names a presence exit it cannot call", "builder-not-a-function", presence, open, render, { exit = "fade" })

	it("names a status that is not a cell, on every collection that takes one", function()
		local cases: { [string]: { [string]: unknown } } = {
			MountBudget = { mountsPerFrame = 1 },
			OrderedCollection = {},
			SpatialCollection = {
				position = centre,
				origin = Compose.cell<<Compose.SpatialCollectionPoint>> { x = 0, y = 0, z = 0 },
				tiers = { { name = "full", radius = 100 } },
			},
		}
		for name, options in cases do
			options.from, options.key, options.render, options.status = rows, List.idOf, render, "not a cell"
			local summary = name .. " was given a status it cannot write to"
			local mount = mounting(Support.read(Compose, name), options)
			expect(refuses("structure/status-not-a-cell", summary, mount).fix):toBe "create it once -- local status = Compose.cell(nil) -- and pass that cell"
		end
	end)
	it("names controls it cannot fill in", function()
		local options = { from = rows, key = List.idOf, render = render, controls = "not a table" }
		local mount = mounting(Compose.OrderedCollection, options)
		refuses("collection/controls-not-a-table", "OrderedCollection cannot fill in these controls", mount)
	end)
end)

return nil
