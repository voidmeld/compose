--!strict

local Header = require "./source-header"
local Tokens = require "./tokens"
local Tree = require "./tree"
local Types = require "./types"
local Datatype = require "./datatype"
local Document = require "./document"

type Node = Types.Node
type Literal = Types.Literal
type Library = Types.Library
type Value = Types.Value
type Props = { [string]: Value }
type Record = { [string | number]: Literal }
type Cursor = Tokens.Cursor

export type ImportGroup = { kind: "require" | "service", name: string }

local unquote = Tokens.unquote
local source = {}

local INPUT_KINDS: { [string]: Types.InputKind } = { value = "value", readable = "readable", cell = "cell" }
local INPUT_TYPES: { [string]: Types.InputType } = {
	string = "string",
	number = "number",
	boolean = "boolean",
	color = "color",
	image = "image",
	vector3 = "vector3",
	list = "list",
	record = "record",
	slot = "slot",
	node = "node",
}
local OPENING: { [string]: boolean } = { ["("] = true, ["{"] = true, ["["] = true, ["<"] = true }
local CLOSING: { [string]: boolean } = { [")"] = true, ["}"] = true, ["]"] = true, [">"] = true }
local TYPE_JOINS: { [string]: boolean } = { ["."] = true, ["|"] = true, ["&"] = true, ["-"] = true }
local AFTER_IMPORT: { [string]: boolean } =
	{ [""] = true, ["local"] = true, export = true, type = true, ["return"] = true }
local SCENE_BINDINGS: { [string]: boolean } = { literal = true, input = true, item = true, node = true, token = true }
local STATIC_PATH = "Type imports require a static module path"
local CAPTURE_MESSAGE = "Node reference is not captured"
local LAYOUT_MESSAGE =
	"Layout functions use a typed readable input: compute the value in the caller and bind props.<input>"
local ITEM_MESSAGE =
	"Item bindings read the declared row parameter; use function(use) return use(current).field end and prepare computed fields in the caller"

function source.importGroup(line: string): ImportGroup?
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

function source.typeImports(code: string, provided: string): { string }?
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

local function readLiteral(cursor: Cursor, callback: (() -> Literal)?): Literal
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
			return unquote(token.text)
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

function source.parseLiteral(code: string): Literal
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

local function inputKind(name: string): Types.InputKind
	return INPUT_KINDS[name] or error(`Unknown input kind {name}`, 0)
end

local function inputType(name: string): Types.InputType
	return INPUT_TYPES[name] or error(`Unknown input type {name}`, 0)
end

local function readState(entry: Record): Types.State
	assert(entry.initial ~= nil, "State needs an initial value")
	return { id = text(entry, "id"), type = inputType(text(entry, "type")), initial = entry.initial }
end

local function readStep(step: Record): Types.SequenceStep
	return {
		delay = optStr(step, "delay"),
		duration = optStr(step, "duration"),
		easing = optStr(step, "easing"),
		state = optStr(step, "state"),
		to = step.to,
		output = optStr(step, "output"),
	}
end

local function readSequence(entry: Record): Types.Sequence
	local steps = list(entry, "steps", readStep)
	return { id = text(entry, "id"), autoplay = flag(entry, "autoplay"), steps = steps }
end

local function stateFrom(header: Record): { Types.State }?
	return if header.state == nil then nil else list(header, "state", readState)
end

local function sequencesFrom(header: Record): { Types.Sequence }?
	return if header.sequences == nil then nil else list(header, "sequences", readSequence)
end

local function readField(field: Record): Types.ItemField
	return {
		id = text(field, "id"),
		type = inputType(text(field, "type")),
		luauType = optional(field, "luauType"),
		fields = if field.fields ~= nil then list(field, "fields", readField) else nil,
		options = stringList(field.options, nil, "Item options are text"),
	}
end

local function readInput(entry: Record): Types.Input
	return {
		id = text(entry, "id"),
		kind = inputKind(text(entry, "kind")),
		luauType = optional(entry, "luauType"),
		type = inputType(text(entry, "type")),
		preview = entry.preview,
		fields = if entry.fields ~= nil then list(entry, "fields", readField) else nil,
		required = flag(entry, "required"),
		options = stringList(entry.options, "Input options are a list", "Input options are text"),
	}
end

local function readOutput(entry: Record): Types.Output
	local names = stringList(entry.args, "Output arguments are a list", "Output arguments name input types")
	local args: { Types.InputType }? = nil
	if names then
		local typed: { Types.InputType } = {}
		for index, argument in names do
			typed[index] = inputType(argument)
		end
		args = typed
	end
	return { id = text(entry, "id"), args = args, row = optStr(entry, "row") }
end

local function contractOf(header: Record): Types.Contract
	local found = header.contract
	assert(type(found) == "table", "The design header needs a contract")
	return { inputs = list(found, "inputs", readInput), outputs = list(found, "outputs", readOutput) }
end

local function sceneProps(record: Record): Props
	local fields = record.props
	assert(type(fields) == "table", "Scene nodes need props")
	local props: Props = {}
	for key, entry in fields do
		assert(type(key) == "string" and type(entry) == "table", "Invalid scene property")
		for field in entry do
			assert(type(field) == "string" and SCENE_BINDINGS[field], `Unsupported scene property binding {field}`)
		end
		props[key] = {
			literal = entry.literal,
			input = optional(entry, "input"),
			item = optional(entry, "item"),
			node = optional(entry, "node"),
			token = optional(entry, "token"),
		}
	end
	return props
end

local sceneNode: (Record) -> Node

local function sceneCase(case: Record): Types.VariantCase
	return {
		value = text(case, "value"),
		kind = text(case, "kind"),
		props = sceneProps(case),
		children = list(case, "children", sceneNode),
	}
end

function sceneNode(record: Record): Node
	local bind = record.bind
	local row = record.rowVariant
	local variant: Types.RowVariant? = nil
	if row ~= nil then
		assert(type(row) == "table", "Invalid scene row variant")
		local cases = list(row, "cases", sceneCase)
		variant = { item = text(row, "item"), cases = cases }
	end
	assert(bind == nil or type(bind) == "table", "Invalid scene binding")
	assert(record.tags == nil and record.tagBinding == nil, "Scene tags are not supported in a literal preview")
	return {
		id = text(record, "id"),
		name = text(record, "name"),
		kind = text(record, "kind"),
		props = sceneProps(record),
		children = list(record, "children", sceneNode),
		nameField = optional(record, "nameField"),
		nameInput = optional(record, "nameInput"),
		when = optional(record, "when"),
		whenIs = stringList(
			record.whenIs,
			"Scene enum conditions list text options",
			"Scene enum conditions list text options"
		),
		slot = optional(record, "slot"),
		hidden = flag(record, "hidden"),
		locked = flag(record, "locked"),
		bind = if bind
			then { from = text(bind, "from"), key = text(bind, "key"), row = optional(bind, "row") }
			else nil,
		rowVariant = variant,
	}
end

local function returnedTable(cursor: Cursor): Record
	local tokens = cursor.tokens
	local last = #tokens
	local start = last - 1
	if tokens[start] and tokens[start].text == "return" and tokens[last].kind == "name" then
		local name = tokens[last].text
		last -= 2
		while start > 1 and tokens[start].text ~= "local" do
			start -= 1
		end
		assert(tokens[start].text == "local" and tokens[start + 1].text == name, "Expected a returned scene local")
		start += 2
		if tokens[start].text == ":" then
			start += 1
			while start < last and (tokens[start].kind == "name" or tokens[start].text == ".") do
				start += 1
			end
		end
		assert(tokens[start].text == "=", "Expected a scene initializer")
	else
		while start > 1 and tokens[start].text ~= "return" do
			start -= 1
		end
		assert(tokens[start] and tokens[start].text == "return", "Expected a returned scene table")
	end
	cursor.at = start + 1
	local value = readLiteral(cursor)
	assert(cursor.at == last + 1 and type(value) == "table", "Expected a single scene literal")
	return value
end

function source.parseScene(code: string, library: Library): Types.Document
	local data = returnedTable(Tokens.cursor(code))
	assert(data.schema == "compose-design/1" and data.library == "Roblox3D", "Expected a Roblox3D design")
	local root, nextId = data.root, data.nextId
	assert(type(root) == "table" and type(nextId) == "number", "Missing scene root or nextId")
	local other = data.rootVariant
	local variant: Types.RootVariant? = nil
	if other ~= nil then
		assert(type(other) == "table", "Invalid scene root variant")
		variant = {
			input = text(other, "input"),
			value = text(other, "value"),
			kind = text(other, "kind"),
			props = sceneProps(other),
			children = if other.children ~= nil then list(other, "children", sceneNode) else nil,
		}
	end
	return Document.validate({
		schema = "compose-design/1",
		name = text(data, "name"),
		library = "Roblox3D",
		nextId = nextId,
		contract = contractOf(data),
		state = stateFrom(data),
		sequences = sequencesFrom(data),
		targets = Header.readTargets(data.targets),
		root = sceneNode(root),
		rootVariant = variant,
	}, library)
end

local function editorNodes(node: Node, path: string, visit: (Node, string) -> ())
	visit(node, path)
	local content: { [string]: string } = {}
	local function templates(value: Literal, at: string)
		if type(value) ~= "table" then
			return
		end
		local id = value["$template"]
		if type(id) == "string" and (content[id] == nil or at < content[id]) then
			content[id] = at
		end
		for key, child in value do
			templates(child, `{at}/{tostring(key)}`)
		end
	end
	for key, property in node.props do
		if property.literal ~= nil then
			templates(property.literal, tostring(key))
		end
	end
	local index = 0
	for _, child in node.children do
		local slot = content[child.id]
		if slot == nil then
			index += 1
		end
		editorNodes(child, if slot then `{path}/content/{slot}` else `{path}/{index}`, visit)
	end
	if node.rowVariant then
		for _, case in node.rowVariant.cases do
			editorNodes(Tree.caseNode(node, nil, case.props, case.children), `{path}/variant/{case.value}`, visit)
		end
	end
end
source.editorNodes = editorNodes

function source.parse(code: string, library: Library): Types.Document
	local cursor = Tokens.cursor(code)
	local peek, take, accept, seq, isKind = cursor.peek, cursor.take, cursor.accept, cursor.seq, cursor.isKind
	local function name(): string
		local token = take()
		assert(token.kind == "name", `Expected a name but found {token.text}`)
		return token.text
	end
	local function quoted(message: string): string
		local token = take()
		assert(token.kind == "string", message)
		return unquote(token.text)
	end
	local function dotted(): string
		local path = name()
		while accept "." do
			path ..= "." .. name()
		end
		return path
	end
	local function lookahead(): string
		local start = cursor.at
		local path = if isKind "name" then dotted() else ""
		cursor.at = start
		return path
	end
	local function annotation(stop: string)
		if not accept ":" then
			return
		end
		local depth = 0
		local previous = ""
		while depth > 0 or peek() ~= stop do
			local part, ahead = take().text, peek()
			local arrow = part == ">" and previous == "-"
			if OPENING[part] then
				depth += 1
			elseif CLOSING[part] and not arrow then
				depth -= 1
			end
			local joined = arrow or TYPE_JOINS[part] or TYPE_JOINS[ahead] or ahead == "<" or ahead == "?"
			if stop == "return" and depth == 0 and not joined then
				break
			end
			previous = part
		end
	end
	local function closeParameters()
		annotation ")"
		take ")"
		annotation "return"
	end
	local function rowParameter(): string
		local parameter = name()
		assert(parameter ~= "use", LAYOUT_MESSAGE)
		assert(
			parameter ~= "props" and parameter ~= "state" and parameter ~= "refs" and parameter ~= library.parameter,
			"Row parameters must not shadow Design inputs, state, references or controls"
		)
		return parameter
	end
	local currentRow = "current"
	local function inRow<T>(parameter: string, read: () -> T): T
		local outerRow = currentRow
		currentRow = parameter
		local result = read()
		currentRow = outerRow
		return result
	end
	local function takeRowField(): string
		seq(currentRow, ":", "peek", "(", ")", ".")
		return name()
	end
	local function rowAlias()
		if peek() == "local" and string.match(peek(1), "^row_[%w]+$") then
			take()
			take()
			seq("=", currentRow)
		end
	end
	local function referenceMessage()
		take ","
		local message = take()
		assert(
			message.kind == "string" and unquote(message.text) == CAPTURE_MESSAGE,
			"Node references assert their capture"
		)
		take ")"
	end
	local calls: { [string]: string } = {}
	for kindName, kind in library.kinds do
		calls[kind.call] = kindName
	end
	local rows: { [string]: Node } = {}
	local contract: Types.Contract = { inputs = {}, outputs = {} }
	local typedLiterals: { [string]: Literal } = {}
	local typedCells: { [string]: { Node } } = {}
	local namedRefs: { [string]: string } = {}
	local node: () -> Node
	local function rowRoot(): Node
		rowAlias()
		local cases: { Types.VariantCase } = {}
		local alternatives: { Node } = {}
		local item: string? = nil
		while accept "if" do
			local field = takeRowField()
			assert(item == nil or item == field, "Row variants read one enum field")
			item = field
			seq("=", "=")
			local selected = quoted "Row variants select text enum options"
			seq("then", "return")
			local alternative = node()
			table.insert(alternatives, alternative)
			table.insert(cases, {
				value = selected,
				kind = alternative.kind,
				props = alternative.props,
				children = alternative.children,
			})
			take "end"
		end
		take "return"
		local root = node()
		if item then
			for _, alternative in alternatives do
				assert(
					(root.nameInput ~= nil or root.nameField ~= nil or alternative.name == root.name)
						and alternative.nameInput == root.nameInput
						and alternative.nameField == root.nameField,
					"Row variants keep one direct root name"
				)
			end
			root.rowVariant = { item = item, cases = cases }
		end
		return root
	end
	local function rowFunction(): Node
		local parameter = rowParameter()
		closeParameters()
		local root = inRow(parameter, rowRoot)
		take "end"
		return root
	end
	local function rowNamed(rowName: string): Node
		return (assert(rows[rowName], `{rowName} is not a row function`))
	end
	local pendingCells: { Node } = {}
	local function cellMarker(cell: Node): Literal
		table.insert(pendingCells, cell)
		return { ["$template"] = cell.id }
	end
	local function plainCallback(): Literal
		if accept "props" then
			take "."
			return { ["$input"] = name() }
		elseif not accept "function" then
			local rowName = dotted()
			assert(
				peek() ~= "(",
				`{rowName} is custom code; compute it in the caller and bind props.<input> or a library token`
			)
			return cellMarker(rowNamed(rowName))
		end
		take "("
		assert(peek() ~= "use", LAYOUT_MESSAGE)
		if isKind "name" or peek() == ")" then
			local parameter = if peek() == ")" then currentRow else rowParameter()
			closeParameters()
			take "return"
			local cell = inRow(parameter, node)
			take "end"
			return cellMarker(cell)
		end
		seq("...", ")", "if", "props", ".")
		local output = name()
		seq("then", "props", ".", output, "(")
		local marker: Record = { ["$output"] = output }
		if accept(currentRow) then
			seq(":", "peek", "(", ")")
			marker["$row"] = true
		else
			take "..."
		end
		seq(")", "end", "end")
		return marker
	end
	local function plain(): Literal
		return readLiteral(cursor, plainCallback)
	end
	local function argumentText(message: string): string
		local wrapped = accept "("
		local value = plain()
		if wrapped then
			take ")"
		end
		assert(type(value) == "string", message)
		return value
	end
	local function token(): string?
		local call = library.token
		if call == nil or not isKind "name" then
			return nil
		end
		local path = lookahead()
		if string.sub(call, -1) == "." and string.sub(path, 1, #call) == call then
			dotted()
			return string.sub(path, #call + 1)
		elseif path == call then
			dotted()
			return argumentText "Token names are text"
		end
		return nil
	end
	local motion = library.motion
	local motionTokens = if motion then Tokens.tokenize(motion.call .. "(") else {}
	local function startsMotion(): boolean
		for index, part in motionTokens do
			if peek(index - 1) ~= part.text then
				return false
			end
		end
		return true
	end
	local value: () -> (Value?, Node?)
	local function chosenNode(): Value
		seq("local", "chosen", "=", "named", "[")
		local wrapped = accept "use"
		if wrapped then
			take "("
		end
		local holder = name()
		take "."
		local refSource = name()
		if wrapped then
			take ")"
		end
		assert(holder == "props" or holder == "state", "A chosen node follows an input or state")
		seq("]", "return")
		local captured = accept "assert"
		if captured then
			take "("
		end
		seq("if", "chosen", "then", "use", "(", "chosen", ")", "else", "nil")
		if captured then
			referenceMessage()
		end
		local candidates: { string } = {}
		for _, id in namedRefs do
			table.insert(candidates, id)
		end
		table.sort(candidates)
		return { nodeFrom = refSource, nodes = candidates }
	end
	local function readableInput(id: string): boolean
		for _, declared in contract.inputs do
			if declared.id == id then
				return declared.kind ~= "value"
			end
		end
		return false
	end
	local function formula(): Value
		if peek() == "local" and peek(1) == "chosen" then
			return chosenNode()
		end
		assert(accept "return", LAYOUT_MESSAGE)
		if accept "assert" then
			seq("(", "use", "(", "refs", ".")
			local target = name()
			take ")"
			referenceMessage()
			return { node = target }
		elseif peek() ~= "use" and peek() ~= "tostring" then
			local datatype = assert(value(), "A datatype formula returns a constructor")
			assert(type(datatype.literal) == "table", "A datatype formula returns components")
			return datatype
		end
		local converted = accept "tostring"
		if converted then
			take "("
		end
		seq("use", "(")
		local row = name()
		assert(row ~= "environment" or row == currentRow, LAYOUT_MESSAGE)
		if row == "props" then
			assert(not converted, ITEM_MESSAGE)
			take "."
			local input = name()
			assert(
				readableInput(input),
				"Input formulas read a declared readable or cell input; bind props.<input> directly"
			)
			take ")"
			return { input = input }
		end
		local qualifier = string.match(row, "^row_([%w]+)$")
		assert(row == currentRow or qualifier ~= nil, ITEM_MESSAGE)
		seq(")", ".")
		local field = name()
		if converted then
			take ")"
		end
		return { item = if qualifier then qualifier .. "." .. field else field }
	end
	local function eventPositions(): { [string]: number }
		local parameters: { [string]: number } = {}
		local count = 0
		while peek() ~= ")" do
			count += 1
			local parameter = name()
			assert(parameter == `event{count}`, "Action parameters use ordered event positions")
			parameters[parameter] = count
			take ":"
			local depth = 0
			repeat
				local part = take().text
				depth += if OPENING[part] then 1 elseif CLOSING[part] then -1 else 0
			until depth == 0 and (peek() == "," or peek() == ")")
			accept ","
		end
		return parameters
	end
	local function action(positions: { [string]: number }?): Value
		seq(")", "if", "props", ".")
		local id = name()
		seq("then", "props", ".", id, "(")
		local arguments: { Types.ActionArgument } = {}
		local supplied: { Literal } = {}
		local fields: { string } = {}
		local forwarded = positions == nil and accept "..."
		while not forwarded and peek() ~= ")" do
			if peek() == currentRow then
				local field = takeRowField()
				table.insert(fields, field)
				table.insert(arguments, { item = field })
			elseif positions then
				table.insert(arguments, { event = assert(positions[name()], "Unknown action event argument") })
			else
				table.insert(supplied, plain())
			end
			accept ","
		end
		seq(")", "end", "end")
		if positions then
			return { output = id, arguments = arguments }
		end
		return {
			output = id,
			args = if not forwarded and (#supplied > 0 or #fields == 0) then supplied else nil,
			fields = if #fields > 0 then fields else nil,
		}
	end
	local function functionValue(): (Value?, Node?)
		take "("
		if accept "use" then
			closeParameters()
			local result = formula()
			take "end"
			return result, nil
		elseif string.match(peek(), "^event%d+$") or (peek() == ")" and peek(1) == "if") then
			return action(eventPositions()), nil
		elseif not isKind "name" and peek() ~= ")" then
			take "..."
			return action(nil), nil
		end
		local parameter = if peek() == ")" then currentRow else rowParameter()
		closeParameters()
		local literal: Literal? = nil
		local template: Node? = inRow(parameter, function(): Node?
			rowAlias()
			if peek() ~= "if" then
				take "return"
				if peek() == "{" or isKind "string" or isKind "number" then
					literal = plain()
					return nil
				end
				return node()
			end
			return rowRoot()
		end)
		take "end"
		return if literal ~= nil then { literal = literal } else nil, template
	end
	local function component(): Types.DatatypeComponent
		local tok = token()
		if tok then
			return { token = tok }
		elseif peek() == "props" or peek() == "use" then
			local live = accept "use"
			if live then
				take "("
			end
			assert(peek() ~= "environment", LAYOUT_MESSAGE)
			seq("props", ".")
			local id = take()
			assert(id.kind == "name", "A datatype component names an input")
			if live then
				take ")"
			end
			return { input = id.text }
		end
		local number = plain()
		assert(type(number) == "number", "Datatype constructors take numeric, token or input components")
		return number
	end
	local function constructor(): Literal?
		local path = lookahead()
		local item = string.match(path, "^Enum%.[%w_]+%.([%w_]+)$")
		local datatype, constant = string.match(path, "^(Vector[23])%.(%l+)$")
		local start = cursor.at
		if item ~= nil then
			dotted()
			return item
		elseif path == "Color3.fromHex" then
			dotted()
			return "#" .. argumentText "Color3.fromHex takes text"
		elseif datatype and (constant == "one" or constant == "zero") then
			dotted()
			local components: Record = {}
			for index = 1, assert(Datatype.arity[datatype]) do
				components[index] = if constant == "one" then 1 else 0
			end
			return components
		end
		local offset, scale = path == "UDim2.fromOffset", path == "UDim2.fromScale"
		if not (offset or scale or string.match(path, "^[%w_]+%.new$")) then
			return nil
		end
		dotted()
		if not accept "(" then
			cursor.at = start
			return nil
		end
		local components: { Types.DatatypeComponent } = {}
		while peek() ~= ")" do
			table.insert(components, component())
			accept ","
		end
		take ")"
		if offset or scale then
			assert(#components == 2, `{path} takes two components`)
			local first, second = components[1], components[2]
			components = if offset then { 0, first, 0, second } else { first, 0, second, 0 }
		end
		return Datatype.literal(components)
	end
	value = function(): (Value?, Node?)
		if motion ~= nil and startsMotion() then
			dotted()
			take "("
			local moving = assert(value(), `{motion.call} moves an input, state or item`)
			take ","
			moving.motion = unquote(take().text)
			take ")"
			return moving, nil
		end
		local bare = peek()
		if isKind "name" and (peek(1) == "," or peek(1) == "}") then
			if rows[bare] ~= nil then
				take()
				return nil, rows[bare]
			elseif typedLiterals[bare] ~= nil then
				take()
				for _, cell in typedCells[bare] or {} do
					table.insert(pendingCells, cell)
				end
				return { literal = typedLiterals[bare] }, nil
			end
		end
		local qualified = peek(1) == "."
		if bare == "sequences" and qualified then
			seq("sequences", ".")
			local played = name()
			seq(".", "play")
			return { play = played }, nil
		elseif bare == "state" and qualified then
			seq("state", ".")
			return { state = name() }, nil
		elseif accept "assert" then
			seq("(", "refs", ".")
			local target = name()
			seq(":", "peek", "(", ")")
			referenceMessage()
			return { node = target }, nil
		elseif accept "refs" then
			take "."
			return { node = name() }, nil
		elseif accept "props" then
			take "."
			local input = name()
			local path: { string } = {}
			while accept "." do
				table.insert(path, name())
			end
			return { input = input, path = if #path > 0 then path else nil }, nil
		elseif accept "function" then
			return functionValue()
		end
		local literal = if qualified and isKind "name" then constructor() else nil
		if literal ~= nil then
			return { literal = literal }, nil
		end
		local tok = token()
		return if tok then { token = tok } else { literal = plain() }, nil
	end
	local nextId = 1
	local function create(kind: string, title: string): Node
		local created: Node = { id = `n{nextId}`, kind = kind, name = title, props = {}, children = {} }
		nextId += 1
		return created
	end
	local function slotNode(): Node
		local condition: string? = nil
		if accept "if" then
			seq("props", ".")
			condition = name()
			take "then"
		end
		seq("props", ".")
		local input = name()
		seq("(", ")")
		if condition then
			assert(condition == input, "Optional slot children test their own factory")
			seq("else", "nil")
		end
		local child = create("$slot", input)
		child.slot = input
		return child
	end
	local function taggedNode(): Node
		take "("
		local inner = node()
		take ","
		local binding = assert(value(), "Tags need a value")
		take ")"
		if binding.input or binding.item then
			inner.tagBinding = binding
			return inner
		end
		local tags: { string } = {}
		if type(binding.literal) == "table" then
			for _, tag in binding.literal do
				if type(tag) == "string" then
					table.insert(tags, tag)
				end
			end
		end
		inner.tags = tags
		return inner
	end
	local function namedNode(kindName: string, imported: boolean): Node
		local wrapped = accept "("
		local result: Node
		if (wrapped or imported) and accept "props" then
			take "."
			local nameInput = name()
			result = create(kindName, if accept "or" then quoted "A named node falls back to text" else kindName)
			result.nameInput = nameInput
		elseif wrapped or (imported and peek() == "tostring") then
			seq("tostring", "(")
			result = create(kindName, kindName)
			result.nameField = takeRowField()
			take ")"
		else
			return create(kindName, quoted "Every node needs a name")
		end
		if wrapped then
			take ")"
		end
		return result
	end
	local function shownNode(): Node
		take "("
		local condition: string? = nil
		local chosen: { string }? = nil
		if accept "function" then
			take "("
			local item = accept "use"
			take ")"
			if item then
				rowAlias()
			end
			take "return"
			local options: { string } = {}
			repeat
				if item then
					seq("use", "(", currentRow, ")", ".")
				else
					seq("props", ".")
				end
				local found = name()
				assert(condition == nil or condition == found, "A shown node compares one enum")
				condition = found
				seq("=", "=")
				if #options == 0 and accept "true" then
					break
				end
				table.insert(options, quoted "A shown node compares an enum with text options")
				chosen = options
			until not accept "or"
			take "end"
		else
			local holder = name()
			assert(holder == "props" or holder == "state", "A shown node reads an input or state")
			take "."
			condition = name()
		end
		seq(",", "function", "(", ")", "return")
		local shown = node()
		seq("end", ")")
		shown.when = condition
		shown.whenIs = chosen
		return shown
	end
	local function keyedNode(): (string, string, Node)
		seq("{", "from", "=")
		local from: string
		if peek() == "function" and peek(2) == ")" then
			seq("function", "(", ")", "return", "props", ".")
			from = name()
			take "end"
		else
			local listed = assert(value(), "A keyed list reads a list")
			from = assert(listed.input or listed.item, "A keyed list reads a list input or item field")
		end
		seq(",", "key", "=", "function", "(", "row")
		closeParameters()
		seq("return", "row", ".")
		local key = name()
		seq("end", ",", "render", "=")
		local row: Node
		if accept "function" then
			take "("
			row = rowFunction()
		else
			row = rowNamed(name())
		end
		accept ","
		take "}"
		return from, key, row
	end
	local captured: { [string]: string } = {}
	local sharedContent: Node? = nil
	node = function(): Node
		if peek() == "props" or peek() == "if" then
			return slotNode()
		elseif accept "rootContent" then
			seq("(", ")")
			return (assert(sharedContent, "Root content needs its shared function"))
		elseif accept "capture" then
			take "("
			local id = quoted "A captured node names its id"
			take ","
			local inner = node()
			take ")"
			captured[id] = inner.id
			return inner
		end
		local call = dotted()
		local tagCall = if library.tags then library.tags.call else nil
		if call == tagCall and peek() == "(" then
			return taggedNode()
		end
		local kindName = assert(calls[call], `{call} is not a {library.name} kind`)
		local kind = library.kinds[kindName]
		local templated = kind.children == "template"
		if kind.design then
			seq("(", library.parameter, ",", "{", kind.design.nameInput, "=")
		end
		local result = namedNode(kindName, kind.design ~= nil)
		local outerCells = pendingCells
		pendingCells = {}
		take(if kind.design then "," else "{")
		local from: string?, key: string? = nil, nil
		local rowId: string? = nil
		local function readProperty()
			local prop = name()
			take "="
			local field = kind.fields[prop]
			local lead = lookahead()
			local direct = field
				and field.type == "value"
				and not field.perRow
				and (calls[lead] ~= nil or lead == "capture" or (tagCall ~= nil and lead == tagCall))
			local property: Value?, template: Node? = nil, nil
			if direct then
				template = node()
			else
				property, template = value()
			end
			if template and field and (direct or field.type == "content") and prop ~= kind.slot then
				result.props[prop] = { literal = cellMarker(template) }
			elseif template then
				assert(
					prop == (if kind.children == "slot" then kind.slot else kind.template),
					`{prop} cannot hold a template`
				)
				if templated then
					rowId = template.id
				end
				table.insert(result.children, template)
			elseif property and templated and prop == kind.source then
				from = assert(property.input or property.item, `{prop} must read a list input or item field`)
			elseif property and templated and prop == kind.key then
				local current = property.literal
				assert(type(current) == "string", "Item keys are text")
				key = current
			elseif property then
				result.props[prop] = property
			end
		end
		while peek() ~= "}" do
			local lead = lookahead()
			if isKind "name" and peek(1) == "=" then
				readProperty()
			elseif library.show ~= nil and lead == library.show then
				dotted()
				table.insert(result.children, shownNode())
			elseif library.keyed ~= nil and lead == library.keyed then
				dotted()
				local listName, itemKey, row = keyedNode()
				from, key, rowId = listName, itemKey, row.id
				table.insert(result.children, row)
			else
				table.insert(result.children, node())
			end
			accept ","
		end
		take "}"
		if kind.design then
			take ")"
		end
		local listed = #result.children
		for _, cell in pendingCells do
			table.insert(result.children, cell)
		end
		pendingCells = outerCells
		if from then
			local field = if kind.key then kind.fields[kind.key] else nil
			local default = if field then field.default else nil
			result.bind = {
				from = from,
				key = key or (if type(default) == "string" then default else "id"),
				row = if listed > 1 then rowId else nil,
			}
		end
		return result
	end
	while not (peek() == "local" and (peek(1) == "design" or peek(1) == "_design")) do
		take()
	end
	take()
	take()
	take "="
	local header = plain()
	assert(type(header) == "table", "The design header is a table")
	contract = contractOf(header)
	while not ((peek() == "return" or peek() == "local") and peek(1) == "function") do
		take()
	end
	take()
	take "function"
	local variant: Types.RootVariant? = nil
	local alternative: Node? = nil
	while not (peek() == "return" and peek(1) ~= "node") do
		local isLocal = peek() == "local"
		if peek() == "if" and peek(1) == "props" then
			seq("if", "props", ".")
			local input = name()
			seq("=", "=")
			local selected = plain()
			assert(type(selected) == "string", "A root variant selects an enum option")
			seq("then", "return")
			local other = node()
			local found: Types.RootVariant = { input = input, value = selected, kind = other.kind, props = other.props }
			alternative, variant = other, found
			take "end"
		elseif isLocal and peek(1) == "function" and peek(2) == "rootContent" then
			seq("local", "function", "rootContent", "(", ")")
			annotation "return"
			take "return"
			sharedContent = node()
			take "end"
		elseif isLocal and peek(1) == "named" then
			while peek() ~= "=" do
				take()
			end
			seq("=", "{")
			while peek() ~= "}" do
				local chosenName = name()
				seq("=", "refs", ".")
				namedRefs[chosenName] = name()
				accept ","
			end
			take "}"
		elseif isLocal and isKind("name", 1) and peek(1) ~= "refs" and peek(2) == ":" then
			take()
			local literalName = name()
			while peek() ~= "=" do
				take()
			end
			take "="
			local outerCells = pendingCells
			pendingCells = {}
			typedLiterals[literalName] = plain()
			typedCells[literalName] = pendingCells
			pendingCells = outerCells
		elseif isLocal and peek(1) == "function" and peek(2) ~= "capture" then
			seq("local", "function")
			local rowName = name()
			take "("
			rows[rowName] = rowFunction()
		else
			take()
		end
	end
	take "return"
	local root = node()
	if alternative and variant then
		assert(
			(root.nameInput ~= nil or alternative.name == root.name)
				and alternative.nameInput == root.nameInput
				and alternative.nameField == root.nameField,
			"Root variants keep one direct root name"
		)
		if sharedContent then
			local function sharesOnly(current: Node): boolean
				local cells = Tree.cellsIn(current.props)
				local found = 0
				for _, child in current.children do
					if not cells[child.id] then
						if child ~= sharedContent then
							return false
						end
						found += 1
					end
				end
				return found == 1
			end
			assert(sharesOnly(root) and sharesOnly(alternative), "Root variants share their content")
			for _, child in alternative.children do
				if child ~= sharedContent then
					table.insert(root.children, child)
				end
			end
		else
			variant.children = alternative.children
		end
	end
	take "end"
	local alternativeProps: Props = if variant then variant.props else {}
	local alternativeChildren: { Node } = if variant and variant.children then variant.children else {}
	local alternativeRoot = Tree.caseNode(root, nil, alternativeProps, alternativeChildren)
	local function capturedId(id: string): string
		return assert(captured[id], `refs.{id} names no captured node`)
	end
	for _, tree in { root, alternativeRoot } do
		Tree.visitProps(tree, function(property: Value)
			if property.node ~= nil then
				property.node = capturedId(property.node)
			end
			local candidates = property.nodes or {}
			for index, candidate in candidates do
				candidates[index] = capturedId(candidate)
			end
		end)
	end
	local ids: { [string]: string } = {}
	nextId = 1
	local function renumber(current: Node)
		local id = `n{nextId}`
		nextId += 1
		ids[current.id] = id
		current.id = id
	end
	local function numbered(id: string): string?
		return ids[id]
	end
	Tree.visit(root, renumber)
	for _, child in alternativeChildren do
		Tree.visit(child, renumber)
	end
	Tree.rewriteIds(root, numbered)
	Tree.rewriteContent(alternativeProps, alternativeChildren, numbered)
	local editor = header.editor
	if editor ~= nil then
		assert(type(editor) == "table", "The editor header is a table")
		local function restore(current: Node, path: string)
			local flags = editor[path]
			if flags ~= nil then
				assert(type(flags) == "table", "Editor flags are a table")
				assert(flags.hidden == nil or type(flags.hidden) == "boolean", "Hidden is a boolean")
				assert(flags.locked == nil or type(flags.locked) == "boolean", "Locked is a boolean")
				if flags.name ~= nil then
					current.name = text(flags, "name")
				end
				current.hidden = flag(flags, "hidden")
				current.locked = flag(flags, "locked")
			end
		end
		editorNodes(root, "root", restore)
		if variant and variant.children then
			editorNodes(alternativeRoot, "alternative", restore)
		end
	end
	return Document.validate({
		schema = "compose-design/1",
		name = text(header, "name"),
		library = library.name,
		nextId = nextId,
		contract = contract,
		typeImports = source.typeImports(code, table.concat(library.prelude, "\n")),
		state = stateFrom(header),
		sequences = sequencesFrom(header),
		targets = Header.readTargets(header.targets),
		root = root,
		rootVariant = variant,
	}, library)
end

return source
