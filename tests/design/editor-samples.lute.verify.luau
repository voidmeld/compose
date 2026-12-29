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
local flat, fixed, both = bench.flat, bench.fixed, bench.both
local Doc = Design.document
local devices = DesignEditor.devices
local draft, authored = Fixtures.draft, Fixtures.authored
local kind, preview, extend = Fixtures.kind, Fixtures.preview, Fixtures.extend
local stageOf, built = Fixtures.stageOf, Fixtures.built
local literal, textOf = Fixtures.literal, Fixtures.textOf
local accept, refuse = Fixtures.accept, Fixtures.refuse

type Bindings = { [string]: Design.Resolved }
type Fields = { [string]: Design.Field }
type Sample = Design.Literal?

local SAMPLE_STATES = { "ordinary", "empty", "busy", "error" }
local PRESENTATIONS = { "inline", "panel" }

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
			design.set("n1", { zone = { input = "zone" }, label = { input = "label" }, state = { input = "state" } })
			local bindings: Bindings =
				{ zone = { readable = sample }, label = { readable = readable }, state = { readable = cell } }
			local function project(document: Design.Document, _library: Design.Library, _use: Compose.Use)
				return document, bindings
			end
			local editor = w.mount {
				library = library,
				document = design.doc,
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
			design.add("n1", "Rows")
			design.bind("n2", "rows", "id")
			design.add("n2", "Static")
			design.doc.root.children[1].children[1].nameField = "id"
			local props: Fixtures.Props = {
				zone = { input = "zone" },
				title = { input = "config", path = { "title" } },
				data = { literal = { zone = { ["$input"] = "zone" }, enabled = { ["$input"] = "enabled" } } },
			}
			design.set("n3", props)
			design.rowVariant("n3", "kind", { value = "alternate", kind = "Static", props = props, children = {} })
			design.rootVariant {
				input = "presentation",
				value = "panel",
				kind = "Stack",
				props = { width = { literal = 500 } },
			}
			local bindings: Bindings = {
				zone = { readable = zone },
				presentation = { readable = presentation },
				rows = { rows = rows },
				enabled = { readable = enabled },
				config = { readable = config },
			}
			local source = Design.emit(design.doc, library)
			local editor, session = w.mount {
				library = library,
				document = design.doc,
				devices = Fixtures.FIRST_TWO,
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
				expect(Fixtures.offset(w, root, "Size", "X")):toBe(500)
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

	flat("applies initial sample states before rendering and preserves a rejected preview choice", function(w)
		local state = Compose.cell "ordinary"
		local design = draft(w.library, w.document)
		design.contract { { id = "sample", kind = "readable", type = "string", preview = "ordinary" } }
		design.set(w.first, { text = { input = "sample" } })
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
			document = design.doc,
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

	fixed(
		"populates parent slot samples with live child Designs on every device and shares capture and close controls",
		function(w)
			local textInput: Design.Input = { id = "text", kind = "readable", type = "string", preview = "ordinary" }
			local childDesign = draft(w.library, "Child")
			childDesign.contract { Fixtures.NAME_INPUT, textInput }
			childDesign.doc.root.nameInput = "name"
			childDesign.add("n1", "Text", authored({ textSize = 100 }, { text = { input = "text" } }), "SampleText")
			local canonical = Compose.cell(Design.emit(childDesign.doc, w.library))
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
			parent.contract { Fixtures.BODY_SLOT }
			parent.doc = Doc.insertSlot(parent.doc, library, "n1", "body")
			local instance = draft(library, "Instance", "Child")
			instance.contract { textInput }
			instance.set("n1", { text = { input = "text" } })
			local state = Compose.cell<<Sample>> "ordinary"
			local backdrop = Compose.cell(false)
			local captures: { string } = {}
			local closed = 0
			local editor = w.mount {
				library = library,
				document = parent.doc,
				identity = { commit = "revision", path = "Parent.luau" },
				devices = devices.all,
				slotSamples = {
					body = function(frameLibrary: Design.Library, device: DesignEditor.Device): unknown
						local value = Doc.rename(instance.doc, frameLibrary, "n1", device.id)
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
end)

return nil
