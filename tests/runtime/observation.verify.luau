--!strict
local Compose = require "../../src/core"
local Spec = require "../support/spec"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect

local advance, frames = Support.advance, Support.listeners
local disposeIdle, variable = Spec.disposeIdle, Spec.variable

local TICK = 1 / 60

local function scene(kind: string, property: string?, value: unknown)
	local world = Support.world()
	local node = world.host.makeNode(kind)
	if property ~= nil then
		world.host.poke(node, property, value)
	end
	return world, node, assert(world.host.adapter.observation)
end
local function observed(world: Support.World, node: Compose.Node, property: string, options: Compose.ObserveOptions?)
	return Support.owned(function()
		return world.runtime.observe(node, property, options)
	end)
end

describe("runtime primitives", function()
	it("keeps styled readables separate and requires their explicit host capability", function()
		local world, node, observation = scene("Frame", "Width", 10)
		local listener: (() -> ())? = nil
		local styled, readStyled = variable<<unknown>>(20)
		local released, release = Support.tally()
		local function observeStyled()
			return world.runtime.observe(node, "Width", { styled = true })
		end
		Compose.withRootOwner(function(owner)
			local function expectRefused(capability: string)
				expect(observeStyled):toThrow(capability)
				expect(Compose.owner.size(owner)):toBe(0)
			end
			expectRefused "readStyledProperty"
			observation.readStyledProperty = readStyled
			expectRefused "observeStyledProperty"
			observation.observeStyledProperty = function(_, _, notify)
				listener = notify
				return release
			end
			local raw, effective = world.runtime.observe(node, "Width"), observeStyled()
			expect(effective == raw):toBe(false)
			expect(observeStyled()):toBe(effective)
			expect({ raw:peek(), effective:peek() }):toEqual { 10, 20 }
			styled.value = nil
			assert(listener)()
			expect(effective:peek()):toBe(nil)
			expect(raw:peek()):toBe(10)
		end)
		expect({ released.count, world.host.liveSubscriptions() }):toEqual { 1, 0 }
	end)
	it("samples styled frame and polling observations through their selected reader", function()
		local world, node, observation = scene "Frame"
		local subscriptions, listeners: { () -> () } = 0, {}
		local width, readWidth = variable(10)
		observation.readStyledProperty = readWidth
		observation.observeStyledProperty = function(_, _, listener)
			table.insert(listeners, listener)
			subscriptions += 1
			return function()
				subscriptions -= 1
			end
		end
		local values, owner = Support.owned(function()
			return {
				world.runtime.observe(node, "Width", { styled = true, frame = true }),
				world.runtime.observe(node, "Width", { styled = true, frame = true, poll = true }),
			}
		end)
		width.value = 20
		for _, listener in listeners do
			listener()
		end
		expect(values[1]:peek()):toBe(10)
		world.host.step(0)
		expect({ values[1]:peek(), values[2]:peek() }):toEqual { 20, 20 }
		width.value = 30
		world.host.step(0)
		expect({ values[1]:peek(), values[2]:peek() }):toEqual { 20, 30 }
		Compose.owner.dispose(owner)
		expect({ subscriptions, frames(world) }):toEqual { 0, 0 }
	end)
	it("samples frame observations before publishing one coherent change", function()
		local world, node = scene("Frame", "Width", 0)
		world.host.poke(node, "Height", 0)
		local seen: { string } = {}
		local owner = Compose.createOwner(world.runtime.reactor)
		local width = Compose.withOwner(owner, function()
			local width = world.runtime.observe(node, "Width", { frame = true })
			local height = world.runtime.observe(node, "Height", { frame = true })
			expect(world.runtime.observe(node, "Width", { frame = true })):toBe(width)
			Compose.watch(function(use)
				table.insert(seen, `{use(width)}:{use(height)}`)
			end)
			return width
		end)
		table.clear(seen)
		world.host.poke(node, "Width", 10)
		world.host.poke(node, "Width", 20)
		world.host.poke(node, "Height", 30)
		expect({ width:peek(), frames(world) }):toEqual { 0, 1 }
		world.host.step(TICK)
		expect(seen):toEqual { "20:30" }
		expect(frames(world)):toBe(0)
		disposeIdle(world, owner)
	end)
	it("does not enter a property reader again when its read emits a notification", function()
		local world, node, observation = scene("Frame", "AbsolutePosition", 10)
		local value, owner = observed(world, node, "AbsolutePosition", { frame = true })
		local read, reads = observation.readProperty, 0
		observation.readProperty = function(target, property)
			reads += 1
			expect(reads):toBe(1)
			local current = read(target, property)
			world.host.poke(node, property, current)
			return current
		end
		world.host.poke(node, "AbsolutePosition", 20)
		expect(reads):toBe(0)
		world.host.step(TICK)
		expect({ reads, value:peek() }):toEqual { 1, 20 }
		reads = 0
		world.host.step(TICK)
		expect(value:peek()):toBe(20)
		disposeIdle(world, owner)
	end)
	it("stops polling after three unchanged frames and polls again after a notification", function()
		local world, node, observation = scene "Text"
		local displayed: unknown, reads = 10, 0
		observation.readProperty = function()
			reads += 1
			return displayed
		end
		local value, owner = observed(world, node, "Bounds", { frame = true, poll = true })
		advance(world, TICK, 4)
		expect(frames(world)):toBe(0)
		reads = 0
		displayed = 15
		world.host.step(TICK)
		expect({ reads, value:peek() }):toEqual { 0, 10 }
		world.host.poke(node, "Bounds", 20)
		for _, expected in { 20, 25 } do
			displayed = expected
			world.host.step(TICK)
			expect(value:peek()):toBe(expected)
		end
		advance(world, TICK, 3)
		expect(frames(world)):toBe(0)
		disposeIdle(world, owner)
	end)
	it("polls silent property changes once per frame until the last holder releases", function()
		local world, node, observation = scene "Text"
		local displayed, readDisplayed = variable<<unknown>>(10)
		observation.readProperty = readDisplayed
		local first, firstOwner = observed(world, node, "Bounds", { frame = true, poll = true })
		local second, secondOwner = observed(world, node, "Bounds", { frame = true, poll = true })
		expect(first):toBe(second)
		expect(world.host.liveSubscriptions()):toBe(1)
		displayed.value = 20
		world.host.step(TICK)
		expect(first:peek()):toBe(20)
		Compose.owner.dispose(firstOwner)
		displayed.value = nil
		world.host.step(TICK)
		expect(second:peek()):toBe(nil)
		disposeIdle(world, secondOwner)
	end)
	it("unwinds failed acquisitions and starts no work without host capabilities", function()
		local world, node, observation = scene "Panel"
		local subscribe = observation.observeProperty
		observation.observeProperty = function(): () -> ()
			error "subscription refused"
		end
		Compose.withRootOwner(function(owner)
			Support.invalidCall("subscription refused", world.runtime.observe, node, "Size")
			expect(Compose.owner.size(owner)):toBe(0)
			observation.observeProperty = subscribe
			world.runtime.observe(node, "Size")
		end)
		expect(world.host.liveSubscriptions()):toBe(0)
		world.host.adapter.frames = nil
		Compose.withRootOwner(function(owner)
			local function expectRefused(build: unknown, options: unknown)
				Support.invalidCall("host.frames", build, options)
				expect(Compose.owner.size(owner)):toBe(0)
			end
			expectRefused(world.runtime.clock, nil)
			expectRefused(world.runtime.settled, {
				sample = function()
					return 0
				end,
			})
			expectRefused(world.runtime.sequence, { steps = {} })
		end)
	end)
	it("shares one property signal until the last holder releases it", function()
		local world, node = scene("Frame", "AbsoluteSize", 10)
		local first, firstOwner = observed(world, node, "AbsoluteSize")
		local second, secondOwner = observed(world, node, "AbsoluteSize")
		expect(first):toBe(second)
		Compose.withOwner(firstOwner, function()
			for _ = 1, 98 do
				expect(world.runtime.observe(node, "AbsoluteSize")):toBe(first)
			end
		end)
		expect({ world.host.liveSubscriptions(), frames(world) }):toEqual { 1, 0 }
		world.host.poke(node, "AbsoluteSize", 20)
		expect(first:peek()):toBe(20)
		Compose.owner.dispose(firstOwner)
		world.host.poke(node, "AbsoluteSize", nil)
		expect(second:peek()):toBe(nil)
		expect(world.host.liveSubscriptions()):toBe(1)
		Compose.owner.dispose(secondOwner)
		expect({ world.host.liveSubscriptions(), world.host.isAlive(node) }):toEqual { 0, true }
	end)
	it("unwinds observation and keeps different properties independent", function()
		local world, node = scene "Frame"
		Support.invalidCall("abort observation", Compose.withRootOwner, function()
			world.runtime.observe(node, "Size")
			world.runtime.observe(node, "Position")
			expect(world.host.liveSubscriptions()):toBe(2)
			error "abort observation"
		end)
		expect(world.host.liveSubscriptions()):toBe(0)
	end)
end)

return nil
