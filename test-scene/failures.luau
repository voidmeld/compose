--!strict

export type Failures = {
	check: (operation: string) -> (),
	refuses: (operation: string) -> boolean,
	next: (operation: string, times: number?) -> (),
	clear: () -> (),
}

return {
	create = function(label: string): Failures
		local pending: { [string]: number } = {}
		local function refuses(operation: string): boolean
			local remaining = pending[operation]
			if remaining == nil or remaining <= 0 then
				return false
			end
			pending[operation] = remaining - 1
			return true
		end
		return {
			check = function(operation: string)
				if refuses(operation) then
					error(("%s: injected failure in %s"):format(label, operation), 0)
				end
			end,
			refuses = refuses,
			next = function(operation: string, times: number?)
				pending[operation] = (pending[operation] or 0) + (if times ~= nil then times else 1)
			end,
			clear = function()
				table.clear(pending)
			end,
		}
	end,
}
