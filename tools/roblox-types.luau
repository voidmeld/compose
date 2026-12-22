--!strict

local fs = require "@std/fs"

local version = assert(
	string.match(fs.readFileToString "rokit.toml", '"JohnnyMorganz/luau%-lsp@([^"]+)"'),
	"rokit.toml pins luau-lsp"
)

return table.freeze {
	version = version,
	url = `https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/{version}/scripts/globalTypes.d.luau`,
	sha256 = "e722cb7e0c4f50402f29c1d60d45fa9be107a5166627b0d3fa503c307df4069f",
}
