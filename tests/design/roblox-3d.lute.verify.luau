--!strict

local Design = require "../../src/design"
local Roblox3D = require "../../src/design/roblox-3d-library"
local DesignEditor = require "../../design-editor"
local Test = require "../harness"
local Lute = require "@verify/src/lute"
local fs = require "@std/fs"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("the 3D design library in the design folder", function()
	it("reads a returned scene literal without running its prelude or accepting executable values", function()
		local schema = Roblox3D.schema()
		local code = [[
local Project = require(script.Parent.Project)
local scene: Project.Document = {
 schema = "compose-design/1", library = "Roblox3D", name = "Display", nextId = 3,
 contract = { inputs = { { id = "widths", kind = "value", type = "list", preview = { 2, 1, 4 } } }, outputs = {} },
 root = { id = "n1", name = "Stand", kind = "Model", props = {}, children = {
  { id = "n2", name = "Top", kind = "Part", props = {
   size = { input = "widths" }, position = { literal = { 0, -2, 0 } }, canCollide = { literal = false },
  }, children = {} },
 } },
}
return scene
]]
		local scene = Design.parseScene(code, schema)
		local part = scene.root.children[1]
		expect(part.props.size.input):toBe "widths"
		expect(part.props.canCollide.literal):toBe(false)
		expect(scene.contract.inputs[1].preview):toEqual { 2, 1, 4 }
		for _, change in
			{
				{ "return scene", "return another" },
				{ "return scene", "scene.name = 'Other' return scene" },
				{ "false", "compute()" },
				{ "Roblox3D", "Other" },
				{ "n2", "n1" },
				{ "Part", "Missing" },
			}
		do
			local changed = string.gsub(code, change[1], change[2])
			local ok = pcall(Design.parseScene, changed, schema)
			expect(ok):toBe(false)
		end
	end)

	it("keeps preview rows, keys and alternative scene geometry in a direct table return", function()
		local scene = Design.parseScene(
			[[
return {
 schema = "compose-design/1", library = "Roblox3D", name = "Exhibit", nextId = 5,
 contract = { inputs = {
  { id = "items", kind = "value", type = "list", fields = {
    { id = "key", type = "string" }, { id = "finish", type = "string", options = {"wood","metal"} }, { id = "tint", type = "color" },
  }, preview = { {key = "Box", finish = "metal", tint = "#AABBCC"} } },
  { id = "mode", kind = "value", type = "string", required = true, options = {"single","all"}, preview = "all" },
 }, outputs = {} },
 root = { id = "n4", name = "Group", kind = "Model", props = {}, children = {
 { id = "n1", name = "Items", kind = "Array", props = {}, bind = { from = "items", key = "key" }, children = {
  { id = "n2", name = "Piece", nameField = "key", kind = "Part", props = { color = { item = "tint" } },
   children = {}, rowVariant = { item = "finish", cases = {
    { value = "metal", kind = "Part", props = { material = { literal = "Metal" } }, children = {} },
   } },
  },
 } },
 } },
 rootVariant = { input = "mode", value = "single", kind = "Model", props = {}, children = {
  { id = "n3", name = "Sample", kind = "Part", props = {}, children = {} },
 } },
}
]],
			Roblox3D.schema()
		)
		expect(assert(scene.root.children[1].bind).from):toBe "items"
		local item = scene.root.children[1].children[1]
		expect(item.nameField):toBe "key"
		expect(item.props.color.item):toBe "tint"
		expect(assert(item.rowVariant).cases[1].props.material.literal):toBe "Metal"
		expect(assert(assert(scene.rootVariant).children)[1].name):toBe "Sample"
	end)

	it("round-trips lighting, viewport and effect nodes with editable fields", function()
		local schema = Roblox3D.schema()
		local checks: { [string]: string } = {
			Atmosphere = "density",
			Sky = "skyboxUp",
			Clouds = "cover",
			BloomEffect = "threshold",
			SunRaysEffect = "spread",
			ColorCorrectionEffect = "tintColor",
			DepthOfFieldEffect = "farIntensity",
			Camera = "fieldOfView",
			Weld = "part0",
			Bone = "transform",
			Trail = "widthScale",
			Highlight = "fillColor",
			ParticleEmitter = "flipbookLayout",
			Beam = "brightness",
			Attachment = "axis",
			Part = "reflectance",
		}
		for kind, key in checks do
			local document = Design.document.new("Preview", schema, "WorldModel")
			document = Design.document.insert(document, schema, document.root.id, kind)
			expect(schema.kinds[kind].fields[key] ~= nil):toBe(true)
			local source = Design.emit(document, schema)
			expect(Design.emit(Design.parse(source, schema), schema)):toBe(source)
		end
	end)

	it("renders a native layer through its supplied constructor with bindings and children intact", function()
		local child = {}
		local parent = {}
		local function build(kind: string, props: { [unknown]: unknown }, name: string)
			return { kind = kind, props = props, name = name }
		end
		local mark = Roblox3D.renderLayer(
			build,
			"Decal",
			"Mark",
			{ image = "texture", transparency = 0.4, parent },
			{ Parent = parent, child }
		)
		expect(mark.kind):toBe "Decal"
		expect(mark.name):toBe "Mark"
		expect(mark.props.Parent):toBe(parent)
		expect(mark.props[1]):toBe(child)
		expect(mark.props[2]):toBe(parent)
		expect(mark.props.Texture):toBe "texture"
		expect(mark.props.Transparency):toBe(0.4)
		local weld =
			Roblox3D.renderLayer(build, "Weld", "Handle", { part0 = parent, part1 = child, c0 = parent, c1 = child })
		expect(weld.props.Part0):toBe(parent)
		expect(weld.props.Part1):toBe(child)
		expect(weld.props.C0):toBe(parent)
		expect(weld.props.C1):toBe(child)
		local wedge = Roblox3D.renderLayer(build, "Part", "Roof", { partClass = "WedgePart", transform = parent })
		expect(wedge.kind):toBe "WedgePart"
		expect(wedge.props.CFrame):toBe(parent)
		expect(wedge.props.Anchored):toBe(true)
		expect(function()
			Roblox3D.renderLayer(build, "Part", "Wall", { badKey = true })
		end):toThrow "badKey"
	end)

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

	it("declares massless on Part, MeshPart and Seat and a WeldConstraint with node references", function()
		local schema = Roblox3D.schema()
		for _, name in { "Part", "MeshPart", "Seat" } do
			local massless = schema.kinds[name].fields.massless
			expect(massless.type):toBe "boolean"
			expect(massless.group):toBe "Physics"
			expect(massless.default):toBe(false)
		end
		local weld = schema.kinds.WeldConstraint
		expect(weld.children):toBe "none"
		expect(weld.fields.part0):toEqual(schema.kinds.Motor6D.fields.part0)
		expect(weld.fields.part1):toEqual(schema.kinds.Motor6D.fields.part1)
		expect(weld.fields.enabled.default):toBe(true)
		local document = Design.document.new("Probe", schema, "Model")
		local head, visor, joint
		document, head = Design.document.insert(document, schema, document.root.id, "Part")
		document, visor = Design.document.insert(document, schema, head, "Part")
		document, joint = Design.document.insert(document, schema, visor, "WeldConstraint")
		document = Design.document.change(document, schema, visor, "anchored", { literal = false })
		document = Design.document.change(document, schema, visor, "massless", { literal = true })
		document = Design.document.change(document, schema, joint, "part0", { node = head })
		document = Design.document.change(document, schema, joint, "part1", { node = visor })
		document = Design.document.change(document, schema, joint, "enabled", { literal = false })
		expect(Design.document.validate(document, schema).root.id):toBe(document.root.id)
		local weldId: string = joint
		expect(function()
			Design.document.change(document, schema, weldId, "part0", { node = "missing" })
		end):toThrow "missing"
		local source = Design.emit(document, schema)
		expect(string.find(source, "Design.WeldConstraint", 1, true) ~= nil):toBe(true)
		expect(string.find(source, "massless = true", 1, true) ~= nil):toBe(true)
		expect(Design.emit(Design.parse(source, schema), schema)):toBe(source)
	end)

	it("welds a document part to a part that a node input supplies", function()
		local schema = Roblox3D.schema()
		local document = Design.document.new("Fitting", schema, "Model")
		local part, joint
		document, part = Design.document.insert(document, schema, document.root.id, "Part")
		document, joint = Design.document.insert(document, schema, document.root.id, "WeldConstraint")
		document = Design.document.setContract(document, schema, {
			inputs = { { id = "host", kind = "readable", type = "node" } },
			outputs = {},
		})
		document = Design.document.change(document, schema, joint, "part0", { node = part })
		document = Design.document.change(document, schema, joint, "part1", { input = "host" })
		local validated = Design.document.validate(document, schema)
		expect(validated.root.children[2].props.part1):toEqual { input = "host" }
		local source = Design.emit(document, schema)
		expect(string.find(source, "part1 = props.host", 1, true) ~= nil):toBe(true)
		expect(string.find(source, "host: Compose.ReadOnlyValue<Instance>", 1, true) ~= nil):toBe(true)
		expect(Design.emit(Design.parse(source, schema), schema)):toBe(source)
		local jointId: string = joint
		local partId: string = part
		local function contracted(input: Design.Input): Design.Document
			local changed = Design.document.copy(document)
			changed.contract = { inputs = { input }, outputs = {} }
			return changed
		end
		expect(function()
			Design.document.validate(contracted { id = "host", kind = "readable", type = "string" }, schema)
		end):toThrow "part1 references another node"
		expect(function()
			Design.document.validate(contracted { id = "host", kind = "cell", type = "node" }, schema)
		end):toThrow "Node input host is a value or readable"
		expect(function()
			Design.document.change(document, schema, partId, "color", { input = "host" })
		end):toThrow "color and input host do not match"
		expect(function()
			Design.document.change(document, schema, jointId, "part0", { input = "missing" })
		end):toThrow "part0 references another node"
	end)

	it("declares a mesh fallback and a SurfaceAppearance whose maps take semantic asset IDs", function()
		local schema = Roblox3D.schema()
		local fallback = schema.kinds.MeshPart.fields.fallback
		expect(fallback.type):toBe "boolean"
		expect(fallback.group):toBe "Mesh"
		expect(fallback.default):toBe(false)
		expect(schema.kinds.Part.fields.fallback):toBeNil()
		local appearance = schema.kinds.SurfaceAppearance
		expect(appearance.category):toBe "Surface"
		expect(appearance.children):toBe "none"
		for order, key in { "colorMap", "normalMap", "roughnessMap", "metalnessMap" } do
			expect(appearance.fields[key]):toEqual { type = "string", group = "Maps", order = order }
		end
		expect(appearance.fields.color.type):toBe "color"
		expect(appearance.fields.alphaMode.options):toEqual { "Overlay", "Transparency", "Opaque", "TintMask" }
		local document = Design.document.new("Probe", schema, "Model")
		local mesh, surface
		document, mesh = Design.document.insert(document, schema, document.root.id, "MeshPart")
		document = Design.document.change(document, schema, mesh, "meshId", { literal = "asset:props.crate" })
		document = Design.document.change(document, schema, mesh, "fallback", { literal = true })
		document, surface = Design.document.insert(document, schema, mesh, "SurfaceAppearance")
		document =
			Design.document.change(document, schema, surface, "colorMap", { literal = "asset:props.crate.color" })
		document =
			Design.document.change(document, schema, surface, "normalMap", { literal = "asset:props.crate.normal" })
		document = Design.document.change(document, schema, surface, "alphaMode", { literal = "Transparency" })
		document = Design.document.change(document, schema, surface, "color", { literal = "#E0C090" })
		local surfaceId: string = surface
		expect(function()
			Design.document.change(document, schema, surfaceId, "alphaMode", { literal = "Glass" })
		end):toThrow "alphaMode must be one of its options"
		Design.document.validate(document, schema)
		local needs = Design.assets.needs(document, { meshId = "mesh", colorMap = "texture", normalMap = "texture" })
		expect(#needs):toBe(3)
		expect(needs[1].id):toBe "props.crate"
		expect(needs[2].id):toBe "props.crate.color"
		expect(needs[2].kind):toBe "texture"
		expect(needs[2].nodeKind):toBe "SurfaceAppearance"
		expect(needs[3].field):toBe "normalMap"
		local source = Design.emit(document, schema)
		expect(string.find(source, "Design.SurfaceAppearance", 1, true) ~= nil):toBe(true)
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
