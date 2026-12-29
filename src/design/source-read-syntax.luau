--!strict

local Literals = require "./source-literal"
local Tokens = require "./tokens"
local Types = require "./types"

type Node = Types.Node
type Literal = Types.Literal

export type Reader = {
	read cursor: Tokens.Cursor,
	read library: Types.Library,
	contract: Types.Contract,
	row: string,
	pendingCells: { Node },
	sharedContent: Node?,
	read rows: { [string]: Node },
	read typedLiterals: { [string]: Literal },
	read typedCells: { [string]: { Node } },
	read namedRefs: { [string]: string },
	read captured: { [string]: string },
}

local OPENING: { [string]: boolean } = { ["("] = true, ["{"] = true, ["["] = true, ["<"] = true }
local CLOSING: { [string]: boolean } = { [")"] = true, ["}"] = true, ["]"] = true, [">"] = true }
local TYPE_JOINS: { [string]: boolean } = { ["."] = true, ["|"] = true, ["&"] = true, ["-"] = true }
local CAPTURE_MESSAGE = "Node reference is not captured"
local LAYOUT_MESSAGE =
	"Layout functions use a typed readable input: compute the value in the caller and bind props.<input>"
local ITEM_MESSAGE =
	"Item bindings read the declared row parameter; use function(use) return use(current).field end and prepare computed fields in the caller"

local function reader(cursor: Tokens.Cursor, library: Types.Library): Reader
	return {
		cursor = cursor,
		library = library,
		contract = { inputs = {}, outputs = {} },
		row = "current",
		pendingCells = {},
		rows = {},
		typedLiterals = {},
		typedCells = {},
		namedRefs = {},
		captured = {},
	}
end

local function create(reader: Reader, node: () -> Node)
	local cursor, library = reader.cursor, reader.library
	local peek, take, accept, seq, isKind = cursor.peek, cursor.take, cursor.accept, cursor.seq, cursor.isKind
	local name, quoted, dotted = cursor.name, cursor.quoted, cursor.dotted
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
	local function inRow<T>(parameter: string, read: () -> T): T
		local outerRow = reader.row
		reader.row = parameter
		local result = read()
		reader.row = outerRow
		return result
	end
	local function takeRowField(): string
		seq(reader.row, ":", "peek", "(", ")", ".")
		return name()
	end
	local function rowAlias()
		if peek() == "local" and string.match(peek(1), "^row_[%w]+$") then
			take()
			take()
			seq("=", reader.row)
		end
	end
	local function referenceMessage()
		take ","
		local message = take()
		assert(
			message.kind == "string" and Tokens.unquote(message.text) == CAPTURE_MESSAGE,
			"Node references assert their capture"
		)
		take ")"
	end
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
		return (assert(reader.rows[rowName], `{rowName} is not a row function`))
	end
	local function cellMarker(cell: Node): Literal
		table.insert(reader.pendingCells, cell)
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
			local parameter = if peek() == ")" then reader.row else rowParameter()
			closeParameters()
			take "return"
			local cell = inRow(parameter, node)
			take "end"
			return cellMarker(cell)
		end
		seq("...", ")", "if", "props", ".")
		local output = name()
		seq("then", "props", ".", output, "(")
		local marker: Literals.Record = { ["$output"] = output }
		if accept(reader.row) then
			seq(":", "peek", "(", ")")
			marker["$row"] = true
		else
			take "..."
		end
		seq(")", "end", "end")
		return marker
	end
	local function plain(): Literal
		return Literals.read(cursor, plainCallback)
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
	return {
		annotation = annotation,
		closeParameters = closeParameters,
		rowParameter = rowParameter,
		inRow = inRow,
		takeRowField = takeRowField,
		rowAlias = rowAlias,
		referenceMessage = referenceMessage,
		rowRoot = rowRoot,
		rowFunction = rowFunction,
		rowNamed = rowNamed,
		cellMarker = cellMarker,
		plain = plain,
		argumentText = argumentText,
	}
end

export type Syntax = typeof(create(...))

return {
	reader = reader,
	create = create,
	LAYOUT_MESSAGE = LAYOUT_MESSAGE,
	ITEM_MESSAGE = ITEM_MESSAGE,
	OPENING = OPENING,
	CLOSING = CLOSING,
}
