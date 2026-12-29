--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Lex = require "../authoring/checks/lex"

local CALLED_REQUIRE = 'require%s*%(%s*"([^"]+)"%s*%)'
local BARE_REQUIRE = 'require%s*"([^"]+)"'
local TOKENS = "[\"'%[%-]"

local HEADER = [=[--!strict
--[[
	%s -- generated bundle. Do not edit.

	Built from %s by tools/bundle.luau. Every module is inlined
	below in dependency order, behind a registry that memoises each one exactly as
	a module tree would. There is no build step and no dependency: this file is a
	ModuleScript body.

	%d modules.
]]

local __compose_modules: { [string]: () -> unknown } = {}
local __compose_loaded: { [string]: { value: unknown } } = {}

local function __compose_require(name: string): unknown
	local already = __compose_loaded[name]
	if already ~= nil then
		return already.value
	end
	local factory = __compose_modules[name]
	if factory == nil then
		error(("bundle: no module named %%q"):format(name), 0)
	end
	local value = factory()
	__compose_loaded[name] = { value = value }
	return value
end
]=]

type Options = {
	entries: { string },
	name: string,
	out: string,
	strip: boolean,
}

local function parse(): Options
	local options: Options = { entries = {}, name = "", out = "", strip = false }
	local args = process.args
	local index = 2
	while index <= #args do
		local flag, value = args[index], args[index + 1]
		if flag == "--strip-comments" then
			options.strip = true
			index += 1
			continue
		elseif flag == "--entry" then
			table.insert(options.entries, value)
		elseif flag == "--name" then
			options.name = value
		elseif flag == "--out" then
			options.out = value
		else
			error(("bundle: unrecognised argument %q"):format(tostring(flag)), 0)
		end
		index += 2
	end
	if #options.entries == 0 or options.name == "" or options.out == "" then
		error("bundle: --entry (at least one), --name, and --out are all required", 0)
	end
	return options
end

local function normalise(path: string): string
	local parts: { string } = {}
	for piece in string.gmatch(path, "[^/]+") do
		if piece == ".." then
			table.remove(parts)
		elseif piece ~= "." then
			table.insert(parts, piece)
		end
	end
	return table.concat(parts, "/")
end

local function directoryOf(path: string): string
	return string.match(path, "^(.*)/[^/]+$") or ""
end

local function resolve(modulePath: string): string?
	for _, candidate in { modulePath .. ".luau", modulePath .. "/init.luau" } do
		if fs.exists(candidate) and fs.type(candidate) == "file" then
			return candidate
		end
	end
	return nil
end

local function targetOf(modulePath: string, request: string): string?
	if string.sub(request, 1, 6) == "@self/" then
		return normalise(modulePath .. "/" .. string.sub(request, 7))
	elseif string.sub(request, 1, 1) == "." then
		return normalise(directoryOf(modulePath) .. "/" .. request)
	end
	return nil
end

local function requiresIn(source: string): { string }
	local code = string.gsub(source, "%-%-%[%[.-%]%]", "")
	code = string.gsub(code, "%-%-%[%[.*$", "")
	code = string.gsub(code, "%-%-[^\n]*", "")
	local found: { string } = {}
	for _, text in string.split(code, "\n") do
		for _, pattern in { CALLED_REQUIRE, BARE_REQUIRE } do
			for request in string.gmatch(text, pattern) do
				table.insert(found, request)
			end
		end
	end
	return found
end

local function collect(modulePath: string, order: { string }, seen: { [string]: string }, visiting: { [string]: true })
	if seen[modulePath] ~= nil then
		return
	end
	if visiting[modulePath] then
		error(("bundle: require cycle at %q"):format(modulePath), 0)
	end
	visiting[modulePath] = true

	local file = resolve(modulePath)
	if file == nil then
		error(("bundle: no module at %q"):format(modulePath), 0)
	end
	local source = fs.readFileToString(file)
	for _, request in requiresIn(source) do
		local target = targetOf(modulePath, request)
		if target == nil then
			error(
				("bundle: %s requires %q, which is neither relative nor @self. A bundled package "):format(
					modulePath,
					request
				) .. "cannot reach outside itself.",
				0
			)
		end
		collect(target, order, seen, visiting)
	end

	visiting[modulePath] = nil
	seen[modulePath] = source
	table.insert(order, modulePath)
end

local function rewrite(modulePath: string, source: string, known: { [string]: string }): string
	local called = string.gsub(source, BARE_REQUIRE, 'require("%1")')
	return (
		string.gsub(called, CALLED_REQUIRE, function(request: string): string
			local target = targetOf(modulePath, request)
			if target == nil or known[target] == nil then
				return ('require("%s")'):format(request)
			end
			return ('__compose_require("%s")'):format(target)
		end)
	)
end

local function commentStart(text: string): (number?, boolean)
	local index = string.find(text, TOKENS)
	while index ~= nil do
		local pair = string.sub(text, index, index + 1)
		if pair == "--" or pair == "[[" then
			return if pair == "--" then index else nil, pair == "[["
		end
		local quoted = string.find(text, "^[\"']", index) ~= nil
		index = string.find(text, TOKENS, if quoted then Lex.skipQuoted(text, index) else index + 1)
	end
	return nil, false
end

local function stripComments(source: string): string
	local kept: { string } = {}
	local inLongComment = false
	for _, sourceLine in string.split(source, "\n") do
		local text = sourceLine
		if inLongComment then
			local close = string.find(text, "]]", 1, true)
			if close == nil then
				continue
			end
			inLongComment = false
			text = string.sub(text, close + 2)
		end

		local at, longString = commentStart(text)
		if longString or string.match(text, "^%s*%-%-!") ~= nil then
			table.insert(kept, text)
			continue
		end
		if at ~= nil then
			local close: number? = nil
			if string.sub(text, at, at + 3) == "--[[" then
				close = string.find(text, "]]", at + 4, true)
				inLongComment = close == nil
			end
			text = string.sub(text, 1, at - 1) .. (if close ~= nil then string.sub(text, close + 2) else "")
		end
		if string.match(text, "^%s*$") == nil then
			table.insert(kept, (string.gsub(text, "%s+$", "")))
		end
	end
	return table.concat(kept, "\n")
end

local options = parse()
local order: { string } = {}
local sources: { [string]: string } = {}
for _, entry in options.entries do
	collect(entry, order, sources, {})
end

local out = { HEADER:format(options.name, table.concat(options.entries, ", "), #order) }
for _, modulePath in order do
	local body = rewrite(modulePath, sources[modulePath], sources)
	if options.strip then
		body = stripComments(body)
	end
	table.insert(out, ("-- ==== %s ===="):format(modulePath))
	table.insert(out, ('__compose_modules["%s"] = function()'):format(modulePath))
	table.insert(out, "\t" .. string.gsub(body, "\n", "\n\t"))
	table.insert(out, "end\n")
end

if #options.entries == 1 then
	table.insert(out, ('return __compose_require("%s")'):format(options.entries[1]))
else
	table.insert(out, "return {")
	for _, entry in options.entries do
		table.insert(out, ('\t["%s"] = __compose_require("%s"),'):format(entry, entry))
	end
	table.insert(out, "}")
end

local directory = directoryOf(options.out)
if directory ~= "" and not fs.exists(directory) then
	process.run { "mkdir", "-p", directory }
end
fs.writeStringToFile(options.out, table.concat(out, "\n") .. "\n")
print(("bundle: %s -> %s (%d modules)"):format(table.concat(options.entries, " + "), options.out, #order))
return nil
