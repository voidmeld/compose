--!strict

local diagnosticsModule: typeof(require "../diagnostics")? = nil
local function diagnostics(): typeof(require "../diagnostics")
	local loaded = diagnosticsModule or require "../diagnostics"
	diagnosticsModule = loaded
	return loaded
end

local function notANumber<R...>(value: unknown): R...
	return diagnostics().raise("animation/no-codec", "numeric motion requires a number", {
		actual = diagnostics().describe(value),
		fix = "select runtime.motion(codec) for another value type",
	})
end

export type Codec<T> = {
	arity: number,

	encode: (value: T, out: { number }) -> (),
	decode: (components: { number }) -> T,

	normalise: ((components: { number }) -> ())?,
}

local numberCodec: Codec<number> = {
	arity = 1,
	encode = function(value: number, out: { number })
		if type(value) ~= "number" then
			return notANumber(value)
		end
		out[1] = value
	end,
	decode = function(components: { number }): number
		return components[1]
	end,
}

local function validate<T>(codec: Codec<T>)
	if
		type(codec) ~= "table"
		or type(codec.arity) ~= "number"
		or codec.arity < 1
		or codec.arity % 1 ~= 0
		or type(codec.encode) ~= "function"
		or type(codec.decode) ~= "function"
	then
		return diagnostics().raise("animation/codec-invalid", "the motion codec is not usable", {
			contract = "a codec needs a positive integer arity, an encode, and a decode",
		})
	end
end

return {
	diagnostics = diagnostics,
	notANumber = notANumber,
	number = numberCodec,
	validate = validate,
}
