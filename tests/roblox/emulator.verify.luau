--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local RobloxSupport = require "../support/roblox"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function fresh()
	local emulator = RobloxSupport.fresh()
	local runtime = Compose.createRuntime(emulator.adapter)
	local function mountFrame(props: Compose.Props): (() -> (), Compose.Node)
		return runtime.mount(function()
			return runtime.create "Frame"(props)
		end, emulator.root)
	end
	return emulator,
		runtime,
		mountFrame,
		function(): { Support.Instance }
			return emulator.environment.childrenOf(Support.instance(emulator.root))
		end
end

local function operations(emulator: Support.Emulator): { string }
	local names: { string } = {}
	for _, entry in emulator.log() do
		table.insert(names, entry.operation)
	end
	return names
end

describe("roblox test scene adapter", function()
	describe("the host", function()
		it("is the adapter's own host, and cannot order children", function()
			local emulator = fresh()
			expect(emulator.adapter.name):toBe "roblox"
			expect(emulator.adapter.render):toBe(emulator.render)
			expect(emulator.render.moveChild):toBeNil()
			expect(Compose.createRuntime(emulator.adapter)):toBeOk()
		end)

		it("logs the render verbs a mount and a disposal issue", function()
			local emulator, _, mountFrame, placed = fresh()

			emulator.clearLog()
			local dispose, frame = mountFrame { Name = "Panel", Attributes = { Tier = 2 } }

			expect(emulator.environment.propertyOf(Support.instance(frame), "Name")):toBe "Panel"
			expect(emulator.environment.attributeOf(Support.instance(frame), "Tier")):toBe(2)
			expect(operations(emulator)):toContain "createNode"
			expect(operations(emulator)):toContain "setProperty"
			expect(operations(emulator)):toContain "setAttribute"
			expect(operations(emulator)):toContain "insertChild"

			local entry = emulator.log()[1]
			expect(entry.operation):toBe "createNode"
			expect(entry.className):toBe "Frame"

			emulator.clearLog()
			dispose()
			expect(operations(emulator)):toContain "destroyNode"
			expect(placed()):toEqual {}
		end)

		it("drives the frame loop from step", function()
			local emulator, runtime = fresh()
			local target = Compose.cell(0)

			local dispose, frame = runtime.mount(function()
				local smooth = runtime.spring(function(use)
					return use(target)
				end, { period = 0.1 })
				return runtime.create "Frame" {
					LayoutOrder = function(use)
						return math.round(use(smooth))
					end,
				}
			end, emulator.root)

			target:set(10)
			runtime:settle()
			for _ = 1, 200 do
				emulator.environment.step(1 / 60)
			end
			expect(emulator.environment.propertyOf(Support.instance(frame), "LayoutOrder")):toBe(10)
			expect(emulator.environment.now()):toBeCloseTo(200 / 60, 1e-9)

			dispose()
			expect(emulator.environment.liveConnections()):toBe(0)
		end)
	end)

	describe("failure injection", function()
		it("unwinds a failed node creation and leaves nothing behind", function()
			local emulator, _, mountFrame, placed = fresh()
			local before = emulator.environment.liveObjects()

			emulator.failNext "createNode"
			local ok, err: unknown = pcall(mountFrame, {})

			expect(ok):toBe(false)
			expect(tostring(err)):toContain "injected failure in createNode"
			expect(emulator.environment.liveObjects()):toBe(before)
			expect(placed()):toEqual {}
		end)

		it("unwinds a failed property write and destroys the node it was writing to", function()
			local emulator, _, mountFrame, placed = fresh()
			local before = emulator.environment.liveObjects()

			emulator.failNext "setProperty"
			local ok = pcall(mountFrame, { Name = "Doomed" })

			expect(ok):toBe(false)
			expect(emulator.environment.liveObjects()):toBe(before)
			expect(placed()):toEqual {}
		end)

		it("refuses an attribute on demand, and reports it by name", function()
			local emulator, _, mountFrame, placed = fresh()

			emulator.failNext "setAttribute"
			local ok, err: unknown = pcall(mountFrame, { Attributes = { Tier = 1 } })

			expect(ok):toBe(false)
			local report = Compose.parseDiagnostic(tostring(err))
			expect(report ~= nil):toBe(true)
			expect((Support.required(report)).code):toBe "props/attribute-value"
			expect(placed()):toEqual {}
		end)

		it("counts down the injected failures and then stops", function()
			local emulator, _, mountFrame, placed = fresh()

			emulator.failNext("createNode", 2)
			for _ = 1, 2 do
				expect(pcall(mountFrame, {})):toBe(false)
			end

			local dispose = mountFrame {}
			expect(#placed()):toBe(1)
			dispose()
		end)

		it("clears an injection that was never spent", function()
			local emulator, _, mountFrame, placed = fresh()

			emulator.failNext "insertChild"
			emulator.clearFailures()
			local dispose = mountFrame {}
			expect(#placed()):toBe(1)
			dispose()
		end)
	end)
end)

return nil
