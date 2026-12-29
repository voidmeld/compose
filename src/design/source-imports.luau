--!strict

local Tokens = require "./tokens"

type ImportGroup = { kind: "require" | "service", name: string }
type Import = { name: string, line: string, position: number }

local AFTER_IMPORT: { [string]: boolean } =
	{ [""] = true, ["local"] = true, export = true, type = true, ["return"] = true }
local STATIC_PATH = "Type imports require a static module path"

local function importGroup(line: string): ImportGroup?
	if string.sub(line, 1, 6) ~= "local " or string.find(line, "\n", 1, true) ~= nil then
		return nil
	end
	local cursor = Tokens.cursor(line)
	local tokens, peek, isKind = cursor.tokens, cursor.peek, cursor.isKind
	local name = tokens[2]
	if name == nil or name.kind ~= "name" then
		return nil
	end
	cursor.at = 3
	if peek() == ":" then
		while tokens[cursor.at] and peek() ~= "=" do
			cursor.at += 1
		end
	end
	local prefix = tokens[cursor.at + 1]
	if peek() ~= "=" or prefix == nil or prefix.kind ~= "name" then
		return nil
	end
	cursor.at += 2
	local function enclosed(open: string, close: string): boolean
		if peek() ~= open then
			return false
		end
		local depth = 0
		while tokens[cursor.at] do
			local text = cursor.take().text
			if text == open then
				depth += 1
			elseif text == close then
				depth -= 1
				if depth == 0 then
					return true
				end
			end
		end
		return false
	end
	local function arguments(): boolean
		if isKind "string" then
			cursor.at += 1
			return true
		end
		return enclosed("(", ")") or enclosed("{", "}")
	end
	local service = peek() == ":" and peek(1) == "GetService"
	local called = false
	while tokens[cursor.at] do
		if peek() == "." and isKind("name", 1) then
			cursor.at += 2
			called = false
		elseif peek() == "[" then
			if not enclosed("[", "]") then
				return nil
			end
			called = false
		elseif peek() == ":" and isKind("name", 1) then
			cursor.at += 2
			if not arguments() then
				return nil
			end
			called = true
		elseif arguments() then
			called = true
		else
			break
		end
	end
	local asserted = peek() == ":" and peek(1) == ":"
	local ended = tokens[cursor.at] == nil or (peek() == ";" and tokens[cursor.at + 1] == nil)
	if not called or not (asserted or ended) then
		return nil
	elseif prefix.text == "require" then
		return { kind = "require", name = name.text }
	end
	return if prefix.text == "game" and service then { kind = "service", name = name.text } else nil
end

local function typeImports(code: string, provided: string): { string }?
	local known: { [string]: boolean } = {}
	local supplied = Tokens.tokenize(provided)
	for index, token in supplied do
		local name, equals, call = supplied[index + 1], supplied[index + 2], supplied[index + 3]
		if token.text == "local" and name and equals and call and equals.text == "=" and call.text == "require" then
			known[name.text] = true
		end
	end
	local cursor = Tokens.cursor(code)
	local tokens, peek, accept, isKind = cursor.tokens, cursor.peek, cursor.accept, cursor.isKind
	local result: { string } = {}
	while tokens[cursor.at] do
		local start = cursor.at
		if peek() == "local" and (peek(1) == "design" or peek(1) == "_design") then
			break
		elseif peek() ~= "local" or peek(2) ~= "=" or peek(3) ~= "require" then
			cursor.at += 1
			continue
		end
		assert(isKind("name", 1), "Type imports declare a local name")
		cursor.at += 4
		if known[tokens[start + 1].text] then
			continue
		end
		local parenthesized = accept "("
		local first = assert(tokens[cursor.at], "Type imports require a module path")
		cursor.at += 1
		if first.kind ~= "string" then
			assert(parenthesized and first.kind == "name", STATIC_PATH)
			if first.text == "game" and accept ":" then
				assert(accept "GetService" and accept "(", STATIC_PATH)
				assert(isKind "string", "Type imports name a service")
				cursor.at += 1
				assert(accept ")", STATIC_PATH)
			end
			while peek() == "." or peek() == "[" do
				local bracketed = peek() == "["
				cursor.at += 1
				assert(tokens[cursor.at], "Type imports require a path segment")
				assert(isKind(if bracketed then "string" else "name"), "Type imports require static path segments")
				cursor.at += 1
				assert(not bracketed or accept "]", STATIC_PATH)
			end
		end
		assert(not parenthesized or accept ")", STATIC_PATH)
		assert(AFTER_IMPORT[peek()], STATIC_PATH)
		table.insert(result, string.sub(code, tokens[start].start, tokens[cursor.at - 1].finish))
	end
	return if #result > 0 then result else nil
end

local function orderImports(lines: { string })
	local run: { Import } = {}
	local kind: string? = nil
	local function flush(finish: number)
		table.sort(run, function(a: Import, b: Import): boolean
			return if a.name ~= b.name then a.name < b.name else a.position < b.position
		end)
		for offset, entry in run do
			lines[finish - #run + offset] = entry.line
		end
		table.clear(run)
	end
	for position, line in table.clone(lines) do
		local found = importGroup(line)
		if found == nil or found.kind ~= kind then
			flush(position - 1)
		end
		kind = if found then found.kind else nil
		if found then
			table.insert(run, { name = found.name, line = line, position = position })
		end
	end
	flush(#lines)
end

return { typeImports = typeImports, order = orderImports }
