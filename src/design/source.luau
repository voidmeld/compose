--!strict

local Document = require "./document"
local Format = require "./source-format"
local Header = require "./source-header"
local Imports = require "./source-imports"
local Literals = require "./source-literal"
local Setup = require "./source-emit-setup"
local Tree = require "./tree"
local Types = require "./types"
local Values = require "./source-emit-value"
local createRows = require "./source-emit-rows"
local emitter = require "./source-emit-node"
local parse = require "./source-read"
local parseScene = require "./source-read-scene"

type Node = Types.Node

export type EmitOptions = Types.EmitOptions

local literal, appendAll = Format.literal, Format.appendAll

local function emitSource(value: Types.Document, library: Types.Library, options: EmitOptions?): string
	local settings: EmitOptions = options or {}
	local exported, controls, propsType = settings.name, settings.controls, settings.propsType
	if exported ~= nil then
		assert(string.match(exported, "^[%a_][%w_]*$") ~= nil, "A component name is a Luau identifier")
	end
	Document.validate(value, library)
	local contract = value.contract
	local lines: { string } = { "--!strict", "" }
	local function add(line: string)
		lines[#lines + 1] = line
	end
	appendAll(lines, library.prelude)
	appendAll(lines, settings.prelude)
	appendAll(lines, Imports.typeImports(table.concat(value.typeImports or {}, "\n"), table.concat(lines, "\n")))
	if controls ~= nil and not settings.localControls then
		add(controls)
	end
	Imports.order(lines)
	if #lines > 2 then
		add ""
	end
	local rowNames: { [string]: boolean } =
		{ props = true, state = true, refs = true, capture = true, rootContent = true }
	rowNames[library.parameter] = true
	for _, kind in library.kinds do
		local lead = string.match(kind.call, "^([%w_]+)")
		if lead then
			rowNames[lead] = true
		end
	end
	local listItemTypes = if propsType == nil then Setup.props(lines, value, library, rowNames) else {}
	local rowTypesAt = #lines + 1
	local header: { [string | number]: Types.Literal } = { name = value.name, contract = Header.contract(contract) }
	header.editor = Header.editor(value)
	local variant = value.rootVariant
	local state, sequences, targets = value.state or {}, value.sequences or {}, value.targets or {}
	header.state = if #state > 0 then Header.state(state) else nil
	header.sequences = if #sequences > 0 then Header.sequences(sequences) else nil
	header.targets = if #targets > 0 then Header.targets(targets) else nil
	appendAll(lines, { "local _design = " .. Format.layout(header), "" })
	local referenced: { [string]: boolean } = {}
	local referencedIds: { string } = {}
	local chosenNames: { [string]: string } = {}
	local nodeNames: { [string]: string } = {}
	local function markRef(id: string, byName: boolean)
		if byName then
			chosenNames[nodeNames[id]] = id
		end
		if not referenced[id] then
			referenced[id] = true
			referencedIds[#referencedIds + 1] = id
		end
	end
	Tree.references(value.root, markRef, nodeNames)
	local alternative: Node? = nil
	local base = value.root
	local sharedContent: Node? = nil
	if variant then
		local made = Tree.caseNode(value.root, variant.kind, variant.props, variant.children or value.root.children)
		if variant.children == nil then
			base = table.clone(value.root)
			local own, other = Tree.cellsIn(value.root.props), Tree.cellsIn(variant.props)
			base.children, sharedContent = Tree.content(value.root.children, own, other)
			made.children = Tree.content(value.root.children, other, own)
		end
		alternative = made
		Tree.references(made, markRef, nodeNames)
	end
	table.sort(referencedIds)
	local rows = createRows(value, library, rowNames, listItemTypes)
	local writer: Values.Writer = {
		value = value,
		library = library,
		rowFunctions = settings.rowFunctions,
		rows = rows,
		referenced = referenced,
		hoisted = {},
		lateHoisted = {},
		rowDefinitions = {},
		sharedContent = sharedContent,
	}
	local emitNode = emitter(writer)
	local parameters = if controls ~= nil then "" else `{library.parameter}: {library.parameterType}, `
	local signature = `({parameters}props: {propsType or "Props"}): {library.returnType}`
	add(if exported then `local function {exported}{signature}` else `return function{signature}`)
	if controls ~= nil and settings.localControls then
		add("\t" .. controls)
	end
	local contentSource: string? = nil
	if variant and variant.children == nil then
		local content = assert(writer.sharedContent, "Root variants share one content node")
		writer.sharedContent = nil
		contentSource = emitNode(content, 2)
		writer.sharedContent = content
	end
	local rootSource = emitNode(base, 1)
	local alternativeSource = if alternative then emitNode(alternative, 2) else nil
	for index, line in rows.typeLines do
		table.insert(lines, rowTypesAt + 2 * index - 2, line)
		table.insert(lines, rowTypesAt + 2 * index - 1, "")
	end
	appendAll(lines, writer.hoisted)
	local readsState = false
	for _, group in
		{ { rootSource, contentSource or "", alternativeSource or "" }, writer.lateHoisted, writer.rowDefinitions }
	do
		for _, definition in group do
			readsState = readsState or string.find(definition, "state.", 1, true) ~= nil
		end
	end
	Setup.references(lines, library, referencedIds, chosenNames)
	local sequenceLines, setsState = Setup.sequences(library, sequences)
	if #state > 0 and (readsState or setsState) then
		add(Setup.states(library, state))
	end
	appendAll(lines, sequenceLines)
	appendAll(lines, writer.rowDefinitions)
	appendAll(lines, writer.lateHoisted)
	if variant and alternativeSource then
		if contentSource then
			add(`\tlocal function rootContent(): {library.returnType}\n\t\treturn {contentSource}\n\tend`)
		end
		add(`\tif props.{variant.input} == {literal(variant.value)} then\n\t\treturn {alternativeSource}\n\tend`)
	end
	appendAll(lines, { `\treturn {rootSource}`, "end" })
	if exported then
		appendAll(lines, { "", `return {exported}` })
	end
	add ""
	return table.concat(lines, "\n")
end

return {
	parse = parse,
	parseScene = parseScene,
	parseLiteral = Literals.parse,
	literal = literal,
	layout = Format.layout,
	emit = emitSource,
}
