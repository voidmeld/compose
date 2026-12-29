--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local flat, solid = bench.flat, bench.solid
local stageOf, sceneOf = Fixtures.stageOf, Fixtures.sceneOf
local rootOf = Fixtures.rootOf
local roundTrip, insertOn = Fixtures.roundTrip, Fixtures.insertOn
local pickCenter, shortcut = Fixtures.pickCenter, Fixtures.shortcut

type World = Support.World
type Editor = DesignEditor.Editor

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
			local x, y = Fixtures.projectTip(w, scene)
			local before = session.document:peek()
			w.drag(scene.viewport, x, y, x + 60, y)
			w.settle()
			local firstX, secondX =
				Fixtures.positionX(w, scene.nodes[w.first]), Fixtures.positionX(w, scene.nodes[second])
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
