--!strict

local Types = require "./types"

type Literal = Types.Literal
type Record = { [string | number]: Literal }

local WIDTH = 120

local function before(a: string | number, b: string | number): boolean
	if type(a) == "number" and type(b) == "number" then
		return a < b
	elseif type(a) == "string" and type(b) == "string" then
		return a < b
	end
	return type(a) == "number"
end

local function keysOf(value: Record): { string | number }
	local keys: { string | number } = {}
	for key in value do
		table.insert(keys, key)
	end
	table.sort(keys, before)
	return keys
end

local function prefix(key: string | number, index: number): string
	if key == index then
		return ""
	elseif type(key) == "string" and string.match(key, "^[%a_][%w_]*$") then
		return key .. " = "
	end
	local text = if type(key) == "string" then string.format("%q", key) else tostring(key)
	return "[" .. text .. "] = "
end

local function literal(value: Literal): string
	if type(value) == "string" then
		return string.format("%q", value)
	elseif type(value) == "number" or type(value) == "boolean" then
		return tostring(value)
	end
	local keys = keysOf(value)
	if #keys == 0 then
		return "{}"
	end
	local pieces: { string } = {}
	for index, key in keys do
		pieces[index] = prefix(key, index) .. literal(value[key])
	end
	return "{ " .. table.concat(pieces, ", ") .. " }"
end

local function tabs(depth: number): string
	return string.rep("\t", depth)
end

local function block(fields: { string }, depth: number): string
	local lines = { "{" }
	for _, field in fields do
		lines[#lines + 1] = `{tabs(depth + 1)}{field},`
	end
	lines[#lines + 1] = tabs(depth) .. "}"
	return table.concat(lines, "\n")
end

local function returning(params: string, body: string, depth: number, returnType: string?): string
	local annotated = if returnType then `: {returnType}` else ""
	return `function({params}){annotated}\n{tabs(depth + 1)}return {body}\n{tabs(depth)}end`
end

local function layoutHeader(header: Literal): string
	local function lay(current: Literal, depth: number, used: number): string
		local single = literal(current)
		if type(current) ~= "table" or single == "{}" or used + #single <= WIDTH then
			return single
		end
		local fields: { string } = {}
		for index, key in keysOf(current) do
			local lead = prefix(key, index)
			fields[index] = lead .. lay(current[key], depth + 1, (depth + 1) * 4 + #lead + 1)
		end
		return block(fields, depth)
	end
	return lay(header, 0, 16)
end

local function appendAll(dst: { string }, src: { string }?)
	for _, line in src or {} do
		dst[#dst + 1] = line
	end
end

return {
	WIDTH = WIDTH,
	keysOf = keysOf,
	prefix = prefix,
	literal = literal,
	tabs = tabs,
	block = block,
	returning = returning,
	layout = layoutHeader,
	appendAll = appendAll,
}
