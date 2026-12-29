--!strict

local Support = require "../support"
local Fixture = require "./design-support"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local built, kind, peek = Fixture.built, Fixture.kind, Fixture.peek

local idField: Design.ItemField = { id = "id", type = "string" }
local nameField: Design.ItemField = { id = "name", type = "string" }
local labelField: Design.ItemField = { id = "label", type = "string" }
local rowFields = { idField, nameField }
local ada: Design.Row = { id = "a", name = "Ada" }
local bo: Design.Row = { id = "b", name = "Bo" }
local plainRows = Fixture.listInput("rows", rowFields)
local previewRows = Fixture.listInput("rows", rowFields, nil, { ada, bo })

local CONTENT: Design.Field, FLAG: Design.Field = { type = "content" }, { type = "boolean" }
local TEXT: Design.Field, VALUE: Design.Field = { type = "string" }, { type = "value" }
local tones: Design.Field = { type = "choice", options = { "body", "title" } }

local library = Fixture.library {
	Stack = kind("Stack", { gap = { type = "number", tokens = true }, Visible = FLAG }, "list", { gap = 4 }),
	Label = kind("Label", { text = TEXT, tone = tones }, "none", { text = "Label" }),
	Button = kind("Button", { label = TEXT, onActivate = { type = "event" } }),
	List = kind("List", { itemSize = { type = "number" } }, "template"),
	Flash = kind("Flash", { target = { type = "node" } }),
	Panel = kind("Panel", { title = TEXT }, "slot"),
	Slot = kind("Slot", { content = CONTENT }),
}
library.token = "UI.token"
library.kinds.Panel.slot = "content"
local listKind = library.kinds.List
listKind.template, listKind.source, listKind.key = "render", "from", "key"

local function toyWith(kinds: { [string]: Design.Kind }): Design.Library
	local toy = table.clone(library)
	toy.kinds = table.clone(library.kinds)
	for name, added in kinds do
		toy.kinds[name] = added
	end
	return toy
end

local function withFields(name: string, fields: { [string]: Design.Field }): Design.Kind
	local copy = table.clone(library.kinds[name])
	copy.fields = table.clone(copy.fields)
	for field, added in fields do
		copy.fields[field] = added
	end
	return copy
end

type InputKind = "value" | "readable" | "cell"
local function required(id: string, valueType: Design.InputType, inputKind: InputKind?): Design.Input
	return { id = id, kind = inputKind or "value", type = valueType, required = true }
end

local function withSession(draft: Fixture.Draft, body: (Design.Session) -> ())
	Core.withRootOwner(function()
		body(Design.session(draft.library, draft.doc))
	end)
end

local function sessionIt(name: string, start: () -> Fixture.Draft, body: (Design.Session) -> ())
	it(name, function()
		withSession(start(), body)
	end)
end

local function childIds(node: Design.Node): { string }
	local ids: { string } = {}
	for _, child in node.children do
		table.insert(ids, child.id)
	end
	return ids
end

local function rootOf(session: Design.Session): Design.Node
	return session.document:peek().root
end

local function collector(): ({ { Design.Literal } }, (arguments: { Design.Literal }) -> ())
	local received: { { Design.Literal } } = {}
	return received, function(arguments: { Design.Literal })
		table.insert(received, arguments)
	end
end

local function taggedToy(): (Design.Library, { { string } })
	local toy, applied = toyWith {}, {}
	local function apply(_node: unknown, tags: { string })
		table.insert(applied, tags)
	end
	toy.tags = { call = "UI.tag", apply = apply }
	return toy, applied
end

local function fixedToken(_name: string): Design.Literal
	return 8
end

local hostClasses: { [string]: string } = { Stack = "Frame", Label = "TextLabel" }
local hostProperties: { [string]: string } = { text = "Text", Visible = "Visible" }

local function hostToy(world: Support.World, keyed: boolean?): Design.Library
	local toy = toyWith {}
	toy.keyed = if keyed then "Toy.keyed" else nil
	for name, class in hostClasses do
		toy.kinds[name] = table.clone(library.kinds[name])
		toy.kinds[name].build = function(props: Fixture.Props, children: { unknown }, nodeName: string): unknown
			local properties: Core.Props = {}
			for index, child in children do
				properties[index] = child
			end
			for key, resolved in props do
				local property = hostProperties[key]
				if property then
					properties[property] = resolved.readable or resolved.literal
				end
			end
			return world.create(class)(nodeName)(properties)
		end
	end
	return toy
end

local function mountDraft(
	world: Support.World,
	draft: Fixture.Draft,
	context: Design.RenderContext?
): (() -> (), Core.Node)
	return world.runtime.mount(function(): Core.Node
		return Support.node(Design.render(draft.doc, draft.library, context))
	end, world.root)
end

local function presentation(preview: string?): Design.Input
	local input = required("presentation", "string")
	input.options, input.preview = { "inline", "panel" }, preview
	return input
end

local function panelVariant(draft: Fixture.Draft, title: string, children: { Design.Node }?)
	local props: Fixture.Values = { title = { literal = title } }
	local variant: Design.RootVariant =
		{ input = "presentation", value = "panel", kind = "Panel", props = props, children = children }
	draft.doc = Doc.setRootVariant(draft.doc, library, variant)
end

local function kindRows(target: Design.Library, root: string, options: { string }, always: boolean?): Fixture.Draft
	local kindField: Design.ItemField = { id = "kind", type = "string", options = options }
	return Fixture.draft("Rows", target, root, { Fixture.listInput("rows", { idField, kindField, nameField }, always) })
end

local function rowVariant(draft: Fixture.Draft, ...: Design.VariantCase)
	draft.doc = Doc.setRowVariant(draft.doc, draft.library, "n2", { item = "kind", cases = { ... } })
end

local function variantCase(value: string, kindName: string, children: { Design.Node }?): Design.VariantCase
	local props: Fixture.Values = if kindName == "Label" then { text = { item = "name" } } else {}
	return { value = value, kind = kindName, props = props, children = children or {} }
end

local function sample(): Fixture.Draft
	local draft = Fixture.draft("Scores", library, "Stack", {
		{ id = "title", kind = "readable", type = "string", preview = "High scores" },
		previewRows,
		{ id = "showClose", kind = "value", type = "boolean", preview = true },
	}, { { id = "onClose" } })
	draft.add("n1", "Label", { text = { input = "title" } })
	local list = draft.list("n1", "rows")
	draft.add(list, "Label", { text = { item = "name" } })
	draft.add("n1", "Button", { onActivate = { output = "onClose", args = { "back" } } })
	draft.set("n1", { Visible = { input = "showClose" }, gap = { token = "space.m" } })
	return draft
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
	it("preserves ordered row and event arguments, false values and the current row key", function()
		local outputs: { Design.Output } = { { id = "onChange", args = { "boolean", "string", "string" } } }
		local draft = Fixture.draft("Editable", library, "List", { plainRows }, outputs)
		draft.bind("n1", "rows", "id")
		local function action(...: Design.ActionArgument): Design.Value
			return { output = "onChange", arguments = { ... } }
		end
		draft.add("n1", "Button", { onActivate = action({ event = 2 }, { item = "id" }, { event = 1 }) })
		local received, onChange = collector()
		Core.withRootOwner(function()
			local list = draft.render { outputs = { onChange = onChange } }
			local row = Core.cell<<Design.Row>> { id = "first", name = "Ada" }
			assert(list.props.render.template)(row)
			local callback = assert(built[#built].props.onActivate.callback)
			callback("new", false)
			row:set { id = "second", name = "Bo" }
			callback("edited", true)
			expect(received):toEqual { { false, "first", "new" }, { true, "second", "edited" } }
			Support.invalidCall("Missing action argument 1", callback, "missing")
		end)
		local function refuse(message: string, ...: Design.ActionArgument)
			draft.refuse(message, "n2", "onActivate", action(...))
		end
		refuse("output arity", { event = 1 })
		refuse("positive contiguous", { event = 0 }, { item = "id" }, { event = 1 })
		refuse("conflicting types", { event = 2 }, { item = "id" }, { event = 2 })
		refuse("must match output type", { event = 2 }, { item = "missing" }, { event = 1 })
		refuse("must match output type", { item = "id" }, { event = 1 }, { event = 2 })
		refuse("positive contiguous", { event = 3 }, { item = "id" }, { item = "name" })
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
	it("retains enum selected row roots and disposes removed alternatives", function()
		local world = Support.world()
		local host, toy = world.host, hostToy(world, true)
		local draft = kindRows(toy, "Stack", { "frame", "notice" })
		draft.add("n1", "Stack")
		draft.bind("n1", "rows", "id")
		rowVariant(draft, variantCase("notice", "Label"))
		local rows = Core.cell<<{ Design.Row }>> {
			{ id = "a", kind = "frame", name = "A" },
			{ id = "b", kind = "notice", name = "B" },
		}
		local dispose, root = mountDraft(world, draft, { bindings = { rows = { rows = rows } } })
		local before = host.childrenOf(root)
		expect({ host.kindOf(before[1]), host.kindOf(before[2]) }):toEqual { "Frame", "TextLabel" }
		rows:set { { id = "b", kind = "notice", name = "Updated" } }
		world.settle()
		expect(host.childrenOf(root)):toEqual { before[2] }
		expect({ host.propertyOf(before[2], "Text"), host.isAlive(before[1]) }):toEqual { "Updated", false }
		dispose()
		expect({ host.isAlive(before[2]), host.liveSubscriptions() }):toEqual { false, 0 }
		rows:set {}
		expect(rows:peek()):toEqual {}
		world.runtime:dispose()
	end)
	it("selects independent root trees and builds only the selected content", function()
		local draft = Fixture.draft("Content", library, "Stack", { presentation() })
		draft.add("n1", "Stack")
		draft.add("n2", "Label")
		draft.doc.nextId = 5
		panelVariant(draft, "Separate", { Fixture.node("n4", "Label", "Plain", { text = { literal = "Plain" } }) })

		local inline = draft.render { inputs = { presentation = "inline" } }
		expect({ inline.children[1].kind, #built }):toEqual { "Stack", 3 }
		local panel = draft.render { inputs = { presentation = "panel" } }
		expect({ #built, panel.name }):toEqual { 1, inline.name }
		local plain = Fixture.open(panel.props.content)
		expect({ plain.name, plain.props.text.literal, #built }):toEqual { "Plain", "Plain", 2 }
		local copy = Doc.copy(draft.doc)
		assert(copy.rootVariant).children = {}
		expect(#assert(assert(draft.doc.rootVariant).children)):toBe(1)
	end)
	it("selects row kinds props and trees from a declared enum field", function()
		local draft = kindRows(library, "List", { "button", "notice", "stack" }, true)
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Button", { label = { item = "name" } })
		draft.doc.nextId = 4
		local nested = { Fixture.node("n3", "Label", "Nested") }
		rowVariant(draft, variantCase("notice", "Label"), variantCase("stack", "Stack", nested))
		local list = draft.render()
		local function row(value: string): Fixture.Built
			return Fixture.row(list, { id = value, kind = value, name = "Prepared" })
		end
		local button, notice, stack = row "button", row "notice", row "stack"
		expect({ button.name, notice.name, stack.name }):toEqual { "Button", "Button", "Button" }
		expect({ button.kind, notice.kind, stack.kind }):toEqual { "Button", "Label", "Stack" }
		expect({ peek(button.props.label), peek(notice.props.text) }):toEqual { "Prepared", "Prepared" }
		expect(stack.children[1].name):toBe "Nested"
		for _, rowFunctions in { false, true } do
			draft.faithful { rowFunctions = rowFunctions }
		end
		draft.invalid("text enum", function(copy)
			assert(copy.root.children[1].rowVariant).item = "name"
		end)
		draft.invalid("enum options", function(copy)
			assert(copy.root.children[1].rowVariant).cases[1].value = "unknown"
		end)
	end)
	it("updates prepared input and item tags and releases their watches", function()
		local toy, applied = taggedToy()
		local draft = Fixture.draft("Tags", toy, "List", {
			required("paint", "string", "readable"),
			Fixture.listInput("rows", { idField, { id = "paint", type = "list", luauType = "Tags" } }),
		})
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Label")
		draft.doc = Doc.bindTags(draft.doc, toy, "n1", { input = "paint" })
		draft.doc = Doc.bindTags(draft.doc, toy, "n2", { item = "paint" })
		local owner = Core.createOwner()
		local paint = Core.cell<<Design.Literal?>> "compact"
		local item = Core.cell<<Design.Row>> { id = "a", paint = { "incoming", "accent" } }
		Core.withOwner(owner, function()
			local list = draft.render { bindings = { paint = { readable = paint } } }
			assert(list.props.render.template)(item)
		end)
		expect(applied):toEqual { { "compact" }, { "incoming", "accent" } }
		paint:set "wide"
		item:set { id = "a", paint = { "outgoing" } }
		expect({ applied[3], applied[4] }):toEqual { { "wide" }, { "outgoing" } }
		Core.owner.dispose(owner)
		paint:set "borrowed"
		item:set { id = "a", paint = {} }
		expect({ #applied, paint:peek() }):toEqual { 4, "borrowed" }
		draft.invalid(nil, function(copy)
			copy.root.tagBinding = { item = "paint" }
		end)
	end)
	it("keeps slot factories in layout order and unwinds failed slot builds", function()
		local world = Support.world()
		local host = world.host
		local draft = Fixture.draft("Layout", hostToy(world), "Stack", { required("body", "slot") })
		draft.add("n1", "Stack", nil, "Before")
		draft.doc = Doc.insertSlot(draft.doc, draft.library, "n1", "body")
		draft.add("n1", "Stack", nil, "After")
		local calls, cleanups, fail = 0, 0, false
		local function body(): unknown
			calls += 1
			Core.cleanup(function()
				cleanups += 1
			end)
			local supplied = world.create "Frame" "Supplied" {}
			assert(not fail, "slot failure")
			return supplied
		end
		local dispose, root = mountDraft(world, draft, { slots = { body = body } })
		expect(calls):toBe(1)
		local names: { string } = {}
		for _, child in host.childrenOf(root) do
			table.insert(names, assert(host.nameOf(child)))
		end
		expect(names):toEqual { "Before", "Supplied", "After" }
		dispose()
		expect(cleanups):toBe(1)
		draft.doc.contract.inputs[1].required = nil
		local disposeOptional, optional = mountDraft(world, draft)
		expect({ #host.childrenOf(optional), calls }):toEqual { 2, 1 }
		disposeOptional()
		draft.doc.contract.inputs[1].required = true
		Support.invalidCall("required slot", mountDraft, world, draft)
		expect(host.liveNodes()):toBe(1)
		fail = true
		Support.invalidCall("slot failure", mountDraft, world, draft, { slots = { body = body } })
		expect({ calls, cleanups, host.liveNodes() }):toEqual { 2, 2, 1 }
		world.runtime:dispose()
	end)
	it("reads inputs inside page records beside lazy document content", function()
		local toy = toyWith { Book = kind("Book", { pages = VALUE }) }
		local draft = Fixture.draft("Pages", toy, "Book", { required("title", "string") })
		draft.doc.root.children = { Fixture.node("n2", "Label", "Content") }
		draft.doc.nextId = 3
		local pages: Design.Literal = { { label = { ["$input"] = "title" }, content = { ["$template"] = "n2" } } }
		draft.set("n1", { pages = { literal = pages } })
		local book = draft.render { inputs = { title = "Prepared title" } }
		expect(#built):toBe(1)
		local page = Support.record(Support.record(book.props.pages.value)[1])
		expect({ page.label, type(page.content) }):toEqual { "Prepared title", "function" }
		expect({ Fixture.builtNode(Support.invoke(page.content)).name, #built }):toEqual { "Content", 2 }
		draft.invalid("record input", function(copy)
			copy.root.props.pages = { literal = { { label = { ["$input"] = "unknown" } } } }
		end)
	end)
	it("retains nested keyed row ownership when an outer row replaces its qualified list", function()
		local world = Support.world()
		local host = world.host
		local nested: Design.ItemField =
			{ id = "rows", type = "list", fields = { idField, { id = "visible", type = "boolean" } } }
		local inputs = { Fixture.listInput("pages", { idField, nested }, true) }
		local draft = Fixture.draft("Nested", hostToy(world, true), "Stack", inputs)
		local page = draft.add("n1", "Stack")
		draft.bind("n1", "pages", "id")
		local row = draft.add(page, "Stack")
		draft.bind(page, "pages.rows", "id")
		draft.set(row, { Visible = { item = "visible" } })
		local pages = Core.cell<<{ Design.Row }>> {
			{ id = "page", rows = { { id = "a", visible = true }, { id = "b", visible = false } } },
		}
		local dispose, root = mountDraft(world, draft, { bindings = { pages = { rows = pages } } })
		world.settle()
		local pageNode = host.childrenOf(root)[1]
		local before = host.childrenOf(pageNode)
		expect(#before):toBe(2)
		pages:set { { id = "page", rows = { { id = "b", visible = true } } } }
		world.settle()
		expect(host.childrenOf(root)[1]):toBe(pageNode)
		expect(host.childrenOf(pageNode)):toEqual { before[2] }
		expect({ host.propertyOf(before[2], "Visible"), host.isAlive(before[1]) }):toEqual { true, false }
		pages:set {}
		world.settle()
		expect({ host.isAlive(pageNode), host.isAlive(before[2]) }):toEqual { false, false }
		dispose()
		pages:set { { id = "borrowed", rows = {} } }
		expect({ #pages:peek(), host.liveNodes(), host.liveSubscriptions() }):toEqual { 1, 1, 0 }
		world.runtime:dispose()
	end)
	it("selects static root kinds with one direct name and shared content", function()
		local inputs = { presentation "inline", required("name", "string"), plainRows }
		local draft = Fixture.draft("Details", library, "Stack", inputs)
		draft.nameInput("n1", "name")
		local content = draft.add("n1", "Stack")
		local label = draft.add(content, "Label")
		draft.add(content, "Flash", { target = { node = label } })
		draft.add(draft.list(content, "rows"), "Label")
		panelVariant(draft, "Details")
		local parsed = draft.emits { 'presentation: "inline" | "panel"', "local function rootContent(): Instance" }
		expect(parsed):toEqual(draft.doc)
		draft.faithful { rowFunctions = true }
		local inline = draft.render { inputs = { name = "Direct" } }
		expect({ inline.kind, inline.name, inline.children[1].children[1].kind }):toEqual { "Stack", "Direct", "Label" }
		local panel = draft.render { bindings = { presentation = { value = "panel" } }, inputs = { name = "Direct" } }
		expect({ panel.kind, panel.name, panel.props.title.literal }):toEqual { "Panel", "Direct", "Details" }
		expect(panel.children):toEqual {}
		local shared = Fixture.open(panel.props.content)
		expect(shared.children[1].kind):toBe "Label"
		expect(assert(shared.children[2].props.target.node):peek()):toBe(shared.children[1])
		draft.invalid("static text enum", function(copy)
			copy.contract.inputs[1].kind = "readable"
		end)
		draft.invalid("enum option", function(copy)
			assert(copy.rootVariant).value = "unknown"
		end)
		Support.invalidCall("enum option", draft.render, { inputs = { presentation = "unknown" } })
	end)
	it("passes live rows to template kinds without snapshotting them", function()
		local rows = Core.cell { ada }
		sample().render { bindings = { rows = { rows = rows } }, token = fixedToken }
		local source = assert(Fixture.find("List").props.from.rows)
		expect(#source:peek()):toBe(1)
		rows:set { bo, ada }
		expect({ #source:peek(), source:peek()[1].name }):toEqual { 2, "Bo" }
	end)
	it("round trips host input types and nested row shapes with typed outputs and slots", function()
		local size: Design.ItemField = { id = "size", type = "record", luauType = "Vector2" }
		local children: Design.ItemField = { id = "children", type = "list", fields = { labelField } }
		local draft = sample()
		draft.contract({
			{ id = "title", kind = "readable", type = "string", luauType = "UI.Caption" },
			{ id = "showClose", kind = "value", type = "boolean" },
			{ id = "geometry", kind = "readable", type = "record", luauType = "UDim2" },
			{ id = "overlay", kind = "value", type = "slot" },
			Fixture.listInput("rows", { idField, nameField, size, children }),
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
	it("binds a row's own list and shows row content by an item field", function()
		local toy = toyWith {}
		toy.show = "Toy.show"
		local rows: Design.ItemField = { id = "rows", type = "list", fields = { idField, labelField } }
		local pageFields: { Design.ItemField } = { idField, { id = "sent", type = "boolean" }, rows }
		local entries: Design.Row = { { id = "a", label = "Alpha" }, { id = "b", label = "Beta" } }
		local sentPage: Design.Row = { id = "p1", sent = true, rows = entries }
		local quietPage: Design.Row = { id = "p2", sent = false, rows = entries }
		local inputs = { Fixture.listInput("pages", pageFields, nil, { sentPage, quietPage }) }
		local draft = Fixture.draft("Board", toy, "Stack", inputs)
		local page = draft.add(draft.list("n1", "pages"), "Stack")
		draft.show(draft.add(page, "Label", { text = { literal = "Sent" } }), "sent")
		local inner = draft.list(page, "rows")
		draft.add(inner, "Label", { text = { item = "label" } })
		draft.emits { "use(current).rows", "use(current).sent == true" }
		draft.bind(inner, "pages.rows", "id")
		local parsed = draft.emits { "local row_pages = current", "use(row_pages).rows" }
		expect(parsed):toEqual(draft.doc)
		draft.source { rowFunctions = true }
		Support.invalidCall("unknown input", draft.bind, inner, "other.rows", "id")
		Support.invalidCall("repeat", draft.bind, "n1", "pages.rows", "id")
		local list = draft.render().children[1]
		table.clear(built)
		local sentRow, quietRow = Fixture.row(list, sentPage), Fixture.row(list, quietPage)
		local sent, sentRows, quietRows = sentRow.children[1], sentRow.children[2], quietRow.children[1]
		expect({ sent.kind, sentRows.kind, quietRows.kind, #built }):toEqual { "Label", "List", "List", 5 }
		expect(sent.props.text.literal):toBe "Sent"
		for _, entriesList in { sentRows, quietRows } do
			expect(#assert(entriesList.props.from.rows):peek()):toBe(2)
		end
	end)
	it("renders column cells and row actions for each item of a repeated list", function()
		local tableKind = kind("Table", {
			columns = { type = "value", luauType = "{ Toy.Column<$Item, $Key> }" },
			actions = { type = "value", perRow = true, luauType = "Toy.Actions" },
		}, "template")
		tableKind.source, tableKind.key = "from", "key"
		local alpha: Design.Row = { id = "a", label = "Alpha", score = 3 }
		local fields: { Design.ItemField } = { idField, labelField, { id = "score", type = "number" } }
		local inputs = { Fixture.listInput("rows", fields, nil, { alpha }) }
		local outputs: { Design.Output } = { { id = "onChoose", row = "rows" } }
		local draft = Fixture.draft("Cells", toyWith { Table = tableKind }, "Stack", inputs, outputs)
		local tableId = draft.list("n1", "rows", "Table")
		local cellId = draft.add(tableId, "Label", { text = { item = "label" } })
		local scoreId = draft.add(tableId, "Label", { text = { item = "score" } })
		local columns: Design.Row = {
			{ id = "label", render = { ["$template"] = cellId } },
			{ id = "score", render = { ["$template"] = scoreId } },
		}
		local activate: Design.Row = { ["$output"] = "onChoose", ["$row"] = true }
		local actions: Design.Row = { { id = "choose", label = "Choose", onActivate = activate } }
		draft.set(tableId, { columns = { literal = columns }, actions = { literal = actions } })
		local _, code = draft.emits {
			"props.onChoose(current:peek())",
			"tostring(use(current).score)",
			"Columns: { Toy.Column<RowsItem, string> } = {",
			"onChoose: ((RowsItem) -> ())?",
			"actions = function(current: Toy.Readable<RowsItem>): Toy.Actions",
		}
		local _, itemTypes = string.gsub(code, "type %w+Item = ", "")
		expect(itemTypes):toBe(1)
		local chosen, onChoose = collector()
		draft.render { outputs = { onChoose = onChoose } }
		local made = Fixture.find "Table"
		expect(#made.children):toBe(0)
		local cells = Support.record(made.props.columns.value)
		local function firstOf(cell: unknown): Fixture.Built
			table.clear(built)
			Support.invoke(Support.read(cell, "render"), Core.cell(alpha))
			return built[1]
		end
		expect({ firstOf(cells[1]).kind, peek(firstOf(cells[2]).props.text) }):toEqual { "Label", "3" }
		local rowChoices = Support.record(Support.invoke(made.props.actions.value, Core.cell(alpha)))
		Support.invoke(Support.read(rowChoices[1], "onActivate"))
		expect(chosen[1][1]):toBe(alpha)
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
		local pasted = rootOf(session).children[2]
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
		expect(childIds(draft.doc.root)):toEqual { iconId }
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
	sessionIt("edits through a session that tracks selection, problems and history", sample, function(session)
		session.select "n2"
		expect(session.insert "Label"):toBe(true)
		local inserted = session.selected:peek()
		local _, parent = Doc.find(rootOf(session), inserted)
		expect({ assert(parent).id, session.change("text", { input = "missing" }) }):toEqual { "n1", false }
		expect({ session.problem:peek() ~= nil, session.remove() }):toEqual { true, true }
		expect({ session.selected:peek(), session.canUndo:peek(), session.undo() }):toEqual { "n1", true, true }
		expect(Doc.find(rootOf(session), inserted) ~= nil):toBe(true)
		session.select "n3"
		session.selectRelative "child"
		expect(session.selected:peek()):toBe "n4"
		session.selectRelative "parent"
		session.selectRelative "next"
		expect(session.selected:peek()):toBe "n5"
	end)
	sessionIt("applies several property changes as one undo step", sample, function(session)
		session.select "n1"
		local initial = rootOf(session)
		expect(session.changeMany { gap = { literal = 12 }, Visible = { literal = false } }):toBe(true)
		local props = rootOf(session).props
		expect({ props.gap.literal, props.Visible.literal }):toEqual { 12, false }
		expect({ session.undo(), rootOf(session) == initial }):toEqual { true, true }
		expect({ session.changeMany { missing = { literal = 1 } }, rootOf(session) == initial }):toEqual { false, true }
	end)
end)

type Memory = { store: Design.LinkStore, source: { text: string }, edit: (text: string) -> () }

local function memory(text: string): Memory
	local source = { text = text }
	local listeners: { () -> () } = {}
	return {
		store = {
			read = function(): string
				return source.text
			end,
			write = function(expected: string, generated: string): boolean
				local accepted = source.text == expected
				source.text = if accepted then generated else source.text
				return accepted
			end,
			watch = function(changed: () -> ()): () -> ()
				table.insert(listeners, changed)
				return function()
					table.clear(listeners)
				end
			end,
		},
		source = source,
		edit = function(next: string)
			source.text = next
			for _, listener in listeners do
				listener()
			end
		end,
	}
end

describe("Compose Design insert placement", function()
	it("inserts beside a leaf and after the selected control", function()
		local stack = table.clone(library.kinds.Stack)
		local toy = toyWith { Stack = stack }
		withSession(Fixture.draft("Leaves", toy, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			session.select "n1"
			expect(session.insert "Label"):toBe(true)
			local last = session.selected:peek()
			session.select(inner)
			stack.leaf = true
			expect(session.insert "Button"):toBe(true)
			stack.leaf = nil
			local children = rootOf(session).children
			expect({ #children, children[1].id, children[2].kind, children[3].id }):toEqual { 3, inner, "Button", last }
			expect(#children[1].children):toBe(0)
			session.select(children[2].id)
			expect(session.insert "Label"):toBe(true)
			children = rootOf(session).children
			expect({ #children, children[3].kind }):toEqual { 4, "Label" }
		end)
	end)
end)

describe("Compose Design clipboard and reorder", function()
	it("copies a subtree, pastes it after a control or into a container, and shifts nodes among siblings", function()
		withSession(Fixture.draft("Clip", library, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			expect(session.insert "Label"):toBe(true)
			session.select(inner)
			expect(session.copy()):toBe(true)
			session.select "n1"
			expect(session.paste()):toBe(true)
			local children = rootOf(session).children
			local twin = children[2]
			expect({ #children, twin.kind, #twin.children, twin.id ~= inner }):toEqual { 2, "Stack", 1, true }
			expect(twin.children[1].id ~= children[1].children[1].id):toBe(true)
			expect(session.selected:peek()):toBe(twin.id)
			expect({ session.shift(-1), rootOf(session).children[1].id }):toEqual { true, twin.id }
			expect(session.shift(-1)):toBe(false)
			session.select(rootOf(session).children[1].children[1].id)
			expect({ session.copy(), session.paste(), #rootOf(session).children[1].children }):toEqual { true, true, 2 }
			session.select "n1"
			expect(session.copy()):toBe(false)
		end)
	end)
end)

describe("Compose Design source link", function()
	it("imports linked source and writes visual edits back", function()
		withSession(Fixture.draft("Empty", library, "Stack"), function(session)
			local code = Design.emit(sample().doc, library)
			local file = memory(code)
			local link = Design.link(session, file.store)
			expect({ link.status:peek(), session.document:peek().name }):toEqual { "synchronized", "Scores" }
			expect(file.source.text):toBe(code)
			session.select "n1"
			expect({ session.change("gap", { literal = 12 }), file.source.text ~= code }):toEqual { true, true }
			expect(Design.parse(file.source.text, library).root.props.gap.literal):toBe(12)
			link.dispose()
		end)
	end)
	sessionIt("follows source edits and refuses to overwrite a changed file", sample, function(session)
		local draft = sample()
		local file = memory(Design.emit(draft.doc, library))
		local link = Design.link(session, file.store)
		draft.rename("n1", "Board")
		file.edit(Design.emit(draft.doc, library))
		expect(rootOf(session).name):toBe "Board"
		local external = file.source.text .. "\n"
		file.source.text = external
		session.select "n1"
		session.change("gap", { literal = 3 })
		expect({ link.status:peek(), file.source.text }):toEqual { "conflict", external }
		expect({ session.problem:peek() ~= nil, link.import() }):toEqual { true, true }
		expect(link.status:peek()):toBe "synchronized"
		link.dispose()
	end)
	sessionIt("keeps custom source untouched", sample, function(session)
		local file = memory "return 1"
		local link = Design.link(session, file.store)
		session.select "n1"
		session.change("gap", { literal = 5 })
		expect({ link.status:peek(), file.source.text }):toEqual { "custom", "return 1" }
		link.dispose()
	end)
end)

describe("Compose Design views as code", function()
	local function viewLibrary(kinds: { [string]: Design.Kind }?): Design.Library
		local toy = toyWith(kinds or {})
		toy.show, toy.keyed = "Toy.show", "Toy.keyed"
		return toy
	end
	local function view(): Fixture.Draft
		local draft = Fixture.draft("ChooseGame", viewLibrary(), "Stack", {
			required("name", "string"),
			Fixture.listInput("games", rowFields, nil, { ada, bo }),
			{ id = "offered", kind = "readable", type = "boolean", preview = false },
		}, { { id = "onPick", args = { "string" } } })
		draft.state { { id = "expanded", type = "boolean", initial = true } }
		draft.nameInput("n1", "name")
		local games = draft.add("n1", "Stack")
		local row = draft.add(games, "Label")
		draft.bind(games, "games", "id")
		draft.set(row, { text = { item = "name" } })
		draft.show(draft.add("n1", "Label"), "offered")
		draft.add("n1", "Stack", { Visible = { state = "expanded" } })
		return draft
	end
	it("emits a props-only view with typed contract, state and conditional rows", function()
		local draft = view()
		local parsed, code = draft.emits({
			"local function ChooseGame(props: Types.ChooseGameProps): Instance",
			"local UI = Toy.controls()",
			"UI.Stack(props.name) ",
			"local state = { expanded = Toy.cell(true) }",
			"from = props.games,\n",
			"Toy.show(props.offered, function()\n",
			"Visible = state.expanded",
		}, {
			name = "ChooseGame",
			controls = "local UI = Toy.controls()",
			propsType = "Types.ChooseGameProps",
			prelude = { 'local Types = require("Types")' },
		})
		expect(string.find(code, "export type Props", 1, true)):toBe(nil)
		expect({ parsed.root.name, parsed.root.nameInput }):toEqual { draft.doc.root.name, "name" }
		local shown = "Toy.show(function() return props.offered == true end,"
		local callback = string.gsub(code, "Toy.show%(props.offered,", shown)
		expect(Design.parse(callback, draft.library)):toEqual(parsed)
		expect(assert(parsed.root.children[1].bind).from):toBe "games"
		expect({ parsed.root.children[2].when, parsed.state and parsed.state[1].id }):toEqual { "offered", "expanded" }
	end)
	it("types required inputs, list rows and output arguments in the emitted props", function()
		view().emits {
			"\tname: string,",
			"export type GamesItem = { id: string, name: string }\n",
			"games: Toy.Readable<{ GamesItem }>?",
			"onPick: ((string) -> ())?",
		}
	end)
	it("renders bound rows, conditional nodes, state and input names", function()
		local root = view().render { inputs = { name = "Picker", offered = false } }
		expect({ root.name, #root.children, #root.children[1].children }):toEqual { "Picker", 2, 2 }
		expect(peek(root.children[2].props.Visible)):toBe(true)
	end)
	it("writes Roblox datatype literals as constructors and reads them back", function()
		local toy = viewLibrary {
			Box = kind("Box", {
				Size = { type = "datatype", datatype = "UDim2" },
				AutomaticSize = { type = "datatype", datatype = "Enum.AutomaticSize" },
				TextColor3 = { type = "color", datatype = "Color3" },
			}),
		}
		local draft = Fixture.draft("Sized", toy, "Stack")
		local box = draft.add("n1", "Box", {
			Size = { literal = { 1, 0, 0, 48 } },
			AutomaticSize = { literal = "Y" },
			TextColor3 = { literal = "#986325" },
		})
		draft.emits {
			"Size = UDim2.new(1, 0, 0, 48)",
			"AutomaticSize = Enum.AutomaticSize.Y",
			'TextColor3 = Color3.fromHex "986325"',
		}
		draft.refuse(nil, box, "Size", { literal = { 1, 0 } })
	end)
	it("names row functions, mixes rows with static children and keeps the header used", function()
		local draft = view()
		draft.bind("n2", "games", "id", "n3")
		draft.add("n2", "Label", { text = { literal = "Archived" } })
		local parsed = draft.emits({
			"local _design = ",
			"export type GamesItem = { id: string, name: string }\n",
			"local function LabelRow(current: Toy.Readable<GamesItem>)",
			"key = function(row: GamesItem): string\n",
			"render = LabelRow,",
			'UI.Label "Label" {',
		}, { name = "ChooseGame", rowFunctions = true })
		expect(#parsed.root.children[1].children):toBe(2)
		expect(#draft.render({ inputs = { name = "Picker" } }).children[1].children):toBe(3)
	end)
	it("preserves dynamic row names through inline and named source round trips", function()
		for _, templated in { false, true } do
			local draft = if templated then sample() else view()
			local row = if templated then "n4" else "n3"
			draft.rename(row, "Letter Row!")
			draft.nameFrom(row, "id")
			for _, rowFunctions in { false, true } do
				local _, parsed = draft.source { rowFunctions = rowFunctions }
				local node = parsed.root.children[if templated then 2 else 1].children[1]
				expect({ node.name, node.nameField }):toEqual { "Letter Row!", "id" }
			end
		end
	end)
	it("keeps fallback names for optional inputs", function()
		local draft = view()
		local contract = Doc.copy(draft.doc).contract
		contract.inputs[1].required = nil
		draft.contract(contract.inputs, contract.outputs)
		draft.emits { 'UI.Stack(props.name or "Stack") ' }
	end)
	it("binds outputs inside literal records and accepts declared extra literal kinds", function()
		local toy = viewLibrary {
			Menu = kind("Menu", {
				items = { type = "value", also = { "table" } },
				gap = { type = "choice", options = { "s", "m" }, also = { "number" } },
			}),
		}
		local draft = Fixture.draft("Report", toy, "Stack", {}, { { id = "onReport", args = {} } })
		local items: Design.Literal = { { label = "Report", onSelect = { ["$output"] = "onReport" } } }
		local menu = draft.add("n1", "Menu", { items = { literal = items }, gap = { literal = 12 } })
		draft.emits { "onSelect = function(...)\n", "gap = 12" }
		draft.render { outputs = { onReport = function() end } }
		expect(type(built[1].props.items.value)):toBe "table"
		draft.refuse(nil, menu, "items", { literal = { { ["$output"] = "onMissing" } } })
		draft.refuse(nil, menu, "gap", { literal = true })
	end)
	it("types table literals, creates controls per call and calls cells without parentheses", function()
		local options: Design.Field = { type = "value", also = { "table" }, luauType = "{ Toy.Option<string> }" }
		local draft = Fixture.draft("Settings", viewLibrary { Picker = kind("Picker", { options = options }) }, "Stack")
		local choices: Design.Literal = { { value = "Medium", label = "Standard" } }
		local picker = draft.add("n1", "Picker", { options = { literal = choices } }, "Difficulty")
		draft.state { { id = "detent", type = "string", initial = "hug" } }
		draft.set("n1", { gap = { literal = 4 } })
		draft.set(picker, { options = { literal = choices } })
		local emitted: Design.EmitOptions =
			{ name = "Settings", controls = "local UI = Toy.controls()", localControls = true }
		draft.emits({
			"local function Settings(props: Props): Instance\n\tlocal UI = Toy.controls()\n",
			'local difficultyOptions: { Toy.Option<string> } = { { label = "Standard", value = "Medium" } }',
			"options = difficultyOptions,",
		}, emitted)
		draft.add("n1", "Label", { text = { state = "detent" } })
		expect(Design.emit(draft.doc, draft.library, emitted)):toContain 'local state = { detent = Toy.cell "hug" }'
	end)
	it("keeps static children beside a template row", function()
		local draft = sample()
		draft.bind("n3", "rows", "id", "n4")
		draft.add("n3", "Label", { text = { literal = "No rows yet" } })
		local parsed = draft.emits { 'text = "No rows yet"' }
		expect(#parsed.root.children[2].children):toBe(2)
		draft.render { token = fixedToken }
		expect(#Fixture.find("List").children):toBe(1)
	end)
	it("follows a node chosen by name through state", function()
		local draft = Fixture.draft("Lucky", viewLibrary(), "Stack")
		draft.state { { id = "source", type = "string", initial = "Stage" } }
		local stage = draft.add("n1", "Label", nil, "Stage")
		local rewards = draft.add("n1", "Label", nil, "Rewards")
		local flash = draft.add("n1", "Flash", { target = { nodeFrom = "source", nodes = { stage, rewards } } })
		draft.emits {
			"local named: { [string]: Toy.Readable<Instance?> } = { Rewards = refs.n3, Stage = refs.n2 }",
			"local chosen = named[use(state.source)]",
		}
		local root = draft.render()
		expect(root.children[1].name):toBe "Stage"
		expect(assert(root.children[3].props.target.node):peek()):toBe(root.children[1])
		draft.refuse(nil, flash, "target", { nodeFrom = "missing", nodes = { stage } })
	end)
	it("refuses conditions, names and state the contract cannot back", function()
		local draft = view()
		Support.invalidCall("which is not a true or false input", draft.show, "n4", "name")
		Support.invalidCall("which is not a text value", draft.nameInput, "n1", "games")
		draft.refuse(nil, "n2", "gap", { state = "missing" })
		Support.invalidCall("cannot repeat children", Doc.showWhen, draft.doc, library, "n4", "offered")
	end)
end)

describe("Compose Design selection sets", function()
	local function siblings(): Fixture.Draft
		local draft = Fixture.draft("Selection", library, "Stack")
		for _ = 1, 4 do
			draft.add("n1", "Label")
		end
		return draft
	end
	local function shows(session: Design.Session, doc: Design.Document): boolean
		return session.document:peek() == doc
	end
	local function undone(session: Design.Session, before: Design.Document, selection: { string })
		expect({ session.undo(), shows(session, before) }):toEqual { true, true }
		expect(session.selection:peek()):toEqual(selection)
	end
	sessionIt("toggles, ranges and clears an ordered selection without adding history", siblings, function(session)
		local function selected(...: string)
			expect(session.selection:peek()):toEqual { ... }
		end
		session.select "n2"
		session.select("n4", "toggle")
		selected("n2", "n4")
		session.select("n2", "toggle")
		selected "n4"
		session.select "n2"
		session.select("n5", "range")
		selected("n2", "n3", "n4", "n5")
		session.select("n3", "range")
		selected("n2", "n3")
		session.selectMany { "n5", "missing", "n2", "n2" }
		selected("n2", "n5")
		session.selectMany {}
		selected()
		expect({ session.selected:peek(), session.canUndo:peek() }):toEqual { "", false }
	end)
	it("changes every selected node atomically and restores the selection through undo and redo", function()
		withSession(siblings(), function(session)
			session.selectMany { "n2", "n4" }
			local before = session.document:peek()
			expect(session.change("text", { literal = "Together" })):toBe(true)
			local after = session.document:peek()
			local texts: { Design.Literal? } = {}
			for index = 1, 3 do
				texts[index] = after.root.children[index].props.text.literal
			end
			expect(texts):toEqual { "Together", "Label", "Together" }
			undone(session, before, { "n2", "n4" })
			expect(session.canUndo:peek()):toBe(false)
			expect({ session.redo(), shows(session, after) }):toEqual { true, true }
			session.selectMany { "n2", "n1" }
			expect(session.change("text", { literal = "Refused" })):toBe(false)
			expect(session.document:peek()):toBe(after)
		end)
	end)
	sessionIt("duplicates, copies, pastes and deletes forests in one step per command", siblings, function(session)
		local function count(): number
			return #rootOf(session).children
		end
		session.selectMany { "n2", "n4" }
		local before = session.document:peek()
		expect({ session.duplicate(), count() }):toEqual { true, 6 }
		expect(session.selection:peek()):toEqual { "n6", "n7" }
		undone(session, before, { "n2", "n4" })
		expect({ session.redo(), session.copy() }):toEqual { true, true }
		session.select "n1"
		local copied = session.document:peek()
		expect({ session.paste(), count(), #session.selection:peek() }):toEqual { true, 8, 2 }
		expect({ session.undo(), shows(session, copied), session.redo() }):toEqual { true, true, true }
		local pasted = session.document:peek()
		expect({ session.remove(), count() }):toEqual { true, 6 }
		expect({ session.undo(), shows(session, pasted) }):toEqual { true, true }
		expect({ #session.selection:peek(), session.redo(), count() }):toEqual { 2, true, 6 }
	end)
	sessionIt("moves and reorders selected siblings in document order with atomic refusals", siblings, function(session)
		local function ids(): string
			return table.concat(childIds(rootOf(session)), " ")
		end
		session.selectMany { "n4", "n3" }
		local before = session.document:peek()
		expect({ session.shift(-1), ids() }):toEqual { true, "n3 n4 n2 n5" }
		local moved = session.document:peek()
		expect({ session.undo(), shows(session, before), session.redo() }):toEqual { true, true, true }
		expect({ session.shift(-1), shows(session, moved) }):toEqual { false, true }
		expect({ session.move("n3", "n1", 3), ids() }):toEqual { true, "n2 n5 n3 n4" }
		expect({ session.undo(), shows(session, moved), session.redo() }):toEqual { true, true, true }
		expect({ session.move("n3", "n4"), rootOf(session).children[3].id }):toEqual { false, "n3" }
	end)
	sessionIt("wraps noncontiguous siblings at the first position and unwraps in order", siblings, function(session)
		session.selectMany { "n4", "n2" }
		local before = session.document:peek()
		expect(session.wrap()):toBe(true)
		local wrapped = session.document:peek()
		local container = wrapped.root.children[1]
		expect(container.kind):toBe "Stack"
		expect(childIds(container)):toEqual { "n2", "n4" }
		expect(wrapped.root.children[2].id):toBe "n3"
		expect(session.selection:peek()):toEqual { container.id }
		undone(session, before, { "n2", "n4" })
		expect({ session.redo(), session.unwrap() }):toEqual { true, true }
		expect(session.selection:peek()):toEqual { "n2", "n4" }
		expect(rootOf(session).children[2].id):toBe "n4"
		expect({ session.undo(), shows(session, wrapped), session.redo() }):toEqual { true, true, true }
		Fixture.roundTrip(session.document:peek(), library)
	end)
	it("normalizes overlapping selections and refuses invalid wrap and unwrap without history", function()
		local draft = siblings()
		local container = draft.add("n1", "Stack")
		local child = draft.add(container, "Label")
		withSession(draft, function(session)
			session.selectMany { container, child }
			expect({ session.copy(), session.remove(), session.undo() }):toEqual { true, true, true }
			expect(shows(session, draft.doc)):toBe(true)
			session.selectMany { "n2", child }
			expect({ session.wrap(), shows(session, draft.doc), session.canUndo:peek() }):toEqual { false, true, false }
			session.select "n2"
			expect(session.unwrap()):toBe(false)
			session.select "n1"
			expect({ session.wrap(), session.unwrap(), shows(session, draft.doc) }):toEqual { false, false, true }
		end)
	end)
	it("remaps references across a copied selection and keeps failed group edits out of history", function()
		local draft = siblings()
		local target = draft.add("n1", "Flash", { target = { node = "n2" } })
		withSession(draft, function(session)
			local function remapped()
				local selection = session.selection:peek()
				expect(Fixture.nodeAt(rootOf(session), selection[2]).props.target.node):toBe(selection[1])
			end
			session.selectMany { "n2", target }
			expect(session.duplicate()):toBe(true)
			remapped()
			expect({ session.undo(), shows(session, draft.doc), session.copy() }):toEqual { true, true, true }
			session.select "n1"
			expect(session.paste()):toBe(true)
			remapped()
			expect(session.undo()):toBe(true)
			session.selectMany { "n2", target }
			expect({ session.remove(), session.undo(), shows(session, draft.doc) }):toEqual { true, true, true }
			session.select "n2"
			expect({ session.remove(), shows(session, draft.doc), session.canUndo:peek() }):toEqual { false, true, false }
		end)
	end)
	it("keeps hidden and locked flags in the header across edits, history and source round trips", function()
		withSession(siblings(), function(session)
			local before = session.document:peek()
			expect(session.hide("n3", true)):toBe(true)
			local hidden = session.document:peek()
			expect({ session.lock("n3", true), session.undo() }):toEqual { true, true }
			expect({ shows(session, hidden), session.redo() }):toEqual { true, true }
			session.select "n3"
			expect(session.rename "HiddenLabel"):toBe(true)
			local _, parsed = Fixture.roundTrip(session.document:peek(), library)
			local node = parsed.root.children[2]
			expect({ node.hidden, node.locked }):toEqual { true, true }
			expect({ node.name, node.props.text.literal }):toEqual { "HiddenLabel", "Label" }
			Fixture.render(parsed, library)
			expect(#built):toBe(5)
			local function exclude(candidate: Design.Node): boolean
				return candidate.hidden == true
			end
			Fixture.render(parsed, library, { exclude = exclude })
			expect({ #built, session.undo(), session.undo(), session.undo() }):toEqual { 4, true, true, true }
			expect(session.document:peek()):toBe(before)
		end)
	end)
	it("attaches editor flags to their content fields when source orders templates differently", function()
		local pair = kind("Pair", { left = CONTENT, right = CONTENT }, "list")
		local extended = Design.extend(library, { kinds = { Pair = pair } })
		local draft = Fixture.draft("Slots", extended, "Pair")
		local right = draft.content("n1", "right", "Label")
		local left = draft.content("n1", "left", "Label")
		draft.rename(right, "Right")
		draft.rename(left, "Left")
		withSession(draft, function(session)
			expect({ session.hide(right, true), session.lock(left, true) }):toEqual { true, true }
			local _, parsed = Fixture.roundTrip(session.document:peek(), extended)
			for _, node in parsed.root.children do
				expect(node.hidden == true):toBe(node.name == "Right")
				expect(node.locked == true):toBe(node.name == "Left")
			end
		end)
	end)
end)

return nil
