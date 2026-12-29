--!strict

local Support = require "../support"
local Fixture = require "./design-support"
local Toy = require "./toy-support"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local built, kind, peek = Fixture.built, Fixture.kind, Fixture.peek
local library, toyWith, sample = Toy.library, Toy.toyWith, Toy.sample
local previewRows, bo = Toy.previewRows, Toy.bo
local CONTENT, TEXT, VALUE = Toy.CONTENT, Toy.TEXT, Toy.VALUE
local required = Toy.required
local collector, taggedToy = Toy.collector, Toy.taggedToy

local function withFields(name: string, fields: { [string]: Design.Field }): Design.Kind
	local copy = table.clone(library.kinds[name])
	copy.fields = table.clone(copy.fields)
	for field, added in fields do
		copy.fields[field] = added
	end
	return copy
end

describe("Compose Design documents", function()
	it("binds an event field to a writable cell input and still refuses other inputs", function()
		local draft = Fixture.draft("Back", library, "Button", {
			required("back", "boolean", "cell"),
			{ id = "shown", kind = "readable", type = "boolean", preview = true },
		})
		draft.set("n1", { onActivate = { input = "back" } })
		draft.emits { "onActivate = props.back" }
		draft.refuse(nil, "n1", "onActivate", { input = "shown" })
	end)
	it("validates imported interfaces and forwards outputs without owning their readable sources", function()
		local inputs = { required("name", "string"), required("text", "string", "readable") }
		local outputs: { Design.Output } = { { id = "onAction", args = { "number" } } }
		local action = Fixture.draft("Action", library, "Button", inputs, outputs)
		action.doc.root.nameInput = "name"
		action.set("n1", { label = { input = "text" }, onActivate = { output = "onAction", args = { 7 } } })
		local source = Core.cell(Design.emit(action.doc, library))
		local imported = Design.imports(library, { Action = { source = source, call = "Action" } })
		local assembly = Fixture.draft("Assembly", imported, "Action", {
			{ id = "title", kind = "readable", type = "string" },
			{ id = "staticTitle", kind = "value", type = "string" },
		}, { { id = "onChoose", args = { "number" } } })
		assembly.refuse("needs its declared input kind", "n1", "text", { input = "staticTitle" })
		assembly.refuse("needs a readable or cell input", "n1", "text", { literal = "Text" })
		assembly.set("n1", { text = { input = "title" }, onAction = { output = "onChoose" } })
		local title = Core.cell<<Design.Literal?>> "Hello"
		local received, onChoose = collector()
		local button =
			assembly.render { bindings = { title = { readable = title } }, outputs = { onChoose = onChoose } }
		expect(button.name):toBe "Action"
		expect(button.props.label.readable):toBe(title)
		assert(button.props.onActivate.callback)()
		expect(received):toEqual { { 7 } }
		assembly.source()
		local changed = Doc.copy(action.doc)
		changed.contract.inputs[2].required = nil
		source:set(Design.emit(changed, library))
		Support.invalidCall("Imported Design contract changed", Design.render, assembly.doc, imported)
		local missing = Core.cell(Design.emit(Doc.new("Missing", library, "Stack"), library))
		local unnamed = { Missing = { source = missing, call = "Missing" } }
		Support.invalidCall("need a root name input", Design.imports, library, unnamed)
		local same = { source = source, call = "Same" }
		local repeated = { First = same, Second = table.clone(same) }
		Support.invalidCall("calls must be distinct", Design.imports, library, repeated)
		title:set "Still borrowed"
		expect(title:peek()):toBe "Still borrowed"
	end)
	it("round trips host input types and nested row shapes with typed outputs and slots", function()
		local size: Design.ItemField = { id = "size", type = "record", luauType = "Vector2" }
		local children: Design.ItemField = { id = "children", type = "list", fields = { Toy.labelField } }
		local draft = sample()
		draft.contract({
			{ id = "title", kind = "readable", type = "string", luauType = "UI.Caption" },
			{ id = "showClose", kind = "value", type = "boolean" },
			{ id = "geometry", kind = "readable", type = "record", luauType = "UDim2" },
			{ id = "overlay", kind = "value", type = "slot" },
			Fixture.listInput("rows", { Toy.idField, Toy.nameField, size, children }),
		}, { { id = "onClose", args = { "number" } }, { id = "onPick", row = "rows" } })
		draft.emits {
			"title: Toy.Readable<UI.Caption>?",
			"geometry: Toy.Readable<UDim2>?",
			"overlay: (() -> Instance)?",
			"size: Vector2, children: { { label: string } }",
			"onPick: ((RowsItem) -> ())?",
		}
		draft.invalid(nil, function(copy)
			copy.contract.inputs[1].luauType = "UI..Caption"
		end)
	end)
	it("rejects values the kind and contract do not declare", function()
		local draft = sample()
		draft.refuse(nil, "n2", "text", { input = "missing" })
		draft.refuse(nil, "n2", "text", { item = "name" })
		draft.refuse(nil, "n2", "tone", { literal = "loud" })
		draft.refuse(nil, "n2", "text", { token = "space.m" })
		draft.refuse(nil, "n5", "label", { output = "onClose" })
		draft.refuse(nil, "n2", "text", { literal = "a", input = "title" })
		draft.set("n5", { onActivate = { output = "onClose" } })
	end)
	it("reads back every literal it writes", function()
		local record: Design.Row = { top = 4, ["two words"] = { "a", { nested = true } } }
		local values: { Design.Literal } = { -4.5, 'line\n"quoted"', false, { 0, 10, 0, -20 }, record }
		for _, value in values do
			local text = Design.literal(value)
			expect(Design.literal(Design.parseLiteral(text))):toBe(text)
		end
		for _, bad in { "{ 1, 2", "1 2" } do
			expect(function()
				Design.parseLiteral(bad)
			end):toThrow()
		end
	end)
	it("inserts a kind with the children it seeds", function()
		local panel = table.clone(library.kinds.Panel)
		panel.seeds = { { kind = "Label", props = { text = "Seeded" } } }
		local draft = Fixture.draft("Seeds", toyWith { Panel = panel }, "Stack")
		draft.add("n1", "Panel")
		local children = draft.doc.root.children[1].children
		expect({ #children, children[1].kind, children[1].props.text.literal }):toEqual { 1, "Label", "Seeded" }
	end)
	it("applies a field only when the fields it requires allow it", function()
		local label = withFields("Label", { emphasis = { type = "boolean", requires = { tone = { "title" } } } })
		local draft = Fixture.draft("Needs", toyWith { Label = label }, "Stack")
		local id = draft.add("n1", "Label")
		draft.refuse("emphasis applies only when tone is title", id, "emphasis", { literal = true })
		draft.set(id, { tone = { literal = "title" } })
		draft.set(id, { emphasis = { literal = true } })
		expect(Fixture.nodeAt(draft.doc.root, id).props.emphasis.literal):toBe(true)
		draft.set(id, { tone = { literal = "body" } })
		expect(Fixture.nodeAt(draft.doc.root, id).props.emphasis):toBe(nil)
	end)
	it("tags nodes for style rules and reads the tags back", function()
		local toy, applied = taggedToy()
		local draft = Fixture.draft("Tags", toy, "Stack")
		local id = draft.add("n1", "Label")
		draft.doc = Doc.tag(draft.doc, toy, id, { "amigos-stat", "amigos-feature" })
		expect(function()
			Doc.tag(draft.doc, toy, id, { "not a tag" })
		end):toThrow()
		local parsed = draft.emits { "UI.tag(" }
		expect(Fixture.nodeAt(parsed.root, id).tags):toEqual { "amigos-stat", "amigos-feature" }
		Design.render(parsed, toy)
		expect(applied):toEqual { { "amigos-stat", "amigos-feature" } }
	end)
	it("moves a bound value with a motion role and reads the role back", function()
		local moved: { string } = {}
		type Moving = Core.ReadOnlyValue<Design.Literal?>
		local toy = toyWith {}
		toy.motion = {
			call = "UI.follow",
			roles = { "move", "fade" },
			animate = function(source: Moving, role: string): Moving
				table.insert(moved, role)
				return source
			end,
		}
		local draft = Fixture.draft("Moving", toy, "Stack")
		draft.state { { id = "spread", type = "number", initial = 8 } }
		local id = draft.add("n1", "Stack", { gap = { state = "spread", motion = "move" } })
		draft.refuse("gap moves with unknown motion role bounce", id, "gap", { state = "spread", motion = "bounce" })
		local follows = "gap moves only when it follows an input, state or item"
		draft.refuse(follows, id, "gap", { literal = 4, motion = "move" })
		local parsed = draft.emits { 'gap = UI.follow(state.spread, "move")' }
		local gap = Fixture.nodeAt(parsed.root, id).props.gap
		expect({ gap.motion, gap.state }):toEqual { "move", "spread" }
		Design.render(parsed, toy)
		expect(moved):toEqual { "move" }
	end)
	it("keeps sequences as design data and plays them from events", function()
		local plays: { string } = {}
		type States = { [string]: Core.Value<Design.Literal?> }
		local function build(sequence: Design.Sequence, states: States, outputs: { [string]: () -> () }): Design.Player
			local function play()
				table.insert(plays, sequence.id)
				for _, step in sequence.steps do
					if step.state ~= nil and step.to ~= nil then
						states[step.state]:set(step.to)
					end
					if step.output ~= nil then
						outputs[step.output]()
					end
				end
			end
			return { play = play }
		end
		local toy = toyWith {}
		toy.sequence = { call = "UI.sequence", toward = "UI.toward", build = build }
		local draft = Fixture.draft("Reveal", toy, "Stack", {}, { { id = "onRevealed" } })
		local id = draft.add("n1", "Button")
		local glow: { Design.State } = {
			{ id = "glow", type = "number", initial = 0 },
			{ id = "open", type = "boolean", initial = false },
		}
		draft.state(glow)
		local lost = { { id = "reveal", steps = { { state = "missing", to = 1 } } } }
		Support.invalidCall("Sequence reveal moves unknown state missing", Doc.setSequences, draft.doc, toy, lost)
		local reveal: { Design.SequenceStep } = {
			{ duration = "glide", easing = "standard", state = "glow", to = 1 },
			{ delay = "short", state = "open", to = true, output = "onRevealed" },
		}
		local sequences: { Design.Sequence } = {
			{ id = "reveal", steps = reveal },
			{ id = "intro", autoplay = true, steps = { { duration = "glide", state = "glow", to = 0.5 } } },
		}
		draft.doc = Doc.setSequences(draft.doc, toy, sequences)
		draft.set(id, { onActivate = { play = "reveal" } })
		draft.refuse("label cannot play a sequence", id, "label", { play = "reveal" })
		local parsed = draft.emits {
			"onActivate = sequences.reveal.play",
			'{ duration = "glide", easing = "standard", sample = UI.toward(state.glow, 1) },',
			'\t\t\t\t{\n\t\t\t\t\tdelay = "short",\n\t\t\t\t\tonStart = function()\n\t\t\t\t\t\tstate.open:set(true)\n\t\t\t\t\tend,\n\t\t\t\t\tonEnd = props.onRevealed,\n\t\t\t\t},',
			"sequences.intro.play()",
		}
		expect(parsed.sequences):toEqual(sequences)
		expect(parsed.state):toEqual(glow)
		local revealed, onRevealed = collector()
		Fixture.render(parsed, toy, { outputs = { onRevealed = onRevealed } })
		expect(plays):toEqual { "intro" }
		assert(Fixture.find("Button").props.onActivate.callback, "the Button gets a play callback")()
		expect(plays):toEqual { "intro", "reveal" }
		expect(#revealed):toBe(1)
	end)
	it("builds a value field's authored node once before its receiver and remaps copied children", function()
		local extended = Design.extend(library, { kinds = { Trailing = kind("Trailing", { item = VALUE }) } })
		local draft = Fixture.draft("Navigation", extended, "Stack")
		local receiver = draft.add("n1", "Trailing")
		local child = draft.content(receiver, "item", "Label")
		local marker: Design.Literal = { ["$template"] = child, extra = true }
		draft.refuse("marker holds only $template", receiver, "item", { literal = marker })
		local root = draft.render()
		expect({ #built, built[1].kind, #root.children[1].children }):toEqual { 3, "Label", 0 }
		expect(root.children[1].props.item.value):toBe(built[1])
		draft.source()
		local session = Design.session(extended, draft.doc)
		session.select(receiver)
		session.copy()
		session.select "n1"
		session.paste()
		local pasted = Toy.rootOf(session).children[2]
		expect(pasted.props.item.literal):toEqual { ["$template"] = pasted.children[1].id }
		expect(pasted.children[1].id == child):toBe(false)
		draft.unset(receiver, "item")
		expect(#Fixture.nodeAt(draft.doc.root, receiver).children):toBe(0)
	end)
	it("holds a content field's subtree as a child and writes it as a builder", function()
		local draft = Fixture.draft("Content", toyWith { Button = withFields("Button", { icon = CONTENT }) }, "Stack")
		local buttonId = draft.add("n1", "Button")
		draft.set(draft.content(buttonId, "icon", "Label"), { text = { literal = "Menu" } })
		draft.emits { "icon = function()" }
		draft.render()
		local icon = Fixture.find("Button").props.icon.value
		expect(type(icon)):toBe "function"
		table.clear(built)
		Support.invoke(icon)
		expect(built[1].kind):toBe "Label"
		draft.unset(buttonId, "icon")
		expect(#Fixture.nodeAt(draft.doc.root, buttonId).children):toBe(0)
	end)
	it("writes tokens as a table path when the library names a path prefix", function()
		local toy = toyWith {}
		toy.token = "T."
		local draft = Fixture.draft("Tokens", toy, "Stack")
		draft.set("n1", { gap = { token = "space.md" } })
		local parsed = draft.emits { "gap = T.space.md," }
		expect(parsed.root.props.gap.token):toBe "space.md"
	end)
	it("undoes and redoes whole edits", function()
		local first = sample().doc
		local history = Design.history(first)
		history.commit(Doc.remove(first, library, "n2"))
		expect(#history.current().root.children):toBe(2)
		expect({ history.undo(), history.current() == first }):toEqual { true, true }
		expect({ history.redo(), #history.current().root.children, history.redo() }):toEqual { true, 2, false }
	end)
	it("isolates nested literals and output arguments across document edits", function()
		local draft = sample()
		local nested: Design.Row = { 1, false }
		draft.set("n5", { onActivate = { output = "onClose", args = { nested } } })
		local original = assert(draft.doc.root.children[3].props.onActivate.args)[1]
		draft.set("n1", { gap = { literal = 8 } })
		local copied = assert(draft.doc.root.children[3].props.onActivate.args)[1]
		assert(type(original) == "table" and type(copied) == "table")
		copied[1] = 9
		expect({ original, nested }):toEqual { { 1, false }, { 1, false } }
	end)
	it("emits typed source and reads the same design back", function()
		local draft = sample()
		draft.doc.contract.inputs[1].required = false
		draft.doc.contract.inputs[3].preview = false
		local parsed = draft.emits { "export type Props", "title: Toy.Readable<string>?", "return use(current).name\n" }
		expect(parsed.contract.inputs[1].required):toBeNil()
		expect({ parsed.contract.inputs[3].preview, parsed.root.props.gap.token }):toEqual { false, "space.m" }
		expect(parsed.root.children[2].bind):toEqual { from = "rows", key = "id" }
		expect(parsed.root.children[3].props.onActivate):toEqual { output = "onClose", args = { "back" } }
	end)
	it("renders bindings, outputs, tokens and keyed templates", function()
		Core.withRootOwner(function()
			local closed, onClose = collector()
			local function token(name: string): Design.Literal
				return if name == "space.m" then 12 else 0
			end
			local root = sample().render { outputs = { onClose = onClose }, token = token }
			local label, list, button = root.children[1], root.children[2], root.children[3]
			expect({ root.props.gap.literal, root.props.Visible.literal }):toEqual { 12, true }
			expect(label.props.text.literal):toBe "High scores"
			expect({ list.props.from.key, #assert(list.props.from.rows):peek() }):toEqual { "id", 2 }
			expect(peek(Fixture.row(list, { id = "c", name = "Cy" }).props.text)):toBe "Cy"
			assert(button.props.onActivate.callback)()
			expect(closed):toEqual { { "back" } }
		end)
	end)
	it("switches between prepared slot inputs and authored content without duplicate properties", function()
		local panelKind = table.clone(library.kinds.Panel)
		panelKind.fields = { content = CONTENT, icon = CONTENT }
		local draft = Fixture.draft("Prepared", toyWith { Panel = panelKind }, "Panel", { required("body", "slot") })
		draft.add("n1", "Label")
		local iconId = draft.content("n1", "icon", "Label")
		draft.set("n1", { content = { input = "body" } })
		expect(Toy.childIds(draft.doc.root)):toEqual { iconId }
		local calls = 0
		local function body(): unknown
			calls += 1
			return "Prepared"
		end
		local panel = draft.render { slots = { body = body } }
		expect({ calls, assert(panel.props.content.slot)(), calls }):toEqual { 0, "Prepared", 1 }
		draft.emits { "content = props.body" }
		draft.unset("n1", "icon")
		draft.add("n1", "Label")
		expect(draft.doc.root.props.content):toBe(nil)
		draft.source()
		draft.content("n1", "content", "Label")
		expect(#draft.doc.root.children):toBe(1)
		draft.source()
	end)
	it("builds slot content only when the slot is called and reads it back from source", function()
		local draft = Fixture.draft("Panel", library, "Panel")
		draft.add("n1", "Label", { text = { literal = "Inside" } })
		Support.invalidCall("Panel cannot take this node", draft.add, "n1", "Label")
		local panel = draft.render()
		expect({ #built, #panel.children }):toEqual { 1, 0 }
		local inside = Fixture.open(panel.props.content)
		expect({ inside.kind, inside.props.text.literal }):toEqual { "Label", "Inside" }
		local parsed = draft.emits { 'content = function()\n\t\t\treturn UI.Label "Label" {' }
		local child = parsed.root.children[1]
		expect({ child.kind, child.props.text.literal }):toEqual { "Label", "Inside" }
	end)
	it("passes item fields as output arguments from a row template", function()
		local draft = Fixture.draft("Pick", library, "Stack", { previewRows }, { { id = "onPick" } })
		local list = draft.list("n1", "rows")
		local row = draft.add(list, "Button", { onActivate = { output = "onPick", fields = { "id" } } })
		draft.refuse("unknown item field missing", row, "onActivate", { output = "onPick", fields = { "missing" } })
		local picked, onPick = collector()
		draft.render { outputs = { onPick = onPick } }
		assert(Fixture.row(Fixture.find "List", bo).props.onActivate.callback)()
		expect(picked):toEqual { { "b" } }
		expect(draft.faithful()):toContain "props.onPick(current:peek().id)"
	end)
	it("references another node by id through render and source", function()
		local draft = Fixture.draft("Pulse", library, "Stack")
		local label = draft.add("n1", "Label")
		local flash = draft.add("n1", "Flash", { target = { node = label } })
		draft.refuse("references unknown node n99", flash, "target", { node = "n99" })
		draft.refuse("references another node", flash, "target", { literal = "n2" })
		draft.render()
		expect(assert(Fixture.find("Flash").props.target.node):peek()):toBe(Fixture.find "Label")
		local parsed = draft.emits {
			"local refs: { [string]: Toy.Cell<Instance?> } = { " .. label .. " = Toy.cell<<Instance?>>(nil) }",
			"local function capture(id: string, node: Instance): Instance",
			`capture(\n\t\t\t"{label}",\n\t\t\tUI.Label "Label"`,
			`assert(use(refs.{label}), "Node reference is not captured")`,
		}
		expect(parsed):toEqual(draft.doc)
	end)
	it("reads forward captures after construction and rejects uncaptured node references", function()
		local draft = Fixture.draft("Forward", library, "Stack")
		local flash = draft.add("n1", "Flash")
		local label = draft.add("n1", "Label")
		draft.set(flash, { target = { node = label } })
		local function captured(root: Fixture.Built): unknown
			return assert(root.children[1].props.target.node):peek()
		end
		local root = draft.render()
		expect(captured(root)):toBe(root.children[2])
		local function isLabel(node: Design.Node): boolean
			return node.id == label
		end
		Support.invalidCall("Node reference is not captured", captured, draft.render { exclude = isLabel })
		draft.contract { required("selected", "string") }
		draft.set(flash, { target = { nodeFrom = "selected", nodes = { label } } })
		local unknownNode = draft.render { inputs = { selected = "Missing" } }
		Support.invalidCall("Node reference is not captured", captured, unknownNode)
	end)
	it("names built nodes and names template rows from an item field", function()
		local draft = Fixture.draft("Roster", library, "Stack", { previewRows })
		local row = draft.add(draft.list("n1", "rows"), "Label")
		draft.nameFrom(row, "name")
		Support.invalidCall("unknown item field missing", draft.nameFrom, row, "missing")
		Support.invalidCall("outside a collection template", draft.nameFrom, "n1", "name")
		expect(draft.render().name):toBe(draft.doc.root.name)
		expect(Fixture.row(Fixture.find "List", bo).name):toBe "Bo"
		expect(draft.faithful()):toContain "UI.Label(tostring(current:peek().name)) {"
	end)
	it("emits a named component and reads it back", function()
		local draft = sample()
		local parts = { "local function Scores(UI: Toy.Controls, props: Props): Instance", "\nreturn Scores\n" }
		local named = draft.emits(parts, { name = "Scores" })
		expect(named):toEqual(Design.parse(Design.emit(draft.doc, library), library))
		Support.invalidCall("identifier", Design.emit, draft.doc, library, { name = "not a name" })
	end)
	it("extends a library with game kinds and their prelude", function()
		local tile = kind("Tile", { label = TEXT })
		tile.call = "Chrome.Tile"
		local prelude = { 'local Chrome = require("Chrome")', 'local Toy = require("Toy")' }
		local extended = Design.extend(library, { kinds = { Tile = tile }, prelude = prelude })
		expect({ extended.kinds.Tile.call, #extended.prelude }):toEqual { "Chrome.Tile", 2 }
		expect({ extended.kinds.Label ~= nil, library.kinds.Tile == nil }):toEqual { true, true }
		local draft = Fixture.draft("Tiles", extended, "Stack")
		draft.add("n1", "Tile")
		expect(draft.emits({ 'Chrome.Tile "Tile"' }).root.children[1].kind):toBe "Tile"
		local perCall = "local function Tiles(props: Props): Instance\n\tlocal UI = Toy.controls()"
		local controls = "local UI = Toy.controls()"
		draft.emits({ perCall, 'Chrome.Tile "Tile"' }, { name = "Tiles", controls = controls, localControls = true })
		local duplicate = { kinds = { Label = library.kinds.Label } }
		Support.invalidCall("already has a kind named Label", Design.extend, library, duplicate)
	end)
end)

return nil
