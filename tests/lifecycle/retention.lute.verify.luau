--!strict

local Bindings = require "../../src/core/runtime/bindings"
local Compose = require "../../src/core"
local TestScene = require "../../test-scene"
local Lute = require "@verify/src/lute"
local Verify = require "@verify/src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

type Sample = { run: () -> (), dispose: () -> () }
type Build = (runtime: Compose.Runtime, target: Compose.Node, remember: (Compose.Node) -> ()) -> Sample

local function measure(context: Verify.Context, name: string, build: Build)
	local readings: { number } = {}
	for _, anchored in { false, true } do
		local host = TestScene.create()
		local weak: { Compose.Node } = {}
		setmetatable(weak, { __mode = "v" })
		local count = 0
		local function remember(node: Compose.Node)
			count += 1
			weak[count] = node
		end
		local function rehearse()
			local runtime = Compose.createRuntime(host.adapter)
			local sample = build(runtime, host.root, remember)
			sample.run()
			sample.dispose()
			runtime:dispose()
		end
		for _ = 1, 4 do
			rehearse()
			Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		end
		local runtime = Compose.createRuntime(host.adapter)
		local releaseAnchor = if anchored
			then runtime.mount(function()
				return runtime.create "Frame" {}
			end, host.root)
			else function() end
		local result = Lute.memory.measure({
			setup = function(): Sample
				return build(runtime, host.root, remember)
			end,
			run = function(sample: Sample)
				sample.run()
			end,
			teardown = function(sample: Sample)
				sample.dispose()
			end,
			iterations = 1,
		}, { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 })
		context:attach(`{name} anchored={anchored}`, "application/json", Lute.encode(result))
		local survivors = 0
		for _ in weak do
			survivors += 1
		end
		releaseAnchor()
		runtime:dispose()
		expect(host.liveNodes()):toBe(1)
		expect(survivors):toBe(0)
		expect(result.mountedKb):toBeGreaterThan(64)
		table.insert(readings, result.teardownRetainedKb)
	end
	for _, retained in readings do
		expect(retained):toBeLessThan(24)
	end
end

describe("teardown heap", function()
	it("releases the reactors used by direct, mapped and effect property classes", function()
		local weak: { unknown } = {}
		setmetatable(weak, { __mode = "v" })
		local function mount()
			local host = TestScene.create()
			local runtime = Compose.createRuntime(host.adapter)
			local cell = Compose.cell(0)
			local release = runtime.mount(function()
				return runtime.create "Frame" {
					Direct = cell,
					Mapped = Compose.map(cell, tostring),
					Effect = function(use)
						return use(cell)
					end,
				}
			end, host.root)
			weak[1] = runtime.reactor
			release()
			runtime:dispose()
		end
		mount()
		Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		expect(weak[1]):toBe(nil)
	end)

	it("keeps a property target available for the lifetime of its runtime", function()
		local host = TestScene.create()
		local weak: { unknown } = {}
		setmetatable(weak, { __mode = "v" })
		local targets = Bindings.newTargets()
		weak[1] = Bindings.propertyTarget(host.adapter, targets)
		Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		expect(weak[1] == Bindings.propertyTarget(host.adapter, targets)):toBe(true)
	end)

	it("releases the final dependent registration while its mount target remains alive", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local targets: { Compose.Node } = {}
		local release = runtime.mount(function()
			for index = 1, 1024 do
				targets[index] = Frame {}
			end
			return Frame(targets)
		end, host.root)
		local function mountAndRelease(target: Compose.Node)
			local dispose = runtime.mount(function()
				return Frame {}
			end, target)
			dispose()
		end
		mountAndRelease(targets[1])
		local function heap(): number
			return Lute.memory.settle({ cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }).heapKb
		end
		local before = heap()
		for _, target in targets do
			mountAndRelease(target)
		end
		local retained = heap() - before
		release()
		runtime:dispose()
		expect(host.liveNodes()):toBe(1)
		expect(retained):toBeLessThan(128)
	end)

	it("does not root unreachable owners through node metadata", function()
		local host = table.clone(TestScene.create().adapter)
		host.render = table.clone(host.render)
		host.render.createNode = function(): Compose.Node
			return {}
		end
		local runtime = Compose.createRuntime(host)
		local weak: { unknown } = {}
		setmetatable(weak, { __mode = "v" })
		local function build()
			local owner = Compose.createOwner()
			weak[1] = owner
			Compose.withOwner(owner, function()
				weak[2] = runtime.create "Frame" {}
			end)
		end
		build()
		Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		expect(weak[1]):toBe(nil)
		expect(weak[2]):toBe(nil)
		runtime:dispose()
	end)

	it("releases animation activity storage while its runtime remains alive", function(_own, context)
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local target = Compose.cell(0)
		local function source(use: Compose.Use): number
			return use(target)
		end
		local warm = Compose.createOwner(runtime.reactor)
		Compose.withOwner(warm, function()
			runtime.spring(source)
		end)
		Compose.owner.dispose(warm)
		local result = Lute.memory.measure({
			setup = function(): Compose.Owner
				local owner = Compose.createOwner(runtime.reactor)
				Compose.withOwner(owner, function()
					for _ = 1, 1024 do
						runtime.spring(source)
					end
				end)
				return owner
			end,
			run = function(_owner: Compose.Owner)
				target:set(1)
				runtime:settle()
			end,
			teardown = function(owner: Compose.Owner)
				Compose.owner.dispose(owner)
			end,
			iterations = 1,
		}, { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 })
		context:attach("animation activity", "application/json", Lute.encode(result))
		expect(result.mountedKb):toBeGreaterThan(64)
		expect(result.teardownRetainedKb):toBeLessThan(48)
		expect(host.counts().frameListeners):toBe(0)
		runtime:dispose()
	end)

	it("releases reordered rows on removal and clear while the collection stays mounted", function()
		local host = TestScene.create { ordersChildren = false }
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local list = Compose.cell { 1, 2, 3, 4 }
		local weak: { Compose.Node } = {}
		setmetatable(weak, { __mode = "v" })
		local dispose = runtime.mount(function()
			return Frame {
				Compose.keyed {
					from = list,
					render = function(value: Compose.ReadOnlyValue<number>, index: Compose.ReadOnlyValue<number>)
						local row = Frame { LayoutOrder = index }
						weak[value:peek()] = row
						return row
					end,
				},
			}
		end, host.root)
		list:set { 3, 4, 2, 1 }
		expect(#weak):toBe(4)
		list:set { 3, 2, 1 }
		Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		expect(weak[4] == nil):toBe(true)
		list:set {}
		Lute.memory.settle { cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }
		expect(next(weak) == nil):toBe(true)
		dispose()
		runtime:dispose()
	end)

	it("releases static child ownership storage", function(_own, context)
		measure(context, "static children", function(runtime, target, remember)
			local Frame = runtime.create "Frame"
			local dispose = runtime.mount(function()
				local children: { Compose.Node } = {}
				for index = 1, 1024 do
					local child = Frame { Frame {} }
					remember(child)
					children[index] = child
				end
				return Frame(children)
			end, target)
			return { run = function() end, dispose = dispose }
		end)
	end)

	it("releases recycled rows and spare rows after changing windows", function(_own, context)
		measure(context, "recycled windows", function(runtime, target, remember)
			local Frame = runtime.create "Frame"
			local items: { number } = {}
			for index = 1, 2048 do
				items[index] = index
			end
			local initial: Compose.OrderedCollectionViewport = { offset = 0, size = 5120 }
			local viewport = Compose.cell(initial)
			local layout: Compose.OrderedCollectionLayout = { itemSize = 10 }
			local dispose = runtime.mount(function()
				return Frame {
					Compose.OrderedCollection {
						from = Compose.cell(items),
						key = function(value: number): number
							return value
						end,
						mode = "windowed",
						viewport = viewport,
						layout = layout,
						overscan = 0,
						recycle = function(value, placement, key)
							local node = Frame {
								Value = value,
								Key = key,
								Offset = function(use)
									return use(placement).offset
								end,
							}
							remember(node)
							return node
						end,
					},
				}
			end, target)
			return {
				dispose = dispose,
				run = function()
					for step = 1, 12 do
						viewport:set { offset = step * 100 + (if step % 2 == 0 then 0 else 5), size = 1280 }
						runtime:settle()
					end
				end,
			}
		end)
	end)

	it("releases keyed rows after updates and replacement", function(_own, context)
		measure(context, "keyed rows", function(runtime, target, remember)
			local Frame = runtime.create "Frame"
			local values: { number } = {}
			for index = 1, 1024 do
				values[index] = index
			end
			local items = Compose.cell(values)
			local dispose = runtime.mount(function()
				return Frame {
					Compose.keyed {
						from = items,
						key = function(value: number): number
							return value
						end,
						render = function(value)
							local node = Frame { Value = value }
							remember(node)
							return node
						end,
					},
				}
			end, target)
			return {
				dispose = dispose,
				run = function()
					local nextValues = table.clone(values)
					for index = 10, #nextValues, 10 do
						nextValues[index] += 2048
					end
					items:set(nextValues)
					runtime:settle()
				end,
			}
		end)
	end)

	it("releases a tree bound to a propagated theme", function(_own, context)
		measure(context, "theme propagation", function(runtime, target, remember)
			local Frame = runtime.create "Frame"
			local tint = Compose.cell(0)
			local theme = Compose.createContext(tint)
			local dispose = runtime.mount(function()
				return theme.provide(tint, function()
					local children: { Compose.Node } = {}
					for index = 1, 1024 do
						local color = theme.read()
						local child = Frame { Tint = color }
						remember(child)
						children[index] = child
					end
					return Frame(children)
				end)
			end, target)
			return {
				dispose = dispose,
				run = function()
					tint:set(1)
					runtime:settle()
				end,
			}
		end)
	end)
end)

describe("mounted heap", function()
	it("bounds cached placements while a window scrolls through a long list", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local count = 20000
		local values: { number } = table.create(count, 0)
		for index = 1, count do
			values[index] = index
		end
		local initial: Compose.OrderedCollectionViewport = { offset = 0, size = 200 }
		local viewport = Compose.cell(initial)
		local dispose = runtime.mount(function()
			return Frame {
				Compose.OrderedCollection {
					from = Compose.cell(values),
					mode = "windowed",
					viewport = viewport,
					layout = { itemSize = 10 },
					render = function(value)
						return Frame { Value = value }
					end,
				},
			}
		end, host.root)
		runtime:settle()
		local mounted = Lute.memory.settle({ cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }).heapKb
		for offset = 200, count * 10 - 200, 200 do
			viewport:set { offset = offset, size = 200 }
			runtime:settle()
		end
		local scrolled = Lute.memory.settle({ cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }).heapKb
		expect(scrolled - mounted):toBeLessThan(512)
		dispose()
		runtime:dispose()
	end)

	it("keeps the size of a bound function after formula-driven updates", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local count = 2048
		local sources: { Compose.Value<number> } = {}
		local dispose = runtime.mount(function()
			local children: { Compose.Node } = {}
			for index = 1, count do
				local source = Compose.cell(index)
				sources[index] = source
				local doubled = Compose.formula(function(use)
					return use(source) * 2
				end)
				children[index] = Frame {
					Value = function(use)
						return use(doubled)
					end,
				}
			end
			return Frame(children)
		end, host.root)
		runtime:settle()
		local mounted = Lute.memory.settle({ cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }).heapKb
		for round = 1, 3 do
			runtime:batch(function()
				for index = 1, count do
					sources[index]:set(index + round * 7)
				end
			end)
			runtime:settle()
		end
		local updated = Lute.memory.settle({ cycles = 8, maxAllocations = 2500000, deadlineSeconds = 10 }).heapKb
		expect(updated - mounted):toBeLessThan(count * 96 / 1024)
		dispose()
		runtime:dispose()
	end)
end)

return nil
