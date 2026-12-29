--!strict

local Format = require "./source-format"
local Types = require "./types"

type Library = Types.Library
type Fields = { Types.ItemField }

local WIDTH, block, literal = Format.WIDTH, Format.block, Format.literal
local SCALARS: { [string]: string } = {
	number = "number",
	boolean = "boolean",
	vector3 = "{ number }",
	list = "{ { [string]: unknown } }",
	record = "{ [string]: unknown }",
}

local function scalar(library: Library, kind: string): string
	if kind == "slot" then
		return `() -> {library.returnType}`
	elseif kind == "node" then
		return library.returnType
	end
	return SCALARS[kind] or "string"
end

local function enumType(options: { string }?): string?
	if options == nil then
		return nil
	end
	local choices: { string } = {}
	for index, option in options do
		choices[index] = literal(option)
	end
	return table.concat(choices, " | ")
end

local function rowType(library: Library, fields: Fields, depth: number?, used: number?): string
	local function shapeOf(field: Types.ItemField, level: number?): string
		local shape: string? = enumType(field.options) or field.luauType
		local nested = field.fields
		if shape == nil and nested ~= nil and #nested > 0 then
			local child = if level ~= nil
				then rowType(
					library,
					nested,
					level + 1,
					(level + 1) * 4 + #field.id + 3 + (if field.type == "list" then 2 else 0)
				)
				else rowType(library, nested, nil, 0)
			shape = if field.type == "list" then "{ " .. child .. " }" else child
		end
		return shape or scalar(library, field.type)
	end
	local pieces: { string } = {}
	for index, field in fields do
		pieces[index] = `{field.id}: {shapeOf(field, nil)}`
	end
	local single = "{ " .. table.concat(pieces, ", ") .. " }"
	if depth == nil or (used or 0) + #single <= WIDTH then
		return single
	end
	for index, field in fields do
		pieces[index] = `{field.id}: {shapeOf(field, depth)}`
	end
	return block(pieces, depth)
end

local function listItemName(input: Types.Input): string
	return string.upper(string.sub(input.id, 1, 1)) .. string.sub(input.id, 2) .. "Item"
end

local function baseType(library: Library, input: Types.Input): string
	if input.type == "slot" then
		return `() -> {input.luauType or library.returnType}`
	end
	local choices = enumType(input.options)
	if choices ~= nil then
		return choices
	end
	if input.luauType ~= nil then
		return input.luauType
	end
	local fields = input.fields
	if fields and #fields > 0 then
		if input.type == "list" then
			return "{ " .. listItemName(input) .. " }"
		elseif input.type == "record" then
			return rowType(library, fields, 0)
		end
	end
	return scalar(library, input.type)
end

local function outputType(library: Library, output: Types.Output, contract: Types.Contract): string
	local row = output.row
	if row ~= nil then
		for _, input in contract.inputs do
			if input.id == row then
				return `({listItemName(input)}) -> ()`
			end
		end
	end
	local args = output.args
	if args == nil then
		return "(...unknown) -> ()"
	end
	local pieces: { string } = {}
	for index, argument in args do
		pieces[index] = scalar(library, argument)
	end
	return "(" .. table.concat(pieces, ", ") .. ") -> ()"
end

local function fieldType(library: Library, input: Types.Input): string
	local shape = baseType(library, input)
	if input.kind == "readable" then
		return `{library.readable}<{shape}>`
	elseif input.kind == "cell" then
		return `{library.cell}<{shape}>`
	end
	return if input.type == "slot" and not input.required then `({shape})` else shape
end

return {
	scalar = scalar,
	rowType = rowType,
	listItemName = listItemName,
	outputType = outputType,
	fieldType = fieldType,
}
