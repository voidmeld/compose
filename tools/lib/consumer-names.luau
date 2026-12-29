--!strict

local Syntax = require "./consumer-syntax"

local escapePattern, matching, spans = Syntax.escapePattern, Syntax.matching, Syntax.spans

export type Names = { [string]: true }

local LOCAL_ALIAS = "local%s+([%w_]+)%s*=%s*"

local function normalizedPath(argument: string): string
	local dotted = string.gsub(string.lower(argument), "%[%s*['\"]([%w_%-]+)['\"]%s*%]", ".%1")
	return (string.gsub(dotted, "%s+", ""))
end

local function requiredPaths(
	contents: string,
	masked: string,
	pattern: string
): { { at: number, name: string, path: string } }
	local found = {}
	local closed = 0
	for start, open, name in spans(masked, pattern) do
		if start <= closed then
			continue
		end
		local close = matching(masked, open, "(", ")")
		if close == nil then
			break
		end
		if name ~= "" then
			closed = close
		end
		table.insert(
			found,
			{ at = start, name = name, path = normalizedPath(string.sub(contents, open + 1, close - 1)) }
		)
	end
	return found
end

local function coreAliases(contents: string, masked: string): Names
	local aliases: Names = { Compose = true }
	for _, import in requiredPaths(contents, masked, LOCAL_ALIAS .. "require%s*%(") do
		if string.find(import.path, "compose.core", 1, true) ~= nil then
			aliases[import.name] = true
		end
	end
	return aliases
end

local function collect(masked: string, pattern: string, into: Names, prefix: string?)
	for _, _, name in spans(masked, pattern) do
		into[(prefix or "") .. name] = true
	end
end

local function memberAliases(masked: string, modules: Names, member: string): Names
	local aliases: Names = {}
	for module in modules do
		collect(masked, LOCAL_ALIAS .. escapePattern(module) .. "%." .. member .. "%f[^%w_]", aliases)
	end
	return aliases
end

local function constructorNames(source: string): Names
	local constructors: Names = {}
	local creates: Names = { create = true }
	collect(source, LOCAL_ALIAS .. "[%w_.]+%.create%f[^%w_]", creates)
	for create in creates do
		collect(source, LOCAL_ALIAS .. escapePattern(create) .. "%s*['\"]", constructors)
		collect(source, LOCAL_ALIAS .. escapePattern(create) .. "%s*%(%s*['\"]", constructors)
	end
	for owner, class in string.gmatch(source, "([%w_.]+)%.constructors%.([%a_][%w_]*)") do
		constructors[`{owner}.constructors.{class}`] = true
	end
	local namespaces: Names = { Host = true }
	collect(source, LOCAL_ALIAS .. "[%w_.]+%.constructors%f[^%w_]", namespaces)
	for namespace in namespaces do
		collect(source, "%f[%w_]" .. escapePattern(namespace) .. "%.([%a_][%w_]*)", constructors, namespace .. ".")
	end
	local cached: Names = {}
	for constructor in constructors do
		for _, stop, alias in spans(source, LOCAL_ALIAS .. escapePattern(constructor) .. "%f[^%w_]") do
			local lineEnd = string.find(source, "\n", stop + 1, true) or #source + 1
			if string.find(string.sub(source, stop + 1, lineEnd - 1), "^%s*;?%s*$") ~= nil then
				cached[alias] = true
			end
		end
	end
	for alias in cached do
		constructors[alias] = true
	end
	return constructors
end

return {
	LOCAL_ALIAS = LOCAL_ALIAS,
	requiredPaths = requiredPaths,
	coreAliases = coreAliases,
	collect = collect,
	memberAliases = memberAliases,
	constructorNames = constructorNames,
}
