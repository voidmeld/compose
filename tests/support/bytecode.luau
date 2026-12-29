--!strict

local luau = require "@lute/luau"

export type Size = { name: string, words: number }

local FIXED = { [0] = 0, [1] = 1, [2] = 8, [4] = 4, [7] = 16 }
local STRING, TABLE, CLOSURE, SHAPE = 3, 5, 6, 8

local function sizes(source: string): { Size }
	local data, at = buffer.fromstring(luau.compile("--!optimize 2\n" .. source).bytecode), 0
	local function byte(): number
		at += 1
		return buffer.readu8(data, at - 1)
	end
	local function varint(): number
		local value, scale = 0, 1
		while true do
			local part = byte()
			value += (part % 128) * scale
			if part < 128 then
				return value
			end
			scale *= 128
		end
	end
	local function constant()
		local kind = byte()
		local fixed = FIXED[kind]
		if fixed ~= nil then
			at += fixed
		elseif kind == STRING or kind == CLOSURE then
			varint()
		elseif kind == TABLE or kind == SHAPE then
			for _ = 1, varint() do
				varint()
				at += if kind == SHAPE then 4 else 0
			end
		else
			error(("the bytecode reader does not know constant kind %d"):format(kind), 0)
		end
	end

	byte()
	local typesVersion, strings: { string } = byte(), {}
	for index = 1, varint() do
		local length = varint()
		strings[index] = buffer.readstring(data, at, length)
		at += length
	end
	if typesVersion == 3 then
		while byte() ~= 0 do
			varint()
		end
	end
	local found: { Size }, seen: { [string]: number } = {}, {}
	for _ = 1, varint() do
		local length = varint()
		local finish = at + length
		at += 5
		local types = varint()
		at += types
		local words = varint()
		at += words * 4
		for _ = 1, varint() do
			constant()
		end
		for _ = 1, varint() do
			varint()
		end
		varint()
		local name = strings[varint()]
		if name ~= nil then
			local order = (seen[name] or 0) + 1
			seen[name] = order
			table.insert(found, { name = if order == 1 then name else ("%s %d"):format(name, order), words = words })
		end
		at = finish
	end
	return found
end

return { sizes = sizes }
