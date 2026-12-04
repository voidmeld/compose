--!strict
local Scanner = require "./lex"
export type Hit = { line: number, rule: string, snippet: string }

local function blank(text: string): string
	return (string.gsub(text, "[^\n]", " "))
end

local function strip(source: string): string
	local out: { string } = {}
	local index = 1
	local length = #source
	while index <= length do
		local char = string.sub(source, index, index)
		local pair = string.sub(source, index, index + 1)
		local stop = if pair == "--"
			then Scanner.skipComment(source, index)
			elseif char == "[" then Scanner.skipLong(source, index)
			else nil
		if stop ~= nil then
			table.insert(out, blank(string.sub(source, index, stop - 1)))
			index = stop
		elseif char == '"' or char == "'" or char == "`" then
			local cursor = index + 1
			while cursor <= length do
				local current = string.sub(source, cursor, cursor)
				if current == "\\" then
					cursor += 2
				elseif current == char then
					break
				else
					cursor += 1
				end
			end
			table.insert(out, char .. blank(string.sub(source, index + 1, cursor - 1)) .. char)
			index = cursor + 1
		else
			table.insert(out, char)
			index += 1
		end
	end
	return table.concat(out)
end

local function matchingLines(code: string, patterns: { string }): { [number]: boolean }
	local lines: { [number]: boolean } = {}
	for _, pattern in patterns do
		for position in string.gmatch(code, pattern) do
			local offset = assert(tonumber(position))
			lines[Scanner.lineOf(code, offset)] = true
		end
	end
	return lines
end

local function scan(source: string): { Hit }
	local hits: { Hit } = {}
	local code = strip(source)
	local anonymousLines = matchingLines(code, { "()%f[%w_]mount%s*%(%s*function%s*%(" })
	local assignmentLines = matchingLines(code, { "%.()Name%s*=[^=]" })
	local propCode = string.gsub(code, "(%f[%w_]type%s+)Name(%s*=)", "%1    %2")
	local propLines = matchingLines(" " .. propCode, { "[^%w_.]()Name%s*=[^=]" })
	local unnamedLines = matchingLines(code, {
		"%f[%w_]()return%s+[%w_.]*Host%.%a+%s*{",
		"%f[%w_]()return%s+[%w_.]*constructors%.%a+%s*{",
	})
	local lineNumber = 0
	for line in string.gmatch(code .. "\n", "(.-)\n") do
		lineNumber += 1
		if assignmentLines[lineNumber] then
			table.insert(hits, { line = lineNumber, rule = "assignment", snippet = line })
		end
		if propLines[lineNumber] then
			table.insert(hits, { line = lineNumber, rule = "prop", snippet = line })
		end
		if anonymousLines[lineNumber] then
			table.insert(hits, { line = lineNumber, rule = "anonymous-component", snippet = line })
		end
		if unnamedLines[lineNumber] then
			table.insert(hits, { line = lineNumber, rule = "unnamed-root", snippet = line })
		end
	end
	return hits
end

local function compare(counts: { [string]: number }, baseline: { [string]: number }): ({ string }, { string })
	local failures: { string } = {}
	local notes: { string } = {}
	for path, found in counts do
		local allowed = baseline[path] or 0
		if found > allowed then
			table.insert(failures, ("%s: %d naming violation(s), baseline %d"):format(path, found, allowed))
		elseif found < allowed then
			table.insert(
				notes,
				("%s: fell from %d to %d; lower the baseline with --write-baseline"):format(path, allowed, found)
			)
		end
	end
	for path, allowed in baseline do
		if counts[path] == nil then
			table.insert(
				notes,
				("%s: fell from %d to 0; lower the baseline with --write-baseline"):format(path, allowed)
			)
		end
	end
	table.sort(failures)
	table.sort(notes)
	return failures, notes
end
return { scan = scan, compare = compare }
