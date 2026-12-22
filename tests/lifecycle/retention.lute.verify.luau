--!strict

local Test = require "../harness"
local Types = require "../../src/core"
local Work = require "../support/work"

local work = Work.create("src", { "test-scene" })
local loadBindings: (string) -> typeof(require "../../src/core/runtime/bindings") = work.load
local loadCompose: (string) -> typeof(Types) = work.load
local loadTestScene: (string) -> typeof(require "../../test-scene") = work.load
local Bindings = loadBindings "src/core/runtime/bindings"
local Compose = loadCompose "src/core"
local TestScene = loadTestScene "test-scene"

local describe, it, expect = Test.describe, Test.it, Test.expect

local FIRST_USE = 16

type Sample = { run: () -> (), dispose: () -> () }
type Build = (runtime: Types.Runtime, target: Types.Node) -> Sample

local function expectNoGrowth(before: Work.Live, after: Work.Live)
	expect(after.objects - before.objects):toBeLessThan(FIRST_USE)
	expect(after.fields - before.fields):toBeLessThan(FIRST_USE)
end

local function expectReleased(build: Build)
	for _, anchored in { false, true } do
		local host = TestScene.create()
		local rehearsed = Compose.createRuntime(host.adapter)
		local rehearsal = build(rehearsed, host.root)
		rehearsal.run()
		rehearsal.dispose()
		rehearsed:dispose()
		local runtime = Compose.createRuntime(host.adapter)
		local releaseAnchor = if anchored
			then runtime.mount(function()
				return runtime.create "Frame" {}
			end, host.root)
			else function() end
		local before = work.live()
		local sample = build(runtime, host.root)
		sample.run()
		local mounted = work.live()
		sample.dispose()
		local after = work.live()
		releaseAnchor()
		runtime:dispose()
		expect(host.liveNodes()):toBe(1)
		expect(mounted.objects - before.objects):toBeGreaterThan(1024)
		expectNoGrowth(before, after)
	end
end

describe("storage after teardown", function()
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
		work.live()
		expect(weak[1]):toBe(nil)
	end)

	it("keeps a property target available for the lifetime of its runtime", function()
		local host = TestScene.create()
		local weak: { unknown } = {}
		setmetatable(weak, { __mode = "v" })
		local targets = Bindings.newTargets()
		weak[1] = Bindings.propertyTarget(host.adapter, targets)
		work.live()
		expect(weak[1] == Bindings.propertyTarget(host.adapter, targets)):toBe(true)
	end)

	it("releases the final dependent registration while its mount target remains alive", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local targets: { Types.Node } = {}
		local release = runtime.mount(function()
			for index = 1, 1024 do
				targets[index] = Frame {}
			end
			return Frame(targets)
		end, host.root)
		local function mountAndRelease(target: Types.Node)
			local dispose = runtime.mount(function()
				return Frame {}
			end, target)
			dispose()
		end
		mountAndRelease(targets[1])
		local before = work.live()
		for _, target in targets do
			mountAndRelease(target)
		end
		local after = work.live()
		release()
		runtime:dispose()
		expect(host.liveNodes()):toBe(1)
		expect(after):toEqual(before)
	end)

	it("does not root unreachable owners through node metadata", function()
		local host = table.clone(TestScene.create().adapter)
		host.render = table.clone(host.render)
		host.render.createNode = function(): Types.Node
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
		work.live()
		expect(weak[1]):toBe(nil)
		expect(weak[2]):toBe(nil)
		runtime:dispose()
	end)

	it("releases animation activity storage while its runtime remains alive", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local target = Compose.cell(0)
		local function source(use: Types.Use): number
			return use(target)
		end
		local warm = Compose.createOwner(runtime.reactor)
		Compose.withOwner(warm, function()
			runtime.spring(source)
		end)
		Compose.owner.dispose(warm)
		local before = work.live()
		local owner = Compose.createOwner(runtime.reactor)
		Compose.withOwner(owner, function()
			for _ = 1, 1024 do
				runtime.spring(source)
			end
		end)
		target:set(1)
		runtime:settle()
		local moving = work.live()
		Compose.owner.dispose(owner)
		local after = work.live()
		expect(moving.objects - before.objects):toBeGreaterThan(1024)
		expectNoGrowth(before, after)
		expect(host.counts().frameListeners):toBe(0)
		runtime:dispose()
	end)

	it("releases reordered rows on removal and clear while the collection stays mounted", function()
		local host = TestScene.create { ordersChildren = false }
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local list = Compose.cell { 1, 2, 3, 4 }
		local weak: { Types.Node } = {}
		setmetatable(weak, { __mode = "v" })
		local dispose = runtime.mount(function()
			return Frame {
				Compose.keyed {
					from = list,
					render = function(value: Types.ReadOnlyValue<number>, index: Types.ReadOnlyValue<number>)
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
		work.live()
		expect(weak[4] == nil):toBe(true)
		list:set {}
		work.live()
		expect(next(weak) == nil):toBe(true)
		dispose()
		runtime:dispose()
	end)

	it("releases static child ownership storage", function()
		expectReleased(function(runtime, target)
			local Frame = runtime.create "Frame"
			local dispose = runtime.mount(function()
				local children: { Types.Node } = {}
				for index = 1, 1024 do
					local child = Frame { Frame {} }
					children[index] = child
				end
				return Frame(children)
			end, target)
			return { run = function() end, dispose = dispose }
		end)
	end)

	it("releases recycled rows and spare rows after changing windows", function()
		expectReleased(function(runtime, target)
			local Frame = runtime.create "Frame"
			local items: { number } = {}
			for index = 1, 2048 do
				items[index] = index
			end
			local initial: Types.OrderedCollectionViewport = { offset = 0, size = 5120 }
			local viewport = Compose.cell(initial)
			local layout: Types.OrderedCollectionLayout = { itemSize = 10 }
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

	it("releases keyed rows after updates and replacement", function()
		expectReleased(function(runtime, target)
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

	it("releases a tree bound to a propagated theme", function()
		expectReleased(function(runtime, target)
			local Frame = runtime.create "Frame"
			local tint = Compose.cell(0)
			local theme = Compose.createContext(tint)
			local dispose = runtime.mount(function()
				return theme.provide(tint, function()
					local children: { Types.Node } = {}
					for index = 1, 1024 do
						local color = theme.read()
						local child = Frame { Tint = color }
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

describe("storage while mounted", function()
	it("bounds cached placements while a window scrolls through a long list", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local count = 20000
		local values: { number } = table.create(count, 0)
		for index = 1, count do
			values[index] = index
		end
		local initial: Types.OrderedCollectionViewport = { offset = 0, size = 200 }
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
		local mounted = work.live()
		for offset = 200, count * 10 - 200, 200 do
			viewport:set { offset = offset, size = 200 }
			runtime:settle()
		end
		expectNoGrowth(mounted, work.live())
		dispose()
		runtime:dispose()
	end)

	it("keeps the size of a bound function after formula-driven updates", function()
		local host = TestScene.create()
		local runtime = Compose.createRuntime(host.adapter)
		local Frame = runtime.create "Frame"
		local count = 2048
		local sources: { Types.Value<number> } = {}
		local dispose = runtime.mount(function()
			local children: { Types.Node } = {}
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
		local mounted = work.live()
		for round = 1, 3 do
			runtime:batch(function()
				for index = 1, count do
					sources[index]:set(index + round * 7)
				end
			end)
			runtime:settle()
		end
		local updated = work.live()
		expect(updated.objects - mounted.objects):toBeLessThan(FIRST_USE)
		expect(updated.fields - mounted.fields):toBeLessThan(3 * count + 1)
		dispose()
		runtime:dispose()
	end)
end)

return nil
