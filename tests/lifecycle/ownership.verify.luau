--!strict

local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local expectClean, resume = Spec.expectClean, Spec.resume

local function expectDetached(world: Support.World, node: Compose.Node, custody: string?)
	expect({ world.host.isAlive(node), world.host.parentOf(node) }):toEqual { true, nil }
	if custody ~= nil then
		expect(Compose.custodyOf(node)):toBe(custody)
	end
end

local function onThread(body: () -> ())
	resume(coroutine.create(body))
end

local function tally(): ({ count: number }, () -> ())
	local total = { count = 0 }
	return total, function()
		total.count += 1
	end
end

local function logged<T>(owner: Compose.Owner, log: { T }, value: T)
	Compose.owner.own(owner, function()
		table.insert(log, value)
	end)
end

local function raising(owner: Compose.Owner, failure: unknown)
	Compose.owner.own(owner, function()
		error(failure, 0)
	end)
end

local function disposalFailure(owner: Compose.Owner): unknown
	local ok, err: unknown = pcall(Compose.owner.dispose, owner)
	expect(ok):toBe(false)
	return err
end

local function worldWith(kind: string, event: string?): (Support.World, Compose.Node)
	local world = Support.world()
	if event ~= nil then
		world.host.declareEvent(kind, event)
	end
	return world, world.host.makeNode(kind)
end

local function mountFrame(world: Support.World, props: Compose.Props?): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create "Frame"(props or {})
	end, world.root)
end

local function ownedNode(runtime: Compose.Runtime, kind: string): (Compose.Owner, Compose.Node)
	local owner = Compose.createOwner(runtime.reactor)
	return owner, Compose.withOwner(owner, function()
		return runtime.create(kind) {}
	end)
end

local function expectBuildFails(owner: Compose.Owner, build: () -> Compose.Node)
	expect(function()
		Compose.withOwner(owner, build)
	end):toThrow()
end

local function expectMountFails(world: Support.World, message: string, build: () -> Compose.Node)
	expect(function()
		world.runtime.mount(build, world.root)
	end):toThrow(message)
end

local function interleaved(older: Compose.Owner, newer: Compose.Owner, prepare: () -> () -> ()): () -> ()
	local callback = coroutine.create(function()
		Compose.withOwner(older, function()
			local proceed = prepare()
			coroutine.yield()
			proceed()
		end)
	end)
	return function()
		resume(callback)
		Compose.withOwner(newer, function()
			resume(callback)
		end)
	end
end

local function liveScopes(report: Compose.InspectOwner): number
	local count = if report.disposed then 0 else 1
	for _, child in report.children do
		count += liveScopes(child)
	end
	return count
end

local function churnGarbage()
	for _ = 1, 200 do
		local garbage = table.create(4000)
		for index = 1, 4000 do
			garbage[index] = { index, index + 1 }
		end
	end
end

describe("ownership", function()
	describe("owners", function()
		it("releases a dependency-free watch callback while preserving its cleanup", function()
			for _, cleanup in { false, true } do
				local root = Compose.createOwner()
				local weak: { { number } } = {}
				Support.weakValues(weak)
				local runs, released = 0, 0
				local function register(): () -> ()
					local payload = { 1 }
					weak[1] = payload
					return Compose.owner.watch(root, function()
						runs += payload[1]
						if cleanup then
							Compose.cleanup(function()
								released += 1
							end)
						end
					end)
				end
				local stop = register()
				churnGarbage()
				expect({ weak[1], runs, released }):toEqual { nil, 1, 0 }
				stop()
				stop()
				Compose.owner.dispose(root)
				expect(released):toBe(if cleanup then 1 else 0)
			end
		end)

		it("releases cleanup captures even while a used disposer is retained", function()
			for _, method in { "release", "dispose", "rollback" } do
				for _, after in { false, true } do
					local root = Compose.createOwner()
					local checkpoint = Compose.owner.checkpoint(root)
					local weak: { { number } } = {}
					Support.weakValues(weak)
					local released = 0
					local function register(): () -> ()
						local payload = { 1 }
						weak[1] = payload
						return Compose.owner.own(
							root,
							function()
								released += payload[1]
							end,
							if after
								then function()
									released += 1
								end
								else nil
						)
					end
					local release = register()
					if method == "release" then
						release()
					elseif method == "dispose" then
						Compose.owner.dispose(root)
					else
						Compose.owner.rollbackTo(root, checkpoint)
					end
					churnGarbage()
					expect(weak[1]):toBe(nil)
					release()
					Compose.owner.dispose(root)
					expect(released):toBe(if after then 2 else 1)
				end
			end
		end)

		it("disposes newest first", function()
			local order: { string } = {}
			local owner = Compose.createOwner()
			for _, name in { "first", "second", "third" } do
				logged(owner, order, name)
			end
			Compose.owner.dispose(owner)
			expect(order):toEqual { "third", "second", "first" }
		end)

		it("disposes deep owner trees iteratively in depth first reverse registration order", function()
			local root = Compose.createOwner()
			local current = root
			local released: { number } = {}
			for index = 1, 10000 do
				logged(current, released, index)
				current = Compose.owner.createChild(current)
			end
			Compose.owner.dispose(root)
			expect(#released):toBe(10000)
			for index, value in released do
				expect(value):toBe(10001 - index)
			end
			expect(Compose.owner.isDisposed(current)):toBe(true)
			Compose.owner.dispose(root)
			expect(#released):toBe(10000)
		end)

		it("disposes each entry exactly once, however it is reached", function()
			local runs, run = tally()
			local owner = Compose.createOwner()
			local detach = Compose.owner.own(owner, run)
			detach()
			detach()
			Compose.owner.dispose(owner)
			Compose.owner.dispose(owner)
			expect(runs.count):toBe(1)
		end)

		it("runs every disposer even when one raises, and reports them all", function()
			local ran: { string } = {}
			local owner = Compose.createOwner()
			logged(owner, ran, "bottom")
			raising(owner, "middle blew up")
			raising(owner, "top blew up")
			local err = tostring(disposalFailure(owner))
			expect(ran):toEqual { "bottom" }
			expect(err):toContain "top blew up"
			expect(err):toContain "middle blew up"
		end)

		it("hands back the one failure exactly as it was raised", function()
			local raised = { code = "cleanup/exploded" }
			local owner = Compose.createOwner()
			local ran: { string } = {}
			logged(owner, ran, "older")
			raising(owner, raised)
			expect(disposalFailure(owner)):toBe(raised)
			expect(ran):toEqual { "older" }
		end)

		it("runs a cleanup a failing cleanup registered on the way out", function()
			local ran: { string } = {}
			local owner = Compose.createOwner()
			logged(owner, ran, "bottom")
			Compose.owner.own(owner, function()
				logged(owner, ran, "late")
				error "top blew up"
			end)
			expect(tostring(disposalFailure(owner))):toContain "top blew up"
			expect(ran):toEqual { "late", "bottom" }
			expect(Compose.owner.size(owner)):toBe(0)
		end)

		it("keeps disposing a parent whose child cleanup raised, and reports both levels", function()
			local ran: { string } = {}
			local parent = Compose.createOwner()
			logged(parent, ran, "parent bottom")
			local child = Compose.owner.createChild(parent)
			logged(child, ran, "child bottom")
			raising(child, "child blew up")
			raising(parent, "parent top blew up")
			local err = tostring(disposalFailure(parent))
			expect(ran):toEqual { "child bottom", "parent bottom" }
			expect(err):toContain "child blew up"
			expect(err):toContain "parent top blew up"
			expect({ Compose.owner.isDisposed(child), Compose.owner.size(parent) }):toEqual { true, 0 }
		end)

		it("disposes a child when its parent goes", function()
			local owner = Compose.createOwner()
			local child = Compose.owner.createChild(owner)
			local released, release = tally()
			Compose.owner.own(child, release)
			Compose.owner.dispose(owner)
			expect({ released.count, Compose.owner.isDisposed(child) }):toEqual { 1, true }
		end)

		it("detaches a child that disposes itself first", function()
			local owner = Compose.createOwner()
			local child = Compose.owner.createChild(owner)
			expect(Compose.owner.size(owner)):toBe(1)
			Compose.owner.dispose(child)
			expect(Compose.owner.size(owner)):toBe(0)
			Compose.owner.dispose(owner)
		end)

		it("does not skip older cleanup when a disposer detaches the next entry", function()
			local parent = Compose.createOwner()
			local ran: { string } = {}
			logged(parent, ran, "older")
			local child = Compose.owner.createChild(parent)
			logged(child, ran, "child")
			Compose.owner.own(parent, function()
				table.insert(ran, "later")
				Compose.owner.dispose(child)
			end)
			Compose.owner.dispose(parent)
			Compose.owner.dispose(parent)
			expect(ran):toEqual { "later", "child", "older" }
			expect({ Compose.owner.isDisposed(child), Compose.owner.size(parent) }):toEqual { true, 0 }
		end)

		it("runs a disposer immediately when registered after disposal", function()
			local owner = Compose.createOwner()
			Compose.owner.dispose(owner)
			local runs, run = tally()
			Compose.owner.own(owner, run)
			expect({ runs.count, Compose.owner.size(owner) }):toEqual { 1, 0 }
		end)
	end)

	describe("custody", function()
		it("destroys what it created", function()
			local world = Support.world()
			local dispose, node = mountFrame(world)
			expect(Compose.custodyOf(node)):toBe "owned"
			dispose()
			expect(world.host.isAlive(node)):toBe(false)
			expectClean(world)
		end)

		it("never destroys a node it did not create", function()
			local world, external = worldWith "External"
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				world.runtime.borrow(external)
				return frame
			end, world.root)

			dispose()
			expect({ world.host.isAlive(external), Compose.custodyOf(external) }):toEqual { true, "borrowed" }
		end)

		it("treats an unknown node as borrowed", function()
			local _, stranger = worldWith "Stranger"
			expect(Compose.custodyOf(stranger)):toBe "borrowed"
		end)

		it("preserves borrowed static children when their containing owner ends", function()
			local world, external = worldWith "External"
			local dispose = mountFrame(world, { external })
			dispose()
			expectDetached(world, external, "borrowed")
		end)

		it("lets parent destruction release static children from the ending owner", function()
			local world = Support.world()
			local dispose = world.runtime.mount(function()
				local children: { Compose.Node } = {}
				for _ = 1, 100 do
					table.insert(children, world.create "Row" {})
				end
				return world.create "Frame"(children)
			end, world.root)
			world.host.resetCounts()
			dispose()
			expect(world.host.counts().removeChild):toBe(1)
			expectClean(world)
		end)

		it("preserves static children owned by another owner", function()
			local world = Support.world()
			local original, child = ownedNode(world.runtime, "Row")
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { child, world.create "Row" {} }
			end, world.root)
			dispose()
			expectDetached(world, child, "owned")
			Compose.owner.dispose(original)
			expectClean(world)
		end)

		it("keeps owner identities distinct across runtimes after earlier owners end", function()
			local world = Support.world()
			local other = Compose.createRuntime(world.host.adapter)
			local first = ownedNode(world.runtime, "Earlier")
			Compose.owner.dispose(first)
			local original, child = ownedNode(other, "External")
			local dispose = world.runtime.mount(function()
				return world.create "Frame" { world.create "Row" { child } }
			end, world.root)
			dispose()
			expectDetached(world, child, "owned")
			Compose.owner.dispose(original)
			other:dispose()
			expectClean(world)
		end)

		it("releases protected descendants before destroying a static ancestor", function()
			for _, dynamic in { false, true } do
				local world, external = worldWith "External"
				local dispose = world.runtime.mount(function()
					local content = if dynamic
						then world.create "Content" {
							Compose.show(Compose.cell(true), function()
								return external
							end),
						}
						else world.create "Content" { external }
					return world.create "Frame" { world.create "Row" { content } }
				end, world.root)
				dispose()
				expectDetached(world, external)
				expect(world.host.liveNodes()):toBe(2)
			end
		end)

		it("detaches same-owner static children when their parent build fails", function()
			local world = Support.world()
			local owner, child = ownedNode(world.runtime, "Row")
			world.host.failNext("insertChild", 1)
			expectBuildFails(owner, function()
				return world.create "Frame" { child, world.create "Row" {} }
			end)
			expectDetached(world, child)
			Compose.owner.dispose(owner)
			expectClean(world)
		end)

		it("preserves an earlier child borrowed while its new parent build fails", function()
			local world = Support.world()
			local owner, child = ownedNode(world.runtime, "Row")
			expectBuildFails(owner, function()
				return world.create "Frame" {
					child,
					function(_mountPoint: Compose.MountPoint)
						world.runtime.borrow(child)
					end,
					false,
				}
			end)
			expectDetached(world, child, "borrowed")
			Compose.owner.dispose(owner)
			expect(world.host.isAlive(child)):toBe(true)
			world.host.adapter.render.destroyNode(child)
			expectClean(world)
		end)

		it("continues unwinding earlier same-owner children after a detach failure", function()
			local world = Support.world()
			local owner = Compose.createOwner(world.runtime.reactor)
			local first, second = Compose.withOwner(owner, function()
				return world.create "First" {}, world.create "Second" {}
			end)
			world.host.failNext "removeChild"
			expectBuildFails(owner, function()
				return world.create "Frame" { first, second, false }
			end)
			expectDetached(world, first)
			Compose.owner.dispose(owner)
			expectClean(world)
		end)

		it("continues releasing static attachments after one detachment fails", function()
			local world = Support.world()
			local first, second = world.host.makeNode "First", world.host.makeNode "Second"
			local dispose = mountFrame(world, { first, second })
			world.host.resetCounts()
			world.host.failNext("removeChild", 1)
			expect(dispose):toThrow()
			expectDetached(world, first)
			expect(world.host.counts().removeChild):toBe(2)
		end)

		it("preserves a newer parent when an old static attachment ends", function()
			local world, external = worldWith "External"
			local disposeFirst = mountFrame(world, { external })
			local disposeSecond, second = mountFrame(world, { external })
			disposeFirst()
			expect(world.host.parentOf(external)):toBe(second)
			expect(world.host.childrenOf(second)):toEqual { external }
			disposeSecond()
			expectDetached(world, external)
		end)

		it("preserves borrowed children when a later property or child insertion fails", function()
			local world, external = worldWith "External"
			world.host.failNext("insertChild", 1)
			expect(function()
				world.runtime.mount(function()
					return world.create "Frame" { external, world.create "Row" {} }
				end, world.root)
			end):toThrow()
			expectDetached(world, external)
			expect(world.host.liveNodes()):toBe(2)
		end)

		it("destroys an adopted node exactly once", function()
			local world, external = worldWith "External"
			local dispose = world.runtime.mount(function()
				expect(world.runtime.adopt(external)):toBe(external)
				return world.create "Frame" {}
			end, world.root)

			expect(Compose.custodyOf(external)):toBe "adopted"
			dispose()
			expect({ world.host.isAlive(external), world.host.counts().destroyNode }):toEqual { false, 2 }
		end)

		it("immediately destroys a late result adopted through its ended owner's callback", function()
			local world = Support.world()
			local owner = Compose.createOwner(world.runtime.reactor)
			local receive = Compose.withOwner(owner, function()
				return Compose.bindOwner(function(node: Compose.Node)
					return world.runtime.adopt(node)
				end)
			end)
			Compose.owner.dispose(owner)
			local result = world.host.makeNode "LateResult"
			world.host.resetCounts()
			expect(receive(result)):toBe(result)
			expect({ world.host.isAlive(result), world.host.counts().destroyNode }):toEqual { false, 1 }
			Compose.owner.dispose(owner)
			expect({ world.host.counts().destroyNode, world.host.liveNodes() }):toEqual { 1, 1 }
		end)

		it("refuses to adopt a node it already owns", function()
			local world = Support.world()
			expectMountFails(world, "owner/already-owned", function()
				local frame = world.create "Frame" {}
				world.runtime.adopt(frame)
				return frame
			end)
		end)

		it("clears properties it wrote onto a borrowed node", function()
			local world, external = worldWith("External", "Poked")
			local tint = Compose.cell "red"
			local pokes, poke = tally()
			local dispose = world.runtime.mount(function()
				world.runtime.decorate(external, { Tint = Support.readOf(tint), Label = "static", Poked = poke })
				return world.create "Frame" {}
			end, world.root)
			expect(world.host.propertyOf(external, "Tint")):toBe "red"
			Spec.publish(world, tint, "blue")
			expect(world.host.propertyOf(external, "Tint")):toBe "blue"
			world.host.dispatch(external, "Poked")
			expect(pokes.count):toBe(1)

			dispose()
			expect(world.host.isAlive(external)):toBe(true)
			expect(world.host.propertyOf(external, "Tint")):toBeNil()
			expect(world.host.propertyOf(external, "Label")):toBeNil()
			world.host.dispatch(external, "Poked")
			expect({ pokes.count, world.host.liveSubscriptions() }):toEqual { 1, 0 }
		end)

		it("keeps no owner for a decoration that holds nothing", function()
			local world = Support.world()
			world.host.declareEvent("Frame", "Poked")
			local owner = Compose.createOwner(world.runtime.reactor)
			local pokes, poke = tally()
			local frame = Compose.withOwner(owner, function()
				local made = world.create "Frame" {}
				local held = Compose.owner.size(owner)
				world.runtime.decorate(made, { Label = "static", Tint = "red" })
				expect(Compose.owner.size(owner)):toBe(held)
				world.runtime.decorate(made, { Poked = poke })
				expect(Compose.owner.size(owner)):toBe(held + 1)
				return made
			end)
			expect(world.host.propertyOf(frame, "Label")):toBe "static"
			expect(world.host.propertyOf(frame, "Tint")):toBe "red"
			world.host.dispatch(frame, "Poked")
			expect(pokes.count):toBe(1)
			Compose.owner.dispose(owner)
			expect({ world.host.isAlive(frame), world.host.liveSubscriptions() }):toEqual { false, 0 }
		end)

		it("mounts one nested node with one insertion and removes it when the mount ends", function()
			local world = Support.world()
			local nested: { stop: () -> (), node: Compose.Node }? = nil
			local dispose, holder = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				world.host.resetCounts()
				local stop, node = world.runtime.mount(function()
					return world.create "Row" {}
				end, frame)
				nested = { stop = stop, node = node }
				expect(world.host.counts().insertChild):toBe(1)
				return frame
			end, world.root)
			local inner = Support.required(nested)
			expect(world.host.parentOf(inner.node)):toBe(holder)
			world.host.resetCounts()
			inner.stop()
			inner.stop()
			expect(world.host.counts().removeChild):toBe(1)
			expect({ world.host.isAlive(inner.node), world.host.isAlive(holder) }):toEqual { false, true }
			dispose()
			expectClean(world)
		end)

		it("keeps a nested mount that returns no node or several nodes", function()
			local world = Support.world()
			local dispose = world.runtime.mount(function()
				local frame = world.create "Frame" {}
				local _, none = Support.invoke(world.runtime.mount, function()
					return nil
				end, frame)
				expect(none):toBeNil()
				Support.invoke(world.runtime.mount, function()
					return world.create "Row" {}, world.create "Row" {}
				end, frame)
				expect(#world.host.childrenOf(frame)):toBe(2)
				Support.invalidCall("mount/not-a-node", world.runtime.mount, function()
					return 5
				end, frame)
				expect(#world.host.childrenOf(frame)):toBe(2)
				return frame
			end, world.root)
			dispose()
			expectClean(world)
		end)

		it("refuses to add children through decorate", function()
			local world, external = worldWith "External"
			expectMountFails(world, "props/decorate-has-children", function()
				world.runtime.decorate(external, { world.create "Text" {} })
				return world.create "Frame" {}
			end)
		end)
	end)

	describe("cleanup", function()
		it("registers a function with the active owner", function()
			local world = Support.world()
			local released, release = tally()
			local dispose = world.runtime.mount(function()
				Compose.cleanup(release)
				return world.create "Frame" {}
			end, world.root)
			expect(released.count):toBe(0)
			dispose()
			expect(released.count):toBe(1)
			expectClean(world)
		end)

		it("accepts an object with destroy or dispose", function()
			local world = Support.world()
			local destroyed, destroy = tally()
			local disposed, release = tally()
			local dispose = world.runtime.mount(function()
				Compose.cleanup { destroy = destroy }
				Compose.cleanup { dispose = release }
				return world.create "Frame" {}
			end, world.root)
			dispose()
			expect({ destroyed.count, disposed.count }):toEqual { 1, 1 }
		end)

		it("refuses something it cannot tear down", function()
			local world = Support.world()
			expectMountFails(world, "owner/uncleanable", function()
				Compose.cleanup(42)
				return world.create "Frame" {}
			end)
		end)

		it("refuses outside a mount", function()
			Compose.__resetForTests()
			expect(function()
				Compose.cleanup(function() end)
			end):toThrow "owner/no-active-owner"
		end)
	end)
	describe("across yields", function()
		for _, checking in { false, true } do
			local name = "keeps portal children and async environment watches under their scopes: "
				.. tostring(checking)
			it(name, function()
				local world, layer = worldWith "Layer"
				Compose.setYieldChecking(checking)
				Compose.inspect.start()
				local owner = Compose.createOwner(world.runtime.reactor)
				local older, newer = Compose.createOwner(), Compose.createOwner()
				local environment = world.host.makeNode "Environment"
				world.host.poke(environment, "Size", 1)
				local open, tab, projection = Compose.cell(false), Compose.cell "table", Compose.cell(1)
				local allocated = 0
				local released, release = tally()
				local function signal(body: () -> ())
					interleaved(older, newer, function()
						return function()
							onThread(body)
						end
					end)()
				end
				local function content(kind: string): Compose.Node
					local child: Compose.Node? = nil
					onThread(function()
						local size = world.runtime.observe(environment, "Size")
						Compose.watch(function(use)
							use(size)
							onThread(function()
								world.create "Measurement" {}
								allocated += 1
								Compose.cleanup(release)
							end)
						end)
						child = world.create(kind) { Size = size }
					end)
					return assert(child)
				end
				local function stageContent(): Compose.Node
					return world.create "Stage" {
						Compose.keyed {
							from = function(use)
								return { use(projection) }
							end,
							key = function(value)
								return value
							end,
							render = function()
								return content "Projection"
							end,
						},
					}
				end
				local function sheetContent()
					return {
						world.create "Sheet" {
							Compose.switch(tab, {
								table = function()
									return content "Table"
								end,
								stage = stageContent,
							}),
						},
					}
				end
				Compose.withOwner(owner, function()
					world.runtime.mount(function()
						return world.create "Shell" {
							Compose.show(open, function()
								return Compose.portal(layer, sheetContent)
							end),
						}
					end, world.root)
				end)
				local function inspected(): { number }
					local report = Support.required(Compose.inspect.owner(owner))
					return { report.totalHolding, liveScopes(report) }
				end
				local baseline = inspected()
				for cycle = 1, 2 do
					signal(function()
						open:set(true)
					end)
					local sheet = world.host.childrenOf(layer)[1]
					expect(world.host.kindOf(sheet)):toBe "Sheet"
					signal(function()
						tab:set "stage"
					end)
					local previous = world.host.childrenOf(world.host.childrenOf(sheet)[1])[1]
					signal(function()
						projection:set(cycle + 1)
						world.host.poke(environment, "Size", cycle + 1)
					end)
					local stage = world.host.childrenOf(sheet)[1]
					local projected = world.host.childrenOf(stage)[1]
					expect({ world.host.kindOf(stage), world.host.kindOf(projected) }):toEqual { "Stage", "Projection" }
					expect({ projected == previous, world.host.isAlive(previous) }):toEqual { false, false }
					expect(world.host.propertyOf(projected, "Size")):toBe(cycle + 1)
					expect({ world.host.liveSubscriptions(), allocated - released.count }):toEqual { 1, 1 }
					signal(function()
						open:set(false)
						tab:set "table"
					end)
					expect(world.host.childrenOf(layer)):toEqual {}
					expect({ world.host.liveSubscriptions(), allocated - released.count }):toEqual { 0, 0 }
					expect(inspected()):toEqual(baseline)
				end
				Compose.owner.dispose(owner)
				Compose.owner.dispose(older)
				Compose.owner.dispose(newer)
				expect(inspected()):toEqual { 0, 0 }
				expect(Compose.inspect.snapshot().outstandingMounts):toBe(0)
				expect({ world.host.isAlive(layer), world.host.liveNodes() }):toEqual { true, 3 }
				Compose.inspect.stop()
				Compose.setYieldChecking(false)
			end)
		end

		it("keeps reactive run resources when distinct owners resume a host notification", function()
			local world = Support.world()
			local watcher = Compose.createOwner(world.runtime.reactor)
			local source = Compose.cell(0)
			local node: Compose.Node? = nil
			local releases, release = tally()
			Compose.owner.watch(watcher, function(use)
				if use(source) > 0 then
					node = world.create "Frame" {}
					Compose.cleanup(release)
				end
			end)
			local older, newer = Compose.createOwner(), Compose.createOwner()
			local childOk, childCause: unknown = nil, nil
			interleaved(older, newer, function()
				return function()
					childOk, childCause = coroutine.resume(coroutine.create(function()
						source:set(1)
					end))
				end
			end)()
			Compose.owner.dispose(older)
			Compose.owner.dispose(newer)
			expect(childCause):toBe(nil)
			expect({ childOk, world.host.isAlive(assert(node)), releases.count }):toEqual { true, true, 0 }
			source:set(2)
			expect(releases.count):toBe(1)
			Compose.owner.dispose(watcher)
			expect(releases.count):toBe(2)
			expectClean(world)
		end)
		for _, mode in { "unbound", "bindOwner", "withOwner", "scoped-unbound", "scoped-bindOwner", "scoped-withOwner" } do
			it("refuses ambiguous resumers unless the child explicitly selects its owner: " .. mode, function()
				local binding = string.gsub(mode, "^scoped%-", "")
				local world, borrowed = worldWith("Frame", "Activated")
				local older, newer = Compose.createOwner(), Compose.createOwner()
				local node: Compose.Node? = nil
				local releases, release = tally()
				local childOk, childCause: unknown = nil, nil
				local function allocate()
					world.runtime.borrow(borrowed)
					node = world.create "Frame" {}
					world.runtime.connect(borrowed, "Activated", function() end)
					Compose.cleanup(release)
				end
				local notify = interleaved(older, newer, function()
					local child = allocate
					if binding == "bindOwner" then
						child = Compose.bindOwner(allocate)
					elseif binding == "withOwner" then
						child = function()
							Compose.withOwner(older, allocate)
						end
					end
					return function()
						childOk, childCause = coroutine.resume(coroutine.create(child))
					end
				end)
				if binding ~= mode then
					local watcher = Compose.createOwner(world.runtime.reactor)
					Compose.owner.watch(watcher, function()
						notify()
					end)
					Compose.owner.dispose(watcher)
				else
					notify()
				end
				Compose.owner.dispose(older)
				local afterOlder = releases.count
				Compose.owner.dispose(newer)
				Compose.owner.dispose(older)
				Compose.owner.dispose(newer)
				if binding == "unbound" then
					expect({ childOk, releases.count }):toEqual { false, 0 }
					expect(node):toBe(nil)
					expect(tostring(childCause)):toContain "owner/no-active-owner"
					expect(tostring(childCause)):toContain "bindOwner"
				else
					local alive = world.host.isAlive(assert(node))
					expect({ childOk, afterOlder, releases.count, alive }):toEqual { true, 1, 1, false }
				end
				local subscriptions, mounts = world.host.liveSubscriptions(), Compose.outstandingMounts()
				expect({ world.host.isAlive(borrowed), subscriptions, mounts }):toEqual { true, 0, 0 }
			end)
		end

		it("keeps an explicit suspended mount when a reactive body resumes it", function()
			local world, borrowed = worldWith("Frame", "Activated")
			local node: Compose.Node? = nil
			local dispose: (() -> ())? = nil
			local releases, release = tally()
			local mounting = coroutine.create(function()
				dispose = world.runtime.mount(function()
					world.runtime.borrow(borrowed)
					coroutine.yield()
					node = world.create "Frame" {}
					world.runtime.connect(borrowed, "Activated", function() end)
					Compose.cleanup(release)
					return node
				end, world.root)
			end)
			resume(mounting)
			local owner = Compose.createOwner(world.runtime.reactor)
			local pulse = Compose.cell(0)
			Compose.owner.watch(owner, function(use)
				if use(pulse) == 0 then
					resume(mounting)
				end
			end)
			pulse:set(1)
			Compose.owner.dispose(owner)
			expect(world.host.isAlive(assert(node))):toBe(true)
			expect({ world.host.liveSubscriptions(), releases.count }):toEqual { 1, 0 }
			local stop = Support.required(dispose)
			stop()
			stop()
			expect({ releases.count, world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual { 1, 0, 0 }
			expect(world.host.isAlive(borrowed)):toBe(true)
		end)

		it("contains a suspended reactive body without lending its run to an independent mount", function()
			local world = Support.world()
			local owner = Compose.createOwner(world.runtime.reactor)
			local pulse = Compose.cell(0)
			local released, release = tally()
			local watching = coroutine.create(function()
				Compose.owner.watch(owner, function(use)
					if use(pulse) == 0 then
						coroutine.yield()
						Compose.cleanup(release)
					end
				end)
			end)
			resume(watching)
			local dispose = mountFrame(world)
			local mountsBefore = Compose.outstandingMounts()
			resume(watching)
			pulse:set(1)
			local mountsAfter = Compose.outstandingMounts()
			Compose.owner.dispose(owner)
			dispose()
			expect({ mountsBefore, mountsAfter, released.count }):toEqual { 1, 1, 1 }
			expectClean(world)
		end)

		it("preserves a suspended run when an unrelated activation ends before its nested owner returns", function()
			local world = Support.world()
			local unrelated = Compose.createOwner(world.runtime.reactor)
			local external = coroutine.create(function()
				Compose.withOwner(unrelated, function()
					coroutine.yield()
				end)
			end)
			resume(external)
			local watcher = Compose.createOwner(world.runtime.reactor)
			local nested = Compose.owner.createChild(watcher)
			local pulse = Compose.cell(0)
			local nestedReleases, releaseNested = tally()
			local runReleases, releaseRun = tally()
			local watching = coroutine.create(function()
				Compose.owner.watch(watcher, function(use)
					if use(pulse) ~= 0 then
						return
					end
					Compose.withOwner(nested, function()
						coroutine.yield()
						Compose.cleanup(releaseNested)
					end)
					Compose.cleanup(releaseRun)
				end)
			end)
			resume(watching)
			resume(external)
			resume(watching)
			pulse:set(1)
			local nestedBeforeDisposal, runBeforeDisposal = nestedReleases.count, runReleases.count
			Compose.owner.dispose(watcher)
			Compose.owner.dispose(watcher)
			Compose.owner.dispose(unrelated)
			expect({ nestedBeforeDisposal, runBeforeDisposal }):toEqual { 0, 1 }
			expect({ nestedReleases.count, runReleases.count }):toEqual { 1, 1 }
			expectClean(world)
		end)

		it("keeps a body that resumed after another mount began under its own owner", function()
			local world = Support.world()
			world.host.declareEvent("Frame", "Activated")

			local firstDispose: (() -> ())? = nil
			local lateNode: Compose.Node? = nil
			local suspended = coroutine.create(function()
				firstDispose = world.runtime.mount(function()
					local frame = world.create "Frame" {}
					coroutine.yield()
					local late = world.create "Frame" {}
					world.runtime.connect(late, "Activated", function() end)
					lateNode = late
					return frame
				end, world.root)
			end)

			coroutine.resume(suspended)
			local secondDispose = mountFrame(world)
			coroutine.resume(suspended)

			expect(Compose.outstandingMounts()):toBe(2)

			secondDispose()
			expect({ world.host.isAlive(assert(lateNode)), world.host.liveSubscriptions() }):toEqual { true, 1 }

			Support.required(firstDispose)()
			expect(world.host.isAlive(assert(lateNode))):toBe(false)
			expectClean(world)
		end)

		it("disposes neither of two interleaved mounts when the other goes", function()
			local world = Support.world()
			world.host.declareEvent("Frame", "Activated")

			local pokes: { [string]: number } = { first = 0, second = 0 }
			local disposes: { [string]: () -> () } = {}
			local nodes: { [string]: Compose.Node } = {}

			local function mountLater(name: string): thread
				return coroutine.create(function()
					disposes[name] = world.runtime.mount(function()
						local frame = world.create "Frame" {}
						coroutine.yield()
						nodes[name] = world.create "Frame" {}
						world.runtime.connect(nodes[name], "Activated", function()
							pokes[name] += 1
						end)
						return frame
					end, world.root)
				end)
			end

			local first, second = mountLater "first", mountLater "second"
			for _, thread in { first, second, first, second } do
				coroutine.resume(thread)
			end

			expect(Compose.outstandingMounts()):toBe(2)

			disposes.first()
			world.host.dispatch(nodes.second, "Activated")
			expect({ pokes.first, pokes.second, world.host.liveSubscriptions() }):toEqual { 0, 1, 1 }

			disposes.second()
			expectClean(world)
		end)

		it("inherits the owner of the body that resumed it", function()
			local world = Support.world()
			local inner: Compose.Node? = nil
			local dispose = world.runtime.mount(function()
				onThread(function()
					inner = world.create "Frame" {}
				end)
				return world.create "Frame" {}
			end, world.root)

			expect(world.host.isAlive(assert(inner))):toBe(true)
			dispose()
			expect(world.host.isAlive(assert(inner))):toBe(false)
			expectClean(world)
		end)

		it("still refuses a callback that runs on its own thread after the mount finished", function()
			local world, external = worldWith("Frame", "Activated")
			local dispose = mountFrame(world)
			onThread(function()
				Support.invalidCall(
					"owner/no-active-owner",
					world.runtime.connect,
					external,
					"Activated",
					function() end
				)
			end)
			dispose()
			expect({ world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual { 0, 0 }
		end)
	end)

	describe("bindOwner", function()
		it("re-enters the owner that created the callback", function()
			local world, external = worldWith("Frame", "Activated")
			local bound: ((Compose.Node) -> number)? = nil
			local firstDispose = world.runtime.mount(function()
				bound = Compose.bindOwner(function(node: Compose.Node): number
					world.runtime.connect(node, "Activated", function() end)
					return 7
				end)
				return world.create "Frame" {}
			end, world.root)
			local secondDispose = mountFrame(world)

			local answer: number? = nil
			onThread(function()
				answer = Support.required(bound)(external)
			end)
			expect({ answer, world.host.liveSubscriptions() }):toEqual { 7, 1 }
			secondDispose()
			expect(world.host.liveSubscriptions()):toBe(1)
			firstDispose()
			expect({ world.host.liveSubscriptions(), Compose.outstandingMounts() }):toEqual { 0, 0 }
		end)

		it("refuses outside any owner, and refuses something that is not a function", function()
			Compose.__resetForTests()
			expect(function()
				Compose.bindOwner(function() end)
			end):toThrow "owner/no-active-owner"

			local owner = Compose.createOwner()
			expect(function()
				Compose.withOwner(owner, function()
					Support.invoke(Compose.bindOwner, 42)
				end)
			end):toThrow "owner/bind-body-not-a-function"
			Compose.owner.dispose(owner)
		end)
	end)
end)

return nil
