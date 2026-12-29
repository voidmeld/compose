--!strict

local CoreTypes = require "./types"
local FocusScope = require "./focus-scope"
local Diagnostics = require "./diagnostics"

export type FocusRect = CoreTypes.FocusRect

local function focusNeighbor(from: FocusRect, candidates: { FocusRect }, direction: FocusScope.Direction): number?
	if direction ~= "left" and direction ~= "right" and direction ~= "up" and direction ~= "down" then
		return Diagnostics.raise("focus-neighbor/unknown-direction", "focusNeighbor needs a known direction", {
			expected = '"left", "right", "up", or "down"',
		})
	end
	local vertical = direction == "up" or direction == "down"
	local forward = direction == "down" or direction == "right"
	local start, extent = from.x, from.width
	local crossStart, crossExtent = from.y, from.height
	if vertical then
		start, extent, crossStart, crossExtent = crossStart, crossExtent, start, extent
	end
	local edge = if forward then start + extent else start
	local bestTier, bestPrimary, bestAcross, found = math.huge, math.huge, math.huge, nil
	for index, candidate in candidates do
		local near, size = candidate.x, candidate.width
		local crossNear, crossSize = candidate.y, candidate.height
		if vertical then
			near, size, crossNear, crossSize = crossNear, crossSize, near, size
		end
		local reach = if forward then near + size - edge else edge - near
		local gap = if forward then near - edge else edge - (near + size)
		local along = (near + size / 2 - edge) * (if forward then 1 else -1)
		local across = math.abs(crossNear + crossSize / 2 - (crossStart + crossExtent / 2))
		local overlap = crossNear < crossStart + crossExtent and crossStart < crossNear + crossSize
		if gap > -extent / 2 and (overlap or reach > 0) then
			local tier, primary
			if overlap then
				tier, primary = 0, gap
			elseif across < along then
				tier, primary = 1, across + along * 0.028
			else
				tier, primary = 2, across / math.max(along, 1) ^ 0.15
			end
			if
				tier < bestTier
				or (tier == bestTier and (primary < bestPrimary or (primary == bestPrimary and across < bestAcross)))
			then
				bestTier, bestPrimary, bestAcross, found = tier, primary, across, index
			end
		end
	end
	return found
end

return focusNeighbor
