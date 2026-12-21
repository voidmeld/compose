--!strict

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

type Listener = (number) -> ()

describe("Roblox frame phases", function()
	it("connects a named phase through the engine and disconnects it with the owner", function()
		Compose.__resetForTests()
		ComposeRoblox.__resetForTests()
		local emulator = Support.emulator()
		local requested: { string } = {}
		local listeners: { Listener } = {}
		local base = emulator.engine
		local engine: ComposeRoblox.Engine = {
			new = base.new,
			readProperty = base.readProperty,
			writeProperty = base.writeProperty,
			heartbeat = base.heartbeat,
			clock = base.clock,
			typeName = base.typeName,
			destroy = base.destroy,
			propertyChanged = base.propertyChanged,
			datatypes = base.datatypes,
			readCFrame = base.readCFrame,
			phase = function(name: string, priority: number?): ComposeRoblox.Signal<number>
				table.insert(requested, `{name}:{tostring(priority)}`)
				return {
					Connect = function(_self, handler: Listener): ComposeRoblox.Connection
						table.insert(listeners, handler)
						return {
							Disconnect = function(_connection)
								table.remove(listeners, assert(table.find(listeners, handler)))
							end,
						}
					end,
				}
			end,
		}
		local runtime = ComposeRoblox.createRuntime(engine)
		local deltas: { number } = {}
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			runtime.onFrame(function(delta)
				table.insert(deltas, delta)
			end, { phase = "RenderStep", priority = 201 })
		end)
		expect(requested):toEqual { "RenderStep:201" }
		listeners[1](0.5)
		expect(deltas):toEqual { 0.5 }
		Compose.owner.dispose(owner)
		expect(#listeners):toBe(0)
	end)

	it("reports one phase when the engine names none", function()
		Compose.__resetForTests()
		ComposeRoblox.__resetForTests()
		local runtime = ComposeRoblox.createRuntime(Support.emulator().engine)
		local owner = Compose.createOwner()
		Compose.withOwner(owner, function()
			expect(function()
				runtime.onFrame(function() end, { phase = "PreSimulation" })
			end):toThrow "frames/no-phases"
		end)
		Compose.owner.dispose(owner)
	end)
end)

return nil
