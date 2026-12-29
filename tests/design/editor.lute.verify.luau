--!strict

local Design = require "../../src/design"
local EditorUI = require "../../design-editor/ui"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local flat, fixed = bench.flat, bench.fixed
local Doc = Design.document
local stageOf, built = Fixtures.stageOf, Fixtures.built
local rootOf, literal, textOf = Fixtures.rootOf, Fixtures.literal, Fixtures.textOf
local offset = Fixtures.offset

type World = Support.World
type Resolved = Design.Resolved
type Bindings = { [string]: Design.Resolved }
type Sample = Design.Literal?

local function expectSameRect(w: World, actual: unknown, expected: unknown)
	local at, size = w.rect(actual)
	local origin, extent = w.rect(expected)
	Fixtures.near({ at.X, at.Y, size.X, size.Y }, { origin.X, origin.Y, extent.X, extent.Y }, 0.01)
end

describe("host-neutral design editor", function()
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
		local design = Fixtures.draft(w.library, "Geometry", w.document.root.kind)
		design.contract { { id = "width", kind = "readable", type = "number", required = true } }
		design.set(
			"n1",
			Fixtures.authored { Size = Design.datatype.literal { 0, { input = "width" }, 0, { token = "size.pill" } } }
		)
		local height, width = Compose.cell<<Sample>>(48), Compose.cell<<Sample>>(240)
		local dispose, root = Fixtures.mountDesign(w, design.doc, w.library, {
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
		Fixtures.roundTrip(session.document:peek(), w.library)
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
		Support.expectClean(w)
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
		Support.expectClean(w)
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
		Support.expectClean(w)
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

	fixed("keeps the cursor anchor during zoom, clamps scale and fits the available stage room", function(w)
		local editor = w.open()
		local stage = stageOf(editor)
		local panel = w.find(editor.root, "StagePanel")
		local holder = w.find(panel, "DesignStage")
		stage.zoomTo(1)
		local x, y = w.center(panel)
		local size = w.point(panel, "AbsoluteSize")
		stage.zoomTo(2, { X = x + 40, Y = y + 30 })
		Fixtures.near({ offset(w, holder, "Position", "X"), offset(w, holder, "Position", "Y") }, { -40, -30 }, 0.001)
		stage.zoomTo(100)
		expect(stage.zoom:peek()):toBe(8)
		stage.zoomTo(0)
		expect(stage.zoom:peek()):toBe(0.02)
		stage.fit()
		local fitted = math.clamp(math.min((size.X - 96) / 480, (size.Y - 120) / 320), 0.02, 1)
		expect(stage.zoom:peek()):toBeCloseTo(fitted, 0.001)
		expect({ offset(w, holder, "Position", "X"), offset(w, holder, "Position", "Y") }):toEqual { 0, 0 }
	end)
end)

return nil
