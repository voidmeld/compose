--!strict

local Design = require "../../src/design"
local Roblox3D = require "../../src/design/roblox-3d-library"
local DesignEditor = require "../../src/design-editor"
local Test = require "../harness"
local Lute = require "@verify/src/lute"
local fs = require "@std/fs"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("the 3D design library in the design folder", function()
	it("is the same library that the design editor exports", function()
		expect(Roblox3D.create):toBe(DesignEditor.roblox3DLibrary)
		expect(Roblox3D.schema):toBe(DesignEditor.roblox3DSchema)
	end)

	it("builds a 3D document schema without the editor", function()
		local schema = Roblox3D.schema()
		local document = Design.document.new("Probe", schema, "Model")
		local part
		document, part = Design.document.insert(document, schema, document.root.id, "Part")
		document = Design.document.change(document, schema, part, "size", { literal = { 2, 2, 2 } })
		expect(Design.document.validate(document, schema).root.id):toBe(document.root.id)
	end)

	it("offers every Enum.Material item that a part takes in each part kind", function()
		local enums = assert(Lute.fixture.load().enums)
		local expected: { string } = {}
		for _, item in assert(enums.Material) do
			if item.name ~= "Air" and item.name ~= "Water" then
				table.insert(expected, item.name)
			end
		end
		table.sort(expected)
		local schema = Roblox3D.schema()
		for _, name in { "Part", "MeshPart", "Seat" } do
			local options = table.clone(assert(schema.kinds[name].fields.material.options))
			table.sort(options)
			expect(options):toEqual(expected)
		end
	end)

	it("validates a part whose material is Plaster, CeramicTiles or Snow", function()
		local schema = Roblox3D.schema()
		for _, material in { "Plaster", "CeramicTiles", "Snow" } do
			local document = Design.document.new("Probe", schema, "Model")
			local part
			document, part = Design.document.insert(document, schema, document.root.id, "Part")
			document = Design.document.change(document, schema, part, "material", { literal = material })
			local validated = Design.document.validate(document, schema)
			expect(validated.root.children[1].id):toBe(part)
			expect(validated.root.children[1].props.material):toEqual { literal = material }
		end
		local empty = Design.document.new("Probe", schema, "Model")
		local document, part = Design.document.insert(empty, schema, empty.root.id, "Part")
		expect(function()
			Design.document.change(document, schema, part, "material", { literal = "Water" })
		end):toThrow "material must be one of its options"
	end)

	it("declares a Seat with the part fields and disabled, and round-trips its source", function()
		local schema = Roblox3D.schema()
		local seat = schema.kinds.Seat
		for _, key in
			{ "position", "rotation", "size", "shape", "color", "material", "transparency", "anchored", "canCollide" }
		do
			expect(seat.fields[key]):toEqual(schema.kinds.Part.fields[key])
		end
		expect(seat.fields.disabled.type):toBe "boolean"
		expect(seat.fields.disabled.default):toBe(false)
		expect(seat.fields.partClass):toBeNil()
		local document = Design.document.new("Probe", schema, "Model")
		local id
		document, id = Design.document.insert(document, schema, document.root.id, "Seat")
		document = Design.document.change(document, schema, id, "disabled", { literal = true })
		document = Design.document.change(document, schema, id, "material", { literal = "Leather" })
		Design.document.validate(document, schema)
		local source = Design.emit(document, schema)
		expect(string.find(source, "Design.Seat", 1, true) ~= nil):toBe(true)
		expect(Design.emit(Design.parse(source, schema), schema)):toBe(source)
	end)

	it("is not loaded by the design module itself", function()
		expect(string.find(fs.readFileToString "src/design/init.luau", "roblox-3d-library", 1, true)):toBe(nil)
	end)

	it("requires nothing from the design editor folder", function()
		for _, entry in fs.listDirectory "src/design" do
			if entry.type == "file" then
				local source = fs.readFileToString("src/design/" .. entry.name)
				expect(string.find(source, "design-editor", 1, true)):toBe(nil)
			end
		end
	end)
end)

return nil
