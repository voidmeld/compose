--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Layer = { id: string }
local world: Support.World

local function ids(root: Compose.Node): { string }
	local result: { string } = {}
	for _, node in world.host.childrenOf(root) do
		result[#result + 1] = tostring(world.host.propertyOf(node, "Id"))
	end
	return result
end

describe("LayerStack", function()
	beforeEach(function()
		world = Support.world()
	end)

	it("retains covered layers and updates top state without rebuilding", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" } }
		local layers = Compose.cell(initialLayers)
		local dispose, root = world.runtime.mount(function()
			return world.create "Root" {
				Compose.LayerStack {
					from = layers,
					key = function(layer: Layer)
						return layer.id
					end,
					render = function(
						layer: Compose.ReadOnlyValue<Layer>,
						state: Compose.ReadOnlyValue<Compose.LayerStackState>
					)
						return world.create "Layer" {
							Id = function(use)
								return use(layer).id
							end,
							Top = function(use)
								return use(state).top
							end,
						}
					end,
				},
			}
		end, world.root)
		expect(ids(root)):toEqual { "world", "menu" }
		local worldNode = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		layers:set { { id = "world" } }
		world.settle()
		expect(world.host.childrenOf(root)[1]):toBe(worldNode)
		expect(world.host.propertyOf(worldNode, "Top")):toBe(true)
		expect(world.host.counts().createNode):toBe(0)
		dispose()
	end)

	it("can retain only the top layer", function()
		local dispose, root = world.runtime.mount(function()
			return world.create "Root" {
				Compose.LayerStack {
					from = Compose.cell((function(value: { Layer }): { Layer }
						return value
					end) { { id = "world" }, { id = "dialog" } }),
					key = function(layer: Layer)
						return layer.id
					end,
					retention = "top",
					render = function(layer: Compose.ReadOnlyValue<Layer>)
						return world.create "Layer" {
							Id = function(use)
								return use(layer).id
							end,
						}
					end,
				},
			}
		end, world.root)
		expect(ids(root)):toEqual { "dialog" }
		dispose()
	end)

	local function exitingStack(layers: Compose.Value<{ Layer }>, retention: Compose.LayerStackRetention?)
		local exits: { [string]: Compose.Value<boolean> } = {}
		local builds: { [string]: number } = {}
		local dispose, root = world.runtime.mount(function()
			return world.create "Root" {
				Compose.LayerStack {
					from = layers,
					key = function(layer: Layer)
						return layer.id
					end,
					retention = retention,
					exit = function(nodes: { Compose.Node }, key: string): Compose.Exiting
						expect(#nodes):toBe(1)
						local completed = Compose.cell(false)
						exits[key] = completed
						return { completed = completed }
					end,
					render = function(
						layer: Compose.ReadOnlyValue<Layer>,
						state: Compose.ReadOnlyValue<Compose.LayerStackState>,
						key: string,
						phase: Compose.PresencePhase
					)
						builds[key] = (builds[key] or 0) + 1
						return world.create "Layer" {
							Id = function(use)
								return use(layer).id
							end,
							Top = function(use)
								return use(state).top
							end,
							Covered = function(use)
								return use(state).covered
							end,
							Exiting = function(use)
								return use(phase.exiting)
							end,
						}
					end,
				},
			}
		end, world.root)
		local function node(id: string): Compose.Node?
			for _, child in world.host.childrenOf(root) do
				if world.host.propertyOf(child, "Id") == id then
					return child
				end
			end
			return nil
		end
		return dispose, root, exits, builds, node
	end

	it("keeps a removed layer mounted with phase.exiting until its exit completes", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" } }
		local layers = Compose.cell(initialLayers)
		local dispose, root, exits, _, node = exitingStack(layers)
		local menu = assert(node "menu")
		local worldNode = assert(node "world")
		expect(world.host.propertyOf(menu, "Exiting")):toBe(false)
		expect(world.host.propertyOf(worldNode, "Covered")):toBe(true)
		layers:set { { id = "world" } }
		world.settle()
		expect(ids(root)):toEqual { "world", "menu" }
		expect(node "menu"):toBe(menu)
		expect(world.host.propertyOf(menu, "Exiting")):toBe(true)
		expect(world.host.propertyOf(menu, "Top")):toBe(false)
		expect(world.host.propertyOf(worldNode, "Top")):toBe(true)
		expect(world.host.propertyOf(worldNode, "Covered")):toBe(false)
		assert(exits.menu):set(true)
		world.settle()
		expect(ids(root)):toEqual { "world" }
		dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("reclaims a leaving layer without rebuilding it when its key returns", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" } }
		local layers = Compose.cell(initialLayers)
		local dispose, root, exits, builds, node = exitingStack(layers)
		local menu = assert(node "menu")
		layers:set { { id = "world" } }
		world.settle()
		local first = assert(exits.menu)
		layers:set { { id = "world" }, { id = "menu" } }
		world.settle()
		expect(node "menu"):toBe(menu)
		expect(world.host.propertyOf(menu, "Exiting")):toBe(false)
		expect(world.host.propertyOf(menu, "Top")):toBe(true)
		first:set(true)
		world.settle()
		expect(ids(root)):toEqual { "world", "menu" }
		expect(builds.menu):toBe(1)
		layers:set { { id = "world" } }
		world.settle()
		expect(exits.menu == first):toBe(false)
		assert(exits.menu):set(true)
		world.settle()
		expect(ids(root)):toEqual { "world" }
		dispose()
	end)

	it("keeps a leaving layer covered by live layers above it and out of their cover", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" }, { id = "dialog" } }
		local layers = Compose.cell(initialLayers)
		local dispose, _, exits, _, node = exitingStack(layers)
		layers:set { { id = "world" }, { id = "dialog" } }
		world.settle()
		local menu = assert(node "menu")
		expect(world.host.propertyOf(menu, "Exiting")):toBe(true)
		expect(world.host.propertyOf(menu, "Covered")):toBe(true)
		layers:set { { id = "world" } }
		world.settle()
		expect(world.host.propertyOf(menu, "Covered")):toBe(false)
		expect(world.host.propertyOf(assert(node "world"), "Top")):toBe(true)
		expect(world.host.propertyOf(assert(node "world"), "Covered")):toBe(false)
		assert(exits.menu):set(true)
		assert(exits.dialog):set(true)
		world.settle()
		expect(node "menu"):toBeNil()
		expect(node "dialog"):toBeNil()
		dispose()
	end)

	it("disposes leaving layers with the stack", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" } }
		local layers = Compose.cell(initialLayers)
		local dispose, _, exits = exitingStack(layers)
		layers:set {}
		world.settle()
		expect(exits.menu ~= nil and exits.world ~= nil):toBe(true)
		dispose()
		expect(world.host.liveNodes()):toBe(1)
		assert(exits.menu):set(true)
		world.settle()
		expect(world.host.liveNodes()):toBe(1)
	end)

	it("mounts the layer beneath while a popped top layer exits under top retention", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "dialog" } }
		local layers = Compose.cell(initialLayers)
		local dispose, root, exits = exitingStack(layers, "top")
		expect(ids(root)):toEqual { "dialog" }
		layers:set { { id = "world" } }
		world.settle()
		expect(ids(root)):toEqual { "world", "dialog" }
		assert(exits.dialog):set(true)
		world.settle()
		expect(ids(root)):toEqual { "world" }
		dispose()
	end)

	it("removes the layer and reports an exit that raises", function()
		local initialLayers: { Layer } = { { id = "world" }, { id = "menu" } }
		local layers = Compose.cell(initialLayers)
		local dispose, root = world.runtime.mount(function()
			return world.create "Root" {
				Compose.LayerStack {
					from = layers,
					key = function(layer: Layer)
						return layer.id
					end,
					exit = function(): Compose.Exiting
						error "exit exploded"
					end,
					render = function(layer: Compose.ReadOnlyValue<Layer>)
						return world.create "Layer" {
							Id = function(use)
								return use(layer).id
							end,
						}
					end,
				},
			}
		end, world.root)
		expect(function()
			layers:set { { id = "world" } }
			world.settle()
		end):toThrow "structure/exit-failed"
		world.settle()
		expect(ids(root)):toEqual { "world" }
		dispose()
	end)

	it("unwinds the whole stack when a layer fails to build", function()
		expect(function()
			world.runtime.mount(function()
				return world.create "Root" {
					Compose.LayerStack {
						from = Compose.cell((function(value: { Layer }): { Layer }
							return value
						end) { { id = "one" }, { id = "two" } }),
						key = function(layer: Layer)
							return layer.id
						end,
						render = function(layer: Compose.ReadOnlyValue<Layer>)
							if layer:peek().id == "two" then
								error "layer failed"
							end
							return world.create "Layer" {}
						end,
					},
				}
			end, world.root)
		end):toThrow "layer failed"
		expect(world.host.liveNodes()):toBe(1)
	end)
end)

return nil
