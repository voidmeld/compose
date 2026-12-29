--!strict

local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local expectClean, mountKind, resume = Spec.expectClean, Spec.mountKind, Spec.resume
local tally, worldWith = Support.tally, Spec.worldWith

local function onThread(body: () -> ())
	resume(coroutine.create(body))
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

describe("ownership", function()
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
			local dispose = mountKind(world, "Frame")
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
			local secondDispose = mountKind(world, "Frame")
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
			local dispose = mountKind(world, "Frame")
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
end)

return nil
