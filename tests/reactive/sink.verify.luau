--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local cell, domainIt = Compose.cell, Spec.domainIt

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
local function countedText(tint: Compose.Value<number>): ({ number }, (index: number) -> (Compose.Use) -> string)
	local runs = { 0 }
	return runs,
		function(index)
			return function(use)
				runs[1] += 1
				return tostring(use(tint)) .. index
			end
		end
end
local function write<T>(world: Support.World, target: Compose.Value<T>, value: T)
	target:set(value)
	world.settle()
end

describe("fused terminal bindings", function()
	it("stops adding queue entries once a source is wide enough to fuse", function()
		local world, tint = Support.world(), cell(0)
		local _, textFor = countedText(tint)
		local function measure(count: number, nextValue: number): number
			local dispose = mountLabels(world, count, textFor)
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
	it("writes every fused binding", function(own)
		local world, tint = Support.world(), cell(0)
		local dispose, root = mountLabels(world, 10, function(index)
			return function(use: Compose.Use)
				return ("%d-%d"):format(use(tint), index)
			end
		end)
		own(dispose)
		write(world, tint, 7)
		local children = world.host.childrenOf(root)
		for index = 1, 10 do
			expect(world.host.propertyOf(children[index], "Text")):toBe(("7-%d"):format(index))
		end
	end)
	it("keeps batch atomicity: nothing runs until the batch closes", function(own)
		local world, tint = Support.world(), cell(0)
		local runs, textFor = countedText(tint)
		own((mountLabels(world, 5, textFor)))
		runs[1] = 0
		world.batch(function()
			tint:set(1)
			tint:set(2)
			tint:set(3)
			expect(runs[1]):toBe(0)
		end)
		world.settle()
		expect(runs[1]):toBe(5)
	end)
	it("suppresses an equal write, as it always did", function(own)
		local world, tint = Support.world(), cell(1)
		local runs, textFor = countedText(tint)
		own((mountLabels(world, 5, textFor)))
		runs[1] = 0
		write(world, tint, 1)
		expect(runs[1]):toBe(0)
	end)
	it("contains one member's failure: its siblings still run", function(own)
		local world, tint = Support.world(), cell(0)
		local runs, textFor = countedText(tint)
		local function broken(use: Compose.Use)
			if use(tint) > 0 then
				error "this member is broken"
			end
			return "0"
		end
		own((mountLabels(world, 3, function(index)
			return if index == 2 then broken else textFor(index)
		end)))
		runs[1] = 0
		pcall(write, world, tint, 1)
		expect(runs[1]):toBe(2)
	end)
	it("evicts a member whose dependency set grows, and keeps it working", function(own)
		local world = Support.world()
		local first, second, widen = cell(1), cell(10), cell(false)
		local dispose, root = mountLabels(world, 1, function()
			return function(use: Compose.Use)
				if use(widen) then
					return ("%d+%d"):format(use(first), use(second))
				end
				return tostring(use(first))
			end
		end)
		own(dispose)
		local function expectText(text: string)
			expect(world.host.propertyOf(world.host.childrenOf(root)[1], "Text")):toBe(text)
		end
		write(world, widen, true)
		expectText "1+10"
		write(world, second, 20)
		expectText "1+20"
		write(world, first, 2)
		expectText "2+20"
	end)
	it("releases exactly what a disposed binding held", function()
		local world, tint = Support.world(), cell(0)
		local runs, textFor = countedText(tint)
		local function mountOne()
			return world.runtime.mount(function()
				return (world.create "Label") { Text = textFor(1) }
			end, world.root)
		end
		local outer, inner = mountOne(), mountOne()
		outer()
		runs[1] = 0
		write(world, tint, 1)
		expect(runs[1]):toBe(1)
		inner()
		runs[1] = 0
		write(world, tint, 2)
		expect({ runs[1], world.host.liveNodes() }):toEqual { 0, 1 }
	end)
	it("does not fuse across two runtimes", function(own)
		local first, second, shared = Support.world(), Support.world(), cell(0)
		for _, world in { first, second } do
			local _, textFor = countedText(shared)
			Spec.mountNode(world, own, "Label", { Text = textFor(1) })
		end
		first.batch(function()
			shared:set(1)
			expect(first.pending()):toBe(1)
		end)
		first.settle()
		second.settle()
	end)
	it("keeps the profiler counting every member's run", function(own)
		local world, tint, clock = Support.world(), cell(0), 0
		local _, textFor = countedText(tint)
		own((mountLabels(world, 6, textFor)))
		Compose.profile.start(function(): number
			clock += 1
			return clock
		end)
		write(world, tint, 1)
		expect(Compose.profile.data(Compose.profile.stop()).totals.runs >= 6):toBe(true)
	end)
end)

describe("direct binding sinks", function()
	it("queues one sink for a wide direct fan-out", function()
		local world, tint = Support.world(), cell "0"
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
	it("lets an unchanged formula stop before its direct bindings", function(own)
		local world, source = Support.world(), cell(0)
		local parity = Compose.formula(function(use)
			return use(source) % 2
		end)
		Spec.mountNode(world, own, "Label", { Text = parity })
		world.host.resetCounts()
		write(world, source, 2)
		expect(world.host.counts().setProperty):toBe(0)
		write(world, source, 3)
		expect(world.host.counts().setProperty):toBe(1)
	end)
end)

describe("grouped terminal watches", function()
	domainIt("runs the rest of a group when its leader is disposed before the drain", function(reactor, root)
		local source = cell(0)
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
	end)
end)

describe("listeners of a disposed formula", function()
	domainIt("stay quiet when an earlier run in the same drain disposes their owner", function(_, root)
		local source, panel = cell(0), Compose.owner.createChild(root)
		local doubled = Compose.withOwner(panel, function()
			return Spec.scaled(source, 2)
		end)
		Compose.owner.watch(root, function(use: Compose.Use)
			if use(source) > 0 then
				Compose.owner.dispose(panel)
			end
		end)
		local seen = Spec.listen(panel, doubled)
		expect(function()
			source:set(1)
		end).never:toThrow()
		expect(seen):toEqual { 0 }
	end)
end)
return nil
