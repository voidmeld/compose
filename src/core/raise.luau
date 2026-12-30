--!strict

local diagnosticsModule: typeof(require "./diagnostics")? = nil

return function(): typeof(require "./diagnostics")
	local loaded = diagnosticsModule or require "./diagnostics"
	diagnosticsModule = loaded
	return loaded
end
