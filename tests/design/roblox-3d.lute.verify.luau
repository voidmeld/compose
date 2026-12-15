--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../src/design-editor"
local Test = require "../harness"
local fs = require "@std/fs"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("the 3D design library under design", function()
	it("is the same library that the design editor exports", function()
		expect(Design.roblox3DLibrary):toBe(DesignEditor.roblox3DLibrary)
		expect(Design.roblox3DSchema):toBe(DesignEditor.roblox3DSchema)
	end)

	it("builds a 3D document schema without the editor", function()
		local schema = Design.roblox3DSchema()
		local document = Design.document.new("Probe", schema, "Model")
		local part
		document, part = Design.document.insert(document, schema, document.root.id, "Part")
		document = Design.document.change(document, schema, part, "size", { literal = { 2, 2, 2 } })
		expect(Design.document.validate(document, schema).root.id):toBe(document.root.id)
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
