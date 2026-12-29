--!strict

local fs = require "@std/fs"
local process = require "@lute/process"

local consumerRules = require "./lib/consumer-rules"
local readableRules = require "./lib/readable-rules"
local walk = require "@verify/src/checks/walk"

type Finding = {
	code: string,
	confidence: consumerRules.Confidence,
	path: string,
	line: number,
	excerpt: string,
	why: string,
	fix: string,
	caveat: string?,
}

local READABLE = { ".luau", ".lua" }

local SKIP = {
	"/vendor/",
	"/packages/",
	"/serverpackages/",
	"/wally_packages/",
	"/.pesde/",
	"/.worktrees/",
	"/compose/src/",
	"/node_modules/",
	"/.git/",
	"/build/",
}

local NAME_CAVEAT = "a reactive body is legitimately called with the reader; this is a false positive if the "
	.. "name refers to a body rather than to a cell or formula"

local function skipped(relative: string): boolean
	local normalized = "/" .. string.lower(relative)
	for _, piece in SKIP do
		if string.find(normalized, piece, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local function below(root: string, path: string): string
	local prefix = (string.gsub(root, "/+$", "")) .. "/"
	if string.sub(path, 1, #prefix) == prefix then
		return string.sub(path, #prefix + 1)
	end
	return (string.gsub(path, "^%./", ""))
end

type Options = { root: string, json: string?, code: string? }

local function parse(): Options
	local options: Options = { root = "", json = nil, code = nil }
	for index = 2, #process.args, 2 do
		local argument, value = process.args[index], process.args[index + 1]
		if argument == "--root" then
			options.root = value
		elseif argument == "--json" then
			options.json = value
		elseif argument == "--code" then
			options.code = value
		else
			error(("compose-check: unrecognised argument %q"):format(tostring(argument)), 0)
		end
	end
	if options.root == "" then
		error("compose-check: --root is required", 0)
	end
	return options
end

local function excerptAt(contents: string, offset: number): string
	local line = string.match(string.sub(contents, offset, offset + 120), "^[^\n]*") or ""
	return (string.gsub(line, "%s+$", ""))
end

local ESCAPES = { ["\\"] = "\\\\", ['"'] = '\\"', ["\n"] = "\\n", ["\t"] = "\\t" }

local function quoted(text: string): string
	return '"' .. string.gsub(text, '[\\"\n\t]', ESCAPES) .. '"'
end

local function toJson(findings: { Finding }, scanned: number, root: string): string
	local entries: { string } = {}
	for _, finding in findings do
		local fields = {
			'"code": ' .. quoted(finding.code),
			'"confidence": ' .. quoted(finding.confidence),
			'"path": ' .. quoted(finding.path),
			'"line": ' .. finding.line,
			'"excerpt": ' .. quoted(finding.excerpt),
			'"why": ' .. quoted(finding.why),
			'"fix": ' .. quoted(finding.fix),
			'"caveat": ' .. (if finding.caveat == nil then "null" else quoted(finding.caveat)),
		}
		table.insert(entries, "    {\n      " .. table.concat(fields, ",\n      ") .. "\n    }")
	end
	local lines = {
		"{",
		'  "schemaVersion": 1,',
		`  "root": {quoted(root)},`,
		`  "filesScanned": {scanned},`,
		`  "findingCount": {#findings},`,
		'  "findings": [',
		table.concat(entries, ",\n"),
		"  ]",
		"}",
	}
	return table.concat(lines, "\n") .. "\n"
end

local function main(): number
	local options = parse()
	if not fs.exists(options.root) then
		print(("compose-check: no such directory: %s"):format(options.root))
		return 1
	end

	local findings: { Finding } = {}
	local scanned = 0

	local files = walk.filesSkipping(options.root, READABLE, function(relative: string, kind: string): boolean
		return skipped(relative .. if kind == "dir" then "/" else "")
	end)
	for _, file in files do
		local relative = below(options.root, file.path)
		scanned += 1
		local source = consumerRules.mask(file.contents)
		local localFunctionCalls = consumerRules.boundLocalFunctionCalls(source)
		local function add(finding: consumerRules.Finding)
			if options.code == nil or finding.code == options.code then
				table.insert(findings, {
					code = finding.code,
					confidence = finding.confidence,
					path = relative,
					line = walk.lineOf(file.contents, finding.offset),
					excerpt = excerptAt(file.contents, finding.offset),
					why = finding.why,
					fix = finding.fix,
					caveat = finding.caveat,
				})
			end
		end
		for _, rule in readableRules.rules do
			for _, occurrence in readableRules.occurrences(source, rule) do
				if not rule.bodyNames or localFunctionCalls[occurrence.offset] == nil then
					add {
						code = rule.code,
						confidence = if rule.bodyNames then "likely" else "certain",
						offset = occurrence.offset,
						why = rule.why,
						fix = rule.fix,
						caveat = if rule.bodyNames then NAME_CAVEAT else nil,
					}
				end
			end
		end
		for _, finding in consumerRules.scan(file.contents, file.path, source) do
			add(finding)
		end
	end

	table.sort(findings, function(left: Finding, right: Finding): boolean
		if left.path ~= right.path then
			return left.path < right.path
		end
		if left.line ~= right.line then
			return left.line < right.line
		end
		return left.code < right.code
	end)

	if options.json ~= nil then
		fs.writeStringToFile(options.json, toJson(findings, scanned, options.root))
		print(("compose-check: wrote %s"):format(options.json))
	end

	if #findings == 0 then
		print(("compose-check: %d file(s) under %s, nothing found"):format(scanned, options.root))
		return 0
	end

	local certain = 0
	for _, finding in findings do
		if finding.confidence == "certain" then
			certain += 1
		end
	end

	print(
		("compose-check: %d finding(s) in %d file(s) -- %d certain, %d likely"):format(
			#findings,
			scanned,
			certain,
			#findings - certain
		)
	)
	print ""
	for _, finding in findings do
		print(("%s:%d  %s  [%s]"):format(finding.path, finding.line, finding.code, finding.confidence))
		print("    " .. finding.excerpt)
		print("    why: " .. finding.why)
		print("    fix: " .. finding.fix)
		if finding.caveat ~= nil then
			print("    note: " .. finding.caveat)
		end
		print ""
	end

	return if certain > 0 then 1 else 0
end

local ok, result = pcall(main)
if not ok then
	print(tostring(result))
end
process.exit(if ok and type(result) == "number" then result else 1)
