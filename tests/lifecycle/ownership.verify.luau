--!strict

local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local expectClean, mountKind, resume = Spec.expectClean, Spec.mountKind, Spec.resume
local tally, worldWith = Support.tally, Spec.worldWith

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
				Spec.churnGarbage()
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
					Spec.churnGarbage()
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
			Support.invalidCall("owner/uncleanable", world.runtime.mount, function()
				Compose.cleanup(42)
				return world.create "Frame" {}
			end, world.root)
		end)

		it("refuses outside a mount", function()
			Compose.__resetForTests()
			expect(function()
				Compose.cleanup(function() end)
			end):toThrow "owner/no-active-owner"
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
			local secondDispose = mountKind(world, "Frame")

			local answer: number? = nil
			resume(coroutine.create(function()
				answer = Support.required(bound)(external)
			end))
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
