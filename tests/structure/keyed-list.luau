--!strict

local Compose = require "../../src/core"
local Support = require "../support"

export type Item = { id: string }
type Identified = { read id: string }
type Render = (Compose.ReadOnlyValue<Identified>, ...unknown) -> Compose.Node

local function items(...: string): { Item }
	local list: { Item } = {}
	for index = 1, select("#", ...) do
		list[index] = { id = (select(index, ...)) }
	end
	return list
end
local function words(ids: string): { Item }
	return items(table.unpack(ids:split " "))
end
local function numbered(count: number, prefix: string): { Item }
	local list: { Item } = {}
	for index = 1, count do
		list[index] = { id = prefix .. index }
	end
	return list
end
local function idOf(item: Identified): string
	return item.id
end
local function idFrom(value: Compose.ReadOnlyValue<Identified>): (Compose.Use) -> string
	return function(use)
		return use(value).id
	end
end
local function idRow(world: Support.World, kind: string): Render
	return function(value)
		return world.create(kind) { Id = idFrom(value) }
	end
end
local function frame(world: Support.World, build: () -> ...unknown): (() -> (), Compose.Node)
	return world.runtime.mount(function()
		return world.create "Frame" { build() }
	end, world.root)
end
local function setter<T>(world: Support.World, cell: Compose.Value<T>): (T) -> ()
	return function(value)
		cell:set(value)
		world.settle()
	end
end
local function order(world: Support.World, root: Compose.Node): string
	return table.concat(Support.idsOf(world, root), " ")
end
local function counts(world: Support.World, ...: string): { number }
	local current, picked: { number } = world.host.counts(), {}
	for index = 1, select("#", ...) do
		picked[index] = Support.numberValue(Support.read(current, (select(index, ...))))
	end
	return picked
end
local function props(world: Support.World, node: Compose.Node, ...: string): { unknown }
	local picked: { unknown } = {}
	for index = 1, select("#", ...) do
		picked[index] = world.host.propertyOf(node, (select(index, ...)))
	end
	return picked
end
local function kept<K>(before: { [K]: Compose.Node }, after: { [K]: Compose.Node }, ...: K): boolean
	for index = 1, select("#", ...) do
		local key = select(index, ...)
		if before[key] == nil or before[key] ~= after[key] then
			return false
		end
	end
	return select("#", ...) > 0
end
local function keptAll<K>(before: { [K]: Compose.Node }, after: { [K]: Compose.Node }): boolean
	for key, node in before do
		if after[key] ~= node then
			return false
		end
	end
	return true
end
local function mount(world: Support.World, initial: { Item }, failing: { [string]: boolean }?)
	local list = Compose.cell(initial)
	local dispose, root = frame(world, function()
		return Compose.keyed {
			from = Support.readOf(list),
			key = idOf,
			render = function(value, index, key)
				if failing and failing[key] then
					error("row render exploded for " .. tostring(key), 0)
				end
				return world.create "Row" { Id = idFrom(value), Order = Support.readOf(index) }
			end,
		}
	end)
	return dispose, root, setter(world, list)
end

return {
	items = items,
	numbered = numbered,
	idOf = idOf,
	idFrom = idFrom,
	idRow = idRow,
	frame = frame,
	setter = setter,
	counts = counts,
	props = props,
	kept = kept,
	keptAll = keptAll,
	words = words,
	order = order,
	mount = mount,
}
