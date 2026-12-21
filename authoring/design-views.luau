--!strict

local Design = require "../src/design"
local Diagnostics = require "./diagnostics"

export type DesignSource = {
	source: string,
	variants: { string }?,
}

export type DesignViewSpec = {
	library: Design.Library,
	designs: { DesignSource },
	emit: Design.EmitOptions?,
	extension: string?,
}

local function designViews(spec: DesignViewSpec): { [string]: string }
	if type(spec) ~= "table" or type(spec.designs) ~= "table" or type(spec.library) ~= "table" then
		return Diagnostics.raise("bake/not-a-spec", "Author.bake.designViews was not given a spec table", {
			actual = Diagnostics.describe(spec),
			expected = "a table with library and designs",
		})
	end
	local extension = spec.extension or ".luau"
	local files: { [string]: string } = {}
	local function add(document: Design.Document)
		local path = document.name .. extension
		if files[path] ~= nil then
			return Diagnostics.raise("bake/duplicate-id", ("two designs are named %q"):format(document.name), {
				entryId = document.name,
				contract = "each design and each variant writes one view module",
				fix = "give the variant its own name",
			})
		end
		files[path] = Design.emit(document, spec.library, spec.emit)
		return nil
	end
	for _, entry in spec.designs do
		local base = Design.parse(entry.source, spec.library)
		add(base)
		for _, code in entry.variants or {} do
			add(Design.variants.apply(base, Design.variants.parse(code), spec.library))
		end
	end
	return files
end

return {
	designViews = designViews,
}
