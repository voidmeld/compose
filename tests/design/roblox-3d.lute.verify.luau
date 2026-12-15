--!strict

local Design = require "../../src/design"
local Roblox3D = require "../../src/design/roblox-3d-library"
local DesignEditor = require "../../src/design-editor"
local Test = require "../harness"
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
