--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local EditorUI = require "../../design-editor/ui"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc, devices = Design.document, DesignEditor.devices
local expectClean = Support.expectClean
local draft, kind, preview, makeLink = Fixtures.draft, Fixtures.kind, Fixtures.preview, Fixtures.makeLink
local stageOf, sceneOf, built = Fixtures.stageOf, Fixtures.sceneOf, Fixtures.built
local rootOf, child, literal = Fixtures.rootOf, Fixtures.child, Fixtures.literal
local accept, refuse, near = Fixtures.accept, Fixtures.refuse, Fixtures.near
local roundTrip, changeAll, insertOn = Fixtures.roundTrip, Fixtures.changeAll, Fixtures.insertOn
local mountDesign, setupMesh, expectProps = Fixtures.mountDesign, Fixtures.setupMesh, Fixtures.expectProps
local positionX, offset, projectTip = Fixtures.positionX, Fixtures.offset, Fixtures.projectTip

type World = Support.World
type Editor = DesignEditor.Editor
type Resolved = Design.Resolved
type Bindings = { [string]: Resolved }
type Fields = { [string]: Design.Field }
type Sample = Design.Literal?

local SAMPLE_STATES = { "ordinary", "empty", "busy", "error" }
local PRESENTATIONS = { "inline", "panel" }
local FIRST_TWO = { devices.all[1], devices.all[2] }
local BODY_SLOT: Design.Input = { id = "body", kind = "value", type = "slot", required = true }
local NAME_INPUT: Design.Input = { id = "name", kind = "value", type = "string", required = true }

local function bench(spaces: { string }, geometry: boolean?)
	return function(name: string, body: (World, string) -> ())
		it(name, function()
			for _, space in spaces do
				local w = Support.world(space, geometry)
				body(w, space)
				Support.finish(w)
			end
		end)
	end
end
local flat, fixed, solid, both = bench { "2d" }, bench({ "2d" }, true), bench { "3d" }, bench { "2d", "3d" }

local function extend(w: World, kinds: { [string]: Design.Kind }): Design.Library
	return Design.extend(w.library, { kinds = kinds })
end

local function shortcut(w: World, editor: Editor, name: string)
	w.click(w.find(editor.root, "ComposeDesignShortcuts"), name, "Pressed")
end

local function textOf(w: World, editor: Editor, name: string): unknown
	return w.find(editor.root, name).Text
end

local function pickCenter(w: World, editor: Editor): string?
	local scene = sceneOf(editor)
	local x, y = w.center(scene.viewport)
	return scene.pick { X = x, Y = y }
end

local function expectSameRect(w: World, actual: unknown, expected: unknown)
	local at, size = w.rect(actual)
	local origin, extent = w.rect(expected)
	near({ at.X, at.Y, size.X, size.Y }, { origin.X, origin.Y, extent.X, extent.Y }, 0.01)
end

local function unscaledSize(w: World, frame: DesignEditor.Frame, id: string): { number }
	local stage = assert(frame.stage)
	local size, zoom = w.point(stage.nodes[id], "AbsoluteSize"), stage.zoom:peek()
	return { size.X / zoom, size.Y / zoom }
end

local function liveWidth(read: (DesignEditor.Device, Compose.Use) -> number)
	return function(device: DesignEditor.Device): DesignEditor.FrameContext
		return {
			resolveToken = function(): Resolved
				return {
					readable = Compose.formula(function(use: Compose.Use): Design.Literal
						return read(device, use)
					end),
				}
			end,
		}
	end
end

describe("host-neutral design editor", function()
	both("mounts value input samples as static props in UI and 3D previews", function(w, space)
		for _, projected in { false, true } do
			local sample = Compose.cell<<Sample>> "ordinary"
			local readable = Compose.cell<<Sample>> "readable"
			local cell = Compose.cell<<Sample>> "cell"
			local builds, releases = 0, 0
			local fields: Fields =
				{ zone = { type = "string" }, label = { type = "string" }, state = { type = "string" } }
			local static = kind("UI.Static", fields, function(props, _children, name)
				local zone = props.zone.value or props.zone.literal or props.zone.readable
				assert(type(zone) == "string", "zone must be a static string")
				expect(props.label.readable):toBe(readable)
				expect(props.state.readable):toBe(cell)
				builds += 1
				Compose.cleanup(function()
					releases += 1
				end)
				local class = if space == "3d" then "Model" else "Frame"
				return w.runtime.create(class) { Name = name, Attributes = { Zone = zone } }
			end)
			local library = extend(w, { Static = static })
			local design = draft(library, "StaticSample", "Static")
			design.contract {
				{ id = "zone", kind = "value", type = "string", preview = "preview" },
				{ id = "label", kind = "readable", type = "string" },
				{ id = "state", kind = "cell", type = "string" },
			}
			design.bind("n1", { zone = { input = "zone" }, label = { input = "label" }, state = { input = "state" } })
			local bindings: Bindings =
				{ zone = { readable = sample }, label = { readable = readable }, state = { readable = cell } }
			local function project(document: Design.Document, _library: Design.Library, _use: Compose.Use)
				return document, bindings
			end
			local editor = w.mount {
				library = library,
				document = design.value,
				unsized = true,
				bindings = if projected then nil else bindings,
				renderPreview = if projected then project else nil,
			}
			local first = built(editor, "n1")
			expect(first:GetAttribute "Zone"):toBe "ordinary"
			readable:set "changed readable"
			w.set(cell, "changed cell")
			expect({ built(editor, "n1"), builds }):toEqual { first, 1 }
			w.set(sample, "changed sample")
			expect(built(editor, "n1") == first):toBe(false)
			expect(built(editor, "n1"):GetAttribute "Zone"):toBe "changed sample"
			expect(bindings.zone.readable):toBe(sample)
			expect({ builds, releases, editor.session.problem:peek() }):toEqual { 2, 1, nil }
			editor.dispose()
			w.settle()
			expect({ releases, sample:peek() }):toEqual { builds, "changed sample" }
		end
	end)

	flat(
		"resolves value input samples before root variants, row variants and draft previews on every device",
		function(w)
			local zone, presentation = Compose.cell<<Sample>> "ordinary", Compose.cell<<Sample>> "inline"
			local rows = Compose.cell<<{ Design.Row }>> {
				{ id = "first", kind = "ordinary" },
				{ id = "second", kind = "alternate" },
			}
			local enabled = Compose.cell<<Sample>>(false)
			local config = Compose.cell<<Sample>> { title = "Prepared" }
			local fields: Fields =
				{ zone = { type = "string" }, title = { type = "string" }, data = { type = "value" } }
			local leaf = kind("UI.Static", fields, function(props, _children, name)
				local current = props.zone.literal
				assert(type(current) == "string", "zone must be a static string")
				expect(props.title.literal):toBe "Prepared"
				expect(props.data.value):toEqual { enabled = false, zone = current }
				return w.runtime.create "Frame" { Name = name, Attributes = { Zone = current } }
			end)
			local library = extend(w, { Static = leaf, Rows = Fixtures.rowsKind(w) })
			local rowFields: { Design.ItemField } = {
				{ id = "id", type = "string" },
				{ id = "kind", type = "string", options = { "ordinary", "alternate" } },
			}
			local design = draft(library, "Samples")
			design.contract {
				{ id = "zone", kind = "value", type = "string" },
				{ id = "presentation", kind = "value", type = "string", required = true, options = PRESENTATIONS },
				{ id = "rows", kind = "value", type = "list", fields = rowFields },
				{ id = "enabled", kind = "value", type = "boolean" },
				{ id = "config", kind = "value", type = "record", fields = { { id = "title", type = "string" } } },
			}
			design.insert("n1", "Rows")
			design.value = Doc.bind(design.value, library, "n2", { from = "rows", key = "id" })
			design.insert("n2", "Static")
			design.value.root.children[1].children[1].nameField = "id"
			local props: Fixtures.Props = {
				zone = { input = "zone" },
				title = { input = "config", path = { "title" } },
				data = { literal = { zone = { ["$input"] = "zone" }, enabled = { ["$input"] = "enabled" } } },
			}
			design.bind("n3", props)
			design.value = Doc.setRowVariant(design.value, library, "n3", {
				item = "kind",
				cases = { { value = "alternate", kind = "Static", props = props, children = {} } },
			})
			design.value = Doc.setRootVariant(
				design.value,
				library,
				{ input = "presentation", value = "panel", kind = "Stack", props = { width = { literal = 500 } } }
			)
			local bindings: Bindings = {
				zone = { readable = zone },
				presentation = { readable = presentation },
				rows = { rows = rows },
				enabled = { readable = enabled },
				config = { readable = config },
			}
			local source = Design.emit(design.value, library)
			local editor, session = w.mount {
				library = library,
				document = design.value,
				devices = FIRST_TWO,
				frame = function()
					return { bindings = bindings }
				end,
				prompt = {
					designPath = "designs/Samples.luau",
					submit = function()
						return {
							message = "Choose a sample",
							variants = { { title = "First", source = source }, { title = "Second", source = source } },
							pick = function(): string
								return "Selected"
							end,
						}
					end,
				},
			}
			w.showAll(editor, true)
			for _, frame in editor.canvas.frames() do
				for _, name in { "first", "second" } do
					expect(w.find(assert(frame.stage).nodes.n1, name):GetAttribute "Zone"):toBe "ordinary"
				end
			end
			presentation:set "panel"
			zone:set "changed sample"
			w.set(rows, { { id = "replacement", kind = "alternate" } })
			for _, frame in editor.canvas.frames() do
				local root = assert(frame.stage).nodes.n1
				expect(w.find(root, "replacement"):GetAttribute "Zone"):toBe "changed sample"
				expect(Support.instance(root):FindFirstChild("first", true)):toBeNil()
				expect(offset(w, root, "Size", "X")):toBe(500)
			end
			w.apply(editor, { action = "Prompt", text = "Prepare two samples", count = 2 })
			expect(assert(editor.execute({ action = "Read" }).prompt).drafts):toBe(true)
			local drafts = w.find(editor.root, "DesignDrafts")
			for index = 1, 2 do
				local card = w.find(drafts, `Draft{index}`)
				expect(w.find(card, "replacement"):GetAttribute "Zone"):toBe "changed sample"
			end
			expect(Design.emit(session.document:peek(), library)):toBe(source)
			expect(session.canUndo:peek()):toBe(false)
			editor.dispose()
			w.settle()
			expect(rows:peek()):toEqual { { id = "replacement", kind = "alternate" } }
		end
	)

	both("keeps owned sample projections out of source and undo history in UI and 3D previews", function(w)
		local state = Compose.cell(0)
		local original = Design.emit(w.document, w.library)
		local link = makeLink(original)
		local builds, releases = 0, 0
		local editor, session = w.mount {
			unsized = true,
			renderPreview = function(value, _library, use)
				builds += 1
				Compose.cleanup(function()
					releases += 1
				end)
				return Doc.rename(value, w.library, value.root.id, "Sample" .. use(state)), {}
			end,
			link = link.store,
		}
		for index = 1, 4 do
			w.set(state, index)
			local name = w.read(built(editor, w.document.root.id), "Name")
			expect({ name, link.state.source }):toEqual { "Sample" .. index, original }
			expect({ link.state.writes, session.canUndo:peek() }):toEqual { 0, false }
		end
		w.apply(editor, { action = "Rename", name = "Authored" })
		expect(Design.parse(link.state.source, w.library).root.name):toBe "Authored"
		expect({ link.state.writes, link.state.conflicts }):toEqual { 1, 0 }
		editor.dispose()
		w.settle()
		expect(releases):toBe(builds)
	end)

	fixed("exposes the active UI stage and mounted root through public create across device selections", function(w)
		local editor = w.mount { devices = FIRST_TWO }
		local function active()
			local stage = assert(editor.stage)
			expect(stage):toBe(editor.canvas.current().stage)
			expect(w.read(stage.nodes[w.document.root.id], "Parent")):toBe(stage.surface)
			return stage
		end
		local first = active()
		expect(editor.scene):toBeNil()
		editor.canvas.select(FIRST_TWO[2].id)
		expect(active() == first):toBe(false)
		editor.canvas.showAll(true)
		w.begin(first.overlay, 0, 0)
		expect(editor.stage):toBe(first)
		expect(editor.scene):toBeNil()
		expect(editor.execute({ action = "Read" }).device):toBe(FIRST_TWO[1].id)
	end)

	solid("exposes the 3D scene and mounted root through public create without a scene target", function(w)
		local editor, session = w.mount { unsized = true }
		local scene = assert(editor.scene)
		expect(scene):toBe(editor.canvas.current().scene)
		expect(editor.stage):toBeNil()
		expect(w.read(scene.nodes[w.document.root.id], "Parent")):toBe(scene.world)
		expect(w.read(scene.world, "Parent")):toBe(scene.viewport)
		expect(w.read(scene.viewport, "CurrentCamera")):toBe(scene.camera)
		w.settle()
		expect(session.problem:peek()):toBeNil()
		accept(editor, { action = "Camera", preset = "fit" })
		expect(pickCenter(w, editor)):toBe(w.first)
	end)

	flat("delivers native text changes and focus with stable row keys in the editor and direct rendering", function(w)
		local fields: Fields = { onChange = { type = "event" }, onFocus = { type = "event" } }
		local inputKind = kind("UI.Input", fields, function(props, _children, name)
			local input = w.runtime.constructors.TextBox {
				Name = name,
				Text = "initial",
				Size = w.values.UDim2.new(0, 120, 0, 36),
			}
			w.runtime.connect(input, "Changed", function(property: unknown)
				if property == "Text" then
					local text = w.read(input, "Text")
					assert(type(text) == "string")
					assert(props.onChange.callback)(text)
				end
			end)
			w.runtime.connect(input, "Focused", function()
				assert(props.onFocus.callback)()
			end)
			return input
		end)
		local library =
			extend(w, { Input = inputKind, Rows = Fixtures.rowsKind(w, w.values.UDim2.new(0, 400, 0, 240)) })
		local design = draft(library, "Editable", "Rows")
		design.contract(
			{ { id = "rows", kind = "readable", type = "list", fields = { { id = "id", type = "string" } } } },
			{ { id = "onChange", args = { "string", "string" } }, { id = "onFocus", args = { "string" } } }
		)
		design.value = Doc.bind(design.value, library, "n1", { from = "rows", key = "id" })
		design.insert("n1", "Input")
		design.value.root.children[1].nameField = "id"
		design.bind("n2", {
			onChange = { output = "onChange", arguments = { { item = "id" }, { event = 1 } } },
			onFocus = { output = "onFocus", arguments = { { item = "id" } } },
		})
		local value = Design.parse(roundTrip(design.value, library), library)
		local rows = Compose.cell<<{ Design.Row }>> { { id = "stable" } }
		local events: { { Design.Literal } } = {}
		local function receive(args: { Design.Literal })
			table.insert(events, args)
		end
		local bindings: Bindings = { rows = { rows = rows } }
		local outputs = { onChange = receive, onFocus = receive }
		local stop, direct = mountDesign(w, value, library, { bindings = bindings, outputs = outputs })
		local editor =
			w.mount { library = library, document = value, bindings = bindings, outputs = outputs, devices = FIRST_TWO }
		editor.execute { action = "Select", ids = {} }
		w.apply(editor, { action = "AllDevices", enabled = true })
		local function exercise(root: Compose.Node)
			table.clear(events)
			local input = w.find(root, "stable")
			input.Text = "new text"
			w.fire(input, "Focused")
			expect(events):toEqual { { "stable", "new text" }, { "stable" } }
		end
		exercise(direct)
		for _, frame in editor.canvas.frames() do
			exercise(frame.root)
		end
		stop()
	end)

	fixed(
		"populates parent slot samples with live child Designs on every device and shares capture and close controls",
		function(w)
			local textInput: Design.Input = { id = "text", kind = "readable", type = "string", preview = "ordinary" }
			local childDesign = draft(w.library, "Child")
			childDesign.contract { NAME_INPUT, textInput }
			childDesign.value.root.nameInput = "name"
			childDesign.insert("n1", "Text", "SampleText", { textSize = 100 }, { text = { input = "text" } })
			local canonical = Compose.cell(Design.emit(childDesign.value, w.library))
			local library = Design.imports(w.library, {
				Child = {
					source = canonical,
					call = "Child",
					save = function(expected: string, generated: string): boolean
						if canonical:peek() ~= expected then
							return false
						end
						canonical:set(generated)
						return true
					end,
				},
			})
			local parent = draft(library, "Parent")
			parent.contract { BODY_SLOT }
			parent.value = Doc.insertSlot(parent.value, library, "n1", "body")
			local instance = draft(library, "Instance", "Child")
			instance.contract { textInput }
			instance.bind("n1", { text = { input = "text" } })
			local state = Compose.cell<<Sample>> "ordinary"
			local backdrop = Compose.cell(false)
			local captures: { string } = {}
			local closed = 0
			local editor = w.mount {
				library = library,
				document = parent.value,
				identity = { commit = "revision", path = "Parent.luau" },
				devices = devices.all,
				slotSamples = {
					body = function(frameLibrary: Design.Library, device: DesignEditor.Device): unknown
						local value = Doc.rename(instance.value, frameLibrary, "n1", device.id)
						return Design.render(value, frameLibrary, { bindings = { text = { readable = state } } })
					end,
				},
				backdrop = function(): unknown
					return w.runtime.constructors.Frame { Name = "SampleBackdrop", Visible = backdrop }
				end,
				previews = {
					preview("State", SAMPLE_STATES, function(choice)
						state:set(choice)
					end),
					preview("Backdrop", { "none", "scene" }, function(choice)
						backdrop:set(choice == "scene")
					end),
				},
				capture = function(name: string, frame: DesignEditor.Frame): { string }
					table.insert(captures, name .. "/" .. frame.device.id)
					return { name .. ".png" }
				end,
				onClose = function()
					closed += 1
				end,
			}
			editor.execute { action = "Select", ids = {} }
			accept(editor, { action = "AllDevices", enabled = true })
			for _, choice in SAMPLE_STATES do
				local result = w.apply(editor, { action = "Preview", name = "State", choice = choice })
				expect({ result.previews.State, textOf(w, editor, "State") }):toEqual { choice, choice }
				expect(#editor.canvas.frames()):toBe(#devices.all)
				local seen: { [unknown]: boolean } = {}
				for _, frame in editor.canvas.frames() do
					local text = w.find(frame.root, "SampleText")
					expect(text.Text):toBe(choice)
					expect(seen[text]):toBeNil()
					seen[text] = true
				end
			end
			w.apply(editor, { action = "Preview", name = "Backdrop", choice = "scene" })
			expect(textOf(w, editor, "Backdrop")):toBe "scene"
			for _, frame in editor.canvas.frames() do
				expect(w.find(frame.root, "SampleBackdrop").Visible):toBe(true)
			end
			local device = devices.all[2]
			w.apply(editor, { action = "Device", id = device.id })
			expect(textOf(w, editor, "Device")):toBe(device.name)
			local result = accept(editor, { action = "Capture", name = "busy" })
			expect({ result.target, result.commit, result.files[1] }):toEqual { "Parent.luau", "revision", "busy.png" }
			w.click(editor.root, "Capture")
			expect(captures):toEqual { "busy/" .. device.id, "Parent/" .. device.id }
			w.click(editor.root, "Close")
			expect(editor.execute({ action = "Read" }).closed):toBe(true)
			accept(editor, { action = "Close" })
			refuse(editor, { action = "Undo" })
			expect(closed):toBe(1)
		end
	)

	fixed("owns authored stage content and replacing native model samples on every device", function(w)
		local library = table.clone(w.library)
		library.kinds = table.clone(w.library.kinds)
		local Host = w.runtime.constructors
		local stageFields: Fields = { content = { type = "content" }, model = { type = "content" } }
		library.kinds.Stage = kind("UI.Stage", stageFields, function(props, _children, name)
			return Host.ViewportFrame(name) {
				Host.WorldModel "StageWorld" { assert(props.content.slot)(), assert(props.model.slot)() },
			}
		end)
		library.kinds.Model = kind("Host.Model", {}, function(_props, _children, name)
			return Host.Model(name) { Host.Part "AuthoredPart" {} }
		end)
		local design = draft(library, "Stages")
		design.contract { { id = "model", kind = "value", type = "slot", luauType = "Model", required = true } }
		design.insert("n1", "Stage")
		design.value = Doc.content(design.value, library, "n2", "content", "Model")
		design.bind("n2", { model = { input = "model" } })
		roundTrip(design.value, library)
		local state = Compose.cell "ordinary"
		local builds, released = 0, 0
		local editor = w.mount {
			library = library,
			document = design.value,
			devices = devices.all,
			slotSamples = {
				model = function(frameLibrary: Design.Library, device: DesignEditor.Device): unknown
					expect(frameLibrary.returnType):toBe(library.returnType)
					local branches: { [string]: () -> Compose.Node | Compose.Directive } = {}
					for _, choice in { "ordinary", "busy", "error" } do
						branches[choice] = function(): Compose.Node | Compose.Directive
							builds += 1
							Compose.cleanup(function()
								released += 1
							end)
							return Host.Part(choice) {}
						end
					end
					return Host.Model(device.id) { Compose.switch(state, branches) }
				end,
			},
		}
		editor.execute { action = "AllDevices", enabled = true }
		local previous: { Compose.Node } = {}
		for _, choice in { "ordinary", "empty", "busy", "error", "ordinary" } do
			w.set(state, choice)
			for _, part in previous do
				expect(w.read(part, "Parent")):toBeNil()
			end
			previous = {}
			expect(#editor.canvas.frames()):toBe(#devices.all)
			local seen: { [unknown]: boolean } = {}
			for _, frame in editor.canvas.frames() do
				local world = w.find(frame.root, "StageWorld")
				expect(seen[world]):toBeNil()
				seen[world] = true
				expect(w.read(w.find(world, "AuthoredPart"), "ClassName")):toBe "Part"
				local model = w.find(world, frame.device.id)
				expect(w.read(model, "Parent")):toBe(world)
				if choice == "empty" then
					expect(#model:GetChildren()):toBe(0)
				else
					table.insert(previous, w.find(model, choice))
				end
			end
		end
		expect(builds - released):toBe(#devices.all)
		editor.dispose()
		editor.dispose()
		expect(released):toBe(builds)
	end)

	flat("inspects required slot leaves and edits children of declared slot kinds", function(w)
		local stack = w.library.kinds.Stack
		local panel = table.clone(stack)
		panel.children, panel.slot, panel.call = "slot", "content", "Design.Panel"
		panel.build = function(props: Bindings, _children: { unknown }, name: string): unknown
			return stack.build(props, { assert(props.content.slot)() }, name)
		end
		local library = extend(w, { Panel = panel })
		local design = draft(library, "Parent")
		design.contract { BODY_SLOT }
		local slot
		design.value, slot = Doc.insertSlot(design.value, library, "n1", "body")
		local text = design.insert(design.insert("n1", "Panel"), "Text")
		local sample = draft(library, "Child", "Text")
		sample.value = Doc.rename(sample.value, library, "n1", "SampleText")
		sample.set("n1", { text = "Sample" })
		local editor, session = w.open {
			library = library,
			document = design.value,
			slotSamples = {
				body = function(frameLibrary: Design.Library, _device: DesignEditor.Device): unknown
					return Design.render(sample.value, frameLibrary)
				end,
			},
		}
		expect(textOf(w, editor, "SampleText")):toBe "Sample"
		local inspector, layers = w.find(editor.root, "DesignInspector"), w.find(editor.root, "DesignLayers")
		w.tap(layers, slot)
		expect({ session.selected:peek(), w.find(inspector, "NodeName").Text }):toEqual { slot, "body" }
		expect(inspector:FindFirstChild "Data"):toBeNil()
		expect(inspector:FindFirstChild "text"):toBeNil()
		for _, ids in { { text, slot }, { slot, text } } do
			session.selectMany(ids)
			w.settle()
			expect(w.find(inspector, "NodeName").Text):toBe "2 selected"
			expect(inspector:FindFirstChild "text"):toBeNil()
		end
		w.tap(layers, text)
		expect(w.box(inspector, "text").Text):toBe "Text"
		w.edit(inspector, "text", "Edited")
		expect({ literal(editor, "text", text), built(editor, text).Text }):toEqual { "Edited", "Edited" }
		w.undo(session)
		expect(w.box(inspector, "text").Text):toBe "Text"
		expect(Design.emit(session.document:peek(), library)):toBe(Design.emit(design.value, library))
		expect(session.problem:peek()):toBeNil()
	end)

	flat("rejects unknown slot samples and unwinds a child sample that fails during construction", function(w)
		local design = draft(w.library, w.document)
		design.contract { { id = "body", kind = "value", type = "slot" } }
		design.value = Doc.insertSlot(design.value, w.library, "n1", "body")
		for _, case in { { "missing", "Unknown slot sample: missing" }, { "body", "sample failed" } } do
			local function failing(): unknown
				w.runtime.constructors.Frame { Name = "FailedSample" }
				error("sample failed", 0)
			end
			expect(function()
				w.mount { document = design.value, unsized = true, slotSamples = { [case[1]] = failing } }
			end):toThrow(case[2])
		end
		expectClean(w)
		local editor = w.mount()
		expect(function()
			w.mount { previews = { preview("Device", { "test" }, function() end) } }
		end):toThrow "Preview name conflicts with an editor control: Device"
		local result = refuse(editor, { action = "Capture", name = "sample" })
		expect(assert(result.problem)):toContain "host capture callback"
	end)

	both(
		"previews an unbound required slot input with a placeholder and draws the rest in UI and 3D",
		function(w, space)
			local design = draft(w.library, w.document)
			design.contract { BODY_SLOT }
			design.value = Doc.insertSlot(design.value, w.library, "n1", "body")
			local editor, session = w.open { document = design.value }
			local frame = editor.canvas.current()
			expect(assert(frame.stage or frame.scene).nodes[w.first] ~= nil):toBe(true)
			local placeholder = assert(built(editor, "n1"):FindFirstChild "SlotPlaceholder_body")
			if space == "2d" then
				expect(w.find(placeholder, "SlotName").Text):toBe "body"
			end
			expect(session.canUndo:peek()):toBe(false)
			expect(session.problem:peek()):toBeNil()
			expect(Design.emit(session.document:peek(), w.library)):toBe(Design.emit(design.value, w.library))
		end
	)

	flat("previews an unbound node input with its first shown candidate and draws the rest", function(w)
		local follow = kind("UI.Follow", { target = { type = "node" } }, function(props, _children, name)
			local target = Support.instance(assert(props.target.node):peek())
			return w.runtime.create "Frame" { Name = name, Attributes = { Target = target.Name } }
		end)
		local library = extend(w, { Follow = follow })
		for _, case in { { nil, "Stage" }, { "Missing", "Stage" }, { "Rewards", "Rewards" } } do
			local design = draft(library, w.document)
			design.contract { { id = "source", kind = "readable", type = "string", required = true, preview = case[1] } }
			design.value = Doc.rename(design.value, library, w.first, "Stage")
			design.value = Doc.rename(design.value, library, w.second, "Rewards")
			local target: Design.Value = { nodeFrom = "source", nodes = { w.first, w.second } }
			local follower = design.insert("n1", "Follow", nil, nil, { target = target })
			local editor, session = w.open { library = library, document = design.value }
			local nodes = stageOf(editor).nodes
			expect(built(editor, follower):GetAttribute "Target"):toBe(case[2])
			expect(nodes[w.first] ~= nil and nodes[w.second] ~= nil):toBe(true)
			expect(session.canUndo:peek()):toBe(false)
			expect(session.problem:peek()):toBeNil()
			expect(session.document:peek()):toEqual(design.value)
			if case[1] == nil then
				expect(session.hide(w.first, true)):toBe(true)
				w.settle()
				expect(built(editor, follower):GetAttribute "Target"):toBe "Rewards"
				expect(session.problem:peek()):toBeNil()
			end
			editor.dispose()
			w.settle()
		end
	end)

	fixed("projects imported layer collectors with the active frame library", function(w)
		local surface = kind("UI.Surface", {}, function(_props, _children, name)
			return w.runtime.constructors.ScreenGui { Name = name, Enabled = true }
		end)
		local base = extend(w, { Surface = surface })
		local screen = draft(base, "Screen", "Surface")
		screen.contract { NAME_INPUT }
		screen.value.root.nameInput = "name"
		local source = Compose.cell(Design.emit(screen.value, base))
		local library = Design.imports(base, { Screen = { source = source, call = "Screen" } })
		local editor = w.open {
			library = library,
			document = Doc.new("Imported", library, "Screen"),
			devices = { devices.all[1] },
		}
		local stage = stageOf(editor)
		expect(w.read(stage.nodes.n1, "ClassName")):toBe "Frame"
		expect(w.read(stage.nodes.n1, "Parent")):toBe(stage.surface)
	end)

	flat("unwinds an authored value node when its receiving kind fails and disposes successful builds once", function(w)
		local fail = true
		local trailing = kind("UI.Trailing", { item = { type = "value" } }, function(props, _children, name)
			if fail then
				error("receiver rejected the node", 0)
			end
			return w.runtime.constructors.Frame { Name = name, EditorUI.node(props.item.value) }
		end)
		local library = extend(w, { Trailing = trailing })
		local value = Doc.content(Doc.new("Direct", library, "Trailing"), library, "n1", "item", "Text")
		expect(function()
			mountDesign(w, value, library)
		end):toThrow "receiver rejected the node"
		expectClean(w)
		fail = false
		local stop = mountDesign(w, value, library)
		stop()
		stop()
	end)

	solid(
		"edits canonical nested 3D Designs and refreshes an assembly from one readable source while preserving selection",
		function(w)
			local Vector3, CFrame = w.values.Vector3, w.values.CFrame
			local fadeInput: Design.Input =
				{ id = "fade", kind = "readable", type = "number", required = true, preview = 0.2 }
			local function canonical(name: string, collision: boolean): string
				local design = draft(w.library, name, "Model")
				design.contract {
					NAME_INPUT,
					fadeInput,
					{ id = "offset", kind = "value", type = "vector3", required = true, preview = { 0, 0, 0 } },
					{ id = "detail", kind = "value", type = "slot" },
				}
				design.value.root.nameInput = "name"
				design.bind("n1", { position = { input = "offset" } })
				local literals: Fixtures.Literals =
					{ size = { 2, 4, 6 }, position = { 1, 2, 3 }, canCollide = collision }
				design.insert("n1", "Part", "Geometry", literals, { transparency = { input = "fade" } })
				return Design.emit((Doc.insertSlot(design.value, w.library, "n1", "detail")), w.library)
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
				local id = assembly.insert("n1", name, name .. "Instance", literals, { fade = { input = "fade" } })
				assembly.value = Doc.content(assembly.value, library, id, "detail", "Part")
				table.insert(ids, id)
			end
			local link = makeLink(Design.emit(assembly.value, library), false)
			local fade = Compose.cell<<Sample>>(0.2)
			local editor = w.open {
				library = library,
				document = assembly.value,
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
			expect(Design.emit(external.value, w.library)):toBe(changedSource)
			expect(editor.session.selection:peek()):toEqual { wall }
			expect(nested.session.selection:peek()):toEqual { "n2" }
			external.insert("n1", "Part", "Extra", nil, nil, 1)
			replaceSource("Wall", Design.emit(external.value, w.library))
			w.settle()
			expect(nested.session.selected:peek()):toBe "n3"
			expect(w.find(scene.nodes[wall], "Extra").Parent):toBe(built(editor, wall))
			local extended = sources:peek().Wall
			expect(Design.emit(Design.parse(extended, w.library), w.library)):toBe(extended)
			expect(editor.session.selection:peek()):toEqual { wall }
			accept(editor, { action = "CloseDesign" })
			expect(w.find(editor.root, "ComposeDesignShortcuts").Enabled):toBe(true)
			assembly.set(wall, { offset = { 30, 0, 0 } })
			link.announce(Design.emit(assembly.value, library))
			w.settle()
			expect(w.find(scene.nodes[wall], "Pivot").CFrame):toBe(CFrame.new(30, 0, 0))
			expect(editor.session.selection:peek()):toEqual { wall }
			expect(Design.emit(Design.parse(link.state.source, library), library)):toBe(link.state.source)
			expect(Design.emit(Design.parse(texts.Brace, w.library), w.library)):toBe(texts.Brace)
			expect(#rootOf(editor).children):toBe(2)
		end
	)

	fixed("keeps actual size per device through switches, grid layout and command-driven fits", function(w)
		local editor = w.open { devices = { devices.all[1], devices.all[5] } }
		local first = editor.canvas.current()
		w.apply(editor, { action = "ActualSize", enabled = true })
		expect({ first.scale:peek(), textOf(w, editor, "ActualSize") }):toEqual { 1, "Fit size" }
		w.apply(editor, { action = "Device", id = "monitor" })
		expect(editor.execute({ action = "Read" }).actualSize):toBe(false)
		w.apply(editor, { action = "Device", id = "phone-portrait" })
		expect({ first.scale:peek(), editor.execute({ action = "Read" }).actualSize }):toEqual { 1, true }
		w.apply(editor, { action = "AllDevices", enabled = true })
		expect({ first.scale:peek(), textOf(w, editor, "AllDevices") }):toEqual { 1, "Single device" }
		expect(w.apply(editor, { action = "Fit" }).actualSize):toBe(false)
		expect(first.scale:peek() < 1):toBe(true)
		refuse(editor, { action = "Zoom", scale = math.nan })
		expect(first.scale:peek() == first.scale:peek()):toBe(true)
	end)

	flat("applies initial sample states before rendering and preserves a rejected preview choice", function(w)
		local state = Compose.cell "ordinary"
		local design = draft(w.library, w.document)
		design.contract { { id = "sample", kind = "readable", type = "string", preview = "ordinary" } }
		design.bind(w.first, { text = { input = "sample" } })
		local calls = 0
		local function count()
			calls += 1
		end
		local invalid = pcall(function()
			w.mount { previews = { preview("State", { "ordinary", "ordinary" }, count) } }
		end)
		expect({ invalid, calls }):toEqual { false, 0 }
		expect(w.env.liveObjects()):toBe(w.baseline.objects)
		local backdrop: Compose.Node? = nil
		local editor, session = w.open {
			document = design.value,
			previews = {
				preview("State", SAMPLE_STATES, function(choice)
					if choice == "error" then
						error "unavailable sample"
					end
					count()
					state:set(choice)
				end, "empty"),
			},
			frame = function(): DesignEditor.FrameContext
				expect(state:peek()):toBe "empty"
				return {
					bindings = { sample = { readable = state } },
					backdrop = function(): unknown
						backdrop = w.runtime.constructors.Frame {
							Name = "SceneBackdrop",
							Size = w.values.UDim2.fromScale(1, 1),
						}
						return backdrop
					end,
				}
			end,
		}
		expect({ calls, w.read(built(editor, w.first), "Text") }):toEqual { 1, "empty" }
		expect(w.read(assert(backdrop), "Parent")):toBe(stageOf(editor).surface)
		local read = editor.execute { action = "Read" }
		expect(read.previewChoices.State):toEqual { "ordinary", "empty", "busy", "error" }
		read.previewChoices.State[1] = "changed"
		expect(editor.execute({ action = "Read" }).previewChoices.State[1]):toBe "ordinary"
		w.apply(editor, { action = "Preview", name = "State", choice = "busy" })
		expect(w.read(built(editor, w.first), "Text")):toBe "busy"
		accept(editor, { action = "Pan", x = 30, y = 10 })
		local rejected = refuse(editor, { action = "Preview", name = "State", choice = "error" })
		expect({ rejected.previews.State, textOf(w, editor, "State") }):toEqual { "busy", "busy" }
		expect(session.problem:peek()):toBe(rejected.problem)
		refuse(editor, { action = "Preview", name = "State", choice = "missing" })
		editor.dispose()
		expect(w.read(assert(backdrop), "Parent")):toBe(nil)
	end)

	flat("reports rejected edits and exposes layer, inspector, navigation and export commands", function(w)
		local exported = ""
		local editor, session = w.mount {
			onExport = function(source: string)
				exported = source
			end,
		}
		accept(editor, { action = "Select", ids = { w.first } })
		local rejected = refuse(editor, { action = "Change", field = "missing", value = { literal = 3 } })
		expect({ rejected.problem ~= nil, rejected.next }):toEqual { true, 'execute({ action = "Read" })' }
		accept(editor, { action = "Rename", name = "SampleTitle" })
		accept(editor, { action = "ChangeMany", changes = { width = { literal = 200 }, height = { literal = 40 } } })
		accept(editor, { action = "Hide", id = w.first, hidden = true })
		accept(editor, { action = "Lock", id = w.first, locked = true })
		local node = child(editor, w.first)
		expect({ node.name, node.hidden, node.locked }):toEqual { "SampleTitle", true, true }
		accept(editor, { action = "Shift", step = 1 })
		expect(rootOf(editor).children[2].id):toBe(w.first)
		accept(editor, { action = "Move", id = w.first, destination = "n1", before = 1 })
		expect(editor.execute({ action = "SelectRelative", direction = "next" }).selection):toEqual { w.second }
		local sized = editor.execute { action = "TextSize", size = 17 }
		expect({ sized.textSize, textOf(w, editor, "TextSize") }):toEqual { 17, "Text 17" }
		refuse(editor, { action = "TextSize", size = 100 })
		refuse(editor, { action = "Pan", x = math.huge, y = 0 })
		local result = accept(editor, { action = "Export" })
		expect(result.source):toBe(exported)
		expect(exported):toBe(Design.emit(session.document:peek(), w.library))
		expect(result.files):toEqual {}
		refuse(editor, { action = "Play", sequence = "missing" })
		refuse(editor, { action = "Select", ids = { "missing" } })
		accept(editor, { action = "Replace", document = w.document })
		accept(editor, { action = "Contract", contract = w.document.contract })
	end)

	solid("uses a descendant primary part without adding a pivot or erasing its offset", function(w)
		local design = draft(w.library, w.document)
		design.set(w.document.root.id, { position = { 4, 5, 6 } }, { primaryPart = { node = w.first } })
		design.set(w.first, { position = { 1, 2, 3 } })
		local editor = w.open { document = design.value }
		local body = built(editor, w.first)
		local model = assert(body.Parent)
		expect({ model.PrimaryPart, body.CFrame }):toEqual { body, w.values.CFrame.new(5, 7, 9) }
		expect(model:FindFirstChild "Pivot"):toBeNil()
		roundTrip(design.value, w.library)
	end)

	solid("rejects an invalid primary part and unwinds the model", function(w)
		local root = w.document.root.id
		local design = draft(w.library, w.document)
		local folder, inner = design.insert(root, "Folder"), design.insert(root, "Model")
		for _, target in { folder, w.first } do
			local owner = if target == folder then root else inner
			local value = Doc.change(design.value, w.library, owner, "primaryPart", { node = target })
			expect(function()
				mountDesign(w, value, w.library)
			end):toThrow "Model primaryPart must reference a descendant BasePart"
			expectClean(w)
		end
	end)

	solid("joins two parts with a motor at its design frames and animates a model through its controller", function(w)
		local CFrame, root = w.values.CFrame, w.document.root.id
		local design = draft(w.library, w.document)
		local arm = design.insert(root, "Part", "RightUpperArm")
		local frames: Fixtures.Literals = { c0Position = { 1.5, 0.5, 0 }, c1Rotation = { 0, 90, 0 } }
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { node = arm } }
		design.insert(arm, "Motor6D", "RightShoulder", frames, ends)
		local controller = design.insert(root, "AnimationController")
		design.set(arm, { anchored = false })
		local editor = w.open { document = design.value }
		local torso = built(editor, w.first)
		local model = assert(torso.Parent)
		local upper = assert(model:FindFirstChild "RightUpperArm")
		local motor = assert(upper:FindFirstChildWhichIsA "Motor6D")
		expectProps(motor, { Name = "RightShoulder", Part0 = torso, Part1 = upper, C0 = CFrame.new(1.5, 0.5, 0) })
		expect({ upper.Anchored, torso.Anchored }):toEqual { false, true }
		expect(motor.C1 ~= CFrame.new(0, 0, 0)):toBe(true)
		local animated = assert(model:FindFirstChildWhichIsA "AnimationController")
		expect(animated:FindFirstChildWhichIsA "Animator" ~= nil):toBe(true)
		expect(Doc.find(design.value.root, controller) ~= nil):toBe(true)
		roundTrip(design.value, w.library)
	end)

	solid("renders beams with forward attachment references and preserves attachment children", function(w)
		local design = draft(w.library, w.document)
		local beamId = design.insert(w.first, "Beam")
		local first = design.insert(w.first, "Attachment", "BeamStart")
		local second = design.insert(w.first, "Attachment", "BeamEnd")
		local light = design.insert(second, "PointLight")
		local ends: Fixtures.Props = { attachment0 = { node = first }, attachment1 = { node = second } }
		design.set(beamId, { width0 = 0.7, color = "#00FF00", transparency = 0.2 }, ends)
		local editor = w.open { document = design.value }
		local part = built(editor, w.first)
		local beam = assert(part:FindFirstChildWhichIsA "Beam")
		expectProps(beam, { Attachment0 = w.find(part, "BeamStart"), Attachment1 = w.find(part, "BeamEnd") })
		local green = w.values.ColorSequence.new(w.values.Color3.new(0, 1, 0))
		expectProps(beam, { Color = green, Transparency = w.values.NumberSequence.new(0.2) })
		expect(w.find(part, child(editor, light).name).Parent):toBe(beam.Attachment1)
		expect(beam.Width0):toBeCloseTo(0.7, 0.0001)
		roundTrip(design.value, w.library)
		accept(editor, { action = "Guides", enabled = false })
		accept(editor, { action = "Pan", x = 20, y = 10 })
		refuse(editor, { action = "ActualSize", enabled = true })
		editor.dispose()
		expectClean(w)
		w.mount { document = design.value }
	end)

	flat("renders three isolated drafts and commits only the chosen source through its pick callback", function(w)
		local original = Design.emit(w.document, w.library)
		local link = makeLink(original, false)
		local picks = 0
		local variants: { { title: string, source: string } } = {}
		for index = 1, 3 do
			local value = Doc.change(w.document, w.library, "n1", "width", { literal = 300 + index * 60 })
			table.insert(variants, { title = "Variant " .. index, source = Design.emit(value, w.library) })
		end
		local editor = w.mount {
			link = link.store,
			prompt = {
				designPath = "designs/Sample.luau",
				submit = function(request: DesignEditor.PromptRequest): DesignEditor.PromptResult
					expect(request.count):toBe(3)
					return {
						message = "Choose a draft",
						variants = variants,
						pick = function(index: number): string
							picks += 1
							link.announce(variants[index].source)
							return "Source updated"
						end,
					}
				end,
			},
		}
		local function draftsOpen(): boolean
			return assert(editor.execute({ action = "Read" }).prompt).drafts
		end
		local text = "Make variants with different spacing"
		local submitted = w.apply(editor, { action = "Prompt", text = text, count = 3 })
		expect(assert(submitted.prompt).busy):toBe(true)
		local comparison = w.find(editor.root, "DesignDrafts")
		for index = 1, 3 do
			local rendered = w.find(w.find(comparison, "Draft" .. index), w.document.root.name)
			expect(offset(w, rendered, "Size", "X")):toBe(300 + index * 60)
		end
		expect({ link.state.source, link.state.writes, literal(editor, "width") }):toEqual { original, 0, 400 }
		refuse(editor, { action = "ChooseDraft", index = 4 })
		w.apply(editor, { action = "ChooseDraft", index = 2 })
		expect({ picks, literal(editor, "width"), link.state.writes }):toEqual { 1, 420, 0 }
		expect(link.state.source):toBe(variants[2].source)
		refuse(editor, { action = "Prompt", text = "More spacing", count = 4 })
		w.apply(editor, { action = "Prompt", text = "More spacing", count = 3 })
		expect(draftsOpen()):toBe(true)
		w.apply(editor, { action = "DiscardDrafts" })
		expect({ draftsOpen(), picks }):toEqual { false, 1 }
	end)

	fixed("edits a shared theme value and updates every open device frame", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local spacing = Compose.cell(24)
		local editor, session = w.mount {
			devices = devices.all,
			frame = liveWidth(function(device, use)
				return device.size.X - use(spacing) * 2
			end),
			theme = {
				fields = {
					{
						id = "spacing.gutter",
						label = "Gutter",
						kind = "spacing",
						maximum = 128,
						read = function(use: Compose.Use): number
							return use(spacing)
						end,
					},
				},
				write = function(id: string, value: DesignEditor.ThemeValue): boolean
					expect(id):toBe "spacing.gutter"
					assert(type(value) == "number")
					spacing:set(value)
					return true
				end,
			},
		}
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		w.showAll(editor, true)
		w.click(editor.root, "Theme")
		local panel = w.find(editor.root, "DesignTheme")
		expect(panel.Visible):toBe(true)
		local input = w.find(w.find(panel, "spacing.gutter"), "TokenValue")
		local function enter(text: string)
			input.Text = text
			w.fire(input, "FocusLost", false)
			w.settle()
			expect(spacing:peek()):toBe(48)
		end
		enter "48"
		for _, frame in editor.canvas.frames() do
			expect(unscaledSize(w, frame, "n1")[1]):toBeCloseTo(frame.device.size.X - 96, 0.01)
		end
		enter "999"
		accept(editor, { action = "ThemeValue", id = "spacing.gutter", value = 64 })
		expect(spacing:peek()):toBe(64)
		refuse(editor, { action = "ThemeValue", id = "spacing.gutter", value = 200 })
		refuse(editor, { action = "ThemeValue", id = "missing", value = 1 })
		expect(spacing:peek()):toBe(64)
	end)

	flat("snapshots the selected node and frame before a deferred prompt submission", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local requests: { DesignEditor.PromptRequest } = {}
		local themes: { DesignEditor.PromptRequest } = {}
		local function record(list: { DesignEditor.PromptRequest }, status: string)
			return function(request: DesignEditor.PromptRequest): string
				table.insert(list, request)
				return status
			end
		end
		local editor, session = w.mount {
			devices = devices.all,
			frame = function(): DesignEditor.FrameContext
				return {
					token = function(): Design.Literal
						return 400
					end,
				}
			end,
			prompt = {
				designPath = "designs/Sample.luau",
				submit = record(requests, "Source updated"),
				theme = record(themes, "Theme saved"),
			},
		}
		local function send(text: string)
			w.find(editor.root, "PromptRequest").Text = text
			w.click(editor.root, "SendPrompt")
		end
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		editor.canvas.select "tv"
		send "Give this node more breathing room"
		session.change("width", { literal = 240 })
		editor.canvas.select "phone-portrait"
		w.settle()
		expect(#requests):toBe(1)
		local request = requests[1]
		expect({ request.designPath, request.frame.id }):toEqual { "designs/Sample.luau", "tv" }
		expect({ request.nodePath[#request.nodePath].id, request.props.width.token }):toEqual { "n1", "frame.width" }
		expect(request.tokens):toEqual { "frame.width" }
		expect(Design.parse(request.source, w.library).root.props.width.token):toBe "frame.width"
		expect(textOf(w, editor, "PromptStatus")):toBe "Source updated"
		w.click(editor.root, "PromptScope")
		send "Warm the shared accent colour"
		w.settle()
		expect({ #requests, #themes, themes[1].frame.id }):toEqual { 1, 1, "phone-portrait" }
		expect(textOf(w, editor, "PromptStatus")):toBe "Theme saved"
	end)

	flat("keeps prompt failures generic and rejects an empty request without invoking the adapter", function(w)
		local calls = 0
		local editor = w.mount {
			prompt = {
				designPath = "designs/Sample.luau",
				submit = function(): string
					calls += 1
					error "private adapter diagnostic"
				end,
			},
		}
		w.tap(editor.root, "SendPrompt")
		expect(calls):toBe(0)
		w.find(editor.root, "PromptRequest").Text = "Make it taller"
		w.tap(editor.root, "SendPrompt")
		expect({ calls, textOf(w, editor, "PromptStatus") }):toEqual { 1, "Prompt failed; source preserved" }
	end)

	flat("matches captured device facts through Verify's simulated Studio device service", function(w)
		w.devices()
		local workspace, invoke, Enum = w.service "Workspace", w.environment.invoke, w.values.Enum
		local camera = workspace:FindFirstChildOfClass "Camera" or w.env.createInstance "Camera"
		camera.Parent = workspace
		local profiles = table.clone(devices.all)
		table.insert(profiles, devices.get "generic_handheld_720")
		local simulator, gui = w.service "StudioDeviceSimulatorService", w.service "GuiService"
		w.rebase()
		local preferred: { [string]: string } = { touch = "Touch", mouse = "KeyboardAndMouse" }
		for _, device in profiles do
			if device.verifyId == nil then
				continue
			end
			invoke(simulator, "SetDeviceAsync", device.verifyId)
			if device.orientation then
				invoke(simulator, "SetOrientationAsync", Enum.ScreenOrientation[device.orientation])
			end
			expect(w.point(camera, "ViewportSize")):toEqual(device.size)
			local first, last = invoke(gui, "GetGuiInset")
			expect(device.guiInset):toEqual {
				left = w.number(first, "X"),
				top = w.number(first, "Y"),
				right = w.number(last, "X"),
				bottom = w.number(last, "Y"),
			}
			for _, mode in { "None", "CoreUISafeInsets", "DeviceSafeInsets" } do
				local actual = invoke(gui, "GetInsetArea", Enum.ScreenInsets[mode])
				local low, high = w.point(actual, "Min"), w.point(actual, "Max")
				expect(devices.area(device, mode)):toEqual {
					x = low.X + device.guiInset.left,
					y = low.Y + device.guiInset.top,
					width = high.X - low.X,
					height = high.Y - low.Y,
				}
			end
			local expected = preferred[device.inputMode] or "Gamepad"
			expect(tostring(w.read(w.input, "PreferredInput"))):toBe("Enum.PreferredInput." .. expected)
		end
	end)

	fixed("keeps live token resolution and selection shared while laying out every device independently", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local factor = Compose.cell(1)
		local function safeWidth(device: DesignEditor.Device): number
			return device.size.X - device.safeArea.left - device.safeArea.right
		end
		local editor, session = w.mount {
			devices = devices.all,
			frame = liveWidth(function(device, use)
				return safeWidth(device) * use(factor)
			end),
		}
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		expect(session.insert "Frame"):toBe(true)
		local detail = assert(session.selected:peek())
		expect(session.change("width", { literal = 3 })):toBe(true)
		expect(session.change("height", { literal = 16 })):toBe(true)
		session.select "n1"
		w.showAll(editor, true)
		expect(#editor.canvas.frames()):toBe(#devices.all)
		for _, multiplier in { 1, 0.5 } do
			w.set(factor, multiplier)
			for _, frame in editor.canvas.frames() do
				near(unscaledSize(w, frame, detail), { 3, 16 }, 0.01)
				local width = math.floor(safeWidth(frame.device) * multiplier)
				expect(unscaledSize(w, frame, "n1")[1]):toBeCloseTo(width, 0.01)
				expect(w.read(w.find(assert(frame.stage).overlay, "DesignSelected"), "Visible")):toBe(true)
			end
		end
		editor.canvas.select "tv"
		w.showAll(editor, false)
		for _, frame in editor.canvas.frames() do
			expect(w.read(frame.root, "Visible")):toBe(frame.device.id == "tv")
		end
		expect(textOf(w, editor, "Device")):toBe(devices.get("tv").name)
		w.tap(editor.root, "Device")
		expect(editor.canvas.current().device.id):toBe "vr"
	end)

	for _, class in { "ScreenGui", "BillboardGui" } do
		fixed("projects " .. class .. " layout into every named device frame", function(w)
			local surface = kind("UI.Surface", {}, function(_props, children, name)
				local props: Compose.Props = { Name = name, Enabled = true }
				if class == "BillboardGui" then
					props.Size = w.values.UDim2.new(0, 300, 0, 120)
				else
					props.ScreenInsets = w.values.Enum.ScreenInsets.CoreUISafeInsets
				end
				for index, item in children do
					props[index] = Support.node(item)
				end
				return w.runtime.constructors[class](props)
			end)
			surface.children = "list"
			local library = extend(w, { Surface = surface })
			local document = Doc.new("Surface", library, "Surface")
			local editor = w.mount { library = library, document = document, devices = devices.all }
			w.showAll(editor, true)
			for _, frame in editor.canvas.frames() do
				local area = devices.area(frame.device, "CoreUISafeInsets")
				local expected = if class == "ScreenGui" then { area.width, area.height } else { 300, 120 }
				near(unscaledSize(w, frame, "n1"), expected, 0.01)
			end
		end)
	end

	solid("keeps one full-size 3D scene when all devices is requested", function(w)
		local editor = w.mount { devices = devices.all }
		w.showAll(editor, true)
		editor.canvas.fit()
		expect(#editor.canvas.frames()):toBe(1)
		local viewport = sceneOf(editor).viewport
		expect(w.point(viewport, "AbsoluteSize")):toEqual(w.point(editor.canvas.root, "AbsoluteSize"))
		expect(pickCenter(w, editor)):toBe(w.first)
	end)

	solid("renders into a borrowed world and restores its camera without destroying foreign content", function(w)
		w.devices()
		local world = w.service "Workspace"
		local camera = Support.instance(assert(world.CurrentCamera))
		local before = { camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType }
		local foreign = w.env.createInstance "Folder"
		foreign.Parent = world
		w.rebase()
		local editor = w.open {
			scene = { world = world, camera = camera },
			identity = { commit = "fixture", path = "Scene.luau" },
		}
		local scene = sceneOf(editor)
		expect(w.read(scene.world, "Parent")):toBe(world)
		local changed = accept(editor, { action = "Camera", preset = "approach-20" })
		expect({ changed.commit, assert(changed.camera).preset }):toEqual { "fixture", "approach-20" }
		expect(textOf(w, editor, "Camera")):toBe "Camera · Approach at 20 studs"
		local eye = assert(editor.execute({ action = "Camera", preset = "eye-height" }).camera)
		local frame, extent = w.environment.invoke(scene.nodes.n1, "GetBoundingBox")
		local floor = w.number(w.read(frame, "Position"), "Y") - w.number(extent, "Y") / 2
		expect(eye.focus.Y):toBeCloseTo(floor + 5.5, 0.001)
		expect(eye.pitch):toBe(0)
		local close = assert(editor.execute({ action = "Camera", preset = "close-up" }).camera)
		local top = assert(editor.execute({ action = "Camera", preset = "top-down" }).camera)
		expect(top.pitch):toBeCloseTo(-90, 0.001)
		expect(close.distance < top.distance):toBe(true)
		local orbit = editor.execute { action = "Orbit", yaw = 60, pitch = -20 }
		expect(assert(orbit.camera).yaw):toBeCloseTo(60, 0.001)
		refuse(editor, { action = "Orbit", yaw = math.nan, pitch = 0 })
		editor.execute { action = "Fit" }
		expect(pickCenter(w, editor)):toBe(w.first)
		editor.dispose()
		expect({ camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType }):toEqual(before)
		expect(foreign.Parent):toBe(world)
		expect(Support.instance(scene.world).Parent):toBe(nil)
	end)

	flat("shares named preview choices and undoable edits between commands and controls", function(w)
		local chosen = "ordinary"
		local editor = w.mount {
			previews = {
				preview("State", SAMPLE_STATES, function(choice)
					chosen = choice
				end),
			},
		}
		editor.execute { action = "Preview", name = "State", choice = "busy" }
		expect(chosen):toBe "busy"
		w.click(editor.root, "State")
		expect({ chosen, editor.execute({ action = "Read" }).previews.State }):toEqual { "error", "error" }
		editor.execute { action = "Select", ids = { w.first } }
		editor.execute { action = "Change", field = "width", value = { literal = 180 } }
		expect(literal(editor, "width", w.first)):toBe(180)
		editor.execute { action = "Undo" }
		expect(literal(editor, "width", w.first)):toBe(120)
		local invalid = refuse(editor, { action = "Device", id = "missing" })
		expect(invalid.next):toBe 'execute({ action = "Read" })'
	end)

	flat("remembers readable chrome sizing across edits and reopening without changing the canvas", function(w)
		local editor, session = w.open()
		local function canvas()
			return {
				surface = w.point(stageOf(editor).surface, "AbsoluteSize"),
				text = w.number(built(editor, w.first), "TextSize"),
			}
		end
		local function search()
			return w.find(w.find(editor.root, "DesignLibrary"), "Search")
		end
		local function title()
			return w.find(w.find(w.find(editor.root, "DesignLayers"), "n1"), "Title")
		end
		local original = canvas()
		for _, control in { search(), title(), w.find(w.find(editor.root, "InspectorPanel"), "Caption") } do
			expect(w.number(control, "TextSize") >= 14):toBe(true)
		end
		w.click(editor.root, "TextSize")
		expect({ w.screen:GetAttribute "ComposeDesignTextSize", search().TextSize }):toEqual { 17, 17 }
		session.insert "Text"
		w.settle()
		expect(title().TextSize):toBe(17)
		editor.dispose()
		editor = w.open()
		expect({ textOf(w, editor, "TextSize"), search().TextSize }):toEqual { "Text 17", 17 }
		expect(canvas()):toEqual(original)
		for _, chosen in { 19, 15 } do
			w.click(editor.root, "TextSize")
			expect(w.screen:GetAttribute "ComposeDesignTextSize"):toBe(chosen)
		end
	end)

	flat("reads native vector components without treating the value as an Instance", function(w)
		local ui = EditorUI.create(w.runtime, w.environment)
		local value = vector.create(3, 4, 5)
		expect(ui.vector(value)):toEqual { X = 3, Y = 4, Z = 5 }
		expect(ui.point(value)):toEqual { X = 3, Y = 4 }
		ui.dispose()
	end)

	flat("renders resolved datatype components through the host and releases reactive bindings", function(w)
		local rootKind = w.library.kinds[w.document.root.kind]
		rootKind.fields.Size = { type = "datatype", datatype = "UDim2", tokens = true }
		rootKind.build = function(props: Bindings, _children: { unknown }, name: string): unknown
			local size = props.Size
			return w.runtime.create "Frame" {
				Name = name,
				Size = function(use: Compose.Use): unknown
					local value = if size.readable then use(size.readable) else size.literal
					assert(type(value) == "table")
					local xScale, xOffset, yScale, yOffset = value[1], value[2], value[3], value[4]
					assert(type(xScale) == "number" and type(xOffset) == "number")
					assert(type(yScale) == "number" and type(yOffset) == "number")
					return w.values.UDim2.new(xScale, xOffset, yScale, yOffset)
				end,
			}
		end
		local design = draft(w.library, "Geometry", w.document.root.kind)
		design.contract { { id = "width", kind = "readable", type = "number", required = true } }
		design.set("n1", { Size = Design.datatype.literal { 0, { input = "width" }, 0, { token = "size.pill" } } })
		local height, width = Compose.cell<<Sample>>(48), Compose.cell<<Sample>>(240)
		local dispose, root = mountDesign(w, design.value, w.library, {
			bindings = { width = { readable = width } },
			resolveToken = function(name: string): Resolved
				return if name == "size.pill" then { readable = height } else { literal = 240 }
			end,
		})
		local function expectSize(x: number, y: number)
			w.settle()
			expect(w.point(root, "AbsoluteSize")):toEqual { X = x, Y = y }
		end
		expectSize(240, 48)
		height:set(64)
		expectSize(240, 64)
		width:set(280)
		expectSize(280, 64)
		dispose()
		width:set(300)
		height:set(72)
		expect({ width:peek(), height:peek() }):toEqual { 300, 72 }
	end)

	flat("shows and selects tokens per datatype component with undo and numeric edits", function(w)
		local datatype, pill, touch = Design.datatype.literal, { token = "size.pill" }, { token = "size.minimumTouch" }
		local fields = w.library.kinds[w.document.root.kind].fields
		local types: { [string]: string } = { Size = "UDim2", Anchor = "Vector2", Padding = "UDim" }
		for key, name in types do
			fields[key] = { type = "datatype", datatype = name, tokens = true }
		end
		local editor, session = w.open {
			document = Doc.change(w.document, w.library, "n1", "Size", { literal = datatype { 1, 0, 0, pill } }),
			tokens = { "size.pill", "size.minimumTouch" },
			token = function(name: string): Design.Literal
				return if name == "size.pill" then 32 else 48
			end,
		}
		local inspector = w.find(editor.root, "DesignInspector")
		local function text(key: string, index: number): unknown
			return w.box(w.find(inspector, key), `Component{index}`).Text
		end
		local function bind(key: string, index: number)
			w.tap(w.find(w.find(inspector, key), `Component{index}`), "Bind")
		end
		expect({ text("Size", 4), text("Size", 1) }):toEqual { "size.pill", "1" }
		bind("Size", 4)
		expect(text("Size", 4)):toBe "size.minimumTouch"
		expect(literal(editor, "Size")):toEqual(datatype { 1, 0, 0, touch })
		w.undo(session)
		expect(text("Size", 4)):toBe "size.pill"
		for index = 1, 4 do
			bind("Size", index)
			expect(text("Size", index)):toBe(if index == 4 then "size.minimumTouch" else "size.pill")
		end
		w.edit(w.find(inspector, "Size"), "Component4", "64")
		expect(text("Size", 4)):toBe "64"
		expect(literal(editor, "Size")):toEqual(datatype { pill, pill, pill, 64 })
		for _, key in { "Anchor", "Padding" } do
			bind(key, 2)
			expect(text(key, 2)):toBe "size.pill"
			expect(literal(editor, key)):toEqual(datatype { 0, pill })
		end
		roundTrip(session.document:peek(), w.library)
	end)

	flat("opens a kit with its native live tokens, token choices and preview slots", function(w)
		local tint = Compose.cell(w.values.Color3.new(0.2, 0.4, 0.6))
		local fields: Fields = { tint = { type = "value", tokens = true }, content = { type = "content" } }
		local surfaceKind = kind("UI.Surface", fields, function(props, _children, name)
			local color, content = props.tint, props.content
			local slot = if content then content.slot else nil
			return w.runtime.create "Frame" {
				Name = name,
				BackgroundColor3 = if color then color.value else nil,
				if slot then slot() else nil,
			}
		end)
		local library = extend(w, { Surface = surfaceKind })
		local design = draft(library, "Preview", "Surface")
		design.contract { { id = "content", kind = "value", type = "slot" } }
		design.bind("n1", { tint = { token = "surface" }, content = { input = "content" } })
		design.value = Doc.rename(design.value, library, "n1", "TokenSurface")
		local kit = DesignEditor.kit("Cards", function(): DesignEditor.Workspace
			return {
				runtime = w.runtime,
				environment = w.environment,
				library = library,
				root = "Surface",
				tokens = { "surface" },
				resolveToken = function(name: string): Resolved
					expect(name):toBe "surface"
					return { value = tint }
				end,
				slots = {
					content = function(): unknown
						return w.runtime.constructors.TextLabel "PreviewSlot" { Text = "Slot" }
					end,
				},
			}
		end)
		local link = makeLink(Design.emit(design.value, library))
		local editor = kit.edit(w.screen, "Preview", link.store)
		w.settle()
		local surface = w.find(w.screen, "TokenSurface")
		expect(w.find(surface, "PreviewSlot")):toBeOk()
		expect(w.read(surface, "BackgroundColor3")):toBe(tint:peek())
		w.set(tint, w.values.Color3.new(0.6, 0.4, 0.2))
		expect(w.read(surface, "BackgroundColor3")):toBe(tint:peek())
		editor.dispose()
		expect(link.state.stops):toBe(1)
	end)

	flat("renders live card bindings, keyed input, opaque geometry, attributes and owned slots", function(w)
		local function build(class: string)
			return function(props: Bindings, children: { unknown }, name: string): unknown
				local fields: { [unknown]: unknown } = {}
				for key, prop in props do
					fields[key] = prop.value or prop.readable or prop.callback or prop.literal
					if prop.slot then
						fields[#fields + 1] = prop.slot()
						fields[key] = nil
					end
				end
				for _, item in children do
					fields[#fields + 1] = item
				end
				fields.Name = name
				return w.runtime.create(class)(fields)
			end
		end
		local cardFields: Fields = {
			Size = { type = "datatype", datatype = "UDim2" },
			Attributes = { type = "value" },
			content = { type = "content" },
		}
		local choiceFields: Fields = { Text = { type = "string" }, Activated = { type = "event" } }
		local card = kind("UI.Card", cardFields, build "Frame")
		card.children = "list"
		local library: Design.Library = {
			name = "Cards",
			parameter = "UI",
			parameterType = "Controls",
			prelude = {},
			returnType = "GuiObject",
			readable = "Compose.ReadOnlyValue",
			cell = "Compose.Cell",
			show = "Compose.show",
			keyed = "Compose.keyed",
			kinds = { Card = card, Choice = kind("UI.Choice", choiceFields, build "TextButton") },
		}
		local itemFields: { Design.ItemField } =
			{ { id = "id", type = "string" }, { id = "label", type = "string" }, { id = "index", type = "number" } }
		local design = draft(library, "Card", "Card")
		design.contract({
			{ id = "size", kind = "readable", type = "record", luauType = "UDim2" },
			{ id = "rows", kind = "readable", type = "list", fields = itemFields },
			{ id = "hint", kind = "readable", type = "boolean" },
			{ id = "overlay", kind = "value", type = "slot" },
		}, { { id = "onSelect", args = { "number" } } })
		design.set("n1", { Attributes = { Occluder = true } }, {
			Size = { input = "size" },
			content = { input = "overlay" },
		})
		local row = design.insert("n1", "Choice")
		design.value = Doc.bind(design.value, library, "n1", { from = "rows", key = "id", row = row })
		design.value = Doc.nameFrom(design.value, library, row, "id")
		design.bind(row, { Text = { item = "label" }, Activated = { output = "onSelect", fields = { "index" } } })
		local hint = design.insert("n1", "Choice", "Hint")
		design.value = Doc.showWhen(design.value, library, hint, "hint")
		local rows = Compose.cell { { id = "a", label = "First", index = 1 } }
		local shown, width = Compose.cell(true), Compose.cell(200)
		local selected: Sample = nil
		local function mount()
			return mountDesign(w, design.value, library, {
				bindings = {
					size = {
						value = function(use: Compose.Use): unknown
							return w.values.UDim2.fromOffset(use(width), 120)
						end,
					},
					rows = { rows = rows },
					hint = { readable = shown },
				},
				slots = {
					overlay = function(): unknown
						return w.runtime.constructors.Frame "Overlay" {}
					end,
				},
				outputs = {
					onSelect = function(args: { Design.Literal })
						selected = args[1]
					end,
				},
			})
		end
		local dispose, root = mount()
		w.settle()
		local first = w.find(root, "a")
		expect({ first.Text, w.point(root, "AbsoluteSize").X }):toEqual { "First", 200 }
		expect(Support.instance(root):GetAttribute "Occluder"):toBe(true)
		rows:set { { id = "a", label = "Changed", index = 3 }, { id = "b", label = "Second", index = 2 } }
		width:set(300)
		w.set(shown, false)
		expect(w.find(root, "a")):toBe(first)
		expect({ first.Text, w.point(root, "AbsoluteSize").X }):toEqual { "Changed", 300 }
		expect(w.find(root, "b")):toBeOk()
		expect(Support.instance(root):FindFirstChild "Hint"):toBeNil()
		w.fire(first, "Activated")
		expect(selected):toBe(3)
		rows:set { { id = "b", label = "Only", index = 1 } }
		w.set(shown, true)
		expect(w.env.isAlive(first)):toBe(false)
		expect(w.find(root, "Hint")):toBeOk()
		dispose()
		dispose()
		expectClean(w)
		w.emulator.failNext "setAttribute"
		expect(mount):toThrow()
	end)

	flat("unwinds failed Host construction after the stage and layers have mounted", function(w)
		local write = w.emulator.render.setProperty
		w.emulator.render.setProperty = function(node: unknown, key: string, value: unknown)
			if key == "Name" and value == "NodeName" then
				error "inspector construction failed"
			end
			write(Support.node(node), key, value)
		end
		expect(function()
			w.mount()
		end):toThrow "inspector construction failed"
		expectClean(w)
		expect(w.env.isAlive(w.screen)):toBe(true)
	end)

	flat("unwinds a refused design attribute without retaining any editor nodes or connections", function(w)
		w.emulator.failNext "setAttribute"
		expect(function()
			w.mount()
		end):toThrow()
	end)

	flat("releases the other panels when a mount cleanup raises", function(w)
		local editor = w.open()
		w.emulator.failNext "removeChild"
		expect(editor.dispose):toThrow "injected failure"
		expectClean(w)
		expect(w.env.isAlive(w.screen)):toBe(true)
	end)

	flat("mounts through Host and releases owned objects and subscriptions while preserving its parent", function(w)
		local editor = w.open()
		for _, name in { "Toolbar", "DesignLayers", "DesignInspector", "StatusBar" } do
			expect(w.find(editor.root, name)):toBeOk()
		end
		local created = 0
		for _, entry in w.emulator.log() do
			created += if entry.operation == "createNode" then 1 else 0
		end
		expect(created > 100):toBe(true)
		editor.dispose()
		editor.dispose()
		expectClean(w)
		expect(w.env.isAlive(w.screen)):toBe(true)
	end)

	flat("resolves live visual selection targets inside each stage and releases closed or detached bounds", function(w)
		local target = Compose.cell<<unknown>>(nil)
		w.library.kinds.Button.selectionTarget = function(_built: unknown, use: Compose.Use): unknown
			return use(target)
		end
		local source = Design.emit(w.document, w.library)
		local editor, session = w.mount()
		local stage = stageOf(editor)
		w.select(session, w.second)
		local outline = w.find(stage.overlay, "DesignSelected")
		local function expectVisible(visible: boolean)
			expect(w.read(outline, "Visible")):toBe(visible)
		end
		expectVisible(false)
		local parent = w.find(editor.root, "DesignSurface")
		local surface = w.env.createInstance "Frame"
		surface.Size = w.values.UDim2.fromOffset(200, 100)
		surface.Position = w.values.UDim2.fromOffset(32, 48)
		surface.Parent = parent
		target:set(surface)
		for _, zoom in { 1, 2 } do
			w.zoomTo(stage, zoom)
			expectVisible(true)
			expectSameRect(w, outline, surface)
		end
		surface.Visible = false
		expectVisible(false)
		surface.Visible = true
		expectVisible(true)
		target:set(nil)
		expectVisible(false)
		target:set(surface)
		surface.Parent = w.screen
		expectVisible(false)
		surface.Parent = parent
		expectVisible(true)
		surface:Destroy()
		expectVisible(false)
		expect(Design.emit(session.document:peek(), w.library)):toBe(source)
		target:set(nil)
	end)

	flat("places selection outlines and constant-screen-size grips at 100% and 200%", function(w)
		local editor, session = w.mount()
		local stage = stageOf(editor)
		session.select(w.first)
		for _, zoom in { 1, 2 } do
			w.zoomTo(stage, zoom)
			local outline = w.find(stage.overlay, "DesignSelected")
			expect(w.read(outline, "Visible")):toBe(true)
			expectSameRect(w, stage.nodes[w.first], outline)
			expect(w.point(w.find(outline, "Handle"), "AbsoluteSize").X):toBeCloseTo(7, 1.01)
			local ring = assert(outline:FindFirstChildWhichIsA "UIStroke")
			expect(w.number(ring, "Thickness") * zoom):toBeCloseTo(1.5, 0.01)
			expect(w.read(w.find(outline, "SizeBadge"), "Text")):toBe "120 × 36"
		end
	end)

	flat("reflects session.move in layer order and rendered child layout order, including undo", function(w)
		local editor, session = w.mount()
		expect(session.move(w.second, "n1", 1)):toBe(true)
		w.settle()
		local layers = w.find(editor.root, "DesignLayers")
		local first, second = w.find(layers, w.first), w.find(layers, w.second)
		local rendered = built(editor, w.second)
		expect({ second.LayoutOrder, first.LayoutOrder, rendered.LayoutOrder }):toEqual { 2, 3, 1 }
		w.undo(session)
		expect(w.find(layers, w.first).LayoutOrder):toBe(2)
	end)

	flat("drags a layer before its sibling through the injected input service", function(w)
		local editor, session = w.open()
		local layers, indicator = w.find(editor.root, "DesignLayers"), w.find(editor.root, "DropIndicator")
		local moving = w.find(layers, w.second)
		local from = w.point(moving, "AbsolutePosition")
		local to = w.point(w.find(layers, w.first), "AbsolutePosition")
		w.begin(moving, from.X + 20, from.Y + 14)
		w.move(to.X + 20, to.Y + 1)
		expect(w.read(indicator, "Visible")):toBe(true)
		w.drop(to.X + 20, to.Y + 1)
		expect({ rootOf(editor).children[1].id, session.selected:peek() }):toEqual { w.second, w.second }
		expect(w.read(w.find(editor.root, "DropIndicator"), "Visible")):toBe(false)
	end)

	flat("lists library kinds by category, filters them by search and inserts the activated kind", function(w)
		local editor = w.mount()
		local panel = w.find(editor.root, "DesignLibrary")
		local kinds, search = w.find(panel, "Kinds"), w.find(panel, "Search")
		local before = #rootOf(editor).children
		search.Text = "butt"
		w.settle()
		expect({ w.find(kinds, "Button").Visible, w.find(kinds, "Text").Visible }):toEqual { true, false }
		w.tap(kinds, "Button")
		local children = rootOf(editor).children
		expect({ #children, children[#children].kind }):toEqual { before + 1, "Button" }
		search.Text = ""
		w.settle()
		expect(w.find(kinds, "Text").Visible):toBe(true)
	end)

	flat("switches devices and previews from the toolbar and folds advanced fields", function(w)
		local chosen: { string } = {}
		local editor = w.open {
			devices = { devices.custom("Phone", { X = 390, Y = 844 }), devices.custom("Tablet", { X = 820, Y = 1180 }) },
			previews = {
				preview("Theme", { "Light", "Dark" }, function(choice)
					table.insert(chosen, choice)
				end),
			},
		}
		local device = w.find(editor.root, "Device")
		expect(device.Text):toBe "Phone"
		w.tap(editor.root, "Device")
		local artboard = w.find(editor.canvas.current().root, "ArtboardSize")
		expect({ device.Text, artboard.Text }):toEqual { "Tablet", "820 × 1180" }
		w.tap(editor.root, "Theme")
		expect(chosen):toEqual { "Light", "Dark" }
	end)

	flat("opens a kit workspace on an empty linked module, seeds it and releases it", function(w)
		local released = 0
		local link = makeLink ""
		local kit = DesignEditor.kit("Test", function(): DesignEditor.Workspace
			return {
				runtime = w.runtime,
				environment = w.environment,
				library = w.library,
				root = w.document.root.kind,
				devices = { devices.custom("Phone", { X = 390, Y = 844 }) },
				dispose = function()
					released += 1
				end,
			}
		end)
		local editor = kit.edit(w.screen, "Seeded", link.store)
		w.settle()
		expect(link.state.source):toContain "local _design"
		expect(link.state.source):toContain '"Seeded"'
		expect(w.find(w.screen, "ArtboardSize").Text):toBe "390 × 844"
		editor.dispose()
		expect(released):toBe(1)
	end)

	flat("lets a library provide the surroundings of the staged design", function(w)
		local rootKind = w.library.kinds[w.document.root.kind]
		local provided: { unknown } = {}
		w.library.provide = function(content: unknown): unknown
			table.insert(provided, content)
			return rootKind.build({}, { content }, "Provided")
		end
		local editor = w.open()
		expect(#provided):toBe(1)
		expect(w.read(provided[1], "Parent")):toBe(w.find(editor.root, "Provided"))
	end)

	flat("edits value fields as Luau literals and node fields by choosing a node", function(w)
		local fields = w.library.kinds[w.document.root.kind].fields
		fields.width = table.clone(fields.width)
		fields.width.type = "value"
		fields.follow = { type = "node", group = "Layout", order = 99 }
		local editor, session = w.open()
		w.edit(w.find(editor.root, "DesignInspector"), "width", "320")
		expect(literal(editor, "width")):toBe(320)
		local inspector = w.find(editor.root, "DesignInspector")
		expect(w.box(inspector, "width").Text):toBe "320"
		w.edit(inspector, "width", "{ 1,")
		expect({ session.problem:peek() ~= nil, literal(editor, "width") }):toEqual { true, 320 }
		w.tap(w.find(inspector, "follow"), "Bind")
		expect(rootOf(editor).props.follow.node):toBe "n1"
	end)

	flat("reports a design that fails to render and keeps editing", function(w)
		local editor, session = w.open()
		local rootKind = w.library.kinds[w.document.root.kind]
		local build = rootKind.build
		rootKind.build = function(): unknown
			error "broken control"
		end
		w.change(session, { Visible = false })
		expect(session.problem:peek() or ""):toContain "broken control"
		rootKind.build = build
		w.change(session, { Visible = true })
		expect(stageOf(editor).nodes[w.document.root.id] ~= nil):toBe(true)
	end)

	flat("labels inspector rows and folds advanced fields until asked", function(w)
		local fields = w.library.kinds[w.document.root.kind].fields
		fields.width, fields.Visible = table.clone(fields.width), table.clone(fields.Visible)
		fields.width.label = "Box width"
		fields.Visible.advanced = true
		local editor = w.open()
		local inspector = w.find(editor.root, "DesignInspector")
		expect(w.find(w.find(inspector, "width"), "Label").Text):toBe "Box width"
		expect(inspector:FindFirstChild("Visible", true)):toBe(nil)
		w.tap(inspector, "Advanced")
		expect(inspector:FindFirstChild("Visible", true) ~= nil):toBe(true)
	end)

	flat("commits inspector text, numeric, toggle, segmented and colour controls", function(w)
		local editor, session = w.mount()
		local inspector = w.find(editor.root, "DesignInspector")
		w.edit(inspector, "width", "320")
		expect(literal(editor, "width")):toBe(320)
		w.tap(w.find(inspector, "Visible"), "Toggle")
		expect(literal(editor, "Visible")):toBe(false)
		w.tap(w.find(inspector, "direction"), "horizontal")
		expect(literal(editor, "direction")):toBe "horizontal"
		w.edit(inspector, "background", "#336699")
		expect(literal(editor, "background")):toBe "#336699"
		w.select(session, w.first)
		w.edit(inspector, "text", "Edited headlessly")
		expect(w.read(built(editor, w.first), "Text")):toBe "Edited headlessly"
	end)

	flat("previews several resize updates and commits width and height as one undo step", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		local stage = stageOf(editor)
		w.zoomTo(stage, 1)
		local x, y = w.center(w.find(w.find(stage.overlay, "DesignSelected"), "Handle"))
		w.begin(stage.overlay, x, y)
		w.move(x - 10, y - 8)
		w.move(x - 30, y - 20)
		expect(session.canUndo:peek()):toBe(false)
		w.drop(x - 30, y - 20)
		expect({ literal(editor, "width", w.first), literal(editor, "height", w.first) }):toEqual { 150, 56 }
		expect(session.undo()):toBe(true)
		expect({ literal(editor, "width", w.first), literal(editor, "height", w.first) }):toEqual { 120, 36 }
		expect(session.canUndo:peek()):toBe(false)
	end)

	flat("drags a node on the canvas past its sibling and drops it there as one undo step", function(w)
		local editor, session = w.mount()
		local stage = stageOf(editor)
		w.zoomTo(stage, 1)
		local x, y = w.center(stage.nodes[w.first])
		local at, size = w.rect(stage.nodes[w.second])
		local below = at.Y + size.Y - 2
		local function markerVisible(): unknown
			return w.read(w.find(stage.overlay, "DesignDropMarker"), "Visible")
		end
		w.begin(stage.overlay, x, y)
		w.move(x, y + 10)
		w.move(x, below)
		expect({ markerVisible(), session.canUndo:peek() }):toEqual { true, false }
		w.drop(x, below)
		local children = rootOf(editor).children
		expect({ children[1].id, children[2].id, markerVisible() }):toEqual { w.second, w.first, false }
		expect({ session.undo(), rootOf(editor).children[1].id }):toEqual { true, w.first }
	end)

	flat("keeps a short press on a node a selection, not a move", function(w)
		local editor, session = w.mount()
		local stage = stageOf(editor)
		w.zoomTo(stage, 1)
		local x, y = w.center(stage.nodes[w.second])
		w.drag(stage.overlay, x, y, x + 2, y + 1)
		w.settle()
		expect({ session.selected:peek(), rootOf(editor).children[2].id }):toEqual { w.second, w.second }
		expect(session.canUndo:peek()):toBe(false)
	end)

	flat("scrubs an inspector number with Shift and commits only when the pointer is released", function(w)
		local editor, session = w.open()
		local row = w.find(w.find(editor.root, "DesignInspector"), "width")
		w.begin(w.find(row, "Label"), 100, 100)
		w.down[w.values.Enum.KeyCode.LeftShift] = true
		w.move(104, 100)
		w.move(110, 100)
		expect({ literal(editor, "width"), session.canUndo:peek() }):toEqual { 400, false }
		w.drop(110, 100)
		expect({ literal(editor, "width"), session.undo() }):toEqual { 450, true }
		expect({ literal(editor, "width"), session.canUndo:peek() }):toEqual { 400, false }
	end)

	flat("runs toolbar and keyboard actions and exports the current source", function(w)
		local exported = ""
		local editor, session = w.mount {
			onExport = function(source: string)
				exported = source
			end,
		}
		session.select(w.first)
		w.tap(editor.root, "Duplicate")
		expect(#rootOf(editor).children):toBe(3)
		shortcut(w, editor, "Undo")
		w.settle()
		expect(#rootOf(editor).children):toBe(2)
		w.click(editor.root, "Export")
		expect(exported):toBe(Design.emit(session.document:peek(), w.library))
	end)

	flat("keeps the source-link status bar synchronized and imports external changes", function(w)
		local source = Design.emit(w.document, w.library)
		local link = makeLink(source)
		local editor, session = w.open { link = link.store }
		local sync = w.find(editor.root, "Sync")
		expect(w.read(sync, "Text")):toBe "● Source synced"
		w.change(session, { width = 360 })
		expect(Design.parse(link.state.source, w.library).root.props.width.literal):toBe(360)
		link.announce "return 1"
		w.settle()
		expect(w.read(sync, "Text")):toBe "○ Custom source · Import"
		link.state.source = source
		w.fire(sync, "Activated")
		w.settle()
		expect(w.read(sync, "Text")):toBe "● Source synced"
		editor.dispose()
		editor.dispose()
		expect(link.state.stops):toBe(1)
	end)

	fixed("keeps the cursor anchor during zoom, clamps scale and fits the available stage room", function(w)
		local editor = w.open()
		local stage = stageOf(editor)
		local panel = w.find(editor.root, "StagePanel")
		local holder = w.find(panel, "DesignStage")
		stage.zoomTo(1)
		local x, y = w.center(panel)
		local size = w.point(panel, "AbsoluteSize")
		stage.zoomTo(2, { X = x + 40, Y = y + 30 })
		near({ offset(w, holder, "Position", "X"), offset(w, holder, "Position", "Y") }, { -40, -30 }, 0.001)
		stage.zoomTo(100)
		expect(stage.zoom:peek()):toBe(8)
		stage.zoomTo(0)
		expect(stage.zoom:peek()):toBe(0.02)
		stage.fit()
		local fitted = math.clamp(math.min((size.X - 96) / 480, (size.Y - 120) / 320), 0.02, 1)
		expect(stage.zoom:peek()):toBeCloseTo(fitted, 0.001)
		expect({ offset(w, holder, "Position", "X"), offset(w, holder, "Position", "Y") }):toEqual { 0, 0 }
	end)

	solid("renders a 3D scene, raycasts the centre and commits a vector3 inspector edit", function(w)
		local editor, session = w.open()
		expect(editor.canvas.current().stage):toBeNil()
		local scene = sceneOf(editor)
		scene.fit()
		expect(pickCenter(w, editor)):toBe(w.first)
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

	solid("builds lights, surface images, material variants and meshes on a 3D part", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		changeAll(session, { materialVariant = "Moss", meshId = "test-mesh" })
		insertOn(session, w.first, "PointLight")
		session.change("brightness", { literal = 2 })
		insertOn(session, w.first, "Decal")
		w.change(session, { image = "test-image" })
		local part = built(editor, w.first)
		expect({
			part.MaterialVariant,
			assert(part:FindFirstChildWhichIsA "SpecialMesh").MeshId,
			assert(part:FindFirstChildWhichIsA "PointLight").Brightness,
			assert(part:FindFirstChildWhichIsA "Decal").Texture,
		}):toEqual { "Moss", "test-mesh", 2, "test-image" }
	end)

	solid("builds every material option on a 3D part", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		for _, material in assert(w.library.kinds.Part.fields.material.options) do
			w.change(session, { material = material })
			expect(tostring(built(editor, w.first).Material)):toBe(`Enum.Material.{material}`)
		end
	end)

	solid("applies effect and post-processing fields to native preview nodes", function(w)
		local editor, session = w.mount()
		local rows = {
			{ "Highlight", "fillTransparency", "FillTransparency" },
			{ "Trail", "lifetime", "Lifetime" },
			{ "ColorCorrectionEffect", "saturation", "Saturation" },
			{ "BloomEffect", "threshold", "Threshold" },
			{ "Atmosphere", "density", "Density" },
			{ "ParticleEmitter", "brightness", "Brightness" },
		}
		for _, row in rows do
			insertOn(session, w.first, row[1])
			w.change(session, { [row[2]] = 0.5 })
			local node = assert(built(editor, w.first):FindFirstChildWhichIsA(row[1]))
			expectProps(node, { ClassName = row[1], [row[3]] = 0.5 })
		end
	end)

	solid("builds a 3D seat with the part body, a shape and a disabled flag", function(w)
		local editor, session = w.mount()
		local id = insertOn(session, w.first, "Seat")
		w.change(session, {
			size = { 3, 1, 2 },
			material = "Leather",
			color = "#804020",
			transparency = 0.25,
			canCollide = false,
			shape = "Cylinder",
		})
		local seat = built(editor, id)
		expectProps(seat, { ClassName = "Seat", Disabled = false, Anchored = true, CanCollide = false })
		expect(seat.Transparency):toBe(0.25)
		expectProps(seat, { Material = "Enum.Material.Leather", Shape = "Enum.PartType.Cylinder" })
		expectProps(seat, { Size = w.values.Vector3.new(3, 1, 2), Color = w.values.Color3.fromRGB(128, 64, 32) })
		w.change(session, { disabled = true })
		expect(built(editor, id).Disabled):toBe(true)
		expect(roundTrip(session.document:peek(), w.library)):toContain "Design.Seat"
	end)

	solid("reuses ready mesh sources within a bounded library owner", function(w)
		local mesh, calls, destroyed = setupMesh(w), 0, 0
		w.environment.values.mesh = function(uri: string): unknown
			calls += 1
			if uri == "failed" then
				return nil
			end
			local source = w.env.createInstance "MeshPart"
			source.Destroying:Connect(function()
				destroyed += 1
			end)
			return source
		end
		Compose.withRootOwner(function()
			local library = DesignEditor.roblox3DLibrary(w.runtime, w.environment, nil, 1)
			local function show(uri: string)
				local design = draft(library, "Probe", "MeshPart")
				design.set("n1", { meshId = uri })
				local stop = mountDesign(w, design.value, library, {})
				local immediate = mesh.applied
				w.settle()
				stop()
				return immediate
			end
			show "first"
			expect({ mesh.applied, show "first", calls }):toEqual { 1, 2, 1 }
			show "failed"
			show "failed"
			expect(calls):toBe(3)
			show "second"
			expect(destroyed):toBe(1)
			show "first"
			expect({ calls, mesh.applied }):toEqual { 5, 4 }
		end, w.runtime.reactor)
		expect(destroyed):toBe(3)
	end)

	solid("loads a design mesh through the environment and applies it after the build", function(w)
		local mesh = setupMesh(w)
		local _, session = w.mount()
		insertOn(session, w.first, "MeshPart")
		w.change(session, { meshId = "generated-mesh" })
		expect(mesh):toEqual { asked = { "generated-mesh" }, applied = 1 }
	end)

	solid("hides the empty mesh while loading and restores authored transparency on success", function(w)
		local editor: Editor
		local id, during: unknown = "", nil
		setupMesh(w, function()
			during = built(editor, id).Transparency
		end)
		editor = w.mount()
		id = insertOn(editor.session, w.first, "MeshPart")
		w.change(editor.session, { transparency = 0.25, meshId = "generated-mesh" })
		expect({ during, built(editor, id).Transparency }):toEqual { 1, 0.25 }
	end)

	solid("uses the latest live transparency after a mesh loads", function(w)
		local fade = Compose.cell<<Sample>>(0.2)
		setupMesh(w, function()
			fade:set(0.6)
		end)
		local design = draft(w.library, w.document)
		design.contract { { id = "fade", kind = "readable", type = "number" } }
		local props: Fixtures.Props = { transparency = { input = "fade" } }
		design.insert(w.document.root.id, "MeshPart", nil, { meshId = "generated-mesh" }, props)
		local stop, mounted = mountDesign(w, design.value, w.library, { bindings = { fade = { readable = fade } } })
		w.settle()
		local part = assert(Support.instance(mounted):FindFirstChildWhichIsA "MeshPart")
		expect(part.Transparency):toBe(0.6)
		w.set(fade, 0.3)
		expect(part.Transparency):toBe(0.3)
		stop()
	end)

	solid("keeps a design texture on a mesh part after its mesh loads", function(w)
		setupMesh(w, nil, function(object)
			object.TextureID = ""
		end)
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		w.change(session, { textureId = "generated-texture", meshId = "generated-mesh" })
		expect(built(editor, mesh).TextureID):toBe "generated-texture"
	end)

	solid("draws a welded fallback block until a design mesh loads and keeps it when the load fails", function(w)
		local editor: Editor
		local id, failing = "", false
		local seen: { { unknown } } = {}
		local function status(): { unknown }
			local part = built(editor, id)
			return { part:GetAttribute "MeshStatus", part:FindFirstChild "Fallback" ~= nil }
		end
		setupMesh(w, function()
			table.insert(seen, status())
			if failing then
				error "mesh unavailable"
			end
		end)
		editor = w.mount()
		id = insertOn(editor.session, w.first, "MeshPart")
		w.change(editor.session, { size = { 2, 3, 4 }, color = "#336699", material = "Wood", fallback = true })
		expect(status()):toEqual { "fallback", true }
		w.change(editor.session, { meshId = "generated-mesh" })
		expect(seen[#seen]):toEqual { "loading", true }
		expect(status()):toEqual { "ready", false }
		expect(built(editor, id).Transparency):toBe(0)
		failing = true
		w.change(editor.session, { meshId = "missing-mesh" })
		local part = built(editor, id)
		local block = assert(part:FindFirstChild "Fallback")
		local weld = assert(block:FindFirstChildWhichIsA "WeldConstraint")
		expect({ part:GetAttribute "MeshStatus", part.Transparency }):toEqual { "fallback", 0 }
		local values = w.values
		expectProps(block, { ClassName = "Part", Material = "Enum.Material.Wood", CFrame = part.CFrame })
		expect(block.Massless):toBe(true)
		expectProps(block, { Size = values.Vector3.new(2, 3, 4), Color = values.Color3.fromRGB(51, 102, 153) })
		expectProps(block, { Anchored = false, CanCollide = false, CanQuery = false, CanTouch = false })
		expectProps(weld, { Part0 = part, Part1 = block })
		w.change(editor.session, { fallback = false })
		expect(built(editor, id):FindFirstChild "Fallback"):toBeNil()
	end)

	solid("builds a surface appearance's colour and alpha mode without a loader", function(w)
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		expect(session.insert "SurfaceAppearance"):toBe(true)
		w.change(session, {
			colorMap = "generated-color",
			normalMap = "generated-normal",
			color = "#FF8000",
			alphaMode = "Transparency",
		})
		local appearance = assert(built(editor, mesh):FindFirstChildWhichIsA "SurfaceAppearance")
		expectProps(appearance, { Name = "SurfaceAppearance", AlphaMode = "Enum.AlphaMode.Transparency" })
		expect(appearance.Color):toEqual(w.values.Color3.fromRGB(255, 128, 0))
		roundTrip(session.document:peek(), w.library)
	end)

	solid("loads surface appearance maps through the environment and adopts the loaded appearance", function(w)
		local requests: { { [string]: string } } = {}
		local made: { unknown } = {}
		w.environment.values.surfaceAppearance = function(maps: { [string]: string }): unknown
			table.insert(requests, maps)
			local appearance = w.env.createInstance "SurfaceAppearance"
			table.insert(made, appearance)
			return appearance
		end
		local editor, session = w.mount()
		local mesh = insertOn(session, w.first, "MeshPart")
		expect(session.insert "SurfaceAppearance"):toBe(true)
		w.change(session, { colorMap = "generated-color", metalnessMap = "generated-metalness", alphaMode = "Opaque" })
		local part = built(editor, mesh)
		local count = 0
		for _, item in part:GetChildren() do
			count += if item.ClassName == "SurfaceAppearance" then 1 else 0
		end
		local loaded = assert(part:FindFirstChildWhichIsA "SurfaceAppearance")
		expect({ count, loaded }):toEqual { 1, Support.instance(made[#made]) }
		expectProps(loaded, { Name = "SurfaceAppearance", AlphaMode = "Enum.AlphaMode.Opaque" })
		expect(requests[#requests]):toEqual { ColorMap = "generated-color", MetalnessMap = "generated-metalness" }
		editor.dispose()
		expect(loaded.Parent):toBeNil()
	end)

	solid("welds a massless unanchored fitting to a part through node references", function(w)
		local design = draft(w.library, w.document)
		local literals: Fixtures.Literals =
			{ size = { 0.2, 0.2, 0.2 }, anchored = false, canCollide = false, massless = true }
		local visor = design.insert(w.document.root.id, "Part", "Visor", literals)
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { node = visor } }
		local weld = design.insert(visor, "WeldConstraint", "VisorWeld", nil, ends)
		local editor, session = w.open { document = design.value }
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
		design.set(w.first, { anchored = false })
		local ends: Fixtures.Props = { part0 = { node = w.first }, part1 = { input = "host" } }
		design.insert(w.first, "WeldConstraint", nil, nil, ends)
		local rig = w.env.createInstance "Part"
		rig.Name = "Head"
		rig.Parent = w.env.root
		local host = Compose.cell<<unknown>>(rig)
		local stop, root = mountDesign(w, design.value, w.library, { bindings = { host = { node = host } } })
		w.settle()
		local joint = assert(Support.instance(root):FindFirstChildWhichIsA("WeldConstraint", true))
		expect({ joint.Part0, joint.Part1, rig.Parent }):toEqual { assert(joint.Parent), rig, w.env.root }
		local editor = w.open { document = design.value }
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
		design.set(root, { position = { 10, 0, 0 } })
		local lamp = design.insert(root, "Part", "Lamp", { position = { 0, 1, 0 } })
		local crate = design.insert(root, "Part", nil, { position = { 0, 0, 2 } })
		local fitting = design.insert(w.first, "Part", "Fitting", { position = { 0, 4, 0 } })
		design.value = Doc.showWhen(design.value, w.library, lamp, "lit")
		design.value = Doc.showWhen(design.value, w.library, fitting, "lit")
		design.value = Doc.bind(design.value, w.library, root, { from = "rows", key = "id", row = crate })
		assert((Doc.find(design.value.root, crate))).nameField = "id"
		Doc.validate(design.value, w.library)
		local source = roundTrip(design.value, w.library)
		expect(source):toContain "Compose.show(props.lit"
		expect(source):toContain "Compose.keyed {"
		local lit = Compose.cell<<Sample>>(true)
		local rows = Compose.cell<<{ Design.Row }>> { { id = "first" } }
		local bindings: Bindings = { lit = { readable = lit }, rows = { rows = rows } }
		local stop, mounted = mountDesign(w, design.value, w.library, { bindings = bindings })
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

	solid("tiles and offsets a texture on a 3D part", function(w)
		local editor, session = w.mount()
		insertOn(session, w.first, "Texture")
		w.change(session, { tileU = 27.2, tileV = 13.6, offsetU = 8.5, offsetV = 2 })
		local texture = assert(built(editor, w.first):FindFirstChildWhichIsA "Texture")
		expectProps(texture, { StudsPerTileU = 27.2, StudsPerTileV = 13.6, OffsetStudsU = 8.5, OffsetStudsV = 2 })
		roundTrip(session.document:peek(), w.library)
	end)

	solid("builds physics flags, attributes, attachments, emitters and sounds, and round-trips them", function(w)
		local editor, session = w.mount()
		session.select(w.first)
		changeAll(session, { canCollide = false, canQuery = false, castShadow = false })
		session.change("attributes", { literal = { PoiId = "gate" } })
		insertOn(session, w.first, "Attachment")
		insertOn(session, w.first, "ParticleEmitter")
		changeAll(session, {
			size = { { 0, 0.25 }, { 1, 0 } },
			color = { { 0, "#FF0000" }, { 1, "#0000FF" } },
			lifetime = { 1, 2 },
			spreadAngle = { 10, 20 },
			shape = "Sphere",
		})
		insertOn(session, w.first, "PointLight")
		session.change("enabled", { literal = false })
		insertOn(session, w.first, "Sound")
		w.change(session, { volume = 0.5 })
		local part = built(editor, w.first)
		local emitter = assert(part:FindFirstChildWhichIsA "ParticleEmitter")
		expectProps(part, { CanCollide = false, CanQuery = false, CanTouch = true, CastShadow = false })
		expect(part:GetAttribute "PoiId"):toBe "gate"
		expect({
			assert(part:FindFirstChildWhichIsA "Attachment").Name,
			assert(part:FindFirstChildWhichIsA "PointLight").Enabled,
			assert(part:FindFirstChildWhichIsA "Sound").Volume,
		}):toEqual { "Attachment", false, 0.5 }
		local values = w.values
		local number, color, Color3 = values.NumberSequenceKeypoint.new, values.ColorSequenceKeypoint.new, values.Color3
		expectProps(emitter, {
			Size = tostring(values.NumberSequence.new { number(0, 0.25), number(1, 0) }),
			Color = tostring(values.ColorSequence.new { color(0, Color3.new(1, 0, 0)), color(1, Color3.new(0, 0, 1)) }),
			Lifetime = tostring(values.NumberRange.new(1, 2)),
			SpreadAngle = tostring(values.Vector2.new(10, 20)),
			Shape = "Enum.ParticleEmitterShape.Sphere",
		})
		local source = roundTrip(session.document:peek(), w.library)
		expect(string.find(source, "canTouch", 1, true)):toBe(nil)
	end)

	it("parses and emits a 3D design from the schema without a runtime", function()
		local schema = DesignEditor.roblox3DSchema()
		for name, definition in schema.kinds do
			expect(definition.call):toBe("Design." .. name)
		end
		local design = draft(schema, "Fixture", "Model")
		design.insert(design.insert("n1", "Folder"), "MeshPart", nil, { canCollide = false })
		expect(roundTrip(design.value, schema)):toContain "Design.MeshPart"
	end)
end)

describe("design editor selection sets", function()
	local function click(w: World, editor: Editor, id: string)
		local stage = stageOf(editor)
		local x, y = w.center(stage.nodes[id])
		w.drag(stage.overlay, x, y)
		w.settle()
	end

	flat("toggles stage selections, draws their union and individual outlines, and clears with Escape", function(w)
		local editor, session = w.open()
		local stage = stageOf(editor)
		w.zoomTo(stage, 1)
		click(w, editor, w.first)
		w.hold("LeftShift", function()
			click(w, editor, w.second)
		end)
		expect(session.selection:peek()):toEqual { w.first, w.second }
		for _, id in { w.first, w.second } do
			expect(w.read(w.find(stage.overlay, `DesignSelected_{id}`), "Visible")):toBe(true)
		end
		local union = w.find(stage.overlay, "DesignSelected")
		local firstAt = w.point(stage.nodes[w.first], "AbsolutePosition")
		local secondAt, secondSize = w.rect(stage.nodes[w.second])
		local at, extent = w.rect(union)
		local height = secondAt.Y + secondSize.Y - firstAt.Y
		for _, difference in { at.X - firstAt.X, at.Y - firstAt.Y, extent.Y - height } do
			expect(math.abs(difference) < 1):toBe(true)
		end
		w.hold("LeftControl", function()
			click(w, editor, w.first)
		end)
		expect(session.selection:peek()):toEqual { w.second }
		shortcut(w, editor, "Parent")
		w.settle()
		expect(session.selection:peek()):toEqual {}
		expect(w.read(union, "Visible")):toBe(false)
	end)

	flat("ranges siblings in layers and applies mixed shared inspector fields to every selected kind", function(w)
		local editor, session = w.mount()
		local layers = w.find(editor.root, "DesignLayers")
		w.click(layers, w.first)
		w.hold("LeftShift", function()
			w.click(layers, w.second)
		end)
		w.settle()
		expect(session.selection:peek()):toEqual { w.first, w.second }
		local inspector = w.find(editor.root, "DesignInspector")
		local label, box = w.find(w.find(inspector, "text"), "Label"), w.box(inspector, "text")
		expect({ label.Text, box.PlaceholderText }):toEqual { "Text (Mixed)", "Mixed" }
		expect(inspector:FindFirstChild("onActivate", true)):toBeNil()
		local before = session.document:peek()
		w.edit(inspector, "text", "Shared", true)
		for _, node in rootOf(editor).children do
			expect(node.props.text.literal):toBe "Shared"
		end
		expect({ session.undo(), session.document:peek(), session.redo() }):toEqual { true, before, true }
		w.hold("LeftMeta", function()
			w.click(layers, w.first)
		end)
		expect(session.selection:peek()):toEqual { w.second }
	end)

	flat("marquees intersecting bounds from empty canvas at multiple zoom levels", function(w)
		local editor, session = w.open()
		local stage = stageOf(editor)
		for _, zoom in { 0.5, 1, 2 } do
			w.zoomTo(stage, zoom)
			local at = w.point(stage.nodes[w.first], "AbsolutePosition")
			local last, extent = w.rect(stage.nodes[w.second])
			local x, y = last.X + extent.X / 2, last.Y + 1
			w.begin(stage.overlay, at.X - 10, at.Y - 10)
			w.move(x, y)
			expect(w.read(w.find(stage.overlay, "DesignMarquee"), "Visible")):toBe(true)
			w.drop(x, y)
			expect(session.selection:peek()):toEqual { w.first, w.second }
			expect(w.read(w.find(stage.overlay, "DesignMarquee"), "Visible")):toBe(false)
		end
		expect(session.canUndo:peek()):toBe(false)
	end)

	flat("drags the selected siblings together in one undoable stage move", function(w)
		local editor, session = w.mount()
		local third = insertOn(session, "n1", "Text")
		session.changeMany { width = { literal = 120 }, height = { literal = 36 } }
		session.selectMany { w.first, w.second }
		w.settle()
		local stage = stageOf(editor)
		local x, y = w.center(stage.nodes[w.first])
		local last, size = w.rect(stage.nodes[third])
		local before = session.document:peek()
		w.drag(stage.overlay, x, y, last.X + 20, last.Y + size.Y + 5)
		w.settle()
		local children = rootOf(editor).children
		expect({ children[1].id, children[2].id, children[3].id }):toEqual { third, w.first, w.second }
		expect({ session.undo(), session.document:peek(), session.redo() }):toEqual { true, before, true }
	end)

	flat("wraps and unwraps from shortcuts and the layer context menu with history and source parity", function(w)
		local editor, session = w.mount()
		local function expectReversible(previous: Design.Document)
			expect({ session.undo(), session.document:peek(), session.redo() }):toEqual { true, previous, true }
			w.settle()
		end
		session.selectMany { w.first, w.second }
		local before = session.document:peek()
		shortcut(w, editor, "Wrap")
		w.settle()
		local wrapped = session.document:peek()
		local container = wrapped.root.children[1]
		expect({ container.kind, #container.children }):toEqual { "Stack", 2 }
		expectReversible(before)
		local layers = w.find(editor.root, "DesignLayers")
		local row = w.find(layers, container.id)
		local point = w.point(row, "AbsolutePosition")
		w.begin(row, point.X + 30, point.Y + 12, "MouseButton2")
		local menu = w.find(editor.root, "LayerContextMenu")
		expect(w.read(menu, "Visible")):toBe(true)
		w.tap(menu, "Unwrap")
		expect(session.selection:peek()):toEqual { w.first, w.second }
		expect(#rootOf(editor).children):toBe(2)
		expectReversible(wrapped)
		w.begin(w.find(layers, w.first), point.X + 30, point.Y + 12, "MouseButton2")
		w.tap(menu, "Wrap")
		w.hold("LeftShift", function()
			shortcut(w, editor, "Wrap")
			shortcut(w, editor, "Unwrap")
		end)
		w.settle()
		expect(#rootOf(editor).children):toBe(2)
		roundTrip(session.document:peek(), w.library)
	end)

	flat("hides and locks layer rows while preserving layer selection, history and header round trips", function(w)
		local editor, session = w.open()
		local stage, layers = stageOf(editor), w.find(editor.root, "DesignLayers")
		w.tap(w.find(layers, w.first), "Hide")
		expect(stage.nodes[w.first]):toBe(nil)
		expect(w.find(layers, w.first)):toBeOk()
		w.undo(session)
		expect(stage.nodes[w.first]):toBeOk()
		expect(session.redo()):toBe(true)
		w.settle()
		w.tap(w.find(layers, w.second), "Lock")
		click(w, editor, w.second)
		expect(session.selection:peek()):toEqual {}
		w.tap(layers, w.second)
		expect(session.selection:peek()):toEqual { w.second }
		local before = session.document:peek()
		local x, y = w.center(stage.nodes[w.second])
		w.drag(stage.overlay, x, y, x + 40, y + 80)
		expect(session.document:peek()):toBe(before)
		local parsed = Design.parse(roundTrip(before, w.library), w.library).root.children
		expect({ parsed[1].hidden, parsed[2].locked }):toEqual { true, true }
		w.undo(session)
		click(w, editor, w.second)
		expect(session.selection:peek()):toEqual { w.second }
	end)

	flat("runs clipboard, reorder and delete shortcuts on the whole selection", function(w)
		local editor, session = w.mount()
		session.selectMany { w.first, w.second }
		local before = session.document:peek()
		shortcut(w, editor, "Duplicate")
		expect({ #rootOf(editor).children, #session.selection:peek() }):toEqual { 4, 2 }
		shortcut(w, editor, "MoveUp")
		expect(rootOf(editor).children[1].id):toBe(session.selection:peek()[1])
		expect(session.undo()):toBe(true)
		shortcut(w, editor, "Copy")
		shortcut(w, editor, "Paste")
		expect(#rootOf(editor).children):toBe(6)
		shortcut(w, editor, "Delete")
		expect({ #rootOf(editor).children, session.undo(), #session.selection:peek() }):toEqual { 4, true, 2 }
		expect({ session.undo(), session.undo(), session.document:peek() }):toEqual { true, true, before }
	end)

	solid(
		"keeps scene selection offsets through a group gizmo move and respects hidden and locked subtrees",
		function(w)
			local editor, session = w.mount()
			local scene = sceneOf(editor)
			local second = insertOn(session, "n1", "Part")
			expect(session.change("position", { literal = { 10, 3, 0 } })):toBe(true)
			session.selectMany { w.first, second }
			w.settle()
			scene.fit()
			w.settle()
			expect(w.find(scene.world, `Selected_{w.first}`)):toBeOk()
			expect(w.find(scene.world, `Selected_{second}`)):toBeOk()
			local x, y = projectTip(w, scene)
			local before = session.document:peek()
			w.drag(scene.viewport, x, y, x + 60, y)
			w.settle()
			local firstX, secondX = positionX(w, scene.nodes[w.first]), positionX(w, scene.nodes[second])
			expect(firstX > 0):toBe(true)
			expect(secondX - firstX):toBeCloseTo(10, 0.001)
			expect({ session.undo(), session.document:peek(), session.redo() }):toEqual { true, before, true }
			expect({ session.hide(w.first, true), session.lock("n1", true) }):toEqual { true, true }
			w.settle()
			expect(scene.nodes[w.first]):toBeNil()
			expect(pickCenter(w, editor)):toBeNil()
			w.select(session, second)
			expect(w.read(w.find(scene.world, "TipX"), "CanQuery")):toBe(false)
			roundTrip(session.document:peek(), w.library)
		end
	)

	solid("toggles scene picks and marquees projected bounds without adding an edit", function(w)
		local editor, session = w.open()
		local viewport = sceneOf(editor).viewport
		sceneOf(editor).fit()
		local at, size = w.rect(viewport)
		local x, y = w.center(viewport)
		session.selectMany {}
		w.hold("LeftShift", function()
			w.drag(viewport, x, y)
			expect(session.selection:peek()):toEqual { w.first }
			w.drag(viewport, x, y)
			expect(session.selection:peek()):toEqual {}
		end)
		w.begin(viewport, at.X + 5, at.Y + 5)
		w.move(at.X + size.X - 5, at.Y + size.Y - 5)
		expect(w.read(w.find(viewport, "DesignMarquee"), "Visible")):toBe(true)
		w.release(at.X + size.X - 5, at.Y + size.Y - 5)
		expect(session.selection:peek()):toEqual { w.first }
		expect(session.canUndo:peek()):toBe(false)
	end)
end)

return nil
