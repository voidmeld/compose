--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"

export type Item = { id: number, priority: number }
type Status = Compose.Value<Compose.MountBudgetStatus>
type Render = (Compose.ReadOnlyValue<Item>, unknown, unknown) -> Compose.Node

local function idOf(item: Item): number
	return item.id
end
local function priorityOf(item: Item): number
	return item.priority
end
local function sequence(count: number, base: number?): { Item }
	local list: { Item } = {}
	for index = 1, count do
		list[index] = { id = (base or 0) + index, priority = 0 }
	end
	return list
end
local function statusCell(): Status
	return Compose.cell { total = 0, mounted = 0, pending = 0 }
end
local function ids(world: Support.World, root: Compose.Node): { number }
	local result: { number } = {}
	for _, node in world.host.childrenOf(root) do
		table.insert(result, Support.numberValue(world.host.propertyOf(node, "Id")))
	end
	return result
end
local function mount(
	world: Support.World,
	initial: { Item },
	limit: number,
	prioritized: boolean,
	status: Status?,
	custom: Render?
)
	local items = Compose.cell(initial)
	local render: Render = custom
		or function(value)
			return world.create "Item" {
				Id = function(use)
					return use(value).id
				end,
			}
		end
	local dispose, root = world.runtime.mount(function()
		return world.create "Root" {
			Compose.MountBudget {
				from = items,
				key = idOf,
				priority = if prioritized then priorityOf else nil,
				mountsPerFrame = limit,
				status = status,
				render = render,
			},
		}
	end, world.root)
	return dispose, root, List.setter(world, items)
end

return { mount = mount, ids = ids, idOf = idOf, sequence = sequence, statusCell = statusCell }
