--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local makeLink = require "./make-link"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local solid = bench.solid
local Doc = Design.document
local draft, authored = Fixtures.draft, Fixtures.authored
local sceneOf, built = Fixtures.sceneOf, Fixtures.built
local accept, refuse = Fixtures.accept, Fixtures.refuse
local roundTrip = Fixtures.roundTrip
local mountDesign, expectProps = Fixtures.mountDesign, Fixtures.expectProps
local positionX, projectTip = Fixtures.positionX, Fixtures.projectTip

type Bindings = { [string]: Design.Resolved }
type Sample = Design.Literal?

describe("host-neutral design editor", function()
	solid(
		"edits canonical nested 3D Designs and refreshes an assembly from one readable source while preserving selection",
		function(w)
			local Vector3, CFrame = w.values.Vector3, w.values.CFrame
			local fadeInput: Design.Input =
				{ id = "fade", kind = "readable", type = "number", required = true, preview = 0.2 }
			local function canonical(name: string, collision: boolean): string
				local design = draft(w.library, name, "Model")
				design.contract {
					Fixtures.NAME_INPUT,
					fadeInput,
					{ id = "offset", kind = "value", type = "vector3", required = true, preview = { 0, 0, 0 } },
					{ id = "detail", kind = "value", type = "slot" },
				}
				design.doc.root.nameInput = "name"
				design.set("n1", { position = { input = "offset" } })
				local literals: Fixtures.Literals =
					{ size = { 2, 4, 6 }, position = { 1, 2, 3 }, canCollide = collision }
				design.add("n1", "Part", authored(literals, { transparency = { input = "fade" } }), "Geometry")
				return Design.emit((Doc.insertSlot(design.doc, w.library, "n1", "detail")), w.library)
			end
			local texts: { [string]: string } = { Wall = canonical("Wall", true), Brace = canonical("Brace", false) }
			local sources = Compose.cell(texts)
			local function replaceSource(name: string, source: string)
				local nextSources = table.clone(sources:peek())
				nextSources[name] = source
				sources:set(nextSources)
			end
			local function imported(name: string): Design.Import
				return {
					source = Compose.formula(function(use: Compose.Use): string
						return use(sources)[name]
					end),
					call = "Pieces." .. name,
					save = function(expected: string, generated: string): boolean
						if sources:peek()[name] ~= expected then
							return false
						end
						replaceSource(name, generated)
						return true
					end,
				}
			end
			local library = Design.imports(w.library, { Wall = imported "Wall", Brace = imported "Brace" })
			local assembly = draft(library, "Assembly", "Model")
			assembly.contract { fadeInput }
			local ids: { string } = {}
			for index, name in { "Wall", "Brace" } do
				local literals: Fixtures.Literals = { offset = { index * 10, 0, 0 } }
				local id =
					assembly.add("n1", name, authored(literals, { fade = { input = "fade" } }), name .. "Instance")
				assembly.content(id, "detail", "Part")
				table.insert(ids, id)
			end
			local link = makeLink(Design.emit(assembly.doc, library), false)
			local fade = Compose.cell<<Sample>>(0.2)
			local editor = w.open {
				library = library,
				document = assembly.doc,
				unsized = true,
				bindings = { fade = { readable = fade } },
				link = link.store,
			}
			local scene = sceneOf(editor)
			for index, id in ids do
				local model = built(editor, id)
				local geometry, pivot = w.find(model, "Geometry"), w.find(model, "Pivot")
				expect({ model.Name, #model:GetChildren() }):toEqual { ({ "WallInstance", "BraceInstance" })[index], 3 }
				local frame = CFrame.new(index * 10 + 1, 2, 3)
				expectProps(geometry, { CanCollide = index == 1, Size = Vector3.new(2, 4, 6), CFrame = frame })
				expectProps(pivot, { CanCollide = false, CFrame = CFrame.new(index * 10, 0, 0) })
			end
			local wall = ids[1]
			local retained = scene.nodes[wall]
			w.set(fade, 0.6)
			expect({ scene.nodes[wall], w.find(retained, "Geometry").Transparency }):toEqual { retained, 0.6 }
			editor.session.select(wall)
			accept(editor, { action = "OpenDesign" })
			local nested = assert(editor.nested())
			expect(w.find(editor.root, "ComposeDesignShortcuts").Enabled):toBe(false)
			nested.session.select "n2"
			w.apply(nested, { action = "Change", field = "size", value = { literal = { 8, 4, 6 } } })
			expect(w.find(scene.nodes[wall], "Geometry").Size):toBe(Vector3.new(8, 4, 6))
			local changedSource = sources:peek().Wall
			w.apply(nested, { action = "Undo" })
			expect(sources:peek().Wall):toBe(texts.Wall)
			w.apply(nested, { action = "Redo" })
			expect(sources:peek().Wall):toBe(changedSource)
			local external = draft(w.library, Design.parse(changedSource, w.library))
			expect(Design.emit(external.doc, w.library)):toBe(changedSource)
			expect(editor.session.selection:peek()):toEqual { wall }
			expect(nested.session.selection:peek()):toEqual { "n2" }
			external.add("n1", "Part", nil, "Extra", 1)
			replaceSource("Wall", Design.emit(external.doc, w.library))
			w.settle()
			expect(nested.session.selected:peek()):toBe "n3"
			expect(w.find(scene.nodes[wall], "Extra").Parent):toBe(built(editor, wall))
			local extended = sources:peek().Wall
			expect(Design.emit(Design.parse(extended, w.library), w.library)):toBe(extended)
			expect(editor.session.selection:peek()):toEqual { wall }
			accept(editor, { action = "CloseDesign" })
			expect(w.find(editor.root, "ComposeDesignShortcuts").Enabled):toBe(true)
			assembly.set(wall, authored { offset = { 30, 0, 0 } })
			link.announce(Design.emit(assembly.doc, library))
			w.settle()
			expect(w.find(scene.nodes[wall], "Pivot").CFrame):toBe(CFrame.new(30, 0, 0))
			expect(editor.session.selection:peek()):toEqual { wall }
			expect(Design.emit(Design.parse(link.state.source, library), library)):toBe(link.state.source)
			expect(Design.emit(Design.parse(texts.Brace, w.library), w.library)):toBe(texts.Brace)
			expect(#Fixtures.rootOf(editor).children):toBe(2)
		end
	)

	solid("uses a descendant primary part without adding a pivot or erasing its offset", function(w)
		local design = draft(w.library, w.document)
		design.set(w.document.root.id, authored({ position = { 4, 5, 6 } }, { primaryPart = { node = w.first } }))
		design.set(w.first, authored { position = { 1, 2, 3 } })
		local editor = w.open { document = design.doc }
		local body = built(editor, w.first)
		local model = assert(body.Parent)
		expect({ model.PrimaryPart, body.CFrame }):toEqual { body, w.values.CFrame.new(5, 7, 9) }
		expect(model:FindFirstChild "Pivot"):toBeNil()
		roundTrip(design.doc, w.library)
	end)

	solid("rejects an invalid primary part and unwinds the model", function(w)
		local root = w.document.root.id
		local design = draft(w.library, w.document)
		local folder, inner = design.add(root, "Folder"), design.add(root, "Model")
		for _, target in { folder, w.first } do
			local owner = if target == folder then root else inner
			local value = Doc.change(design.doc, w.library, owner, "primaryPart", { node = target })
			expect(function()
				mountDesign(w, value, w.library)
			end):toThrow "Model primaryPart must reference a descendant BasePart"
			Support.expectClean(w)
		end
	end)

	solid("joins two parts with a motor at its design frames and animates a model through its controller", function(w)
		local CFrame, root = w.values.CFrame, w.document.root.id
		local design = draft(w.library, w.document)
		local arm = design.add(root, "Part", nil, "RightUpperArm")
		local frames: Fixtures.Literals = { c0Position = { 1.5, 0.5, 0 }, c1Rotation = { 0, 90, 0 } }
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { node = arm } }
		design.add(arm, "Motor6D", authored(frames, ends), "RightShoulder")
		local controller = design.add(root, "AnimationController")
		design.set(arm, authored { anchored = false })
		local editor = w.open { document = design.doc }
		local torso = built(editor, w.first)
		local model = assert(torso.Parent)
		local upper = assert(model:FindFirstChild "RightUpperArm")
		local motor = assert(upper:FindFirstChildWhichIsA "Motor6D")
		expectProps(motor, { Name = "RightShoulder", Part0 = torso, Part1 = upper, C0 = CFrame.new(1.5, 0.5, 0) })
		expect({ upper.Anchored, torso.Anchored }):toEqual { false, true }
		expect(motor.C1 ~= CFrame.new(0, 0, 0)):toBe(true)
		local animated = assert(model:FindFirstChildWhichIsA "AnimationController")
		expect(animated:FindFirstChildWhichIsA "Animator" ~= nil):toBe(true)
		expect(Doc.find(design.doc.root, controller) ~= nil):toBe(true)
		roundTrip(design.doc, w.library)
	end)

	solid("renders beams with forward attachment references and preserves attachment children", function(w)
		local design = draft(w.library, w.document)
		local beamId = design.add(w.first, "Beam")
		local first = design.add(w.first, "Attachment", nil, "BeamStart")
		local second = design.add(w.first, "Attachment", nil, "BeamEnd")
		local light = design.add(second, "PointLight")
		local ends: Fixtures.Props = { attachment0 = { node = first }, attachment1 = { node = second } }
		design.set(beamId, authored({ width0 = 0.7, color = "#00FF00", transparency = 0.2 }, ends))
		local editor = w.open { document = design.doc }
		local part = built(editor, w.first)
		local beam = assert(part:FindFirstChildWhichIsA "Beam")
		expectProps(beam, { Attachment0 = w.find(part, "BeamStart"), Attachment1 = w.find(part, "BeamEnd") })
		local green = w.values.ColorSequence.new(w.values.Color3.new(0, 1, 0))
		expectProps(beam, { Color = green, Transparency = w.values.NumberSequence.new(0.2) })
		expect(w.find(part, Fixtures.child(editor, light).name).Parent):toBe(beam.Attachment1)
		expect(beam.Width0):toBeCloseTo(0.7, 0.0001)
		roundTrip(design.doc, w.library)
		accept(editor, { action = "Guides", enabled = false })
		accept(editor, { action = "Pan", x = 20, y = 10 })
		refuse(editor, { action = "ActualSize", enabled = true })
		editor.dispose()
		Support.expectClean(w)
		w.mount { document = design.doc }
	end)

	solid("renders a 3D scene, raycasts the centre and commits a vector3 inspector edit", function(w)
		local editor, session = w.open()
		expect(editor.canvas.current().stage):toBeNil()
		local scene = sceneOf(editor)
		scene.fit()
		expect(Fixtures.pickCenter(w, editor)):toBe(w.first)
		w.select(session, w.first)
		local x = w.find(w.find(w.find(editor.root, "DesignInspector"), "position"), "X")
		x.Text = "4"
		w.fire(x, "FocusLost")
		w.settle()
		expect(positionX(w, scene.nodes[w.first])):toBeCloseTo(4, 0.001)
		w.undo(session)
		expect(positionX(w, scene.nodes[w.first])):toBeCloseTo(0, 0.001)
	end)

	solid("translates through a raycast gizmo, commits once, and orbits without changing the document", function(w)
		local editor, session = w.mount()
		local scene = sceneOf(editor)
		for _, selection in { w.first, "n1" } do
			w.select(session, selection)
			scene.fit()
			local x, y = projectTip(w, scene)
			w.emulator.clearLog()
			w.begin(scene.viewport, x, y)
			w.move(x + 60, y)
			local written = false
			for _, entry in w.emulator.log() do
				local moved = entry.operation == "setProperty" and entry.key == "CFrame"
				written = written or (moved and entry.node == scene.nodes[w.first])
			end
			expect({ written, session.canUndo:peek() }):toEqual { true, false }
			w.drop(x + 60, y)
			expect(positionX(w, scene.nodes[w.first]) > 0):toBe(true)
			w.undo(session)
			expect(positionX(w, scene.nodes[w.first])):toBeCloseTo(0, 0.001)
			expect(session.canUndo:peek()):toBe(false)
			local before = positionX(w, scene.camera)
			w.drag(scene.viewport, x, y, x + 30, y + 10, "MouseButton2")
			local moved = math.abs(positionX(w, scene.camera) - before)
			expect({ moved > 0.1, session.canUndo:peek() }):toEqual { true, false }
		end
	end)

	solid("preserves YXZ rotation when the 3D library builds through Host", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		w.change(session, { rotation = { 30, 45, 60 } })
		local CFrame = w.values.CFrame
		local rotation = CFrame.fromEulerAnglesYXZ(math.rad(30), math.rad(45), math.rad(60))
		local actual = { w.environment.invoke(w.read(built(editor, w.first), "CFrame"), "GetComponents") }
		for index, component in { (CFrame.new(0, 3, 0) * rotation):GetComponents() } do
			local value = actual[index]
			assert(type(value) == "number")
			expect(value):toBeCloseTo(component, 1e-5)
		end
	end)

	solid("welds a massless unanchored fitting to a part through node references", function(w)
		local design = draft(w.library, w.document)
		local literals: Fixtures.Literals =
			{ size = { 0.2, 0.2, 0.2 }, anchored = false, canCollide = false, massless = true }
		local visor = design.add(w.document.root.id, "Part", authored(literals), "Visor")
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { node = visor } }
		local weld = design.add(visor, "WeldConstraint", ends, "VisorWeld")
		local editor, session = w.open { document = design.doc }
		local head = built(editor, w.first)
		local fitting = assert(assert(head.Parent):FindFirstChild "Visor")
		local joint = assert(fitting:FindFirstChildWhichIsA "WeldConstraint")
		expect({ joint.Name, joint.Part0, joint.Part1, joint.Enabled }):toEqual { "VisorWeld", head, fitting, true }
		expect({ fitting.Massless, fitting.Anchored, head.Massless }):toEqual { true, false, false }
		session.select(weld)
		w.change(session, { enabled = false })
		local rebuilt = assert(built(editor, w.first).Parent)
		expect(w.find(rebuilt, "VisorWeld").Enabled):toBe(false)
		roundTrip(session.document:peek(), w.library)
	end)

	solid("welds a rendered fitting to a part outside the document through a node input", function(w)
		local design = draft(w.library, w.document)
		design.contract { { id = "host", kind = "readable", type = "node" } }
		design.set(w.first, authored { anchored = false })
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { input = "host" } }
		design.add(w.first, "WeldConstraint", ends)
		local rig = w.env.createInstance "Part"
		rig.Name = "Head"
		rig.Parent = w.env.root
		local host = Compose.cell<<unknown>>(rig)
		local stop, root = mountDesign(w, design.doc, w.library, { bindings = { host = { node = host } } })
		w.settle()
		local joint = assert(Support.instance(root):FindFirstChildWhichIsA("WeldConstraint", true))
		expect({ joint.Part0, joint.Part1, rig.Parent }):toEqual { assert(joint.Parent), rig, w.env.root }
		local editor = w.open { document = design.doc }
		local fitting = built(editor, w.first)
		local unbound = assert(fitting:FindFirstChildWhichIsA "WeldConstraint")
		expect({ unbound.Part0, unbound.Part1 }):toEqual { fitting, nil }
		editor.dispose()
		stop()
		expect(rig.Parent):toBe(w.env.root)
		rig:Destroy()
	end)

	solid("renders a live 3D scene whose model shows a conditional part and a bound list of parts", function(w)
		local root = w.document.root.id
		local design = draft(w.library, w.document)
		design.contract {
			{ id = "lit", kind = "readable", type = "boolean" },
			{ id = "rows", kind = "readable", type = "list", fields = { { id = "id", type = "string" } } },
		}
		design.set(root, authored { position = { 10, 0, 0 } })
		local lamp = design.add(root, "Part", authored { position = { 0, 1, 0 } }, "Lamp")
		local crate = design.add(root, "Part", authored { position = { 0, 0, 2 } })
		local fitting = design.add(w.first, "Part", authored { position = { 0, 4, 0 } }, "Fitting")
		design.show(lamp, "lit")
		design.show(fitting, "lit")
		design.bind(root, "rows", "id", crate)
		assert((Doc.find(design.doc.root, crate))).nameField = "id"
		Doc.validate(design.doc, w.library)
		local source = roundTrip(design.doc, w.library)
		expect(source):toContain "Compose.show(props.lit"
		expect(source):toContain "Compose.keyed {"
		local lit = Compose.cell<<Sample>>(true)
		local rows = Compose.cell<<{ Design.Row }>> { { id = "first" } }
		local bindings: Bindings = { lit = { readable = lit }, rows = { rows = rows } }
		local stop, mounted = mountDesign(w, design.doc, w.library, { bindings = bindings })
		w.settle()
		local function expectPositions(expected: { [string]: { number } | false })
			for name, at in expected do
				local found = Support.instance(mounted):FindFirstChild(name, true)
				if at then
					local position = w.read(assert(found, name), "Position")
					expect({ w.number(position, "X"), w.number(position, "Y"), w.number(position, "Z") }):toEqual(at)
				else
					expect(found):toBeNil()
				end
			end
		end
		expectPositions { Lamp = { 10, 1, 0 }, Fitting = { 10, 4, 0 }, first = { 10, 0, 2 } }
		w.set(lit, false)
		expectPositions { Lamp = false, Fitting = false }
		lit:set(true)
		w.set(rows, { { id = "first" }, { id = "second" } })
		expectPositions { Lamp = { 10, 1, 0 }, Fitting = { 10, 4, 0 }, second = { 10, 0, 2 } }
		w.set(rows, { { id = "second" } })
		expectPositions { first = false, second = { 10, 0, 2 } }
		stop()
		w.settle()
	end)

	it("parses and emits a 3D design from the schema without a runtime", function()
		local schema = DesignEditor.roblox3DSchema()
		for name, definition in schema.kinds do
			expect(definition.call):toBe("Design." .. name)
		end
		local design = draft(schema, "Fixture", "Model")
		design.add(design.add("n1", "Folder"), "MeshPart", authored { canCollide = false })
		expect(roundTrip(design.doc, schema)):toContain "Design.MeshPart"
	end)
end)

return nil
