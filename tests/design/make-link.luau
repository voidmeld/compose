--!strict

local Design = require "../../src/design"

return function(initial: string, allowWrite: boolean?)
	local notify: (() -> ())? = nil
	local state = { source = initial, writes = 0, conflicts = 0, stops = 0 }
	local store: Design.LinkStore = {
		read = function(): string
			return state.source
		end,
		write = function(expected: string, generated: string): boolean
			state.writes += 1
			state.conflicts += if state.source == expected then 0 else 1
			if allowWrite == false or state.source ~= expected then
				return false
			end
			state.source = generated
			return true
		end,
		watch = function(changed: () -> ()): () -> ()
			notify = changed
			return function()
				state.stops += 1
				notify = nil
			end
		end,
	}
	return {
		store = store,
		state = state,
		announce = function(source: string)
			state.source = source
			assert(notify)()
		end,
	}
end
