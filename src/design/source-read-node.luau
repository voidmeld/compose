--!strict

local Syntax = require "./source-read-syntax"
local Types = require "./types"
local readValue = require "./source-read-value"

type Node = Types.Node
type Value = Types.Value

return function(reader: Syntax.Reader): (() -> Node, Syntax.Syntax)
	local cursor, library = reader.cursor, reader.library
	local peek, take, accept, seq, isKind = cursor.peek, cursor.take, cursor.accept, cursor.seq, cursor.isKind
	local name, quoted, dotted, lookahead = cursor.name, cursor.quoted, cursor.dotted, cursor.lookahead
	local node: () -> Node
	local syntax = Syntax.create(reader, function(): Node
		return node()
	end)
	local value = readValue(reader, syntax, function(): Node
		return node()
	end)
	local takeRowField, rowAlias = syntax.takeRowField, syntax.rowAlias
	local calls: { [string]: string } = {}
	for kindName, kind in library.kinds do
		calls[kind.call] = kindName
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
					seq("use", "(", reader.row, ")", ".")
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
		syntax.closeParameters()
		seq("return", "row", ".")
		local key = name()
		seq("end", ",", "render", "=")
		local row: Node
		if accept "function" then
			take "("
			row = syntax.rowFunction()
		else
			row = syntax.rowNamed(name())
		end
		accept ","
		take "}"
		return from, key, row
	end
	node = function(): Node
		if peek() == "props" or peek() == "if" then
			return slotNode()
		elseif accept "rootContent" then
			seq("(", ")")
			return (assert(reader.sharedContent, "Root content needs its shared function"))
		elseif accept "capture" then
			take "("
			local id = quoted "A captured node names its id"
			take ","
			local inner = node()
			take ")"
			reader.captured[id] = inner.id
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
		local outerCells = reader.pendingCells
		reader.pendingCells = {}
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
				result.props[prop] = { literal = syntax.cellMarker(template) }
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
		for _, cell in reader.pendingCells do
			table.insert(result.children, cell)
		end
		reader.pendingCells = outerCells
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
	return node, syntax
end
