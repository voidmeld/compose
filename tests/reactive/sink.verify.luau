--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function mountLabels(world: Support.World, count: number, textFor: (number) -> unknown): (() -> (), Compose.Node)
	local Label = world.create "Label"
	return world.runtime.mount(function()
		local children = table.create(count)
		for index = 1, count do
			children[index] = Label { Text = textFor(index) }
		end
		return (world.create "Frame")(children)
	end, world.root)
end

describe("fused terminal bindings", function()
	it("stops adding queue entries once a source is wide enough to fuse", function()
		local world, tint = Support.world(), Compose.cell(0)
		local function measure(count: number, nextValue: number): number
			local dispose = mountLabels(world, count, function(index)
				return function(use: Compose.Use)
					return tostring(use(tint)) .. index
				end
			end)
			local entries = 0
			world.batch(function()
				tint:set(nextValue)
				entries = world.pending()
			end)
			world.settle()
			dispose()
			return entries
		end
		local narrowEntries, wideEntries = measure(20, 1), measure(200, 2)
		expect({ wideEntries <= narrowEntries, wideEntries < 20, narrowEntries < 20 }):toEqual { true, true, true }
	end)

	it("writes every fused binding", function()
		local world, tint = Support.world(), Compose.cell(0)
		local dispose, root = mountLabels(world, 10, function(index)
			return function(use: Compose.Use)
				return ("%d-%d"):format(use(tint), index)
			end
		end)
		tint:set(7)
		world.settle()
		local children = world.host.childrenOf(root)
		for index = 1, 10 do
			expect(world.host.propertyOf(children[index], "Text")):toBe(("7-%d"):format(index))
		end
		dispose()
	end)

	it("keeps batch atomicity: nothing runs until the batch closes", function()
		local world, tint, runs = Support.world(), Compose.cell(0), 0
		local dispose = mountLabels(world, 5, function(index)
			return function(use: Compose.Use)
				runs += 1
				return tostring(use(tint)) .. index
			end
		end)
		runs = 0
		world.batch(function()
			tint:set(1)
			tint:set(2)
			tint:set(3)
			expect(runs):toBe(0)
		end)
		world.settle()
		expect(runs):toBe(5)
		dispose()
	end)

	it("suppresses an equal write, as it always did", function()
		local world, tint, runs = Support.world(), Compose.cell(1), 0
		local dispose = mountLabels(world, 5, function()
			return function(use: Compose.Use)
				runs += 1
				return tostring(use(tint))
			end
		end)
		runs = 0
		tint:set(1)
		world.settle()
		expect(runs):toBe(0)
		dispose()
	end)

	it("contains one member's failure: its siblings still run", function()
		local world, tint, ran = Support.world(), Compose.cell(0), 0
		local Label = world.create "Label"
		local function good(use: Compose.Use)
			ran += 1
			return tostring(use(tint))
		end
		local dispose = world.runtime.mount(function()
			return (world.create "Frame") {
				Label { Text = good },
				Label {
					Text = function(use)
						if use(tint) > 0 then
							error "this member is broken"
						end
						return "0"
					end,
				},
				Label { Text = good },
			}
		end, world.root)
		ran = 0
		pcall(function()
			tint:set(1)
			world.settle()
		end)
		expect(ran):toBe(2)
		dispose()
	end)

	it("evicts a member whose dependency set grows, and keeps it working", function()
		local world = Support.world()
		local first, second, widen = Compose.cell(1), Compose.cell(10), Compose.cell(false)
		local dispose, root = world.runtime.mount(function()
			return (world.create "Frame") {
				(world.create "Label") {
					Text = function(use: Compose.Use)
						if use(widen) then
							return ("%d+%d"):format(use(first), use(second))
						end
						return tostring(use(first))
					end,
				},
			}
		end, world.root)
		local node = world.host.childrenOf(root)[1]
		widen:set(true)
		world.settle()
		expect(world.host.propertyOf(node, "Text")):toBe "1+10"
		second:set(20)
		world.settle()
		expect(world.host.propertyOf(node, "Text")):toBe "1+20"
		first:set(2)
		world.settle()
		expect(world.host.propertyOf(node, "Text")):toBe "2+20"
		dispose()
	end)

	it("releases exactly what a disposed binding held", function()
		local world, tint, runs = Support.world(), Compose.cell(0), 0
		local function mountOne()
			return world.runtime.mount(function()
				return (world.create "Label") {
					Text = function(use)
						runs += 1
						return tostring(use(tint))
					end,
				}
			end, world.root)
		end
		local outer, inner = mountOne(), mountOne()
		outer()
		runs = 0
		tint:set(1)
		world.settle()
		expect(runs):toBe(1)
		inner()
		runs = 0
		tint:set(2)
		world.settle()
		expect({ runs, world.host.liveNodes() }):toEqual { 0, 1 }
	end)

	it("does not fuse across two runtimes", function()
		local first, second, shared = Support.world(), Support.world(), Compose.cell(0)
		local function mountOn(w: Support.World)
			return w.runtime.mount(function()
				return (w.create "Label") {
					Text = function(use)
						return tostring(use(shared))
					end,
				}
			end, w.root)
		end
		local disposeFirst, disposeSecond = mountOn(first), mountOn(second)
		first.batch(function()
			shared:set(1)
			expect(first.pending()):toBe(1)
		end)
		first.settle()
		second.settle()
		disposeFirst()
		disposeSecond()
	end)

	it("keeps the profiler counting every member's run", function()
		local world, tint = Support.world(), Compose.cell(0)
		local dispose = mountLabels(world, 6, function(index)
			return function(use: Compose.Use)
				return tostring(use(tint)) .. index
			end
		end)
		local clock = 0
		Compose.profile.start(function(): number
			clock += 1
			return clock
		end)
		tint:set(1)
		world.settle()
		expect(Compose.profile.data(Compose.profile.stop()).totals.runs >= 6):toBe(true)
		dispose()
	end)
end)

describe("direct binding sinks", function()
	it("queues one sink for a wide direct fan-out", function()
		local world, tint = Support.world(), Compose.cell "0"
		local dispose, root = mountLabels(world, 200, function()
			return tint
		end)
		world.batch(function()
			tint:set "1"
			expect(world.pending()):toBe(1)
		end)
		for _, node in world.host.childrenOf(root) do
			expect(world.host.propertyOf(node, "Text")):toBe "1"
		end
		dispose()
		expect(world.host.leaked()):toEqual { "Root#1" }
	end)

	it("lets an unchanged formula stop before its direct bindings", function()
		local world, source = Support.world(), Compose.cell(0)
		local parity = Compose.formula(function(use)
			return use(source) % 2
		end)
		local dispose = world.runtime.mount(function()
			return (world.create "Label") { Text = parity }
		end, world.root)
		world.host.resetCounts()
		source:set(2)
		world.settle()
		expect(world.host.counts().setProperty):toBe(0)
		source:set(3)
		world.settle()
		expect(world.host.counts().setProperty):toBe(1)
		dispose()
	end)
end)

describe("grouped terminal watches", function()
	it("runs the rest of a group when its leader is disposed before the drain", function()
		local reactor = Compose.reactor.create()
		local root, source = Compose.createOwner(reactor), Compose.cell(0)
		local seen: { number }, owners: { Compose.Owner } = {}, {}
		for index = 1, 5 do
			local owner = Compose.owner.createChild(root)
			owners[index], seen[index] = owner, -1
			Compose.owner.watchTerminal(owner, function(use: Compose.Use)
				seen[index] = use(source)
			end)
		end
		Compose.reactor.batch(reactor, function()
			source:set(1)
			Compose.owner.dispose(owners[1])
		end)
		expect(seen):toEqual { 0, 1, 1, 1, 1 }
		Compose.owner.dispose(root)
	end)
end)

describe("listeners of a disposed formula", function()
	it("stay quiet when an earlier run in the same drain disposes their owner", function()
		local reactor = Compose.reactor.create()
		local root, source = Compose.createOwner(reactor), Compose.cell(0)
		local panel = Compose.owner.createChild(root)
		local doubled = Compose.withOwner(panel, function()
			return Compose.formula(function(use: Compose.Use): number
				return use(source) * 2
			end)
		end)
		Compose.owner.watch(root, function(use: Compose.Use)
			if use(source) > 0 then
				Compose.owner.dispose(panel)
			end
		end)
		local seen = 0
		Compose.owner.watchStatic(panel, doubled, function(value: number)
			seen = value
		end)
		expect(function()
			source:set(1)
		end).never:toThrow()
		expect(seen):toBe(0)
		Compose.owner.dispose(root)
	end)
end)

return nil
