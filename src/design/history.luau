--!strict

local Types = require "./types"
export type History = Types.History

return function(initial: Types.Document): History
	local past: { Types.Document }, future: { Types.Document }, present = {}, {}, initial
	local function move(from: { Types.Document }, to: { Types.Document }): boolean
		local target = table.remove(from)
		if target == nil then
			return false
		end
		to[#to + 1] = present
		present = target
		return true
	end
	return {
		current = function(): Types.Document
			return present
		end,
		commit = function(nextValue: Types.Document)
			past[#past + 1] = present
			if #past > 100 then
				table.remove(past, 1)
			end
			table.clear(future)
			present = nextValue
		end,
		undo = function(): boolean
			return move(past, future)
		end,
		redo = function(): boolean
			return move(future, past)
		end,
		canUndo = function(): boolean
			return #past > 0
		end,
		canRedo = function(): boolean
			return #future > 0
		end,
	}
end
