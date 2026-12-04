--!strict
local function skipQuoted(source: string, index: number): number
	local quote = string.sub(source, index, index)
	local cursor = index + 1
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
local function lineOf(source: string, position: number): number
	local _, newlines = string.gsub(string.sub(source, 1, position - 1), "\n", "")
	return newlines + 1
end
return { skipQuoted = skipQuoted, skipLong = skipLong, skipComment = skipComment, lineOf = lineOf }
