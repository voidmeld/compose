--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Emulator = require "../../test-scene/roblox"
local Spec = require "../support/spec"
local Support = require "../support"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function signalWithConnect(connect: (unknown, () -> ()) -> Emulator.Connection): Emulator.Signal<()>
	return {
		Connect = connect,
		Wait = function() end,
		Once = connect,
		Fire = function() end,
		DisconnectAll = function() end,
	}
end

local function styledWorld(isValueBase: boolean?, initial: { [string]: unknown }?)
	local emulator = RobloxSupport.fresh "raise"
	local env, runtime = emulator.environment, ComposeRoblox.createRuntime(emulator.engine)
	local raw: Emulator.Signal<unknown> = env.newSignal()
	local styled: Emulator.Signal<()> = env.newSignal()
	local values: { [string]: unknown } = initial or { BackgroundTransparency = 0.4, LayoutOrder = 7 }
	local overrides: { [string]: unknown } = {}
	local signals: { [string]: Emulator.Signal<()> } = {}
	local node = {
		Changed = raw,
		StyledPropertiesChanged = styled,
		IsA = function(_self: unknown, class: string): boolean
			return if isValueBase then class == "ValueBase" else false
		end,
		GetStyled = function(_self: unknown, property: string): unknown
			local override = overrides[property]
			return if override ~= nil then override else values[property]
		end,
		GetPropertyChangedSignal = function(_self: unknown, property: string): Emulator.Signal<()>
			if signals[property] == nil then
				signals[property] = env.newSignal()
			end
			return signals[property]
		end,
	}
	return env, runtime, ComposeRoblox.createHost(emulator.engine), raw, styled, values, overrides, node, signals
end

describe("roblox adapter", function()
	describe("styled observation", function()
		it("observes ValueBase Value and Name through property signals instead of Changed payloads", function()
			for _, sample in { { initial = "", replacement = "next" }, { initial = 0, replacement = 12 } } do
				local initial: unknown, replacement: unknown = sample.initial, sample.replacement
				local env, runtime, _, changed, _, values, _, node, signals =
					styledWorld(true, { Value = initial, Name = "Value" })
				local observed, owner = Support.owned(function()
					return {
						runtime.observe(node, "Value", { styled = true }),
						runtime.observe(node, "Name", { styled = true }),
					}
				end)
				values.Value = replacement
				changed:Fire(replacement)
				signals.Value:Fire()
				expect(observed[1]:peek()):toBe(replacement)
				values.Name = "renamed"
				signals.Name:Fire()
				expect(observed[2]:peek()):toBe "renamed"
				values.Value, values.Name = initial, "Value"
				changed:Fire(initial)
				signals.Value:Fire()
				signals.Name:Fire()
				expect({ observed[1]:peek(), observed[2]:peek() }):toEqual { initial, "Value" }
				Compose.owner.dispose(owner)
				expect(env.liveConnections()):toBe(0)
			end
		end)
		it("shares the style channel and observes only the requested raw properties", function()
			local env, _, host, raw, styled, values, overrides, node = styledWorld()
			local runtime = Compose.createRuntime(host)
			local before = env.liveConnections()
			local first = Compose.createOwner(runtime.reactor)
			local second = Compose.createOwner(runtime.reactor)
			local function observe(owner: Compose.Owner, property: string): Compose.ReadOnlyValue<unknown>
				return Compose.withOwner(owner, function()
					return runtime.observe(node, property, { styled = true })
				end)
			end
			local alpha = observe(first, "BackgroundTransparency")
			expect(observe(second, "BackgroundTransparency")):toBe(alpha)
			local order = observe(second, "LayoutOrder")
			expect(env.liveConnections() - before):toBe(3)
			overrides.LayoutOrder = 11
			raw:Fire "LayoutOrder"
			expect(order:peek()):toBe(7)
			overrides.LayoutOrder = nil
			expect({ alpha:peek(), order:peek() }):toEqual { 0.4, 7 }
			local notified = Spec.track(first, Support.readOf(alpha))
			overrides.BackgroundTransparency = 0.8
			node:GetPropertyChangedSignal("BackgroundTransparency"):Fire()
			expect(alpha:peek()):toBe(0.8)
			local masked = #notified
			values.BackgroundTransparency, values.LayoutOrder = 0.2, 9
			styled:Fire()
			expect({ alpha:peek(), #notified, order:peek() }):toEqual { 0.8, masked, 9 }
			overrides.BackgroundTransparency = nil
			node:GetPropertyChangedSignal("BackgroundTransparency"):Fire()
			expect(alpha:peek()):toBe(0.2)
			Compose.owner.dispose(first)
			expect(env.liveConnections() - before):toBe(3)
			Compose.owner.dispose(second)
			Compose.owner.dispose(second)
			expect(env.liveConnections()):toBe(before)
		end)
		it("delivers remaining subscribers after errors and handles reentrant removal and acquisition", function()
			local env, _, host, _, styled, _, _, node = styledWorld()
			local observe = assert(assert(host.observation).observeStyledProperty)
			local seen, see = Support.tally()
			local stopBroken = observe(node, "BackgroundTransparency", function()
				error "observer refused"
			end)
			local stopGood = observe(node, "LayoutOrder", see)
			Support.invalidCall("observer refused", styled.Fire, styled)
			expect(seen.count):toBe(1)
			stopBroken()
			stopGood()
			local later, seeLater = Support.tally()
			local stopLater: (() -> ())? = nil
			local stopSelf: (() -> ())? = nil
			stopSelf = observe(node, "LayoutOrder", function()
				assert(stopSelf)()
				stopLater = observe(node, "LayoutOrder", seeLater)
			end)
			styled:Fire()
			expect(later.count):toBe(0)
			styled:Fire()
			expect(later.count):toBe(1)
			assert(stopLater)()
			expect(env.liveConnections()):toBe(0)
		end)
		it("unwinds failed style or property channel acquisition", function()
			local env, _, host, _, styled, _, _, node = styledWorld()
			local runtime = Compose.createRuntime(host)
			local function refuse(message: string): Emulator.Signal<()>
				return signalWithConnect(function(): Emulator.Connection
					error(message)
				end)
			end
			local function expectUnwind(err: string)
				Compose.withRootOwner(function(owner)
					Support.invalidCall(err, runtime.observe, node, "BackgroundTransparency", { styled = true })
					expect(Compose.owner.size(owner)):toBe(0)
				end)
				expect(env.liveConnections()):toBe(0)
			end
			node.StyledPropertiesChanged = refuse "style channel refused"
			expectUnwind "style channel refused"
			node.StyledPropertiesChanged = styled
			node.GetPropertyChangedSignal = function(): Emulator.Signal<()>
				return refuse "property channel refused"
			end
			expectUnwind "property channel refused"
		end)
		it("skips subscribers removed during fanout and disconnects both channels after a cleanup error", function()
			local env, _, host, _, styled, _, _, node = styledWorld()
			local observe = assert(assert(host.observation).observeStyledProperty)
			local calls = 0
			local stops: { () -> () } = {}
			for index = 1, 2 do
				stops[index] = observe(node, "LayoutOrder", function()
					calls += 1
					stops[3 - index]()
				end)
			end
			styled:Fire()
			expect(calls):toBe(1)
			stops[1]()
			stops[2]()
			local signal = node:GetPropertyChangedSignal "LayoutOrder"
			node.GetPropertyChangedSignal = function()
				return signalWithConnect(function(_self: unknown, listener: () -> ())
					local connection = signal:Connect(listener)
					return {
						Connected = connection.Connected,
						Disconnect = function(): ()
							connection:Disconnect()
							error "raw disconnect refused"
						end,
					}
				end)
			end
			local stop = observe(node, "LayoutOrder", function() end)
			expect(stop):toThrow "raw disconnect refused"
			expect(env.liveConnections()):toBe(0)
			stop()
		end)
	end)
end)

return nil
