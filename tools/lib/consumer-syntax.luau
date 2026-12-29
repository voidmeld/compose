--!strict

local Lex = require "../../authoring/checks/lex"

local spans = Lex.spans
local WORD = "[%a_][%w_]*"

local function blank(text: string): string
	return (string.gsub(text, "[^\n]", " "))
end

local function mask(contents: string): string
	local padded = contents .. "\n"
	local out: { string } = {}
	local copied, from = 1, 1
	local function hide(first: number, last: number)
		if last >= first then
			table.insert(out, string.sub(contents, copied, first - 1))
			table.insert(out, blank(string.sub(contents, first, last)))
			copied = last + 1
		end
	end
	while true do
		local at = string.find(contents, "[%-%[\"']", from)
		if at == nil then
			break
		end
		local character = string.sub(contents, at, at)
		from = at + 1
		if character == "[" then
			local stop = Lex.skipLong(contents, at)
			if stop ~= nil then
				local _, opened = string.find(contents, "^%[=*%[", at)
				assert(opened ~= nil)
				hide(opened + 1, stop - (opened - at + 1) - 1)
				from = stop
			end
		elseif character ~= "-" then
			from = Lex.skipQuoted(padded, at)
			hide(at + 1, from - 2)
		elseif string.sub(contents, at, at + 1) == "--" then
			from = Lex.skipComment(contents, at)
			hide(at, from - 1)
		end
	end
	table.insert(out, string.sub(contents, copied))
	return table.concat(out)
end

local function escapePattern(value: string): string
	return (string.gsub(value, "([^%w])", "%%%1"))
end

local function matching(source: string, openAt: number, opening: string, closing: string): number?
	local _, close = string.find(source, "^%b" .. opening .. closing, openAt)
	return close
end

local function precedingToken(source: string, at: number): string
	local finish = at - 1
	while string.find(source, "^%s", finish) ~= nil and finish >= 1 do
		finish -= 1
	end
	local start = finish
	while start > 1 and string.find(source, "^[%w_][%w_]", start - 1) ~= nil do
		start -= 1
	end
	return if finish < 1 then "" else string.sub(source, start, finish)
end

type OpenBlock = { expression: boolean, elseSeen: boolean }
type Blocks = { stack: { OpenBlock }, pendingDo: number }

local EXPRESSION_CONTEXT_WORDS: { [string]: true } = {
	["return"] = true,
	["and"] = true,
	["or"] = true,
	["not"] = true,
	["while"] = true,
	["until"] = true,
	["in"] = true,
}

local function openExpression(stack: { OpenBlock }): OpenBlock?
	while #stack > 0 and stack[#stack].expression and stack[#stack].elseSeen do
		table.remove(stack)
	end
	local top = stack[#stack]
	return if top ~= nil and top.expression then top else nil
end

local function inExpressionContext(source: string, wordAt: number, stack: { OpenBlock }): boolean
	local token = precedingToken(source, wordAt)
	if token == "then" or token == "else" or token == "elseif" then
		return openExpression(stack) ~= nil
	end
	return EXPRESSION_CONTEXT_WORDS[token] == true or string.find(token, "^[=(,{%[+%-*/%%^<~#;:.]") ~= nil
end

local function advance(blocks: Blocks, word: string, source: string, wordAt: number): number
	local stack = blocks.stack
	if word == "if" then
		local expression = inExpressionContext(source, wordAt, stack)
		if not expression then
			openExpression(stack)
		end
		table.insert(stack, { expression = expression, elseSeen = false })
		return if expression then 0 else 1
	elseif word == "else" then
		local top = openExpression(stack)
		if top ~= nil then
			top.elseSeen = true
		end
	elseif word == "do" and blocks.pendingDo > 0 then
		blocks.pendingDo -= 1
	elseif word == "function" or word == "repeat" or word == "do" or word == "for" or word == "while" then
		if word == "for" or word == "while" then
			blocks.pendingDo += 1
		end
		table.insert(stack, { expression = false, elseSeen = false })
		return 1
	elseif word == "end" or word == "until" then
		while #stack > 0 and stack[#stack].expression do
			table.remove(stack)
		end
		table.remove(stack)
		return -1
	end
	return 0
end

type Entry = { offset: number, text: string }

local OPENING = { ["{"] = "{", ["("] = "(", ["["] = "[" }
local CLOSING = { ["}"] = "{", [")"] = "(", ["]"] = "[" }

local function tableEntries(source: string, openAt: number): { Entry }
	local close = matching(source, openAt, "{", "}")
	if close == nil then
		return {}
	end
	local entries: { Entry } = {}
	local depth: { [string]: number } = { ["{"] = 0, ["("] = 0, ["["] = 0 }
	local blockDepth = 0
	local blocks: Blocks = { stack = {}, pendingDo = 0 }
	local entryAt = openAt + 1
	local index = entryAt
	while index < close do
		local character = string.sub(source, index, index)
		local opened, closed = OPENING[character], CLOSING[character]
		if opened ~= nil then
			depth[opened] += 1
		elseif closed ~= nil then
			depth[closed] -= 1
		elseif string.find(character, "[%a_]") ~= nil then
			local word = assert((string.match(source, WORD, index)))
			blockDepth = math.max(0, blockDepth + advance(blocks, word, source, index))
			index += #word - 1
		elseif character == "," and blockDepth == 0 and depth["{"] == 0 and depth["("] == 0 and depth["["] == 0 then
			table.insert(entries, { offset = entryAt, text = string.sub(source, entryAt, index - 1) })
			entryAt = index + 1
		end
		index += 1
	end
	table.insert(entries, { offset = entryAt, text = string.sub(source, entryAt, close - 1) })
	return entries
end

local function blockEnd(source: string, openAt: number): number
	local depth = 0
	local blocks: Blocks = { stack = {}, pendingDo = 0 }
	for start, stop in spans(source, WORD, openAt) do
		local delta = advance(blocks, string.sub(source, start, stop), source, start)
		depth += delta
		if delta < 0 and depth <= 0 then
			return stop
		end
	end
	return #source
end

type Range = { start: number, finish: number }

local function functionRanges(source: string): { Range }
	local ranges: { Range } = {}
	for start in spans(source, "%f[%w_]function%f[^%w_]") do
		table.insert(ranges, { start = start, finish = blockEnd(source, start) })
	end
	return ranges
end

local function innermostRange(ranges: { Range }, offset: number): Range?
	local innermost: Range? = nil
	for _, range in ranges do
		if range.start <= offset and offset <= range.finish and (innermost == nil or range.start > innermost.start) then
			innermost = range
		end
	end
	return innermost
end

local function innermostFunction(ranges: { Range }, offset: number): number?
	local innermost = innermostRange(ranges, offset)
	return if innermost ~= nil then innermost.start else nil
end

local function controlBlocks(source: string): { Range }
	local ranges: { Range } = {}
	local open: { Range } = {}
	local blocks: Blocks = { stack = {}, pendingDo = 0 }
	for start, stop in spans(source, WORD) do
		local word = string.sub(source, start, stop)
		local delta = advance(blocks, word, source, start)
		if delta > 0 then
			local range = { start = start, finish = #source }
			table.insert(open, range)
			if word ~= "function" then
				table.insert(ranges, range)
			end
		elseif delta < 0 then
			local range = table.remove(open)
			if range ~= nil then
				range.finish = start
			end
		end
	end
	return ranges
end

local function boundLocalFunctionCalls(source: string): { [number]: true }
	local controls = controlBlocks(source)
	local functions = functionRanges(source)
	local accepted: { [number]: true } = {}
	for declarationAt, nameEnd in spans(source, "%f[%w_]local%s+function%s+[%a_][%w_]*") do
		if string.find(source, "^%s*%(", nameEnd + 1) == nil then
			continue
		end
		local name = assert(string.match(string.sub(source, declarationAt, nameEnd), "[%w_]+$"))
		local nameAt = nameEnd - #name + 1
		local scope = innermostRange(functions, declarationAt)
		local scopeEnd = if scope ~= nil then scope.finish else #source
		local safe = true
		for _, range in controls do
			if range.start < declarationAt and declarationAt < range.finish then
				safe = false
			end
		end
		local calls: { number } = {}
		for at, stop in spans(source, "%f[%w_]" .. name .. "%f[^%w_]") do
			if at == nameAt then
				continue
			end
			local before = precedingToken(source, at)
			local called = string.find(source, "^%s*%(", stop + 1) ~= nil
			local stored = before == "=" and string.find(source, "^%s*[,}]", stop + 1) ~= nil
			local bound = at > declarationAt and at < scopeEnd
			if not bound or before == "." or before == ":" or before == "function" or not (called or stored) then
				safe = false
			elseif called then
				table.insert(calls, at)
			end
		end
		if safe then
			accepted[nameAt] = true
			for _, offset in calls do
				accepted[offset] = true
			end
		end
	end
	return accepted
end

local function memberNames(modules: { [string]: true }, aliases: { [string]: true }, member: string): { string }
	local names: { string } = {}
	for alias in aliases do
		table.insert(names, alias)
	end
	for module in modules do
		table.insert(names, module .. "." .. member)
	end
	return names
end

export type Call = { offset: number, open: number }

local function callForms(masked: string, names: { string }, opening: string): { Call }
	local calls: { Call } = {}
	for _, name in names do
		for start, open in spans(masked, "%f[%w_]" .. escapePattern(name) .. "%s*" .. escapePattern(opening)) do
			table.insert(calls, { offset = start, open = open })
		end
	end
	return calls
end

return {
	mask = mask,
	escapePattern = escapePattern,
	matching = matching,
	spans = spans,
	tableEntries = tableEntries,
	blockEnd = blockEnd,
	functionRanges = functionRanges,
	innermostFunction = innermostFunction,
	boundLocalFunctionCalls = boundLocalFunctionCalls,
	memberNames = memberNames,
	callForms = callForms,
}
