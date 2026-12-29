--!strict
local Core, Design = require "../../src/core", require "../../src/design"
local DesignEditor, Test = require "../../design-editor", require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local schema, kinds = DesignEditor.roblox3DSchema(), { meshId = "mesh", textureId = "texture" }
local function house(): Design.Document
	local document = Design.document.new("House", schema, "Model")
	local function part(name: string, props: { { field: string, literal: Design.Literal } })
		local id
		document, id = Design.document.insert(document, schema, document.root.id, "Part")
		document = Design.document.rename(document, schema, id, name)
		for _, prop in props do
			document = Design.document.change(document, schema, id, prop.field, { literal = prop.literal })
		end
	end
	part("Roof", {
		{ field = "size", literal = { 8, 3, 4 } },
		{ field = "meshId", literal = "asset:town.roof.thatch" },
		{ field = "textureId", literal = "asset:town.thatch" },
	})
	part("Wall", { { field = "meshId", literal = "mesh://fixed" } })
	part("Broken", { { field = "meshId", literal = "asset: not an id" } })
	return document
end
describe("design asset needs", function()
	it("lists every semantic asset a design names, with its field, kind, node and size", function()
		local n = Design.assets.needs(house(), kinds)
		expect({ #n, n[1].id, n[1].field, n[1].kind, n[1].node }):toEqual {
			2,
			"town.roof.thatch",
			"meshId",
			"mesh",
			"Roof",
		}
		expect({ n[1].nodeKind, n[1].size, n[2].id, n[2].kind }):toEqual { "Part", { 8, 3, 4 }, "town.thatch", "texture" }
	end)
	it("reads the same needs from emitted design source", function()
		local n = Design.assets.needs(Design.parse(Design.emit(house(), schema), schema), kinds)
		expect({ #n, n[1].id }):toEqual { 2, "town.roof.thatch" }
	end)
	it("resolves semantic assets when a design renders and leaves other values alone", function()
		local seen: { [string]: { mesh: Design.Literal?, texture: Design.Literal?, textured: boolean } } = {}
		local asked: { string } = {}
		local base = table.clone(schema)
		base.kinds = {}
		for name, kind in schema.kinds do
			local c = table.clone(kind)
			c.build = function(props: { [string]: Design.Resolved }, _: { unknown }, label: string): unknown
				local mesh, texture = props.meshId, props.textureId
				seen[label] = {
					mesh = if mesh then mesh.literal else nil,
					texture = if texture then texture.literal else nil,
					textured = texture ~= nil,
				}
				return label
			end
			base.kinds[name] = c
		end
		local lib = Design.assets.library(base, function(id: string, field: string): Design.Literal?
			table.insert(asked, `{field}:{id}`)
			return if id == "town.roof.thatch" then "mesh://delivered" else nil
		end)
		Core.withRootOwner(function()
			Design.render(house(), lib)
		end)
		table.sort(asked)
		expect({ seen.Roof.mesh, seen.Roof.texture == nil, seen.Roof.textured }):toEqual {
			"mesh://delivered",
			true,
			false,
		}
		expect({ seen.Wall.mesh, seen.Broken.mesh }):toEqual { "mesh://fixed", "asset: not an id" }
		expect(asked):toEqual { "meshId:town.roof.thatch", "textureId:town.thatch" }
	end)
end)
return nil
