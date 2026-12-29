--!strict

local EmitTypes = require "./source-emit-types"
local Format = require "./source-format"
local Types = require "./types"

type Library = Types.Library

local WIDTH, block, literal, tabs = Format.WIDTH, Format.block, Format.literal, Format.tabs
local appendAll = Format.appendAll

local function props(
	lines: { string },
	value: Types.Document,
	library: Library,
	rowNames: { [string]: boolean }
): { [string]: string }
	local contract = value.contract
	local listItemTypes: { [string]: string } = {}
	if #contract.inputs == 0 and #contract.outputs == 0 then
		appendAll(lines, { "export type Props = {}", "" })
		return listItemTypes
	end
	local members: { string } = {}
	for _, input in contract.inputs do
		local fields = input.fields
		if input.type == "list" and fields and #fields > 0 then
			local name = EmitTypes.listItemName(input)
			local lead = `export type {name} = `
			listItemTypes[input.id] = name
			rowNames[name] = true
			appendAll(lines, { lead .. EmitTypes.rowType(library, fields, 0, #lead), "" })
		end
		table.insert(members, `{input.id}: {EmitTypes.fieldType(library, input)}{if input.required then "" else "?"}`)
	end
	for _, output in contract.outputs do
		table.insert(members, `{output.id}: ({EmitTypes.outputType(library, output, contract)})?`)
	end
	appendAll(lines, { "export type Props = " .. block(members, 0), "" })
	return listItemTypes
end

local function references(lines: { string }, library: Library, ids: { string }, chosenNames: { [string]: string })
	if #ids == 0 then
		return
	end
	local newCell = assert(library.newCell, `{library.name} cannot reference nodes; it names no cell constructor`)
	local cells: { string } = {}
	for index, id in ids do
		cells[index] = `{id} = {newCell}<<{library.returnType}?>>(nil)`
	end
	local lead = `\tlocal refs: \{ [string]: {library.cell}<{library.returnType}?> } = `
	local single = lead .. "{ " .. table.concat(cells, ", ") .. " }"
	table.insert(lines, if #single + 3 <= WIDTH then single else lead .. block(cells, 1))
	table.insert(lines, `\tlocal function capture(id: string, node: {library.returnType}): {library.returnType}`)
	appendAll(lines, { "\t\trefs[id]:set(node)", "\t\treturn node", "\tend" })
	local entries: { string } = {}
	for name, id in chosenNames do
		table.insert(entries, `{name} = refs.{id}`)
	end
	table.sort(entries)
	if #entries > 0 then
		local named = `\tlocal named: \{ [string]: {library.readable}<{library.returnType}?> } = `
		table.insert(lines, named .. "{ " .. table.concat(entries, ", ") .. " }")
	end
end

local function stepSource(sequencing: Types.Sequencing, step: Types.SequenceStep): string
	local parts: { string } = {}
	for _, pair in { { "delay", step.delay }, { "duration", step.duration }, { "easing", step.easing } } do
		local tok = pair[2]
		if tok ~= nil then
			parts[#parts + 1] = `{pair[1]} = {literal(tok)}`
		end
	end
	local target, to = step.state, step.to
	local sets = target ~= nil and to ~= nil and type(to) ~= "number"
	if target ~= nil and to ~= nil then
		parts[#parts + 1] = if sets
			then `onStart = function()\n{tabs(6)}state.{target}:set({literal(to)})\n{tabs(5)}end`
			else `sample = {sequencing.toward}(state.{target}, {literal(to)})`
	end
	if step.output ~= nil then
		parts[#parts + 1] = `onEnd = props.{step.output}`
	end
	local single = "{ " .. table.concat(parts, ", ") .. " }"
	return if sets or #single + 17 > WIDTH then block(parts, 4) else single
end

local function sequences(library: Library, declared: { Types.Sequence }): ({ string }, boolean)
	local lines: { string } = {}
	local setsState = false
	if #declared == 0 then
		return lines, setsState
	end
	local sequencing = assert(library.sequence, `{library.name} cannot play sequences`)
	local entries: { string } = {}
	local autoplay: { string } = {}
	for index, sequence in declared do
		local steps: { string } = {}
		for at, step in sequence.steps do
			steps[at] = stepSource(sequencing, step)
			setsState = setsState or (step.state ~= nil and step.to ~= nil)
		end
		entries[index] = `{sequence.id} = {sequencing.call} {block({ "steps = " .. block(steps, 3) }, 2)}`
		if sequence.autoplay then
			table.insert(autoplay, `\tsequences.{sequence.id}.play()`)
		end
	end
	table.insert(lines, "\tlocal sequences = " .. block(entries, 1))
	appendAll(lines, autoplay)
	return lines, setsState
end

local function states(library: Library, state: { Types.State }): string
	local newCell = assert(library.newCell, `{library.name} cannot hold state; it names no cell constructor`)
	local cells: { string } = {}
	for index, entry in state do
		local initial = entry.initial
		local bare = type(initial) == "string" or type(initial) == "table"
		cells[index] = `{entry.id} = {newCell}` .. (if bare then " " .. literal(initial) else `({literal(initial)})`)
	end
	return "\tlocal state = { " .. table.concat(cells, ", ") .. " }"
end

return { props = props, references = references, sequences = sequences, states = states }
