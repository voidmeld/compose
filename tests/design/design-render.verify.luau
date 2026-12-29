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
local idField, nameField, labelField = Toy.idField, Toy.nameField, Toy.labelField
local required, fixedToken = Toy.required, Toy.fixedToken
local plainRows = Fixture.listInput("rows", Toy.rowFields)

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
	draft.rootVariant { input = "presentation", value = "panel", kind = "Panel", props = props, children = children }
end

local function kindRows(target: Design.Library, root: string, options: { string }, always: boolean?): Fixture.Draft
	local kindField: Design.ItemField = { id = "kind", type = "string", options = options }
	return Fixture.draft("Rows", target, root, { Fixture.listInput("rows", { idField, kindField, nameField }, always) })
end

local function variantCase(value: string, kindName: string, children: { Design.Node }?): Design.VariantCase
	local props: Fixture.Values = if kindName == "Label" then { text = { item = "name" } } else {}
	return { value = value, kind = kindName, props = props, children = children or {} }
end

describe("Compose Design documents", function()
	it("preserves ordered row and event arguments, false values and the current row key", function()
		local outputs: { Design.Output } = { { id = "onChange", args = { "boolean", "string", "string" } } }
		local draft = Fixture.draft("Editable", library, "List", { plainRows }, outputs)
		draft.bind("n1", "rows", "id")
		local function action(...: Design.ActionArgument): Design.Value
			return { output = "onChange", arguments = { ... } }
		end
		draft.add("n1", "Button", { onActivate = action({ event = 2 }, { item = "id" }, { event = 1 }) })
		local received, onChange = Toy.collector()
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
	it("retains enum selected row roots and disposes removed alternatives", function()
		local world = Support.world()
		local host, toy = world.host, hostToy(world, true)
		local draft = kindRows(toy, "Stack", { "frame", "notice" })
		draft.add("n1", "Stack")
		draft.bind("n1", "rows", "id")
		draft.rowVariant("n2", "kind", variantCase("notice", "Label"))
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
		draft.rowVariant("n2", "kind", variantCase("notice", "Label"), variantCase("stack", "Stack", nested))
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
		local toy, applied = Toy.taggedToy()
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
		local toy = toyWith { Book = kind("Book", { pages = Toy.VALUE }) }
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
		local rows = Core.cell { Toy.ada }
		sample().render { bindings = { rows = { rows = rows } }, token = fixedToken }
		local source = assert(Fixture.find("List").props.from.rows)
		expect(#source:peek()):toBe(1)
		rows:set { Toy.bo, Toy.ada }
		expect({ #source:peek(), source:peek()[1].name }):toEqual { 2, "Bo" }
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
		local chosen, onChoose = Toy.collector()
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
end)

return nil
