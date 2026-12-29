--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

type Resource = Compose.AcquireSharedResource<string>

local function mountFrame(world: Support.World, body: () -> ()): () -> ()
	return (world.runtime.mount(function()
		body()
		return world.create "Frame" {}
	end, world.root))
end
local function mountUsing(world: Support.World, resource: Resource): () -> ()
	return mountFrame(world, function()
		resource()
	end)
end
local function logged(log: { string }, name: string, nested: Resource?): Resource
	return Compose.createSharedResource(function()
		local value = if nested then name .. "+" .. nested() else name
		table.insert(log, "build " .. name)
		return value, function()
			table.insert(log, "tear " .. name)
		end
	end)
end
local function counted()
	local builds = 0
	return Compose.createSharedResource(function()
		builds += 1
		return { id = builds }, nil
	end),
		function(): number
			return builds
		end
end
local function failsOnce(message: string, value: string): (Resource, () -> number)
	local attempts = 0
	return Compose.createSharedResource(function(): (string, (() -> ())?)
		attempts += 1
		if attempts == 1 then
			error(message)
		end
		return value, nil
	end),
		function(): number
			return attempts
		end
end
local function pokable()
	local world = Support.world()
	return world, world.host.makeNode "External"
end

describe("createSharedResource", function()
	Test.beforeEach(function()
		Compose.__resetForTests()
	end)
	it("builds once for many consumers", function()
		local acquire, builds = counted()
		Spec.withOwner(function()
			local first, second = acquire(), acquire()
			expect({ builds(), first == second }):toEqual { 1, true }
		end)
	end)
	it("tears down when the last reference goes, and not before", function()
		local log: { string } = {}
		local acquire = logged(log, "value")
		local first, second = Compose.createOwner(), Compose.createOwner()
		for _, owner in { first, second } do
			Compose.withOwner(owner, function()
				acquire()
			end)
		end
		Compose.owner.dispose(first)
		expect(log):toEqual { "build value" }
		Compose.owner.dispose(second)
		Compose.owner.dispose(second)
		expect(log):toEqual { "build value", "tear value" }
	end)
	it("builds a fresh one after the count reaches zero", function()
		local acquire, builds = counted()
		local function take()
			return acquire()
		end
		local firstValue, first = Support.owned(take)
		Compose.owner.dispose(first)
		local secondValue, second = Support.owned(take)
		expect({ builds(), secondValue == firstValue }):toEqual { 2, false }
		Compose.owner.dispose(second)
	end)
	it("does not take a reference when the factory raises", function()
		local acquire = failsOnce("could not build", "second attempt")
		Spec.withOwner(function()
			Support.invalidCall("could not build", acquire)
			expect(acquire()):toBe "second attempt"
		end)
	end)
	it("follows a mounted tree", function()
		local world, log: { string } = Support.world(), {}
		local acquire = logged(log, "atlas")
		local function Panel()
			acquire()
			return world.create "Frame" {}
		end
		local dispose = world.runtime.mount(function()
			return world.create "Screen" { Panel(), Panel() }
		end, world.root)
		expect(log):toEqual { "build atlas" }
		dispose()
		expect(log):toEqual { "build atlas", "tear atlas" }
	end)
	it("refuses outside a mount", function()
		Support.invalidCall("async/shared-no-owner", logged({}, "value"))
	end)
	it("refuses a factory that is not a function", function()
		Support.invalidCall("async/shared-needs-a-factory", Compose.createSharedResource, 42)
	end)
end)

describe("runtime.connect", function()
	it("subscribes to an existing node and releases with the owner", function()
		local world, external = pokable()
		world.host.declareEvent("External", "Poked")
		local pokes, poke = Support.tally()
		local dispose = mountFrame(world, function()
			world.runtime.connect(external, "Poked", poke)
		end)
		world.host.dispatch(external, "Poked")
		expect(pokes.count):toBe(1)
		dispose()
		world.host.dispatch(external, "Poked")
		expect({ pokes.count, world.host.liveSubscriptions(), world.host.isAlive(external) }):toEqual { 1, 0, true }
	end)
	it("returns an unsubscribe that is safe to call twice", function()
		local world, external = pokable()
		local pokes, poke = Support.tally()
		local dispose = mountFrame(world, function()
			local off = world.runtime.connect(external, "Poked", poke)
			off()
			off()
		end)
		world.host.dispatch(external, "Poked")
		expect({ pokes.count, world.host.liveSubscriptions() }):toEqual { 0, 0 }
		dispose()
	end)
	it("refuses outside a mount, and refuses a non-node", function()
		local world, external = pokable()
		Support.invalidCall("owner/no-active-owner", world.runtime.connect, external, "Poked", function() end)
		expect(function()
			mountFrame(world, function()
				Support.invoke(world.runtime.connect, 42, "Poked", function() end)
			end)
		end):toThrow "mount/not-a-node"
	end)
end)

describe("mount point misuse", function()
	it("raises when a child function is written against the parent node", function()
		local world = Support.world()
		local ok, err: unknown = pcall(world.runtime.mount, function()
			return world.create "Frame" {
				function(parent: Compose.MountPoint)
					local invalid: { [string]: unknown } = {}
					setmetatable(invalid, { __newindex = parent })
					invalid.Parent = nil
				end,
			}
		end, world.root)
		expect(ok):toBe(false)
		expect(tostring(err)):toContain "structure/not-a-mount-point"
		expect(tostring(err)):toContain "receives a mount point"
	end)
	it("leaves a correctly written directive alone", function()
		Spec.withMount(function(world)
			return world.create "Frame" {
				Compose.show(function()
					return true
				end, function()
					return world.create "Panel" {}
				end),
			}
		end, function(world, frame)
			expect(world.host.childrenOf(frame)):toHaveLength(1)
		end)
	end)
end)

describe("nested shared resources", function()
	local function pair(): (Support.World, Resource, { string })
		local log: { string } = {}
		return Support.world(), logged(log, "A", logged(log, "B")), log
	end
	it("keeps the nested resource while the outer one is still held", function()
		local world, outer, log = pair()
		local first, second = mountUsing(world, outer), mountUsing(world, outer)
		expect(log):toEqual { "build B", "build A" }
		first()
		expect(log):toEqual { "build B", "build A" }
		second()
		expect(log):toEqual { "build B", "build A", "tear A", "tear B" }
	end)
	it("tears each level down exactly once", function()
		local world, outer, log = pair()
		local dispose = mountUsing(world, outer)
		dispose()
		dispose()
		expect(log):toEqual { "build B", "build A", "tear A", "tear B" }
	end)
	it("builds both again after the last reference goes", function()
		local world, outer, log = pair()
		mountUsing(world, outer)()
		local second = mountUsing(world, outer)
		expect(log):toEqual { "build B", "build A", "tear A", "tear B", "build B", "build A" }
		second()
	end)
	it("releases the nested lifetime when the outer teardown raises", function()
		local innerBuilds, innerTeardowns = 0, 0
		local inner = Compose.createSharedResource(function()
			innerBuilds += 1
			return { id = innerBuilds }, function()
				innerTeardowns += 1
			end
		end)
		local outer = Compose.createSharedResource(function()
			return inner(), function(): ()
				error "outer cleanup failed"
			end
		end)
		local first, releaseFirst = outer.detached()
		expect(releaseFirst):toThrow "outer cleanup failed"
		releaseFirst()
		expect(innerTeardowns):toBe(1)
		local second, releaseSecond = outer.detached()
		expect({ second == first, second.id }):toEqual { false, 2 }
		expect(releaseSecond):toThrow "outer cleanup failed"
		releaseSecond()
		expect(innerTeardowns):toBe(2)
	end)
	it("runs and reports outer and nested cleanup failures", function()
		local builds, log: { string } = 0, {}
		local function failingFirst(name: string, acquire: () -> number)
			return Compose.createSharedResource(function()
				local generation = acquire()
				return generation,
					function()
						table.insert(log, `{name} {generation}`)
						if generation == 1 then
							error(name .. " cleanup failed")
						end
					end
			end)
		end
		local inner = failingFirst("inner", function()
			builds += 1
			return builds
		end)
		local outer = failingFirst("outer", function()
			return inner()
		end)
		local first, releaseFirst = outer.detached()
		local ok, err: unknown = pcall(releaseFirst)
		expect({ first, ok, table.concat(log, ",") }):toEqual { 1, false, "outer 1,inner 1" }
		for _, message in { "2 errors while disposing an owner", "outer cleanup failed", "inner cleanup failed" } do
			expect(tostring(err)):toContain(message)
		end
		releaseFirst()
		expect(log):toEqual { "outer 1", "inner 1" }
		local second, releaseSecond = outer.detached()
		expect(second):toBe(2)
		releaseSecond()
		releaseSecond()
		expect(log):toEqual { "outer 1", "inner 1", "outer 2", "inner 2" }
	end)
	it("unwinds both levels when the nested acquisition fails", function()
		local world, log: { string } = Support.world(), {}
		local inner = logged(log, "B")
		local outer = Compose.createSharedResource(function(): (string, (() -> ())?)
			inner()
			table.insert(log, "reached")
			error "the outer factory failed"
		end)
		expect(function()
			mountUsing(world, outer)
		end):toThrow()
		expect(log):toEqual { "build B", "reached", "tear B" }
	end)
	it("does not poison the cache when a build fails", function()
		local world = Support.world()
		local resource, attempts = failsOnce("first build fails", "value")
		pcall(mountUsing, world, resource)
		local dispose, node = world.runtime.mount(function()
			return world.create "Frame" { Text = resource() }
		end, world.root)
		expect({ world.host.propertyOf(node, "Text"), attempts() }):toEqual { "value", 2 }
		dispose()
	end)
	it("hands a detached caller the release, and takes it twice safely", function()
		local log: { string } = {}
		local value, release = logged(log, "value").detached()
		expect(value):toBe "value"
		release()
		release()
		expect(log):toEqual { "build value", "tear value" }
	end)
end)

return nil
