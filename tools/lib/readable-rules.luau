--!strict

local Syntax = require "./consumer-syntax"

export type Rule = {
	code: string,
	pattern: string,
	why: string,
	fix: string,
	bodyNames: boolean?,
}
export type Occurrence = { offset: number, capture: string? }

local BODY_NAMES = {
	"function",
	"body",
	"source",
	"render",
	"window",
	"compute",
	"builder",
	"condition",
	"from",
	"when",
	"produce",
	"read",
	"effect",
	"fn",
}

local RULES: { Rule } = {
	{
		code = "CMP011",
		pattern = "%f[%w_]([%w_]+)%s*%(use%)",
		why = "a tracked read is use(x), not x(use)",
		fix = "write use(x); only a reactive body is called with the reader",
		bodyNames = true,
	},
	{
		code = "CMP016",
		pattern = "local%s+[%w_]+%s*,%s*[%w_]+%s*=%s*[%w_.]*cell%s*%([^,()\n]*%)%s*\n",
		why = "a cell is one object, not a value and a setter",
		fix = "write `local value = Compose.cell(x)` and use value:set(...) and value:peek()",
	},
}

local function occurrences(contents: string, rule: Rule): { Occurrence }
	local found: { Occurrence } = {}
	for start, _, name in Syntax.spans(contents, rule.pattern) do
		if not rule.bodyNames then
			table.insert(found, { offset = start })
		elseif table.find(BODY_NAMES, name) == nil and string.match(name, "^.+Body$") == nil then
			table.insert(found, { offset = start, capture = name })
		end
	end
	return found
end

return { rules = RULES, occurrences = occurrences }
