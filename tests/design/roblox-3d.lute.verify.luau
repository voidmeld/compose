--!strict
local Design, Roblox3D = require "../../src/design", require "../../src/design/roblox-3d-library"
local DesignEditor, Test, Support = require "../../design-editor", require "../harness", require "../support"
local Lute, fs = require "@verify/src/lute", require "@std/fs"
local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc, schema, expectThrows = Design.document, Roblox3D.schema(), Support.invalidCall
local kinds, emptyModel = schema.kinds, Doc.new("Probe", schema, "Model")
local function expectEqual(a: unknown, b: unknown)
	expect(a):toEqual(b)
end
local function add(
	d: Design.Document,
	p: string,
	k: string,
	lits: { [string]: Design.Literal }?
): (Design.Document, string)
	local id
	d, id = Doc.insert(d, schema, p, k)
	if lits then
		for field, literal in lits do
			d = Doc.change(d, schema, id, field, { literal = literal })
		end
	end
	return d, id
end
local function expectRoundTrip(d: Design.Document, ...: string)
	local s = Design.emit(d, schema)
	expect(Design.emit(Design.parse(s, schema), schema)):toBe(s)
	for _, w in { ... } do
		expect(s):toContain(w)
	end
end
describe("the 3D design library in the design folder", function()
	it("reads a returned scene literal without running its prelude or accepting executable values", function()
		local code =
			'local Project = require(script.Parent.Project)\nlocal scene: Project.Document = { schema = "compose-design/1", library = "Roblox3D", name = "Display", nextId = 3, contract = { inputs = { { id = "widths", kind = "value", type = "list", preview = { 2, 1, 4 } } }, outputs = {} }, root = { id = "n1", name = "Stand", kind = "Model", props = {}, children = { { id = "n2", name = "Top", kind = "Part", props = { size = { input = "widths" }, position = { literal = { 0, -2, 0 } }, canCollide = { literal = false } }, children = {} } } } }\nreturn scene\n'
		local sc = Design.parseScene(code, schema)
		local p = sc.root.children[1].props
		expectEqual(
			{ p.size.input, p.canCollide.literal, sc.contract.inputs[1].preview },
			{ "widths", false, { 2, 1, 4 } }
		)
		local edits =
			"return scene|return another;return scene|scene.name = 'Other' return scene;false|compute();Roblox3D|Other;n2|n1;Part|Missing"
		for a, b in string.gmatch(edits, "([^;|]+)|([^;]+)") do
			expectThrows("", Design.parseScene, string.gsub(code, assert(a), assert(b)), schema)
		end
	end)
	it("keeps preview rows, keys and alternative scene geometry in a direct table return", function()
		local src =
			'return { schema = "compose-design/1", library = "Roblox3D", name = "Exhibit", nextId = 5, contract = { inputs = { { id = "items", kind = "value", type = "list", fields = { { id = "key", type = "string" }, { id = "finish", type = "string", options = {"wood","metal"} }, { id = "tint", type = "color" } }, preview = { {key = "Box", finish = "metal", tint = "#AABBCC"} } }, { id = "mode", kind = "value", type = "string", required = true, options = {"single","all"}, preview = "all" } }, outputs = {} }, root = { id = "n4", name = "Group", kind = "Model", props = {}, children = { { id = "n1", name = "Items", kind = "Array", props = {}, bind = { from = "items", key = "key" }, children = { { id = "n2", name = "Piece", nameField = "key", kind = "Part", props = { color = { item = "tint" } }, children = {}, rowVariant = { item = "finish", cases = { { value = "metal", kind = "Part", props = { material = { literal = "Metal" } }, children = {} } } } } } } } }, rootVariant = { input = "mode", value = "single", kind = "Model", props = {}, children = { { id = "n3", name = "Sample", kind = "Part", props = {}, children = {} } } } }'
		local sc = Design.parseScene(src, schema)
		local item = sc.root.children[1].children[1]
		expectEqual(
			{ assert(sc.root.children[1].bind).from, item.nameField, item.props.color.item },
			{ "items", "key", "tint" }
		)
		local rv, rvc =
			assert(item.rowVariant).cases[1].props.material.literal, assert(assert(sc.rootVariant).children)[1].name
		expectEqual({ rv, rvc }, { "Metal", "Sample" })
	end)
	it("round-trips lighting, viewport and effect nodes with editable fields", function()
		local wm, pairs =
			Doc.new("Preview", schema, "WorldModel"),
			"Atmosphere:density Sky:skyboxUp Clouds:cover BloomEffect:threshold SunRaysEffect:spread ColorCorrectionEffect:tintColor DepthOfFieldEffect:farIntensity Camera:fieldOfView Weld:part0 Bone:transform Trail:widthScale Highlight:fillColor ParticleEmitter:flipbookLayout Beam:brightness Attachment:axis Part:reflectance"
		for k, f in string.gmatch(pairs, "(%w+):(%w+)") do
			expect(kinds[assert(k)].fields[assert(f)] ~= nil):toBe(true)
			expectRoundTrip((Doc.insert(wm, schema, "n1", assert(k))))
		end
	end)
	it("renders a native layer through its supplied constructor with bindings and children intact", function()
		local c, p, renderLayer = {}, {}, Roblox3D.renderLayer
		local function build(kind: string, props: { [unknown]: unknown }, name: string)
			return { kind = kind, props = props, name = name }
		end
		local m = renderLayer(build, "Decal", "Mark", { image = "texture", transparency = 0.4, p }, { Parent = p, c })
		local w = renderLayer(build, "Weld", "Handle", { part0 = p, part1 = c, c0 = p, c1 = c })
		local g = renderLayer(build, "Part", "Roof", { partClass = "WedgePart", transform = p })
		local mp, wp, gp = m.props, w.props, g.props
		expectEqual({ m.kind, m.name, mp.Texture, mp.Transparency }, { "Decal", "Mark", "texture", 0.4 })
		expectEqual({ mp.Parent == p, mp[1] == c, mp[2] == p }, { true, true, true })
		expectEqual({ wp.Part0 == p, wp.Part1 == c, wp.C0 == p, wp.C1 == c }, { true, true, true, true })
		expectEqual({ g.kind, gp.CFrame == p, gp.Anchored }, { "WedgePart", true, true })
		expectThrows("badKey", renderLayer, build, "Part", "Wall", { badKey = true })
	end)
	it("is the same library that the design editor exports", function()
		expect(Roblox3D.create):toBe(DesignEditor.roblox3DLibrary)
		expect(Roblox3D.schema):toBe(DesignEditor.roblox3DSchema)
	end)
	it("builds a 3D document schema without the editor", function()
		local d = add(emptyModel, "n1", "Part", { size = { 2, 2, 2 } })
		expect(Doc.validate(d, schema).root.id):toBe(d.root.id)
	end)
	it("offers every Enum.Material item that a part takes in each part kind", function()
		local want: { string } = {}
		for _, item in assert(assert(Lute.fixture.load().enums).Material) do
			if item.name ~= "Air" and item.name ~= "Water" then
				table.insert(want, item.name)
			end
		end
		table.sort(want)
		for _, name in { "Part", "MeshPart", "Seat" } do
			local opts = table.clone(assert(kinds[name].fields.material.options))
			table.sort(opts)
			expectEqual(opts, want)
		end
	end)
	it("validates a part whose material is Plaster, CeramicTiles or Snow", function()
		for _, m in { "Plaster", "CeramicTiles", "Snow" } do
			local d, part = add(emptyModel, "n1", "Part", { material = m })
			local c = Doc.validate(d, schema).root.children[1]
			expectEqual({ c.id, c.props.material }, { part, { literal = m } })
		end
		local d, part = Doc.insert(emptyModel, schema, "n1", "Part")
		expectThrows(
			"material must be one of its options",
			Doc.change,
			d,
			schema,
			part,
			"material",
			{ literal = "Water" }
		)
	end)
	it("declares a Seat with the part fields and disabled, and round-trips its source", function()
		local sf, pf = kinds.Seat.fields, kinds.Part.fields
		for _, k in string.split("position rotation size shape color material transparency anchored canCollide", " ") do
			expectEqual(sf[k], pf[k])
		end
		expectEqual({ sf.disabled.type, sf.disabled.default, sf.partClass == nil }, { "boolean", false, true })
		local d = add(emptyModel, "n1", "Seat", { disabled = true, material = "Leather" })
		Doc.validate(d, schema)
		expectRoundTrip(d, "Design.Seat")
	end)
	it("declares massless on Part, MeshPart and Seat and a WeldConstraint with node references", function()
		for _, n in { "Part", "MeshPart", "Seat" } do
			local m = kinds[n].fields.massless
			expectEqual({ m.type, m.group, m.default }, { "boolean", "Physics", false })
		end
		local wf, mf = kinds.WeldConstraint.fields, kinds.Motor6D.fields
		expectEqual(
			{ kinds.WeldConstraint.children, wf.part0, wf.part1, wf.enabled.default },
			{ "none", mf.part0, mf.part1, true }
		)
		local d, head = add(emptyModel, "n1", "Part")
		local visor, joint
		d, visor = add(d, head, "Part", { anchored = false, massless = true })
		d, joint = add(d, visor, "WeldConstraint", { enabled = false })
		d = Doc.change(Doc.change(d, schema, joint, "part0", { node = head }), schema, joint, "part1", { node = visor })
		expect(Doc.validate(d, schema).root.id):toBe(d.root.id)
		expectThrows("missing", Doc.change, d, schema, joint, "part0", { node = "missing" })
		expectRoundTrip(d, "Design.WeldConstraint", "massless = true")
	end)
	it("welds a document part to a part that a node input supplies", function()
		local d, part = add(Doc.new("Fitting", schema, "Model"), "n1", "Part")
		local joint
		d, joint = add(d, "n1", "WeldConstraint")
		d = Doc.setContract(d, schema, { inputs = { { id = "host", kind = "readable", type = "node" } }, outputs = {} })
		d = Doc.change(
			Doc.change(d, schema, joint, "part0", { node = part }),
			schema,
			joint,
			"part1",
			{ input = "host" }
		)
		expectEqual(Doc.validate(d, schema).root.children[2].props.part1, { input = "host" })
		expectRoundTrip(d, "part1 = props.host", "host: Compose.ReadOnlyValue<Instance>")
		local errs: { { i: Design.Input, m: string } } = {
			{ i = { id = "host", kind = "readable", type = "string" }, m = "part1 references another node" },
			{ i = { id = "host", kind = "cell", type = "node" }, m = "Node input host is a value or readable" },
		}
		for _, e in errs do
			local c = Doc.copy(d)
			c.contract = { inputs = { e.i }, outputs = {} }
			expectThrows(e.m, Doc.validate, c, schema)
		end
		expectThrows("color and input host do not match", Doc.change, d, schema, part, "color", { input = "host" })
		expectThrows("part0 references another node", Doc.change, d, schema, joint, "part0", { input = "missing" })
	end)
	it("declares a mesh fallback and a SurfaceAppearance whose maps take semantic asset IDs", function()
		local fb, app = kinds.MeshPart.fields.fallback, kinds.SurfaceAppearance
		expectEqual(
			{ fb.type, fb.group, fb.default, kinds.Part.fields.fallback == nil },
			{ "boolean", "Mesh", false, true }
		)
		expectEqual({ app.category, app.children, app.fields.color.type }, { "Surface", "none", "color" })
		for i, k in { "colorMap", "normalMap", "roughnessMap", "metalnessMap" } do
			expectEqual(app.fields[k], { type = "string", group = "Maps", order = i })
		end
		expectEqual(app.fields.alphaMode.options, { "Overlay", "Transparency", "Opaque", "TintMask" })
		local d, mesh = add(emptyModel, "n1", "MeshPart", { meshId = "asset:props.crate", fallback = true })
		local sa: { [string]: Design.Literal } = {
			colorMap = "asset:props.crate.color",
			normalMap = "asset:props.crate.normal",
			alphaMode = "Transparency",
			color = "#E0C090",
		}
		local s
		d, s = add(d, mesh, "SurfaceAppearance", sa)
		expectThrows(
			"alphaMode must be one of its options",
			Doc.change,
			d,
			schema,
			s,
			"alphaMode",
			{ literal = "Glass" }
		)
		Doc.validate(d, schema)
		local n = Design.assets.needs(d, { meshId = "mesh", colorMap = "texture", normalMap = "texture" })
		expectEqual(
			{ #n, n[1].id, n[2].id, n[2].kind, n[2].nodeKind, n[3].field },
			{ 3, "props.crate", "props.crate.color", "texture", "SurfaceAppearance", "normalMap" }
		)
		expectRoundTrip(d, "Design.SurfaceAppearance")
	end)
	it("is not loaded by the design module itself", function()
		expect(string.find(fs.readFileToString "src/design/init.luau", "roblox-3d-library", 1, true)):toBe(nil)
	end)
	it("requires nothing from the design editor folder", function()
		for _, e in fs.listDirectory "src/design" do
			if e.type == "file" then
				expect(string.find(fs.readFileToString("src/design/" .. e.name), "design-editor", 1, true)):toBe(nil)
			end
		end
	end)
end)
return nil
