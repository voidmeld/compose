--!strict

local Datatype = require "./datatype"
local Literals = require "./source-literal"
local Syntax = require "./source-read-syntax"
local Tokens = require "./tokens"
local Types = require "./types"

type Node = Types.Node
type Literal = Types.Literal
type Value = Types.Value

local LAYOUT_MESSAGE, ITEM_MESSAGE = Syntax.LAYOUT_MESSAGE, Syntax.ITEM_MESSAGE

return function(reader: Syntax.Reader, syntax: Syntax.Syntax, node: () -> Node): () -> (Value?, Node?)
	local cursor, library = reader.cursor, reader.library
	local peek, take, accept, seq, isKind = cursor.peek, cursor.take, cursor.accept, cursor.seq, cursor.isKind
	local name, dotted, lookahead = cursor.name, cursor.dotted, cursor.lookahead
	local closeParameters, rowParameter = syntax.closeParameters, syntax.rowParameter
	local takeRowField, referenceMessage = syntax.takeRowField, syntax.referenceMessage
	local plain, argumentText = syntax.plain, syntax.argumentText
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
		for _, id in reader.namedRefs do
			table.insert(candidates, id)
		end
		table.sort(candidates)
		return { nodeFrom = refSource, nodes = candidates }
	end
	local function readableInput(id: string): boolean
		for _, declared in reader.contract.inputs do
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
		assert(row ~= "environment" or row == reader.row, LAYOUT_MESSAGE)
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
		assert(row == reader.row or qualifier ~= nil, ITEM_MESSAGE)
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
				depth += if Syntax.OPENING[part] then 1 elseif Syntax.CLOSING[part] then -1 else 0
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
			if peek() == reader.row then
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
		local parameter = if peek() == ")" then reader.row else rowParameter()
		closeParameters()
		local literal: Literal? = nil
		local template: Node? = syntax.inRow(parameter, function(): Node?
			syntax.rowAlias()
			if peek() ~= "if" then
				take "return"
				if peek() == "{" or isKind "string" or isKind "number" then
					literal = plain()
					return nil
				end
				return node()
			end
			return syntax.rowRoot()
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
			local components: Literals.Record = {}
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
			moving.motion = Tokens.unquote(take().text)
			take ")"
			return moving, nil
		end
		local bare = peek()
		if isKind "name" and (peek(1) == "," or peek(1) == "}") then
			if reader.rows[bare] ~= nil then
				take()
				return nil, reader.rows[bare]
			elseif reader.typedLiterals[bare] ~= nil then
				take()
				for _, cell in reader.typedCells[bare] or {} do
					table.insert(reader.pendingCells, cell)
				end
				return { literal = reader.typedLiterals[bare] }, nil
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
		local literal: Literal? = if qualified and isKind "name" then constructor() else nil
		if literal ~= nil then
			return { literal = literal }, nil
		end
		local tok = token()
		return if tok then { token = tok } else { literal = plain() }, nil
	end
	return value
end
