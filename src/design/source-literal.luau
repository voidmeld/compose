--!strict

local Tokens = require "./tokens"
local Types = require "./types"

type Literal = Types.Literal
export type Record = { [string | number]: Literal }

local function readLiteral(cursor: Tokens.Cursor, callback: (() -> Literal)?): Literal
	local peek, accept, isKind = cursor.peek, cursor.accept, cursor.isKind
	local function take(expected: string?): Tokens.Token
		return cursor.take(expected, "The value ended early")
	end
	local function read(): Literal
		local boolean = peek() == "true" or peek() == "false"
		if callback ~= nil and isKind "name" and not boolean then
			return callback()
		end
		local token = take()
		if token.kind == "string" then
			return Tokens.unquote(token.text)
		elseif token.kind == "number" then
			return (assert(tonumber(token.text), "Invalid number"))
		elseif boolean then
			return token.text == "true"
		end
		assert(token.text == "{", `Unexpected {token.text}`)
		local result: Record = {}
		local index = 0
		while peek() ~= "}" do
			local key: string | number
			if accept "[" then
				local raw = read()
				assert(type(raw) == "string" or type(raw) == "number", "Table keys are text or numbers")
				key = raw
				take "]"
				take "="
			elseif isKind "name" and peek(1) == "=" then
				key = take().text
				take "="
			else
				index += 1
				key = index
			end
			result[key] = read()
			accept ","
		end
		take "}"
		return result
	end
	return read()
end

local function parseLiteral(code: string): Literal
	local cursor = Tokens.cursor(code)
	local value = readLiteral(cursor)
	assert(cursor.at > #cursor.tokens, "Unexpected text after the value")
	return value
end

local function text(record: Record, key: string): string
	local found = record[key]
	assert(type(found) == "string", `The design header needs text at {key}`)
	return found
end

local function optional(record: Record, key: string): string?
	return if record[key] == nil then nil else text(record, key)
end

local function optStr(record: Record, key: string): string?
	local found = record[key]
	return if type(found) == "string" then found else nil
end

local function flag(record: Record, key: string): boolean?
	return if record[key] == true then true else nil
end

local function list<T>(record: Record, key: string, read: (Record) -> T): { T }
	local found = record[key]
	local result: { T } = {}
	if found == nil then
		return result
	end
	assert(type(found) == "table", `The design header needs a list at {key}`)
	for _, entry in found do
		assert(type(entry) == "table", `The design header list {key} holds records`)
	end
	for _, entry in found do
		if type(entry) == "table" then
			table.insert(result, read(entry))
		end
	end
	return result
end

local function stringList(found: Literal?, listErr: string?, itemErr: string): { string }?
	if found == nil or (listErr == nil and type(found) ~= "table") then
		return nil
	end
	assert(type(found) == "table", listErr)
	local items: { string } = {}
	for _, entry in found do
		assert(type(entry) == "string", itemErr)
		table.insert(items, entry)
	end
	return items
end

return {
	read = readLiteral,
	parse = parseLiteral,
	text = text,
	optional = optional,
	optStr = optStr,
	flag = flag,
	list = list,
	stringList = stringList,
}
