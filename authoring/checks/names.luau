--!strict

local Scanner = require "./lex"

export type Hit = { line: number, rule: string, snippet: string }

local function matchingLines(code: string, patterns: { string }): { [number]: boolean }
	local lines: { [number]: boolean } = {}
	for _, pattern in patterns do
		for position in string.gmatch(code, pattern) do
			lines[Scanner.lineOf(code, assert(tonumber(position)))] = true
		end
	end
	return lines
end

local function scan(source: string): { Hit }
	local code = Scanner.blank(source, true)
	local rules = {
		{ rule = "assignment", lines = matchingLines(code, { "%.()Name%s*=[^=]" }) },
		{
			rule = "prop",
			lines = matchingLines(
				" " .. string.gsub(code, "(%f[%w_]type%s+)Name(%s*=)", "%1    %2"),
				{ "[^%w_.]()Name%s*=[^=]" }
			),
		},
		{ rule = "anonymous-component", lines = matchingLines(code, { "()%f[%w_]mount%s*%(%s*function%s*%(" }) },
		{
			rule = "unnamed-root",
			lines = matchingLines(code, {
				"%f[%w_]()return%s+[%w_.]*Host%.%a+%s*{",
				"%f[%w_]()return%s+[%w_.]*constructors%.%a+%s*{",
			}),
		},
	}
	local hits: { Hit } = {}
	local lineNumber = 0
	for line in string.gmatch(code .. "\n", "(.-)\n") do
		lineNumber += 1
		for _, entry in rules do
			if entry.lines[lineNumber] then
				table.insert(hits, { line = lineNumber, rule = entry.rule, snippet = line })
			end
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
