--!strict

local Core = require "../../src/core"
local Design = require "../../src/design"
local DesignEditor = require "../../src/design-editor"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local schema = DesignEditor.roblox3DSchema()
local kinds = { meshId = "mesh", textureId = "texture" }

local function house(): Design.Document
	local document = Design.document.new("House", schema, "Model")
	local root = document.root.id
	local roof, wall, plain
	document, roof = Design.document.insert(document, schema, root, "Part")
	document = Design.document.rename(document, schema, roof, "Roof")
	document = Design.document.change(document, schema, roof, "size", { literal = { 8, 3, 4 } })
	document = Design.document.change(document, schema, roof, "meshId", { literal = "asset:town.roof.thatch" })
	document = Design.document.change(document, schema, roof, "textureId", { literal = "asset:town.thatch" })
	document, wall = Design.document.insert(document, schema, root, "Part")
	document = Design.document.rename(document, schema, wall, "Wall")
	document = Design.document.change(document, schema, wall, "meshId", { literal = "mesh://fixed" })
	document, plain = Design.document.insert(document, schema, root, "Part")
	document = Design.document.rename(document, schema, plain, "Broken")
	document = Design.document.change(document, schema, plain, "meshId", { literal = "asset: not an id" })
	return document
end

describe("design asset needs", function()
	it("lists every semantic asset a design names, with its field, kind, node and size", function()
		local needs = Design.assets.needs(house(), kinds)
		expect(#needs):toBe(2)
		expect(needs[1].id):toBe "town.roof.thatch"
		expect(needs[1].field):toBe "meshId"
		expect(needs[1].kind):toBe "mesh"
		expect(needs[1].node):toBe "Roof"
		expect(needs[1].nodeKind):toBe "Part"
		expect(needs[1].size):toEqual { 8, 3, 4 }
		expect(needs[2].id):toBe "town.thatch"
		expect(needs[2].kind):toBe "texture"
	end)

	it("reads the same needs from emitted design source", function()
		local source = Design.emit(house(), schema)
		local needs = Design.assets.needs(Design.parse(source, schema), kinds)
		expect(#needs):toBe(2)
		expect(needs[1].id):toBe "town.roof.thatch"
	end)

	it("resolves semantic assets when a design renders and leaves other values alone", function()
		local seen: { [string]: { [string]: Design.Literal? } } = {}
		local base: Design.Library = table.clone(schema)
		local built: { [string]: Design.Kind } = {}
		for name, kind in schema.kinds do
			local copy = table.clone(kind)
			copy.build = function(props: { [string]: Design.Resolved }, _children: { unknown }, label: string): unknown
				local record: { [string]: Design.Literal? } = {}
				for field, property in props do
					record[field] = property.literal
				end
				record.hasTexture = props.textureId ~= nil
				seen[label] = record
				return label
			end
			built[name] = copy
		end
		base.kinds = built
		local asked: { string } = {}
		local library = Design.assets.library(base, function(id: string, field: string): Design.Literal?
			table.insert(asked, `{field}:{id}`)
			return if id == "town.roof.thatch" then "mesh://delivered" else nil
		end)
		Core.withRootOwner(function()
			Design.render(house(), library)
		end)
		expect(seen.Roof.meshId):toBe "mesh://delivered"
		expect(seen.Roof.textureId):toBeNil()
		expect(seen.Roof.hasTexture):toBe(false)
		expect(seen.Wall.meshId):toBe "mesh://fixed"
		expect(seen.Broken.meshId):toBe "asset: not an id"
		table.sort(asked)
		expect(asked):toEqual { "meshId:town.roof.thatch", "textureId:town.thatch" }
	end)
end)

return nil
