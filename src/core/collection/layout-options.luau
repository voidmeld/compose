--!strict

local Diagnostics = require "../diagnostics"
local Layout = require "./layout"
local Support = require "../structure/support"

local KNOWN_LAYOUT: { [string]: true } = {
	kind = true,
	columns = true,
	itemSize = true,
	gap = true,
	crossSize = true,
	crossGap = true,
}

local function numberOr(value: unknown, fallback: number): number
	return if type(value) == "number" and value == value then value else fallback
end

local function geometryOptions(value: unknown): Layout.Options
	local supplied = Support.optionsOf(value, "OrderedCollection.layout", "kind = ..., itemSize = ...")
	Support.noUnknownFields(supplied, "OrderedCollection.layout", KNOWN_LAYOUT)
	assert(type(supplied) == "table")
	local layoutOptions: { [unknown]: unknown } = {}
	for key, item in supplied do
		layoutOptions[key] = item
	end
	local kind = layoutOptions.kind or "list"
	if kind ~= "list" and kind ~= "grid" then
		return Diagnostics.raise(
			"collection/unknown-layout",
			"OrderedCollection was given a layout kind it does not have",
			{
				primitive = "OrderedCollection",
				actual = Diagnostics.describe(layoutOptions.kind),
				expected = '"list" or "grid"',
			}
		)
	end
	return {
		count = 0,
		columns = if kind == "grid" then math.max(1, math.floor(numberOr(layoutOptions.columns, 1))) else 1,
		rowSize = numberOr(layoutOptions.itemSize, 1),
		gap = numberOr(layoutOptions.gap, 0),
		crossSize = numberOr(layoutOptions.crossSize, 0),
		crossGap = numberOr(layoutOptions.crossGap, 0),
	}
end

return { geometryOptions = geometryOptions, numberOr = numberOr }
