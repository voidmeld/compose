--!strict

local Compose = require "../../src/core"
local Helpers = require "../helpers"
local Trace = require "./trace"

export type Item = {
	id: number,
	name: string,
	level: Compose.Value<number>,
	maximum: number,
	state: Compose.Value<number>,
	status: Compose.Value<number>,
	distance: Compose.Value<number>,
	visible: Compose.Value<boolean>,
	category: Compose.Value<number>,
	group: Compose.Value<number>,
}

local function sparseItem(entity: Trace.Entity): Item
	return {
		id = entity.id,
		name = entity.name,
		level = Compose.cell(entity.level),
		maximum = entity.maximum,
		state = Compose.cell(entity.state),
		status = Compose.cell(entity.status),
		distance = Compose.cell(entity.distance),
		visible = Compose.cell(entity.visible),
		category = Compose.cell(entity.category),
		group = Compose.cell(entity.group),
	}
end

local function sparse(count: number): { Item }
	local items = table.create<<Item>>(count)
	for index, entity in Trace.entities(count) do
		items[index] = sparseItem(entity)
	end
	return items
end

local function copy(count: number): { Trace.Entity }
	local items = table.create<<Trace.Entity>>(count)
	for index, entity in Trace.entities(count) do
		items[index] = table.clone(entity)
	end
	return items
end

local function recruit(id: number, category: number, group: number): Trace.Entity
	return {
		id = id,
		name = ("Recruit %d"):format(id),
		category = category,
		group = group,
		level = 1000,
		maximum = 1000,
		state = 1,
		status = 0,
		distance = 100,
		visible = true,
	}
end

local function applySparse(items: { Item }, tick: Trace.Tick): number
	for _, change in tick.changes do
		local item = items[change.index]
		item.level:set(change.level)
		item.state:set(change.state)
		item.status:set(change.status)
	end
	for _, change in tick.visibility do
		local item = items[change.index]
		item.visible:set(change.visible)
		item.distance:set(change.distance)
	end
	return #tick.changes * 3 + #tick.visibility * 2
end

local function labelText(name: string, level: number, maximum: number, status: number, tier: number): string
	if tier == 3 then
		return ("%d"):format(math.floor((level / maximum) * 100))
	elseif tier == 2 then
		return ("%s %d"):format(name, math.floor((level / maximum) * 100))
	end
	return ("%s %d %s"):format(name, math.floor((level / maximum) * 100), Trace.effectsOf(status))
end

local function summaryText(name: string, level: number, maximum: number, state: number): string
	if state == 0 then
		return ("%s OFF"):format(name)
	elseif state == 2 then
		return ("%s HELD"):format(name)
	end
	return ("%s %d/%d"):format(name, level, maximum)
end

local function label(runtime: Compose.Runtime, value: Helpers.Readable<Item>): Compose.Directive
	return Compose.show(function(use)
		return use(use(value).visible)
	end, function()
		return runtime.constructors.BillboardGui {
			Name = ("Label%d"):format(value:peek().id),
			Text = function(use: Helpers.Use): string
				local item = use(value)
				local tier = Trace.tierOf(use(item.distance))
				return labelText(item.name, use(item.level), item.maximum, use(item.status), tier)
			end,
			Tier = function(use: Helpers.Use): number
				return Trace.tierOf(use(use(value).distance))
			end,
		}
	end)
end

return {
	sparseItem = sparseItem,
	sparse = sparse,
	copy = copy,
	recruit = recruit,
	applySparse = applySparse,
	labelText = labelText,
	summaryText = summaryText,
	label = label,
}
