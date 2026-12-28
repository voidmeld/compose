--!strict

local Compose = require "../../src/core"
local Support = require "../support"

export type Item = { id: number, priority: number }

local function ids(world: Support.World, root: Compose.Node): { number }
	local result: { number } = {}
	for _, node in world.host.childrenOf(root) do
		result[#result + 1] = Support.numberValue(world.host.propertyOf(node, "Id"))
	end
	return result
end

local function mount(
	world: Support.World,
	items: Compose.Value<{ Item }>,
	limit: number,
	status: Compose.Value<Compose.MountBudgetStatus>?,
	prioritized: boolean
)
	local function priority(item: Item)
		return item.priority
	end
	return world.runtime.mount(function()
		return world.create "Root" {
			Compose.MountBudget {
				from = items,
				key = function(item: Item)
					return item.id
				end,
				priority = if prioritized then priority else nil,
				mountsPerFrame = limit,
				status = status,
				render = function(value: Compose.ReadOnlyValue<Item>)
					return world.create "Item" {
						Id = function(use)
							return use(value).id
						end,
					}
				end,
			},
		}
	end, world.root)
end

return { mount = mount, ids = ids }
