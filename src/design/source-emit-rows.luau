--!strict

local Document = require "./document"
local EmitTypes = require "./source-emit-types"
local Format = require "./source-format"
local Types = require "./types"

type Node = Types.Node
type Fields = { Types.ItemField }

local returning, rowType, scalar = Format.returning, EmitTypes.rowType, EmitTypes.scalar

local function create(
	value: Types.Document,
	library: Types.Library,
	rowNames: { [string]: boolean },
	listItemTypes: { [string]: string }
)
	local rowTypeLines: { string } = {}
	local rowItemTypes: { [string]: string } = {}
	local function rowBase(template: Node): string
		local rootName = string.gsub(template.name, "[^%w_]", "")
		if not string.match(rootName, "^%u") then
			return "Row" .. rootName
		end
		return if string.match(rootName, "Row$") then rootName else rootName .. "Row"
	end
	local function unique(rootName: string): string
		local name = rootName
		local suffix = 1
		while rowNames[name] do
			suffix += 1
			name = rootName .. tostring(suffix)
		end
		rowNames[name] = true
		return name
	end
	local scopes: { Fields } = {}
	local function scoped<T>(fields: Fields?, write: () -> T): T
		local opened: Fields = fields or {}
		table.insert(scopes, opened)
		local written = write()
		table.remove(scopes)
		return written
	end
	local function scope(): Fields
		return scopes[#scopes] or {}
	end
	local function fieldsOf(from: string): Fields?
		local declared = Document.input(value, from)
		if declared ~= nil then
			return declared.fields
		end
		local selected = string.match(from, "^[%w]+%.([%w_]+)$") or from
		for _, field in scope() do
			if field.id == selected then
				return field.fields
			end
		end
		return nil
	end
	local function sourceOf(from: string, depth: number): string
		if Document.input(value, from) ~= nil then
			return `props.{from}`
		end
		local qualifier, selected = string.match(from, "^([%w]+)%.([%w_]+)$")
		return returning("use", if qualifier then `use(row_{qualifier}).{selected}` else `use(current).{from}`, depth)
	end
	local function itemType(template: Node, from: string?, provided: Fields?): string?
		local known = rowItemTypes[template.id] or (if from then listItemTypes[from] else nil)
		if known ~= nil then
			rowItemTypes[template.id] = known
			return known
		end
		local found: Fields? = if provided ~= nil then provided elseif from then fieldsOf(from) else nil
		if found == nil or #found == 0 then
			return nil
		end
		local name = unique(if provided then "RepeatedItem" else rowBase(template) .. "Item")
		rowItemTypes[template.id] = name
		if from then
			listItemTypes[from] = name
		end
		local lead = `type {name} = `
		rowTypeLines[#rowTypeLines + 1] = lead .. rowType(library, found, 0, #lead)
		return name
	end
	local function rowParameter(template: Node, from: string?, provided: Fields?): string
		local typed = itemType(template, from, provided)
		return if typed then `current: {library.rowReadable or library.readable}<{typed}>` else "current"
	end
	local function keyTypeOf(from: string, key: string, fallback: string): string
		for _, field in fieldsOf(from) or {} do
			if field.id == key then
				return scalar(library, field.type)
			end
		end
		return fallback
	end
	local function keyFunction(template: Node, bind: Types.Bind, depth: number): string
		local typed = itemType(template, bind.from)
		if typed == nil then
			return returning("row", "row." .. bind.key, depth)
		end
		return returning(`row: {typed}`, "row." .. bind.key, depth, keyTypeOf(bind.from, bind.key, "string"))
	end
	return {
		typeLines = rowTypeLines,
		rowBase = rowBase,
		unique = unique,
		scoped = scoped,
		scope = scope,
		fieldsOf = fieldsOf,
		sourceOf = sourceOf,
		itemType = itemType,
		rowParameter = rowParameter,
		keyTypeOf = keyTypeOf,
		keyFunction = keyFunction,
	}
end

export type Rows = typeof(create(...))

return create
