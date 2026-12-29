--!strict

local function skipQuoted(source: string, index: number): number
	local quote, cursor = string.sub(source, index, index), index + 1
	while cursor <= #source do
		local char = string.sub(source, cursor, cursor)
		if char == "\\" then
			cursor += 2
		elseif char == quote then
			return cursor + 1
		else
			cursor += 1
		end
	end
	return #source + 1
end

local function skipLong(source: string, index: number): number?
	local equals = string.match(source, "^%[(=*)%[", index)
	if equals == nil then
		return nil
	end
	local close = "]" .. equals .. "]"
	local found = string.find(source, close, index + #equals + 2, true)
	return if found == nil then #source + 1 else found + #close
end

local function skipComment(source: string, index: number): number
	local long = skipLong(source, index + 2)
	if long ~= nil then
		return long
	end
	local newline = string.find(source, "\n", index, true)
	return if newline == nil then #source + 1 else newline
end

local function mask(text: string): string
	return (string.gsub(text, "[^\n]", " "))
end

local function blank(source: string, keepQuotes: boolean?): string
	local out: { string } = {}
	local cursor, length = 1, #source
	while cursor <= length do
		local char = string.sub(source, cursor, cursor)
		if char == '"' or char == "'" or char == "`" then
			local stop = skipQuoted(source, cursor)
			if keepQuotes then
				local innerEnd = if stop <= length + 1 and string.sub(source, stop - 1, stop - 1) == char
					then stop - 2
					else stop - 1
				table.insert(out, char .. mask(string.sub(source, cursor + 1, innerEnd)) .. char)
			else
				table.insert(out, mask(string.sub(source, cursor, stop - 1)))
			end
			cursor = stop
		else
			local stop = if char == "-" and string.sub(source, cursor, cursor + 1) == "--"
				then skipComment(source, cursor)
				elseif char == "[" then skipLong(source, cursor)
				else nil
			if stop ~= nil then
				table.insert(out, mask(string.sub(source, cursor, stop - 1)))
				cursor = stop
			else
				table.insert(out, char)
				cursor += 1
			end
		end
	end
	return table.concat(out)
end

local function spans(source: string, pattern: string, from: number?): () -> (number?, number, string)
	local cursor = from or 1
	return function()
		local start, stop, capture: unknown = string.find(source, pattern, cursor)
		if start == nil or stop == nil or cursor > #source then
			return nil, 0, ""
		end
		cursor = math.max(start, stop) + 1
		return start, stop, if type(capture) == "string" then capture else ""
	end
end

local function lineOf(source: string, position: number): number
	local _, newlines = string.gsub(string.sub(source, 1, position - 1), "\n", "")
	return newlines + 1
end

return {
	skipQuoted = skipQuoted,
	skipLong = skipLong,
	skipComment = skipComment,
	blank = blank,
	spans = spans,
	lineOf = lineOf,
}
