--!strict

export type Fields = {
	read set: string?,
	read entryId: string?,
	read key: string?,
	read index: number?,
	read expected: string?,
	read actual: string?,
	read contract: string?,
	read fix: string?,
	read detail: string?,
}

local FIELD_ORDER = { "set", "entryId", "key", "index", "expected", "actual", "contract", "fix", "detail" }

export type RojoValue = string | number | boolean | { number } | { [string]: RojoValue }

local function format(code: string, summary: string, fields: Fields?): string
	local lines = { ("Authoring[%s]: %s"):format(code, summary) }
	local supplied: { [string]: unknown } = {}
	for name, value in fields or {} do
		supplied[name] = value
	end
	for _, name in FIELD_ORDER do
		if supplied[name] ~= nil then
			table.insert(lines, ("  %s: %s"):format(name, tostring(supplied[name])))
		end
	end
	return table.concat(lines, "\n")
end

local function raise<Code, R...>(code: Code & string, summary: string, fields: Fields?): R...
	error(format(code, summary, fields), 0)
end

local function need<R...>(
	code: string,
	summary: string,
	expected: string?,
	actual: string?,
	key: string?,
	index: number?
): R...
	return raise(code, summary, { key = key, index = index, expected = expected, actual = actual })
end

local function reporter(prefix: string)
	local namespace = prefix .. "/"
	return function(code: string, summary: string, fields: Fields): never
		return raise(namespace .. code, summary, fields)
	end
end

local function describe(value: unknown): string
	if type(value) == "string" then
		return string.format("%q", value)
	end
	local kind = type(value)
	return if kind == "number" or kind == "boolean" then tostring(value) else "<" .. kind .. ">"
end

local function isFinite(value: unknown): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function isScalar(value: unknown): boolean
	return type(value) == "string" or type(value) == "boolean" or isFinite(value)
end

local function renderScalar(value: string | number | boolean): string
	if type(value) == "string" then
		return string.format("%q", value)
	end
	return if type(value) == "number" then ("%.17g"):format(value) else tostring(value)
end

local function fields(value: unknown): { [unknown]: unknown }?
	if type(value) ~= "table" then
		return nil
	end
	local result: { [unknown]: unknown } = {}
	for key, item in value do
		result[key] = item
	end
	return result
end

local function indexById<T>(
	entries: { T },
	idOf: (T) -> string,
	onDuplicate: (string) -> never
): ({ string }, { [string]: T })
	local ids: { string } = {}
	local byId: { [string]: T } = {}
	for _, entry in entries do
		local id = idOf(entry)
		if byId[id] ~= nil then
			onDuplicate(id)
		end
		byId[id] = entry
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids, byId
end

local function isList(value: { [unknown]: unknown }): boolean
	local count = 0
	for _ in value do
		count += 1
	end
	return count == #value
end

local function isFiniteNumberArray(value: unknown): boolean
	if type(value) ~= "table" then
		return false
	end
	local count = 0
	for key, element in value do
		if type(key) ~= "number" or key ~= math.floor(key) or key < 1 or not isFinite(element) then
			return false
		end
		count += 1
	end
	return count == #value
end

local function isRojoValue(value: unknown): boolean
	if isScalar(value) then
		return true
	end
	if type(value) ~= "table" then
		return false
	end
	if isFiniteNumberArray(value) then
		return true
	end
	local count = 0
	for key, item in value do
		count += 1
		if count > 1 or type(key) ~= "string" or not isRojoValue(item) then
			return false
		end
	end
	return count == 1
end

local function copyRojoValue(value: RojoValue): RojoValue
	if type(value) ~= "table" then
		return value
	end
	local array: { number }? = nil
	local object: { [string]: RojoValue }? = nil
	for key, element in value do
		if type(key) == "number" then
			assert(type(element) == "number")
			local target: { number } = array or {}
			array = target
			target[key] = element
		else
			local target: { [string]: RojoValue } = object or {}
			object = target
			target[key] = copyRojoValue(element)
		end
	end
	return array or object or {}
end

return {
	reporter = reporter,
	raise = raise,
	need = need,
	format = format,
	describe = describe,
	fields = fields,
	indexById = indexById,
	isFinite = isFinite,
	isList = isList,
	isScalar = isScalar,
	renderScalar = renderScalar,
	isRojoValue = isRojoValue,
	copyRojoValue = copyRojoValue,
}
