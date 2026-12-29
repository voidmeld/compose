--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local EditorUI = require "../../design-editor/ui"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local flat, fixed, both = bench.flat, bench.fixed, bench.both
local Doc = Design.document
local devices = DesignEditor.devices
local draft, authored = Fixtures.draft, Fixtures.authored
local kind, preview, extend = Fixtures.kind, Fixtures.preview, Fixtures.extend
local stageOf, built = Fixtures.stageOf, Fixtures.built
local mountDesign = Fixtures.mountDesign

type Bindings = { [string]: Design.Resolved }
type Fields = { [string]: Design.Field }
type Sample = Design.Literal?

describe("host-neutral design editor", function()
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
		design.add("n1", "Stage")
		design.content("n2", "content", "Model")
		design.set("n2", { model = { input = "model" } })
		Fixtures.roundTrip(design.doc, library)
		local state = Compose.cell "ordinary"
		local builds, released = 0, 0
		local editor = w.mount {
			library = library,
			document = design.doc,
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
		design.contract { Fixtures.BODY_SLOT }
		local slot
		design.doc, slot = Doc.insertSlot(design.doc, library, "n1", "body")
		local text = design.add(design.add("n1", "Panel"), "Text")
		local sample = draft(library, "Child", "Text")
		sample.rename("n1", "SampleText")
		sample.set("n1", authored { text = "Sample" })
		local editor, session = w.open {
			library = library,
			document = design.doc,
			slotSamples = {
				body = function(frameLibrary: Design.Library, _device: DesignEditor.Device): unknown
					return Design.render(sample.doc, frameLibrary)
				end,
			},
		}
		expect(Fixtures.textOf(w, editor, "SampleText")):toBe "Sample"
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
		expect({ Fixtures.literal(editor, "text", text), built(editor, text).Text }):toEqual { "Edited", "Edited" }
		w.undo(session)
		expect(w.box(inspector, "text").Text):toBe "Text"
		expect(Design.emit(session.document:peek(), library)):toBe(Design.emit(design.doc, library))
		expect(session.problem:peek()):toBeNil()
	end)

	flat("rejects unknown slot samples and unwinds a child sample that fails during construction", function(w)
		local design = draft(w.library, w.document)
		design.contract { { id = "body", kind = "value", type = "slot" } }
		design.doc = Doc.insertSlot(design.doc, w.library, "n1", "body")
		for _, case in { { "missing", "Unknown slot sample: missing" }, { "body", "sample failed" } } do
			local function failing(): unknown
				w.runtime.constructors.Frame { Name = "FailedSample" }
				error("sample failed", 0)
			end
			expect(function()
				w.mount { document = design.doc, unsized = true, slotSamples = { [case[1]] = failing } }
			end):toThrow(case[2])
		end
		Support.expectClean(w)
		local editor = w.mount()
		expect(function()
			w.mount { previews = { preview("Device", { "test" }, function() end) } }
		end):toThrow "Preview name conflicts with an editor control: Device"
		local result = Fixtures.refuse(editor, { action = "Capture", name = "sample" })
		expect(assert(result.problem)):toContain "host capture callback"
	end)

	both(
		"previews an unbound required slot input with a placeholder and draws the rest in UI and 3D",
		function(w, space)
			local design = draft(w.library, w.document)
			design.contract { Fixtures.BODY_SLOT }
			design.doc = Doc.insertSlot(design.doc, w.library, "n1", "body")
			local editor, session = w.open { document = design.doc }
			local frame = editor.canvas.current()
			expect(assert(frame.stage or frame.scene).nodes[w.first] ~= nil):toBe(true)
			local placeholder = assert(built(editor, "n1"):FindFirstChild "SlotPlaceholder_body")
			if space == "2d" then
				expect(w.find(placeholder, "SlotName").Text):toBe "body"
			end
			expect(session.canUndo:peek()):toBe(false)
			expect(session.problem:peek()):toBeNil()
			expect(Design.emit(session.document:peek(), w.library)):toBe(Design.emit(design.doc, w.library))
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
			design.rename(w.first, "Stage")
			design.rename(w.second, "Rewards")
			local target: Design.Value = { nodeFrom = "source", nodes = { w.first, w.second } }
			local follower = design.add("n1", "Follow", { target = target })
			local editor, session = w.open { library = library, document = design.doc }
			local nodes = stageOf(editor).nodes
			expect(built(editor, follower):GetAttribute "Target"):toBe(case[2])
			expect(nodes[w.first] ~= nil and nodes[w.second] ~= nil):toBe(true)
			expect(session.canUndo:peek()):toBe(false)
			expect(session.problem:peek()):toBeNil()
			expect(session.document:peek()):toEqual(design.doc)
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
		screen.contract { Fixtures.NAME_INPUT }
		screen.doc.root.nameInput = "name"
		local source = Compose.cell(Design.emit(screen.doc, base))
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
		Support.expectClean(w)
		fail = false
		local stop = mountDesign(w, value, library)
		stop()
		stop()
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
		design.bind("n1", "rows", "id")
		design.add("n1", "Input")
		design.doc.root.children[1].nameField = "id"
		design.set("n2", {
			onChange = { output = "onChange", arguments = { { item = "id" }, { event = 1 } } },
			onFocus = { output = "onFocus", arguments = { { item = "id" } } },
		})
		local value = Design.parse(Fixtures.roundTrip(design.doc, library), library)
		local rows = Compose.cell<<{ Design.Row }>> { { id = "stable" } }
		local events: { { Design.Literal } } = {}
		local function receive(args: { Design.Literal })
			table.insert(events, args)
		end
		local bindings: Bindings = { rows = { rows = rows } }
		local outputs = { onChange = receive, onFocus = receive }
		local stop, direct = mountDesign(w, value, library, { bindings = bindings, outputs = outputs })
		local editor = w.mount {
			library = library,
			document = value,
			bindings = bindings,
			outputs = outputs,
			devices = Fixtures.FIRST_TWO,
		}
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
		design.set(
			"n1",
			authored({ Attributes = { Occluder = true } }, {
				Size = { input = "size" },
				content = { input = "overlay" },
			})
		)
		local row = design.add("n1", "Choice")
		design.bind("n1", "rows", "id", row)
		design.nameFrom(row, "id")
		design.set(row, { Text = { item = "label" }, Activated = { output = "onSelect", fields = { "index" } } })
		local hint = design.add("n1", "Choice", nil, "Hint")
		design.show(hint, "hint")
		local rows = Compose.cell { { id = "a", label = "First", index = 1 } }
		local shown, width = Compose.cell(true), Compose.cell(200)
		local selected: Sample = nil
		local function mount()
			return mountDesign(w, design.doc, library, {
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
		Support.expectClean(w)
		w.emulator.failNext "setAttribute"
		expect(mount):toThrow()
	end)
end)

return nil
