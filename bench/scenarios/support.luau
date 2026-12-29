--!strict

local Helpers = require "../helpers"

export type Item = {
	id: number,
	name: string,
	kind: string,
	priority: number,
	quantity: number,
}

export type Entity = {
	id: number,
	name: string,
	level: number,
	maximum: number,
	status: string,
	visible: boolean,
}

local KINDS = { "document", "image", "audio", "video", "archive", "other" }
local PREFIXES = { "Annual", "Brief", "Daily", "Draft", "Final", "Interim", "Monthly", "Weekly" }
local NOUNS = { "Report", "Summary", "Invoice", "Ledger", "Memo", "Notice", "Receipt", "Survey" }
local PARITY_KEYS = { "Name", "Size", "Visible", "Text", "LayoutOrder" }

local function items(count: number): { Item }
	local next = Helpers.sequence(20260828)
	local made = table.create<<Item>>(count)
	for index = 1, count do
		local prefix = PREFIXES[math.floor(next() * #PREFIXES) + 1]
		local noun = NOUNS[math.floor(next() * #NOUNS) + 1]
		made[index] = {
			id = index,
			name = ("%s %s %d"):format(prefix, noun, index),
			kind = KINDS[math.floor(next() * #KINDS) + 1],
			priority = math.floor(next() * 5) + 1,
			quantity = math.floor(next() * 99) + 1,
		}
	end
	return made
end

local function entities(count: number, prefix: string): { Entity }
	local next = Helpers.sequence(19770401)
	local made = table.create<<Entity>>(count)
	for index = 1, count do
		made[index] = {
			id = index,
			name = ("%s-%03d"):format(prefix, index),
			level = math.floor(next() * 100) + 1,
			maximum = 100,
			status = "none",
			visible = true,
		}
	end
	return made
end

local function sortKey(item: Item, mode: string): string
	if mode == "name" then
		return item.name
	end
	return ("%02d:%s"):format(99 - item.priority, item.name)
end

local function matches(item: Item, filter: string): boolean
	if filter == "" then
		return true
	end
	return string.find(item.kind, filter, 1, true) ~= nil or string.find(item.name, filter, 1, true) ~= nil
end

return {
	items = items,
	entities = entities,
	sortKey = sortKey,
	matches = matches,
	KINDS = KINDS,
	PARITY_KEYS = PARITY_KEYS,
}
