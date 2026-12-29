--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect, beforeEach = Test.describe, Test.it, Test.expect, Test.beforeEach

type Layer = List.Item
type State = Compose.ReadOnlyValue<Compose.LayerStackState>
local words = List.words
local world: Support.World

local function mount(build: () -> ...unknown): (() -> (), (string) -> ())
	local dispose, root = List.frame(world, build)
	return dispose, function(ids)
		expect(List.order(world, root)):toBe(ids)
	end
end

describe("LayerStack", function()
	beforeEach(function()
		world = Support.world()
	end)
	it("retains covered layers and updates top state without rebuilding", function()
		local layers = Compose.cell(words "world menu")
		local dispose, root = List.frame(world, function()
			return Compose.LayerStack {
				from = layers,
				key = List.idOf,
				render = function(layer: Compose.ReadOnlyValue<Layer>, state: State)
					return world.create "Layer" {
						Id = List.idFrom(layer),
						Top = function(use)
							return use(state).top
						end,
					}
				end,
			}
		end)
		expect(List.order(world, root)):toBe "world menu"
		local worldNode = world.host.childrenOf(root)[1]
		world.host.resetCounts()
		List.setter(world, layers)(words "world")
		expect(world.host.childrenOf(root)[1]):toBe(worldNode)
		expect({ world.host.propertyOf(worldNode, "Top"), world.host.counts().createNode }):toEqual { true, 0 }
		dispose()
	end)
	it("can retain only the top layer", function()
		local dispose, shows = mount(function()
			return Compose.LayerStack {
				from = Compose.cell(words "world dialog"),
				key = List.idOf,
				retention = "top",
				render = List.idRow(world, "Layer"),
			}
		end)
		shows "dialog"
		dispose()
	end)

	local function exitingStack(initial: string, retention: Compose.LayerStackRetention?)
		local layers = Compose.cell(words(initial))
		local exits: { [string]: Compose.Value<boolean> }, builds: { [string]: number } = {}, {}
		local dispose, root = List.frame(world, function()
			return Compose.LayerStack {
				from = layers,
				key = List.idOf,
				retention = retention,
				exit = function(nodes: { Compose.Node }, key: string): Compose.Exiting
					expect(#nodes):toBe(1)
					local completed = Compose.cell(false)
					exits[key] = completed
					return { completed = completed }
				end,
				render = function(
					layer: Compose.ReadOnlyValue<Layer>,
					state: State,
					key: string,
					phase: Compose.PresencePhase
				)
					builds[key] = (builds[key] or 0) + 1
					return world.create "Layer" {
						Id = List.idFrom(layer),
						Top = function(use)
							return use(state).top
						end,
						Covered = function(use)
							return use(state).covered
						end,
						Exiting = Support.readOf(phase.exiting),
					}
				end,
			}
		end)
		local set, stack = List.setter(world, layers), { dispose = dispose, exits = exits, builds = builds }
		function stack.set(ids: string)
			set(if ids == "" then {} else words(ids))
		end
		function stack.shows(ids: string)
			expect(List.order(world, root)):toBe(ids)
		end
		function stack.node(id: string): Compose.Node?
			return Support.nodesByKey(world, root)[id]
		end
		function stack.props(id: string, ...: string): { unknown }
			return List.props(world, assert(stack.node(id)), ...)
		end
		function stack.complete(...: string)
			for index = 1, select("#", ...) do
				assert(exits[(select(index, ...))]):set(true)
			end
			world.settle()
		end
		return stack
	end

	it("keeps a removed layer mounted with phase.exiting until its exit completes", function()
		local stack = exitingStack "world menu"
		local menu, worldNode = assert(stack.node "menu"), assert(stack.node "world")
		expect({ stack.props("menu", "Exiting"), stack.props("world", "Covered") }):toEqual { { false }, { true } }
		stack.set "world"
		stack.shows "world menu"
		expect(stack.node "menu" == menu and stack.node "world" == worldNode):toBe(true)
		expect(stack.props("menu", "Exiting", "Top")):toEqual { true, false }
		expect(stack.props("world", "Top", "Covered")):toEqual { true, false }
		stack.complete "menu"
		stack.shows "world"
		stack.dispose()
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("reclaims a leaving layer without rebuilding it when its key returns", function()
		local stack = exitingStack "world menu"
		local menu = assert(stack.node "menu")
		stack.set "world"
		local first = assert(stack.exits.menu)
		stack.set "world menu"
		expect(stack.node "menu"):toBe(menu)
		expect(stack.props("menu", "Exiting", "Top")):toEqual { false, true }
		stack.complete "menu"
		stack.shows "world menu"
		expect(stack.builds.menu):toBe(1)
		stack.set "world"
		expect(stack.exits.menu == first):toBe(false)
		stack.complete "menu"
		stack.shows "world"
		stack.dispose()
	end)
	it("keeps a leaving layer covered by live layers above it and out of their cover", function()
		local stack = exitingStack "world menu dialog"
		stack.set "world dialog"
		local menu = assert(stack.node "menu")
		expect(stack.props("menu", "Exiting", "Covered")):toEqual { true, true }
		stack.set "world"
		expect(world.host.propertyOf(menu, "Covered")):toBe(false)
		expect(stack.props("world", "Top", "Covered")):toEqual { true, false }
		stack.complete("menu", "dialog")
		expect({ stack.node "menu" == nil, stack.node "dialog" == nil }):toEqual { true, true }
		stack.dispose()
	end)
	it("disposes leaving layers with the stack", function()
		local stack = exitingStack "world menu"
		stack.set ""
		expect(stack.exits.menu ~= nil and stack.exits.world ~= nil):toBe(true)
		stack.dispose()
		expect(world.host.liveNodes()):toBe(1)
		stack.complete "menu"
		expect(world.host.liveNodes()):toBe(1)
	end)
	it("mounts the layer beneath while a popped top layer exits under top retention", function()
		local stack = exitingStack("world dialog", "top")
		stack.shows "dialog"
		stack.set "world"
		stack.shows "world dialog"
		stack.complete "dialog"
		stack.shows "world"
		stack.dispose()
	end)
	it("removes the layer and reports an exit that raises", function()
		local layers = Compose.cell(words "world menu")
		local dispose, shows = mount(function()
			return Compose.LayerStack {
				from = layers,
				key = List.idOf,
				exit = function(): Compose.Exiting
					error "exit exploded"
				end,
				render = List.idRow(world, "Layer"),
			}
		end)
		expect(function()
			List.setter(world, layers)(words "world")
		end):toThrow "structure/exit-failed"
		world.settle()
		shows "world"
		dispose()
	end)
	it("unwinds the whole stack when a layer fails to build", function()
		expect(function()
			mount(function()
				return Compose.LayerStack {
					from = Compose.cell(words "one two"),
					key = List.idOf,
					render = function(layer: Compose.ReadOnlyValue<Layer>)
						if layer:peek().id == "two" then
							error "layer failed"
						end
						return world.create "Layer" {}
					end,
				}
			end)
		end):toThrow "layer failed"
		expect(world.host.liveNodes()):toBe(1)
	end)
end)

return nil
