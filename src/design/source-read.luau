--!strict

local Types = require "./types"
local Datatype = require "./datatype"
local Document = require "./document"

type Node = Types.Node
type Literal = Types.Literal
type Library = Types.Library
type Value = Types.Value
type Record = { [string | number]: Literal }
type TokenKind = "name" | "string" | "number" | "symbol"
type Token = { kind: TokenKind, text: string, start: number, finish: number }

export type ImportGroup = { kind: "require" | "service", name: string }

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

local function tokenize(code: string): { Token }
	local tokens: { Token } = {}
	local at = 1
	local function push(kind: TokenKind, text: string, finish: number)
		tokens[#tokens + 1] = { kind = kind, text = text, start = at, finish = finish }
		at = finish + 1
	end
	while at <= #code do
		local ch = string.sub(code, at, at)
		local _, space = string.find(code, "^%s+", at)
		if space then
			at = space + 1
		elseif string.sub(code, at, at + 1) == "--" then
			local stop = string.find(code, "\n", at, true)
			at = if stop then stop + 1 else #code + 1
		elseif ch == '"' then
			local stop = at + 1
			while stop <= #code and string.sub(code, stop, stop) ~= '"' do
				stop += if string.sub(code, stop, stop) == "\\" then 2 else 1
			end
			push("string", string.sub(code, at, stop), stop)
		elseif string.match(ch, "[%a_]") then
			local word = assert(string.match(code, "^[%w_]+", at))
			push("name", word, at + #word - 1)
		elseif string.match(code, "^%-?%d", at) then
			local num = string.match(code, "^%-?%d+%.?%d*[eE][%+%-]?%d+", at)
				or assert(string.match(code, "^%-?%d+%.?%d*", at))
			push("number", num, at + #num - 1)
		elseif string.sub(code, at, at + 2) == "..." then
			push("symbol", "...", at + 2)
		else
			push("symbol", ch, at)
		end
	end
	return tokens
end

local function unquote(text: string): string
	return (
		string.gsub(string.sub(text, 2, -2), "\\(.)", function(escaped: string): string
			return if escaped == "n" then "\n" elseif escaped == "t" then "\t" else escaped
		end)
	)
end

local function caseNode(base: Node, props: { [string]: Value }, children: { Node }): Node
	local wrapper = table.clone(base)
	wrapper.rowVariant = nil
	wrapper.props, wrapper.children = props, children
	return wrapper
end

function source.importGroup(line: string): ImportGroup?
	if string.sub(line, 1, 6) ~= "local " or string.find(line, "\n", 1, true) ~= nil then
		return nil
	end
	local tokens = tokenize(line)
	local name = tokens[2]
	if name == nil or name.kind ~= "name" then
		return nil
	end
	local at = 3
	local function peek(offset: number?): string
		local token = tokens[at + (offset or 0)]
		return if token then token.text else ""
	end
	local function named(offset: number): boolean
		local token = tokens[at + offset]
		return token ~= nil and token.kind == "name"
	end
	if peek() == ":" then
		while tokens[at] and peek() ~= "=" do
			at += 1
		end
	end
	local prefix = tokens[at + 1]
	if peek() ~= "=" or prefix == nil or prefix.kind ~= "name" then
		return nil
	end
	at += 2
	local function enclosed(open: string, close: string): boolean
		local depth = 0
		while tokens[at] do
			local text = peek()
			at += 1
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
		local token = tokens[at]
		if token and token.kind == "string" then
			at += 1
			return true
		end
		return (peek() == "(" and enclosed("(", ")")) or (peek() == "{" and enclosed("{", "}"))
	end
	local service = peek() == ":" and peek(1) == "GetService"
	local called = false
	while tokens[at] do
		if peek() == "." and named(1) then
			at += 2
			called = false
		elseif peek() == "[" then
			if not enclosed("[", "]") then
				return nil
			end
			called = false
		elseif peek() == ":" and named(1) then
			at += 2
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
	if tokens[at] and not asserted and not (peek() == ";" and tokens[at + 1] == nil) then
		return nil
	end
	if called and prefix.text == "require" then
		return { kind = "require", name = name.text }
	elseif called and prefix.text == "game" and service then
		return { kind = "service", name = name.text }
	end
	return nil
end

function source.typeImports(code: string, provided: string): { string }?
	local known: { [string]: boolean } = {}
	local supplied = tokenize(provided)
	for index, token in supplied do
		local name, equals, call = supplied[index + 1], supplied[index + 2], supplied[index + 3]
		if token.text == "local" and name and equals and call and equals.text == "=" and call.text == "require" then
			known[name.text] = true
		end
	end
	local tokens = tokenize(code)
	local result: { string } = {}
	local at = 1
	local function peek(offset: number?): string
		local token = tokens[at + (offset or 0)]
		return if token then token.text else ""
	end
	local function take(expected: string)
		assert(peek() == expected, "Type imports require a static module path")
		at += 1
	end
	while tokens[at] do
		if peek() == "local" and (peek(1) == "design" or peek(1) == "_design") then
			break
		end
		if peek() ~= "local" or peek(2) ~= "=" or peek(3) ~= "require" then
			at += 1
			continue
		end
		local start = at
		local imported = tokens[at + 1]
		assert(imported.kind == "name", "Type imports declare a local name")
		at += 4
		if known[imported.text] then
			continue
		end
		local parenthesized = peek() == "("
		if parenthesized then
			at += 1
		end
		local first = assert(tokens[at], "Type imports require a module path")
		at += 1
		if first.kind ~= "string" then
			assert(parenthesized and first.kind == "name", "Type imports require a static module path")
			if first.text == "game" and peek() == ":" then
				take ":"
				take "GetService"
				take "("
				assert(tokens[at] and tokens[at].kind == "string", "Type imports name a service")
				at += 1
				take ")"
			end
			while peek() == "." or peek() == "[" do
				local bracketed = peek() == "["
				at += 1
				local segment = assert(tokens[at], "Type imports require a path segment")
				assert(
					segment.kind == (if bracketed then "string" else "name"),
					"Type imports require static path segments"
				)
				at += 1
				if bracketed then
					take "]"
				end
			end
		end
		if parenthesized then
			take ")"
		end
		local nextTok = peek()
		assert(
			nextTok == "" or nextTok == "local" or nextTok == "export" or nextTok == "type" or nextTok == "return",
			"Type imports require a static module path"
		)
		table.insert(result, string.sub(code, tokens[start].start, tokens[at - 1].finish))
	end
	return if #result > 0 then result else nil
end

local function readLiteral(
	tokens: { Token },
	start: number,
	callback: ((at: number) -> (Literal, number))?
): (Literal, number)
	local at = start
	local function peek(offset: number?): string
		local token = tokens[at + (offset or 0)]
		return if token then token.text else ""
	end
	local function take(expected: string?): Token
		local token = assert(tokens[at], "The value ended early")
		assert(expected == nil or token.text == expected, `Expected {expected or ""} but found {token.text}`)
		at += 1
		return token
	end
	local function read(): Literal
		local ahead = tokens[at]
		local named = ahead ~= nil and ahead.kind == "name" and ahead.text ~= "true" and ahead.text ~= "false"
		if callback ~= nil and (peek() == "function" or named) then
			local marker, after = callback(at)
			at = after
			return marker
		end
		local token = take()
		if token.kind == "string" then
			return unquote(token.text)
		elseif token.kind == "number" then
			return assert(tonumber(token.text), "Invalid number")
		elseif token.text == "true" or token.text == "false" then
			return token.text == "true"
		end
		assert(token.text == "{", `Unexpected {token.text}`)
		local result: Record = {}
		local index = 0
		while peek() ~= "}" do
			local key: string | number
			if peek() == "[" then
				take "["
				local raw = read()
				if type(raw) == "string" or type(raw) == "number" then
					key = raw
				else
					error "Table keys are text or numbers"
				end
				take "]"
				take "="
			elseif tokens[at] and tokens[at].kind == "name" and peek(1) == "=" then
				key = take().text
				take "="
			else
				index += 1
				key = index
			end
			result[key] = read()
			if peek() == "," then
				take ","
			end
		end
		take "}"
		return result
	end
	local value = read()
	return value, at
end

function source.parseLiteral(code: string): Literal
	local tokens = tokenize(code)
	local value, after = readLiteral(tokens, 1)
	assert(after > #tokens, "Unexpected text after the value")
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

local function list(record: Record, key: string): { Record }
	local found = record[key]
	local result: { Record } = {}
	if found == nil then
		return result
	end
	assert(type(found) == "table", `The design header needs a list at {key}`)
	for _, entry in found do
		assert(type(entry) == "table", `The design header list {key} holds records`)
		table.insert(result, entry)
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
	local found = INPUT_KINDS[name]
	if found then
		return found
	end
	error(`Unknown input kind {name}`, 0)
end

local function inputType(name: string): Types.InputType
	local found = INPUT_TYPES[name]
	if found then
		return found
	end
	error(`Unknown input type {name}`, 0)
end

local function stateFrom(header: Record): { Types.State }?
	if header.state == nil then
		return nil
	end
	local state: { Types.State } = {}
	for _, entry in list(header, "state") do
		assert(entry.initial ~= nil, "State needs an initial value")
		table.insert(state, { id = text(entry, "id"), type = inputType(text(entry, "type")), initial = entry.initial })
	end
	return state
end

local function sequencesFrom(header: Record): { Types.Sequence }?
	if header.sequences == nil then
		return nil
	end
	local sequences: { Types.Sequence } = {}
	for _, entry in list(header, "sequences") do
		local steps: { Types.SequenceStep } = {}
		for _, step in list(entry, "steps") do
			table.insert(steps, {
				delay = optStr(step, "delay"),
				duration = optStr(step, "duration"),
				easing = optStr(step, "easing"),
				state = optStr(step, "state"),
				to = step.to,
				output = optStr(step, "output"),
			})
		end
		table.insert(
			sequences,
			{ id = text(entry, "id"), autoplay = if entry.autoplay == true then true else nil, steps = steps }
		)
	end
	return sequences
end

local function fieldsFrom(entry: Record): { Types.ItemField }
	local declared: { Types.ItemField } = {}
	for _, field in list(entry, "fields") do
		table.insert(declared, {
			id = text(field, "id"),
			type = inputType(text(field, "type")),
			luauType = optional(field, "luauType"),
			fields = if field.fields ~= nil then fieldsFrom(field) else nil,
			options = stringList(field.options, nil, "Item options are text"),
		})
	end
	return declared
end

local function contractOf(header: Record): Types.Contract
	local found = header.contract
	assert(type(found) == "table", "The design header needs a contract")
	local inputs: { Types.Input } = {}
	for _, entry in list(found, "inputs") do
		table.insert(inputs, {
			id = text(entry, "id"),
			kind = inputKind(text(entry, "kind")),
			luauType = optional(entry, "luauType"),
			type = inputType(text(entry, "type")),
			preview = entry.preview,
			fields = if entry.fields ~= nil then fieldsFrom(entry) else nil,
			required = if entry.required == true then true else nil,
			options = stringList(entry.options, "Input options are a list", "Input options are text"),
		})
	end
	local outputs: { Types.Output } = {}
	for _, entry in list(found, "outputs") do
		local rawArgs = stringList(entry.args, "Output arguments are a list", "Output arguments name input types")
		local args: { Types.InputType }? = nil
		if rawArgs then
			local typed: { Types.InputType } = {}
			for _, argument in rawArgs do
				table.insert(typed, inputType(argument))
			end
			args = typed
		end
		table.insert(outputs, { id = text(entry, "id"), args = args, row = optStr(entry, "row") })
	end
	return { inputs = inputs, outputs = outputs }
end

local function sceneProps(record: Record): { [string]: Value }
	local fields = record.props
	assert(type(fields) == "table", "Scene nodes need props")
	local props: { [string]: Value } = {}
	for key, entry in fields do
		assert(type(key) == "string" and type(entry) == "table", "Invalid scene property")
		for field in entry do
			assert(
				field == "literal" or field == "input" or field == "item" or field == "node" or field == "token",
				`Unsupported scene property binding {field}`
			)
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
local function sceneChildren(record: Record): { Node }
	local children: { Node } = {}
	for _, child in list(record, "children") do
		table.insert(children, sceneNode(child))
	end
	return children
end

function sceneNode(record: Record): Node
	local bind = record.bind
	local row = record.rowVariant
	local variant: Types.RowVariant? = nil
	if row ~= nil then
		assert(type(row) == "table", "Invalid scene row variant")
		local cases: { Types.VariantCase } = {}
		for _, case in list(row, "cases") do
			table.insert(cases, {
				value = text(case, "value"),
				kind = text(case, "kind"),
				props = sceneProps(case),
				children = sceneChildren(case),
			})
		end
		variant = { item = text(row, "item"), cases = cases }
	end
	assert(bind == nil or type(bind) == "table", "Invalid scene binding")
	assert(record.tags == nil and record.tagBinding == nil, "Scene tags are not supported in a literal preview")
	return {
		id = text(record, "id"),
		name = text(record, "name"),
		kind = text(record, "kind"),
		props = sceneProps(record),
		children = sceneChildren(record),
		nameField = optional(record, "nameField"),
		nameInput = optional(record, "nameInput"),
		when = optional(record, "when"),
		whenIs = stringList(
			record.whenIs,
			"Scene enum conditions list text options",
			"Scene enum conditions list text options"
		),
		slot = optional(record, "slot"),
		hidden = if record.hidden == true then true else nil,
		locked = if record.locked == true then true else nil,
		bind = if bind
			then { from = text(bind, "from"), key = text(bind, "key"), row = optional(bind, "row") }
			else nil,
		rowVariant = variant,
	}
end

local function returnedTable(tokens: { Token }): Record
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
	local value, after = readLiteral(tokens, start + 1)
	assert(after == last + 1 and type(value) == "table", "Expected a single scene literal")
	return value
end

function source.parseScene(code: string, library: Library): Types.Document
	local data = returnedTable(tokenize(code))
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
			children = if other.children ~= nil then sceneChildren(other) else nil,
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
		if slot then
			editorNodes(child, `{path}/content/{slot}`, visit)
		else
			index += 1
			editorNodes(child, `{path}/{index}`, visit)
		end
	end
	if node.rowVariant then
		for _, case in node.rowVariant.cases do
			editorNodes(caseNode(node, case.props, case.children), `{path}/variant/{case.value}`, visit)
		end
	end
end

function source.parse(code: string, library: Library): Types.Document
	local tokens = tokenize(code)
	local at = 1
	local function peek(offset: number?): string
		local token = tokens[at + (offset or 0)]
		return if token then token.text else ""
	end
	local function take(expected: string?): Token
		local token = assert(tokens[at], "The design source ended early")
		assert(expected == nil or token.text == expected, `Expected {expected or ""} but found {token.text}`)
		at += 1
		return token
	end
	local function seq(...: string)
		for index = 1, select("#", ...) do
			take(select(index, ...))
		end
	end
	local function comma()
		if peek() == "," then
			take ","
		end
	end
	local function name(): string
		local token = take()
		assert(token.kind == "name", `Expected a name but found {token.text}`)
		return token.text
	end
	local function dotted(): string
		local path = name()
		while peek() == "." do
			take "."
			path ..= "." .. name()
		end
		return path
	end
	local function annotation(stop: string)
		if peek() ~= ":" then
			return
		end
		take ":"
		local depth = 0
		local previous = ""
		while depth > 0 or peek() ~= stop do
			local part = take().text
			if part == "(" or part == "{" or part == "[" or part == "<" then
				depth += 1
			elseif part == ")" or part == "}" or part == "]" or (part == ">" and previous ~= "-") then
				depth -= 1
			end
			local ahead = peek()
			if
				stop == "return"
				and depth == 0
				and part ~= "."
				and part ~= "|"
				and part ~= "&"
				and part ~= "-"
				and not (part == ">" and previous == "-")
				and ahead ~= "."
				and ahead ~= "<"
				and ahead ~= "?"
				and ahead ~= "|"
				and ahead ~= "&"
				and ahead ~= "-"
			then
				break
			end
			previous = part
		end
	end
	local layoutMessage =
		"Layout functions use a typed readable input: compute the value in the caller and bind props.<input>"
	local itemMessage =
		"Item bindings read the declared row parameter; use function(use) return use(current).field end and prepare computed fields in the caller"
	local function rowParameter(): string
		local parameter = name()
		assert(parameter ~= "use", layoutMessage)
		assert(
			parameter ~= "props" and parameter ~= "state" and parameter ~= "refs" and parameter ~= library.parameter,
			"Row parameters must not shadow Design inputs, state, references or controls"
		)
		return parameter
	end
	local currentRow = "current"
	local function takeRowPeek()
		seq(currentRow, ":", "peek", "(", ")", ".")
	end
	local function rowAlias()
		if peek() == "local" and string.match(peek(1), "^row_[%w]+$") then
			take "local"
			take()
			seq("=", currentRow)
		end
	end
	local function referenceMessage()
		take ","
		local message = take()
		assert(
			message.kind == "string" and unquote(message.text) == "Node reference is not captured",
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
	local function rowBody(parameter: string?): Node
		local outerRow = currentRow
		currentRow = parameter or currentRow
		rowAlias()
		local cases: { Types.VariantCase } = {}
		local alternatives: { Node } = {}
		local item: string? = nil
		while peek() == "if" do
			take "if"
			takeRowPeek()
			local field = name()
			assert(item == nil or item == field, "Row variants read one enum field")
			item = field
			seq("=", "=")
			local selected = take()
			assert(selected.kind == "string", "Row variants select text enum options")
			seq("then", "return")
			local alternative = node()
			table.insert(alternatives, alternative)
			table.insert(cases, {
				value = unquote(selected.text),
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
		currentRow = outerRow
		return root
	end
	local pendingCells: { Node } = {}
	local function plain(): Literal
		local value, after = readLiteral(tokens, at, function(position: number): (Literal, number)
			at = position
			if peek() == "props" then
				seq("props", ".")
				return { ["$input"] = name() }, at
			end
			if peek() ~= "function" then
				local rowName = dotted()
				assert(
					peek() ~= "(",
					`{rowName} is custom code; compute it in the caller and bind props.<input> or a library token`
				)
				local cell = assert(rows[rowName], `{rowName} is not a row function`)
				table.insert(pendingCells, cell)
				local reference: Record = { ["$template"] = cell.id }
				return reference, at
			end
			seq("function", "(")
			assert(peek() ~= "use", layoutMessage)
			if (tokens[at] and tokens[at].kind == "name") or peek() == ")" then
				local outerRow = currentRow
				if peek() ~= ")" then
					currentRow = rowParameter()
					annotation ")"
				end
				take ")"
				annotation "return"
				take "return"
				local cell = node()
				take "end"
				currentRow = outerRow
				table.insert(pendingCells, cell)
				local reference: Record = { ["$template"] = cell.id }
				return reference, at
			end
			seq("...", ")", "if", "props", ".")
			local output = name()
			seq("then", "props", ".", output, "(")
			local marker: Record = { ["$output"] = output }
			if peek() == currentRow then
				seq(currentRow, ":", "peek", "(", ")")
				marker["$row"] = true
			else
				take "..."
			end
			seq(")", "end", "end")
			return marker, at
		end)
		at = after
		return value
	end
	local nextId = 1
	local function token(): string?
		local call = library.token
		if call == nil or tokens[at] == nil or tokens[at].kind ~= "name" then
			return nil
		end
		local start = at
		local path = dotted()
		if string.sub(call, -1) == "." and string.sub(path, 1, #call) == call then
			return string.sub(path, #call + 1)
		elseif path == call then
			local wrapped = peek() == "("
			if wrapped then
				take "("
			end
			local label = plain()
			if wrapped then
				take ")"
			end
			assert(type(label) == "string", "Token names are text")
			return label
		end
		at = start
		return nil
	end
	local motion = library.motion
	local motionTokens = if motion then tokenize(motion.call .. "(") else {}
	local function startsMotion(): boolean
		for index, part in motionTokens do
			if peek(index - 1) ~= part.text then
				return false
			end
		end
		return true
	end
	local function value(): (Value?, Node?)
		if motion ~= nil and startsMotion() then
			dotted()
			take "("
			local moving = assert(value(), `{motion.call} moves an input, state or item`)
			take ","
			moving.motion = unquote(take().text)
			take ")"
			return moving, nil
		end
		local bare = tokens[at]
		if bare and bare.kind == "name" and (peek(1) == "," or peek(1) == "}") then
			if rows[bare.text] ~= nil then
				take()
				return nil, rows[bare.text]
			elseif typedLiterals[bare.text] ~= nil then
				take()
				for _, cell in typedCells[bare.text] or {} do
					table.insert(pendingCells, cell)
				end
				return { literal = typedLiterals[bare.text] }, nil
			end
		end
		if peek() == "sequences" and peek(1) == "." then
			seq("sequences", ".")
			local played = name()
			seq(".", "play")
			return { play = played }, nil
		elseif peek() == "state" and peek(1) == "." then
			seq("state", ".")
			return { state = name() }, nil
		elseif peek() == "assert" then
			seq("assert", "(", "refs", ".")
			local target = name()
			seq(":", "peek", "(", ")")
			referenceMessage()
			return { node = target }, nil
		elseif peek() == "refs" then
			seq("refs", ".")
			return { node = name() }, nil
		elseif peek() == "props" then
			seq("props", ".")
			local input = name()
			local path: { string } = {}
			while peek() == "." do
				take "."
				table.insert(path, name())
			end
			return { input = input, path = if #path > 0 then path else nil }, nil
		elseif peek() == "function" then
			seq("function", "(")
			local reactive = peek() == "use"
			if reactive then
				take "use"
				annotation ")"
				take ")"
				annotation "return"
			end
			if reactive and peek() == "local" and peek(1) == "chosen" then
				seq("local", "chosen", "=", "named", "[")
				local wrapped = peek() == "use"
				if wrapped then
					seq("use", "(")
				end
				local holder = name()
				take "."
				local refSource = name()
				if wrapped then
					take ")"
				end
				assert(holder == "props" or holder == "state", "A chosen node follows an input or state")
				seq("]", "return")
				local cap = peek() == "assert"
				if cap then
					seq("assert", "(")
				end
				seq("if", "chosen", "then", "use", "(", "chosen", ")", "else", "nil")
				if cap then
					referenceMessage()
				end
				take "end"
				local candidates: { string } = {}
				for _, id in namedRefs do
					table.insert(candidates, id)
				end
				table.sort(candidates)
				return { nodeFrom = refSource, nodes = candidates }, nil
			elseif reactive then
				assert(peek() == "return", layoutMessage)
				take "return"
				if peek() == "assert" then
					seq("assert", "(", "use", "(", "refs", ".")
					local target = name()
					take ")"
					referenceMessage()
					take "end"
					return { node = target }, nil
				end
				if peek() ~= "use" and peek() ~= "tostring" then
					local datatype = assert(value(), "A datatype formula returns a constructor")
					assert(type(datatype.literal) == "table", "A datatype formula returns components")
					take "end"
					return datatype, nil
				end
				local converted = peek() == "tostring"
				if converted then
					seq("tostring", "(")
				end
				seq("use", "(")
				local row = name()
				assert(row ~= "environment" or row == currentRow, layoutMessage)
				if row == "props" then
					assert(not converted, itemMessage)
					take "."
					local input = name()
					local readable = false
					for _, declared in contract.inputs do
						if declared.id == input then
							readable = declared.kind ~= "value"
						end
					end
					assert(
						readable,
						"Input formulas read a declared readable or cell input; bind props.<input> directly"
					)
					seq(")", "end")
					return { input = input }, nil
				end
				assert(row == currentRow or string.match(row, "^row_[%w]+$") ~= nil, itemMessage)
				seq(")", ".")
				local field = name()
				if converted then
					take ")"
				end
				take "end"
				local qualifier = string.match(row, "^row_([%w]+)$")
				return { item = if qualifier then qualifier .. "." .. field else field }, nil
			elseif string.match(peek(), "^event%d+$") or (peek() == ")" and peek(1) == "if") then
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
						if part == "(" or part == "{" or part == "[" or part == "<" then
							depth += 1
						elseif part == ")" or part == "}" or part == "]" or part == ">" then
							depth -= 1
						end
					until depth == 0 and (peek() == "," or peek() == ")")
					comma()
				end
				seq(")", "if", "props", ".")
				local id = name()
				seq("then", "props", ".", id, "(")
				local arguments: { Types.ActionArgument } = {}
				while peek() ~= ")" do
					if peek() == currentRow then
						takeRowPeek()
						table.insert(arguments, { item = name() })
					else
						table.insert(arguments, { event = assert(parameters[name()], "Unknown action event argument") })
					end
					comma()
				end
				seq(")", "end", "end")
				return { output = id, arguments = arguments }, nil
			elseif (tokens[at] and tokens[at].kind == "name") or peek() == ")" then
				local outerRow = currentRow
				if peek() ~= ")" then
					currentRow = rowParameter()
					annotation ")"
				end
				take ")"
				annotation "return"
				rowAlias()
				if peek() == "if" then
					local child = rowBody()
					take "end"
					currentRow = outerRow
					return nil, child
				end
				take "return"
				local ahead = tokens[at]
				if ahead ~= nil and (ahead.text == "{" or ahead.kind == "string" or ahead.kind == "number") then
					local perRow = plain()
					take "end"
					currentRow = outerRow
					return { literal = perRow }, nil
				end
				local child = node()
				take "end"
				currentRow = outerRow
				return nil, child
			end
			seq("...", ")", "if", "props", ".")
			local id = name()
			seq("then", "props", ".", id, "(")
			local args: { Literal }? = nil
			local passed: { string }? = nil
			if peek() == "..." then
				take "..."
			else
				local supplied: { Literal } = {}
				local fields: { string } = {}
				while peek() ~= ")" do
					if peek() == currentRow then
						takeRowPeek()
						table.insert(fields, name())
					else
						table.insert(supplied, plain())
					end
					comma()
				end
				if #supplied > 0 or #fields == 0 then
					args = supplied
				end
				if #fields > 0 then
					passed = fields
				end
			end
			seq(")", "end", "end")
			return { output = id, args = args, fields = passed }, nil
		end
		if tokens[at] and tokens[at].kind == "name" and peek(1) == "." then
			local start = at
			local path = dotted()
			local item = string.match(path, "^Enum%.[%w_]+%.([%w_]+)$")
			if item ~= nil then
				return { literal = item }, nil
			elseif path == "Color3.fromHex" then
				local wrapped = peek() == "("
				if wrapped then
					take "("
				end
				local hex = plain()
				if wrapped then
					take ")"
				end
				assert(type(hex) == "string", "Color3.fromHex takes text")
				return { literal = "#" .. hex }, nil
			elseif
				path == "Vector2.one"
				or path == "Vector2.zero"
				or path == "Vector3.one"
				or path == "Vector3.zero"
			then
				local datatype, constant = string.match(path, "^(%w+)%.(%w+)$")
				local components: Record = {}
				for index = 1, assert(Datatype.arity[assert(datatype)]) do
					components[index] = if constant == "one" then 1 else 0
				end
				return { literal = components }, nil
			elseif
				(string.match(path, "^[%w_]+%.new$") or path == "UDim2.fromOffset" or path == "UDim2.fromScale")
				and peek() == "("
			then
				take "("
				local components: { Types.DatatypeComponent } = {}
				while peek() ~= ")" do
					local tok = token()
					if tok then
						components[#components + 1] = { token = tok }
					elseif peek() == "props" or peek() == "use" then
						local live = peek() == "use"
						if live then
							seq("use", "(")
						end
						assert(peek() ~= "environment", layoutMessage)
						seq("props", ".")
						local id = take()
						assert(id.kind == "name", "A datatype component names an input")
						if live then
							take ")"
						end
						components[#components + 1] = { input = id.text }
					else
						local num = plain()
						assert(type(num) == "number", "Datatype constructors take numeric, token or input components")
						components[#components + 1] = num
					end
					comma()
				end
				take ")"
				if path == "UDim2.fromOffset" or path == "UDim2.fromScale" then
					assert(#components == 2, `{path} takes two components`)
					components = if path == "UDim2.fromOffset"
						then { 0, components[1], 0, components[2] }
						else { components[1], 0, components[2], 0 }
				end
				return { literal = Datatype.literal(components) }, nil
			end
			at = start
		end
		local tok = token()
		if tok then
			return { token = tok }, nil
		end
		return { literal = plain() }, nil
	end
	local captured: { [string]: string } = {}
	local sharedContent: Node? = nil
	node = function(): Node
		if peek() == "props" or peek() == "if" then
			local opt = peek() == "if"
			local condition: string? = nil
			if opt then
				seq("if", "props", ".")
				condition = name()
				take "then"
			end
			seq("props", ".")
			local input = name()
			seq("(", ")")
			if opt then
				assert(condition == input, "Optional slot children test their own factory")
				seq("else", "nil")
			end
			local child: Node =
				{ id = `n{nextId}`, kind = "$slot", name = input, slot = input, props = {}, children = {} }
			nextId += 1
			return child
		end
		if peek() == "rootContent" then
			seq("rootContent", "(", ")")
			local content = assert(sharedContent, "Root content needs its shared function")
			return content
		end
		if peek() == "capture" then
			seq("capture", "(")
			local capId = take()
			assert(capId.kind == "string", "A captured node names its id")
			take ","
			local inner = node()
			take ")"
			captured[unquote(capId.text)] = inner.id
			return inner
		end
		local call = dotted()
		local tagging = library.tags
		if tagging ~= nil and call == tagging.call and peek() == "(" then
			take "("
			local inner = node()
			take ","
			local binding = assert(value(), "Tags need a value")
			take ")"
			if binding.input or binding.item then
				inner.tagBinding = binding
				return inner
			end
			local raw = binding.literal
			local tags: { string } = {}
			if type(raw) == "table" then
				for _, tag in raw do
					if type(tag) == "string" then
						table.insert(tags, tag)
					end
				end
			end
			inner.tags = tags
			return inner
		end
		local kindName = assert(calls[call], `{call} is not a {library.name} kind`)
		local kind = library.kinds[kindName]
		local templated = kind.children == "template"
		if kind.design then
			seq("(", library.parameter, ",", "{", kind.design.nameInput, "=")
		end
		local nodeName = take()
		local nameField: string? = nil
		local nodeTitle: string
		local nameInput: string? = nil
		if (nodeName.text == "(" and peek() == "props") or (kind.design and nodeName.text == "props") then
			if nodeName.text == "(" then
				take "props"
			end
			take "."
			nameInput = name()
			nodeTitle = kindName
			if peek() == "or" then
				take "or"
				local fallback = take()
				assert(fallback.kind == "string", "A named node falls back to text")
				nodeTitle = unquote(fallback.text)
			end
			if nodeName.text == "(" then
				take ")"
			end
		elseif nodeName.text == "(" or (kind.design and nodeName.text == "tostring") then
			if nodeName.text == "(" then
				take "tostring"
			end
			take "("
			takeRowPeek()
			nameField = name()
			take ")"
			if nodeName.text == "(" then
				take ")"
			end
			nodeTitle = kindName
		else
			assert(nodeName.kind == "string", "Every node needs a name")
			nodeTitle = unquote(nodeName.text)
		end
		local result: Node = {
			id = `n{nextId}`,
			kind = kindName,
			name = nodeTitle,
			nameField = nameField,
			nameInput = nameInput,
			props = {},
			children = {},
		}
		nextId += 1
		local outerCells = pendingCells
		pendingCells = {}
		take(if kind.design then "," else "{")
		local from: string?, key: string? = nil, nil
		local rowId: string? = nil
		while peek() ~= "}" do
			if tokens[at] and tokens[at].kind == "name" and peek(1) == "=" then
				local prop = name()
				take "="
				local contentField = kind.fields[prop]
				local start = at
				local lead = if tokens[at] and tokens[at].kind == "name" then dotted() else ""
				at = start
				local direct = contentField
					and contentField.type == "value"
					and not contentField.perRow
					and (calls[lead] ~= nil or lead == "capture" or (library.tags and lead == library.tags.call))
				local property: Value? = nil
				local template: Node? = nil
				if direct then
					template = node()
				else
					property, template = value()
				end
				if template and contentField and (direct or contentField.type == "content") and prop ~= kind.slot then
					local marker: Record = { ["$template"] = template.id }
					result.props[prop] = { literal = marker }
					table.insert(pendingCells, template)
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
			else
				local start = at
				local lead = if tokens[at] and tokens[at].kind == "name" then dotted() else ""
				if library.show ~= nil and lead == library.show then
					take "("
					local condition: string
					local chosen: { string }? = nil
					if peek() == "function" then
						seq("function", "(")
						local item = peek() == "use"
						if item then
							take "use"
						end
						take ")"
						if item then
							rowAlias()
						end
						take "return"
						local read: string? = nil
						local function accessor()
							if item then
								seq("use", "(", currentRow, ")", ".")
							else
								seq("props", ".")
							end
							local found = name()
							assert(read == nil or read == found, "A shown node compares one enum")
							read = found
							seq("=", "=")
						end
						accessor()
						if peek() == "true" then
							take "true"
						else
							local options: { string } = {}
							while true do
								local option = take()
								assert(option.kind == "string", "A shown node compares an enum with text options")
								table.insert(options, unquote(option.text))
								if peek() ~= "or" then
									break
								end
								take "or"
								accessor()
							end
							chosen = options
						end
						condition = assert(read)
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
					table.insert(result.children, shown)
				elseif library.keyed ~= nil and lead == library.keyed then
					seq("{", "from", "=")
					local listName: string
					if peek() == "function" and peek(2) == ")" then
						seq("function", "(", ")", "return", "props", ".")
						listName = name()
						take "end"
					else
						local listValue = assert(value(), "A keyed list reads a list")
						listName =
							assert(listValue.input or listValue.item, "A keyed list reads a list input or item field")
					end
					seq(",", "key", "=", "function", "(", "row")
					annotation ")"
					take ")"
					annotation "return"
					seq("return", "row", ".")
					local itemKey = name()
					seq("end", ",", "render", "=")
					local row: Node
					if peek() == "function" then
						seq("function", "(")
						local parameter = rowParameter()
						annotation ")"
						take ")"
						annotation "return"
						row = rowBody(parameter)
						take "end"
					else
						local rowName = name()
						row = assert(rows[rowName], `{rowName} is not a row function`)
					end
					comma()
					take "}"
					from, key, rowId = listName, itemKey, row.id
					table.insert(result.children, row)
				else
					at = start
					table.insert(result.children, node())
				end
			end
			comma()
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
			local row = if rowId ~= nil and listed > 1 then rowId else nil
			local keyProp = kind.key
			local field = if keyProp then kind.fields[keyProp] else nil
			local default = if field then field.default else nil
			result.bind = { from = from, key = key or (if type(default) == "string" then default else "id"), row = row }
		end
		return result
	end
	while not (peek() == "local" and (peek(1) == "design" or peek(1) == "_design")) do
		take()
	end
	take "local"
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
		if peek() == "if" and peek(1) == "props" then
			seq("if", "props", ".")
			local input = name()
			seq("=", "=")
			local selected = plain()
			assert(type(selected) == "string", "A root variant selects an enum option")
			seq("then", "return")
			alternative = node()
			local found: Types.RootVariant =
				{ input = input, value = selected, kind = alternative.kind, props = alternative.props }
			variant = found
			take "end"
		elseif peek() == "local" and peek(1) == "function" and peek(2) == "rootContent" then
			seq("local", "function", "rootContent", "(", ")")
			annotation "return"
			take "return"
			sharedContent = node()
			take "end"
		elseif peek() == "local" and peek(1) == "named" then
			seq("local", "named")
			while peek() ~= "=" do
				take()
			end
			seq("=", "{")
			while peek() ~= "}" do
				local chosenName = name()
				seq("=", "refs", ".")
				namedRefs[chosenName] = name()
				comma()
			end
			take "}"
		elseif
			peek() == "local"
			and tokens[at + 1]
			and tokens[at + 1].kind == "name"
			and peek(1) ~= "refs"
			and peek(2) == ":"
		then
			take "local"
			local literalName = name()
			take ":"
			while peek() ~= "=" do
				take()
			end
			take "="
			local outerCells = pendingCells
			pendingCells = {}
			typedLiterals[literalName] = plain()
			typedCells[literalName] = pendingCells
			pendingCells = outerCells
		elseif peek() == "local" and peek(1) == "function" and peek(2) ~= "capture" then
			seq("local", "function")
			local rowName = name()
			take "("
			local parameter = rowParameter()
			annotation ")"
			take ")"
			annotation "return"
			rows[rowName] = rowBody(parameter)
			take "end"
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
				local cells: { [string]: true } = {}
				for _, property in current.props do
					if property.literal ~= nil then
						Document.cellsOf(property.literal, cells)
					end
				end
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
	local function remap(current: Node)
		for _, property in current.props do
			local target = property.node
			if target ~= nil then
				property.node = assert(captured[target], `refs.{target} names no captured node`)
			end
			local candidates = property.nodes
			if candidates then
				local remapped: { string } = {}
				for _, candidate in candidates do
					remapped[#remapped + 1] = assert(captured[candidate], `refs.{candidate} names no captured node`)
				end
				property.nodes = remapped
			end
		end
		for _, child in current.children do
			remap(child)
		end
		if current.rowVariant then
			for _, case in current.rowVariant.cases do
				remap(caseNode(current, case.props, case.children))
			end
		end
	end
	remap(root)
	if alternative then
		remap(caseNode(alternative, alternative.props, if sharedContent then {} else alternative.children))
	end
	do
		local ids: { [string]: string } = {}
		nextId = 1
		local function renumber(current: Node)
			local id = `n{nextId}`
			nextId += 1
			ids[current.id] = id
			current.id = id
			for _, child in current.children do
				renumber(child)
			end
			if current.rowVariant then
				for _, case in current.rowVariant.cases do
					for _, child in case.children do
						renumber(child)
					end
				end
			end
		end
		renumber(root)
		if variant and variant.children then
			for _, child in variant.children do
				renumber(child)
			end
		end
		local function markers(current: Literal)
			if type(current) ~= "table" then
				return
			end
			local template = current["$template"]
			if type(template) == "string" then
				current["$template"] = ids[template]
			end
			for _, item in current do
				markers(item)
			end
		end
		local function bindings(current: Node)
			for _, property in current.props do
				if property.node then
					property.node = ids[property.node]
				end
				if property.nodes then
					for index, id in property.nodes do
						property.nodes[index] = ids[id]
					end
				end
				if property.literal ~= nil then
					markers(property.literal)
				end
			end
			if current.bind and current.bind.row then
				current.bind.row = ids[current.bind.row]
			end
			for _, child in current.children do
				bindings(child)
			end
			if current.rowVariant then
				for _, case in current.rowVariant.cases do
					bindings(caseNode(current, case.props, case.children))
				end
			end
		end
		bindings(root)
		if variant then
			bindings(caseNode(root, variant.props, variant.children or {}))
		end
	end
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
				current.hidden = if flags.hidden == true then true else nil
				current.locked = if flags.locked == true then true else nil
			end
		end
		editorNodes(root, "root", restore)
		if variant and variant.children then
			editorNodes(caseNode(root, variant.props, variant.children), "alternative", restore)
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
		root = root,
		rootVariant = variant,
	}, library)
end

source.editorNodes = editorNodes

return source
