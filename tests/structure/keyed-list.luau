--!strict

local Compose = require "../../src/core"
local Support = require "../support"

export type Item = { id: string }

local function items(...: string): { Item }
	local list: { Item } = {}
	for index = 1, select("#", ...) do
		table.insert(list, { id = (select(index, ...)) })
	end
	return list
end

local function idOf(item: Item): string
	return item.id
end

local function mountList(world: Support.World, initial: { Item }, failing: { [string]: boolean }?)
	local list = Compose.cell(initial)
	local dispose, root = world.runtime.mount(function()
		return world.create "Frame" {
			Compose.keyed {
				from = function(use: Compose.Use)
					return use(list)
				end,
				render = function(value, index, key)
					if failing and failing[key] then
						error(("row render exploded for %s"):format(tostring(key)), 0)
					end
					return world.create "Row" {
						Id = function(use)
							return use(value).id
						end,
						Order = function(use)
							return use(index)
						end,
					}
				end,
				key = idOf,
			},
		}
	end, world.root)
	return dispose, root, list
end

return { items = items, idOf = idOf, mount = mountList }
