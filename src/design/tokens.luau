--!strict

export type Kind = "name" | "string" | "number" | "symbol"
export type Token = { kind: Kind, text: string, start: number, finish: number }
export type Cursor = {
	at: number,
	read tokens: { Token },
	read peek: (offset: number?) -> string,
	read isKind: (kind: Kind, offset: number?) -> boolean,
	read take: (expected: string?, ended: string?) -> Token,
	read accept: (expected: string) -> boolean,
	read seq: (...string) -> (),
	read name: () -> string,
	read quoted: (message: string) -> string,
	read dotted: () -> string,
	read lookahead: () -> string,
}

local function tokenize(code: string): { Token }
	local tokens: { Token }, at = {}, 1
	local function push(kind: Kind, text: string)
		tokens[#tokens + 1] = { kind = kind, text = text, start = at, finish = at + #text - 1 }
		at += #text
	end
	while at <= #code do
		local ch = string.sub(code, at, at)
		local _, space = string.find(code, "^%s+", at)
		if space then
			at = space + 1
		elseif string.sub(code, at, at + 1) == "--" then
			at = (string.find(code, "\n", at, true) or #code) + 1
		elseif ch == '"' then
			local stop = at + 1
			while stop <= #code and string.sub(code, stop, stop) ~= '"' do
				stop += if string.sub(code, stop, stop) == "\\" then 2 else 1
			end
			push("string", string.sub(code, at, stop))
		elseif string.match(ch, "[%a_]") then
			push("name", assert(string.match(code, "^[%w_]+", at)))
		elseif string.match(code, "^%-?%d", at) then
			push(
				"number",
				string.match(code, "^%-?%d+%.?%d*[eE][%+%-]?%d+", at) or assert(string.match(code, "^%-?%d+%.?%d*", at))
			)
		else
			push("symbol", if string.sub(code, at, at + 2) == "..." then "..." else ch)
		end
	end
	return tokens
end

local function unquote(text: string): string
	return (
		string.gsub(string.sub(text, 2, -2), "\\(.)", function(e: string): string
			return if e == "n" then "\n" elseif e == "t" then "\t" else e
		end)
	)
end

local function cursor(code: string): Cursor
	local tokens = tokenize(code)
	local self: Cursor
	local function peek(offset: number?): string
		local token = tokens[self.at + (offset or 0)]
		return if token then token.text else ""
	end
	local function isKind(kind: Kind, offset: number?): boolean
		local token = tokens[self.at + (offset or 0)]
		return token ~= nil and token.kind == kind
	end
	local function take(expected: string?, ended: string?): Token
		local token = assert(tokens[self.at], ended or "The design source ended early")
		assert(expected == nil or token.text == expected, `Expected {expected or ""} but found {token.text}`)
		self.at += 1
		return token
	end
	local function accept(expected: string): boolean
		local found = peek() == expected
		if found then
			self.at += 1
		end
		return found
	end
	local function name(): string
		local token = take()
		assert(token.kind == "name", `Expected a name but found {token.text}`)
		return token.text
	end
	local function dotted(): string
		local path = name()
		while accept "." do
			path ..= "." .. name()
		end
		return path
	end
	self = {
		at = 1,
		tokens = tokens,
		peek = peek,
		isKind = isKind,
		take = take,
		accept = accept,
		seq = function(...: string)
			for index = 1, select("#", ...) do
				take((select(index, ...)))
			end
		end,
		name = name,
		quoted = function(message: string): string
			local token = take()
			assert(token.kind == "string", message)
			return unquote(token.text)
		end,
		dotted = dotted,
		lookahead = function(): string
			local start = self.at
			local path = if isKind "name" then dotted() else ""
			self.at = start
			return path
		end,
	}
	return self
end

return { tokenize = tokenize, unquote = unquote, cursor = cursor }
