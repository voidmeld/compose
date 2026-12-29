--!strict

local Core = require "../../src/core"
local Design = require "../../src/design"
local Fixture = require "./design-support"
local Source = require "./source-support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local kind = Fixture.kind
local CORE, TARGET, ROW_FORMS = Source.CORE, Source.TARGET, Source.ROW_FORMS
local CONTENT, EVENT = Source.CONTENT, Source.EVENT
local idField, textField, templateType = Source.idField, Source.textField, Source.templateType
local library, withKinds, withPrelude, withControls =
	Source.library, Source.withKinds, Source.withPrelude, Source.withControls
local input, swap, expectParseThrows = Source.input, Source.swap, Source.expectParseThrows
local tools = Source.tools "design-source-typing"
local writeTmp, runTmp, checkRoundTrip = tools.writeTmp, tools.runTmp, tools.checkRoundTrip

local function optional(declared: Design.Input): Design.Input
	declared.required = nil
	return declared
end

local function presentation(other: string): Design.Input
	return input("presentation", "value", "string", nil, { "inline", other })
end

local function choiceRows(kinds: { string }, ...: Design.ItemField): Design.Input
	local kindField: Design.ItemField = { id = "kind", type = "string", options = kinds }
	return Fixture.listInput("rows", { idField, kindField, textField, ... }, true)
end

local function taggedRows(): Design.Input
	return choiceRows({ "button", "notice", "stack" }, { id = "tags", type = "list", luauType = "Tags" })
end

local noticeRow: Design.VariantCase =
	{ value = "notice", kind = "Notice", props = { text = { item = "text" } }, children = {} }

local function variantLibrary(): Design.Library
	local sheet = kind("Sheet", { header = { type = "value", luauType = "Target" } }, "list")
	local copy = withKinds { Sheet = sheet }
	copy.prelude = {
		CORE,
		TARGET,
		"type ButtonTarget = { name: string, pressed: boolean }",
		"type NoticeTarget = { name: string, text: string }",
		'type Choice = { id: string, kind: "button" | "notice", text: string }',
		"type Controls = {",
		"\tBox: (string) -> ({ [number]: (Target | (() -> Target))? }) -> Target,",
		"\tButton: (string) -> ({ label: Core.Input<string> }) -> ButtonTarget,",
		"\tNotice: (string) -> ({ text: Core.Input<string> }) -> NoticeTarget,",
		"\tSheet: (string) -> ({ [number]: (Target | (() -> Target))?, header: Target? }) -> Target,",
		templateType("Choices", "Choice"),
		"}",
	}
	return copy
end

describe("Design emitted source", function()
	it("types and round trips ordered row actions and executes the emitted callbacks", function()
		local typed = withPrelude {
			CORE,
			"type Row = { id: string }",
			TARGET,
			"type InputProps = { onChange: (string) -> (), onFocus: () -> (), onMixed: (string, boolean) -> () }",
			"type Controls = {",
			"\tInput: (string) -> (InputProps) -> Target,",
			templateType("Rows", "Row"),
			"}",
		}
		typed.kinds.Input = kind("Input", { onChange = EVENT, onFocus = EVENT, onMixed = EVENT })
		local draft = Fixture.draft("Editable", typed, "Rows", { Fixture.listInput("rows", { idField }, true) }, {
			{ id = "onChange", args = { "string", "string" } },
			{ id = "onFocus", args = { "string" } },
			{ id = "onMixed", args = { "boolean", "string", "string" } },
		})
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Input", {
			onChange = { output = "onChange", arguments = { { item = "id" }, { event = 1 } } },
			onFocus = { output = "onFocus", arguments = { { item = "id" } } },
			onMixed = { output = "onMixed", arguments = { { event = 2 }, { item = "id" }, { event = 1 } } },
		})
		writeTmp("typed-row.luau", (checkRoundTrip(draft, nil, "equal")))
		local runner = [[
--!strict
local Core = require "../src/core"
local editable = require "./typed-row"
local calls = {}
local row = Core.cell { id = "stable" }
local input
local function control(receive)
    return function(name)
        return function(props)
            receive(props)
            return { name = name }
        end
    end
end
editable({
    Rows = control(function(props) props.render(row) end),
    Input = control(function(props) input = props end),
}, {
    rows = Core.cell { { id = "stable" } },
    onChange = function(key, text) table.insert(calls, { key, text }) end,
    onFocus = function(key) table.insert(calls, { key }) end,
    onMixed = function(flag, key, text) table.insert(calls, { flag, key, text }) end,
})
assert(input)
input.onChange("new")
input.onFocus()
input.onMixed("changed", false)
row:set { id = "retained" }
input.onChange("again")
assert(calls[1][1] == "stable" and calls[1][2] == "new")
assert(calls[2][1] == "stable" and #calls[2] == 1)
assert(calls[3][1] == false and calls[3][2] == "stable" and calls[3][3] == "changed")
assert(calls[4][1] == "retained" and calls[4][2] == "again")
]]
		runTmp("typed-row-run.luau", runner)
	end)
	it("round trips typed imported components with named slots without expanding their trees", function()
		local nested = Fixture.draft("Reusable", library, "Box", {
			input("name", "value", "string"),
			input("text", "readable", "string"),
			optional(input("body", "value", "slot")),
		})
		nested.doc.root.nameInput = "name"
		nested.add("n1", "Button", { label = { input = "text" } })
		nested.doc = Doc.insertSlot(nested.doc, library, "n1", "body")
		local source = Core.cell((checkRoundTrip(nested, nil, "equal")))
		local prelude = {
			"local function ReusableRow(",
			"\t_ui: Controls,",
			"\tprops: { name: string, text: Core.ReadOnlyValue<string>, body: (() -> Target)? }",
			"): Target",
			"\treturn { name = props.name }",
			"end",
		}
		local reusable = { source = source, call = "ReusableRow", prelude = prelude }
		local imported = Design.imports(library, { Reusable = reusable })
		local textInput = input("text", "readable", "string")
		local assembly = Fixture.draft("Assembly", imported, "Box", { textInput })
		for _, name in { "Left", "Right" } do
			assembly.content(assembly.add("n1", "Reusable", { text = { input = "text" } }, name), "body", "Box")
		end
		local code = checkRoundTrip(assembly, nil, "equal")
		expect(code):toContain "ReusableRow(UI, {"
		expect(string.find(code, "label =", 1, true)):toBeNil()
		local rows = Fixture.draft("Rows", imported, "Choices", { textInput, taggedRows() })
		rows.bind("n1", "rows", "id")
		rows.add("n1", "Reusable", { text = { input = "text" } })
		rows.doc.root.children[1].nameField = "id"
		for _, options in ROW_FORMS do
			checkRoundTrip(rows, options, "equal")
		end
	end)
	it("strictly types one authored node passed directly to a value field", function()
		local draft = Fixture.draft("Navigation", library, "Trailing")
		draft.set(draft.content("n1", "item", "Button"), { label = { literal = "Next" } })
		expect((checkRoundTrip(draft, nil, "equal"))):toContain 'item = UI.Button "Button"'
	end)
	it("strictly types native constructors with prepared static and reactive input components", function()
		local inputs = { input("offset", "value", "number"), input("rise", "readable", "number") }
		local draft = Fixture.draft("Components", library, "Box", inputs)
		local size = Design.datatype.literal { 1, { input = "offset" }, 0, { input = "rise" } }
		draft.set("n1", { Size = { literal = size } })
		local constructor =
			"local UDim2 = { new = function(_xs: number, xo: number, _ys: number, yo: number): Dimension return { x = xo, y = yo } end }"
		checkRoundTrip(draft, { prelude = { constructor } }, "canonical")
	end)
	it("strictly types qualified outer row lists in inline and named row functions", function()
		local nested: Design.ItemField = { id = "rows", type = "list", fields = { idField } }
		local pages = Fixture.listInput("pages", { idField, nested }, true)
		local draft = Fixture.draft("Nested", library, "Pages", { pages })
		draft.bind("n1", "pages", "id")
		draft.add(draft.list(draft.add("n1", "Box"), "pages.rows", "Rows"), "Box")
		for _, options in ROW_FORMS do
			checkRoundTrip(draft, options, "equal", "canonical")
		end
	end)
	it("strictly types both static root wrappers around one shared content function", function()
		local draft = Fixture.draft("Roots", library, "Box", { presentation "panel" })
		draft.add("n1", "Box")
		draft.rootVariant { input = "presentation", value = "panel", kind = "Panel", props = {} }
		checkRoundTrip(draft, nil, "canonical")
	end)
	it("strictly types forward node references and selected node bindings without casts", function()
		local draft = Fixture.draft("References", library, "Box", { input("selected", "readable", "string") })
		local flash, target, selected = draft.add("n1", "Flash"), draft.add("n1", "Box"), draft.add("n1", "Flash")
		draft.set(flash, { target = { node = target } })
		draft.set(selected, { target = { nodeFrom = "selected", nodes = { target } } })
		expect(string.find(checkRoundTrip(draft, nil, "canonical"), "::", 1, true)):toBeNil()
	end)
	it("emits narrowed native anchors with exact identity and formatter stable bytes", function()
		local typed = withControls("NativeControls", {
			"type NativeControls = Controls & {\n\tCallout: (string) -> ({ anchor: Target, onRetire: (() -> ())? }) -> Target,\n}",
		}, {
			Callout = kind("Callout", { anchor = { type = "node", reference = "native" }, onRetire = EVENT }),
		})
		local selected = optional(input("selected", "value", "string"))
		local draft = Fixture.draft("Anchored", typed, "Box", { selected }, { { id = "onRetire", args = {} } })
		local trigger = draft.add("n1", "Button", { label = { literal = "Help" } })
		local callout = draft.add("n1", "Callout", { anchor = { node = trigger }, onRetire = { output = "onRetire" } })
		local code = checkRoundTrip(draft)
		expect(code):toContain(`assert(refs.{trigger}:peek(), "Node reference is not captured")`)
		expect(string.find(code, "::", 1, true)):toBeNil()
		writeTmp("native-anchor.luau", code)
		expectParseThrows(swap(code, '"Node reference is not captured"', '"Missing"'), "assert their capture", typed)
		writeTmp("native-anchor-missing.luau", Design.emit(Doc.move(draft.doc, typed, callout, "n1", 1), typed))
		local runner = [[
--!strict
local anchored = require "./native-anchor"
local missing = require "./native-anchor-missing"
local trigger = { name = "trigger" }
local calls, retired = 0, 0
local controls = {
    Box = function(name) return function() return { name = name } end end,
    Button = function() return function() return trigger end end,
    Callout = function(name)
        return function(props)
            assert(props.anchor == trigger)
            calls += 1
            props.onRetire()
            return { name = name }
        end
    end,
}
anchored(controls, { onRetire = function() retired += 1 end })
assert(calls == 1 and retired == 1)
local ok, problem = pcall(function() missing(controls, {}) end)
assert(not ok and string.find(tostring(problem), "Node reference is not captured", 1, true))
assert(calls == 1)
]]
		runTmp("native-anchor-run.luau", runner)
		draft.refuse("direct node reference", callout, "anchor", { nodeFrom = "selected", nodes = { trigger } })
		local parent = "n1"
		for _ = 1, 10 do
			parent = draft.add(parent, "Box")
		end
		draft.doc = Doc.move(draft.doc, typed, callout, parent)
		checkRoundTrip(draft, nil, "equal")
	end)
	it("emits two typed reference cells with formatter stable bytes", function()
		local typed = withControls("Controls", { "type CapturedTarget = Target" }, {})
		typed.returnType = "CapturedTarget"
		local draft = Fixture.draft("References", typed, "Box")
		for _ = 1, 2 do
			local flash, target = draft.add("n1", "Flash"), draft.add("n1", "Box")
			draft.set(flash, { target = { node = target } })
		end
		checkRoundTrip(draft)
	end)
	it("strictly types distinct root content trees with formatter stable bytes", function()
		local draft = Fixture.draft("Roots", library, "Box", { presentation "panel" })
		draft.add("n1", "Box")
		draft.add("n2", "Box")
		draft.doc.nextId = 5
		local plain = Fixture.node("n4", "Box", "Plain")
		plain.hidden, plain.locked = true, true
		draft.rootVariant { input = "presentation", value = "panel", kind = "Panel", props = {}, children = { plain } }
		checkRoundTrip(draft)
	end)
	it("strictly types enum row roots and bound item tags in inline and named rows", function()
		local draft = Fixture.draft("Rows", library, "Choices", { taggedRows() })
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Button", { label = { item = "text" } })
		draft.doc.root.children[1].nameField = "id"
		draft.doc = Doc.bindTags(draft.doc, library, "n2", { item = "tags" })
		draft.doc.nextId = 4
		local hidden = Fixture.node("n3", "Box", "Content")
		hidden.hidden = true
		draft.rowVariant("n2", "kind", noticeRow, { value = "stack", kind = "Box", props = {}, children = { hidden } })
		for _, tagField in { "tags", "text" } do
			draft.doc = Doc.bindTags(draft.doc, library, "n2", { item = tagField })
			for _, options in ROW_FORMS do
				checkRoundTrip(draft, options)
			end
		end
	end)
	it("annotates a row function whose variants build different kinds so strict analysis accepts it", function()
		local draft = Fixture.draft("Mixed", variantLibrary(), "Choices", { choiceRows { "button", "notice" } })
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Button", { label = { item = "text" } })
		draft.rowVariant("n2", "kind", noticeRow)
		for _, options in ROW_FORMS do
			expect((checkRoundTrip(draft, options))):toContain "RowsItem>): Target\n"
		end
	end)
	it("keeps a template prop on either root when root variants share their content", function()
		local mixed = variantLibrary()
		for _, sheetFirst in { false, true } do
			local draft = Fixture.draft("Shared", mixed, "Sheet", { presentation "sheet" })
			draft.add(draft.add("n1", "Box"), "Notice", { text = { literal = "Body" } })
			local heading = draft.content("n1", "header", "Notice")
			draft.rename(heading, "Heading")
			draft.set(heading, { text = { literal = "Title" } })
			local props: Fixture.Values = {}
			if not sheetFirst then
				local root = draft.doc.root
				props, root.props, root.kind = root.props, {}, "Box"
			end
			local other = if sheetFirst then "Box" else "Sheet"
			draft.rootVariant { input = "presentation", value = "sheet", kind = other, props = props }
			local code, parsed = checkRoundTrip(draft, nil, "equal")
			expect(code):toContain 'header = UI.Notice "Heading"'
			expect(code):toContain "rootContent(),"
			for _, option in { "inline", "sheet" } do
				local rendered = Fixture.render(parsed, mixed, { inputs = { presentation = option } })
				local sheet, header = (option == "sheet") ~= sheetFirst, Fixture.prop(rendered, "header")
				local class = if sheet then "Sheet" else "Box"
				expect({ rendered.kind, #rendered.children, rendered.children[1].kind }):toEqual { class, 1, "Box" }
				local name = if header then Fixture.builtNode(header.value).name else nil
				expect(name):toBe(if sheet then "Heading" else nil)
			end
		end
	end)
	it("strictly types input tags and caller slots at their layout positions", function()
		local inputs = { input("body", "value", "slot"), input("paint", "readable", "string") }
		local draft = Fixture.draft("Slots", library, "Box", inputs)
		draft.add("n1", "Box")
		draft.doc = Doc.insertSlot(draft.doc, library, "n1", "body")
		draft.add("n1", "Box")
		draft.doc = Doc.bindTags(draft.doc, library, "n1", { input = "paint" })
		local body, paint = draft.doc.contract.inputs[1], draft.doc.contract.inputs[2]
		for _, list in { false, true } do
			paint.type = if list then "list" else "string"
			paint.luauType = if list then "Tags" else nil
			for _, required in { true, false } do
				body.required = if required then true else nil
				checkRoundTrip(draft)
			end
		end
	end)
	it("types native slot results independently of the UI root and preserves optional factories", function()
		local typed = withControls("StageControls", {
			"type Model = { parts: number }",
			"type StageControls = Controls & {\n\tStage: (string) -> ({ model: (() -> Model)?, content: () -> Model }) -> Target,\n}",
		}, { Stage = kind("Stage", { model = CONTENT, content = CONTENT }) })
		local model, required =
			optional(input("model", "value", "slot", "Model")), input("content", "value", "slot", "Model")
		local draft = Fixture.draft("Stage", typed, "Box", { model, required })
		draft.add("n1", "Stage", { model = { input = "model" }, content = { input = "content" } })
		local code = checkRoundTrip(draft)
		expect(code):toContain "model: (() -> Model)?"
		expect(code):toContain "content: () -> Model"
		draft.invalid("must be a value", function(copy)
			copy.contract.inputs[1].kind = "readable"
		end)
		draft.invalid(nil, function(copy)
			copy.contract.inputs[1].luauType = "Model | Target"
		end)
	end)
	it("passes a plain list to keyed through a readable body", function()
		local typed = withKinds {}
		typed.keyed = "Core.keyed"
		local items = Fixture.listInput("items", { idField }, true)
		items.kind = "value"
		local draft = Fixture.draft("List", typed, "Box", { items })
		draft.add("n1", "Box")
		draft.bind("n1", "items", "id")
		for _, options in ROW_FORMS do
			expect((checkRoundTrip(draft, options, "equal"))):toContain "from = function()"
		end
	end)
	it("emits one named row for a list inside a page factory", function()
		local items = Fixture.listInput("items", { idField }, true)
		local draft = Fixture.draft("Catalog", library, "Book", { items })
		local page = Fixture.node("n2", "Rows", "Content", nil, { Fixture.node("n3", "Box", "Entry") })
		page.bind = { from = "items", key = "id" }
		draft.doc.root.children = { page }
		draft.doc.nextId = 4
		draft.set("n1", { pages = { literal = { { label = "Entries", content = { ["$template"] = "n2" } } } } })
		local code = checkRoundTrip(draft, { rowFunctions = true }, "equal")
		local _, count = string.gsub(code, "local function EntryRow", "")
		expect(count):toBe(1)
	end)
	it("strictly types input labels beside document owned page factories", function()
		local draft = Fixture.draft("Pages", library, "Book", { input("title", "value", "string") })
		draft.doc.root.children = { Fixture.node("n2", "Box", "Page") }
		draft.doc.nextId = 3
		local page: Design.Literal = { label = { ["$input"] = "title" }, content = { ["$template"] = "n2" } }
		draft.set("n1", { pages = { literal = { page } } })
		checkRoundTrip(draft)
	end)
end)

return nil
