--!strict

local Support = require "../support"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document

type Built = { kind: string, props: { [string]: Design.Resolved }, children: { Built }, name: string }

local built: { Built } = {}

local function builtNode(value: unknown): Built
	for _, record in built do
		if record == value then
			return record
		end
	end
	error("Expected a node made by this fixture", 0)
end

local function findBuilt(kind: string): Built
	local found: Built? = nil
	for _, record in built do
		if record.kind == kind then
			found = record
		end
	end
	return assert(found)
end

local function builder(
	kind: string
): (props: { [string]: Design.Resolved }, children: { unknown }, name: string) -> unknown
	return function(props: { [string]: Design.Resolved }, children: { unknown }, name: string): unknown
		local nodes: { Built } = {}
		for _, child in children do
			table.insert(nodes, builtNode(child))
		end
		local record: Built = { kind = kind, props = props, children = nodes, name = name }
		table.insert(built, record)
		return record
	end
end

local stackDefaults: { [string]: Design.Literal } = { gap = 4 }
local labelDefaults: { [string]: Design.Literal } = { text = "Label" }
local rowFields: { Design.ItemField } = { { id = "id", type = "string" }, { id = "name", type = "string" } }
local ada: Design.Row = { id = "a", name = "Ada" }
local bo: Design.Row = { id = "b", name = "Bo" }
local rowsPreview: Design.Literal = { ada, bo }

local library: Design.Library = {
	name = "Toy",
	parameter = "UI",
	parameterType = "Toy.Controls",
	prelude = { 'local Toy = require("Toy")' },
	returnType = "Instance",
	readable = "Toy.Readable",
	cell = "Toy.Cell",
	newCell = "Toy.cell",
	token = "UI.token",
	kinds = {
		Stack = {
			fields = { gap = { type = "number", tokens = true }, Visible = { type = "boolean" } },
			defaults = stackDefaults,
			children = "list",
			call = "UI.Stack",
			build = builder "Stack",
		},
		Label = {
			fields = { text = { type = "string" }, tone = { type = "choice", options = { "body", "title" } } },
			defaults = labelDefaults,
			children = "none",
			call = "UI.Label",
			build = builder "Label",
		},
		Button = {
			fields = { label = { type = "string" }, onActivate = { type = "event" } },
			children = "none",
			call = "UI.Button",
			build = builder "Button",
		},
		List = {
			fields = { itemSize = { type = "number" } },
			children = "template",
			template = "render",
			source = "from",
			key = "key",
			call = "UI.List",
			build = builder "List",
		},
		Flash = {
			fields = { target = { type = "node" } },
			children = "none",
			call = "UI.Flash",
			build = builder "Flash",
		},
		Panel = {
			fields = { title = { type = "string" } },
			children = "slot",
			slot = "content",
			call = "UI.Panel",
			build = builder "Panel",
		},
		Slot = {
			fields = { content = { type = "content" } },
			children = "none",
			call = "UI.Slot",
			build = builder "Slot",
		},
	},
}

local function findNode(root: Design.Node, id: string): Design.Node
	local found = Doc.find(root, id)
	return assert(found)
end

local function makeDoc(
	name: string,
	lib: Design.Library,
	root: string,
	inputs: { Design.Input }?,
	outputs: { Design.Output }?
): Design.Document
	local doc = Doc.new(name, lib, root)
	if inputs or outputs then
		doc = Doc.setContract(doc, lib, { inputs = inputs or {}, outputs = outputs or {} })
	end
	return doc
end

local function roundTrip(
	doc: Design.Document,
	lib: Design.Library?,
	opts: Design.EmitOptions?
): (string, Design.Document)
	local target = lib or library
	local code = Design.emit(doc, target, opts)
	local parsed = Design.parse(code, target)
	expect(Design.emit(parsed, target, opts)):toBe(code)
	return code, parsed
end

local function hasAll(code: string, parts: { string })
	for _, part in parts do
		expect(code):toContain(part)
	end
end

local function withSession(doc: Design.Document, fn: (Design.Session) -> (), lib: Design.Library?)
	Core.withRootOwner(function()
		fn(Design.session(lib or library, doc))
	end)
end

local function cloneWithKinds(base: Design.Library, kinds: { [string]: Design.Kind }): Design.Library
	local copy = table.clone(base)
	copy.kinds = table.clone(base.kinds)
	for k, v in kinds do
		copy.kinds[k] = v
	end
	return copy
end

local function hostToy(world: Support.World, keyed: boolean?): Design.Library
	local toy = table.clone(library)
	if keyed then
		toy.keyed = "Toy.keyed"
	end
	toy.kinds = table.clone(library.kinds)
	for _, kind in { "Stack", "Label" } do
		toy.kinds[kind] = table.clone(library.kinds[kind])
		toy.kinds[kind].build = function(
			props: { [string]: Design.Resolved },
			children: { unknown },
			name: string
		): unknown
			local properties: Core.Props = {}
			for index, child in children do
				properties[index] = child
			end
			if props.text then
				properties.Text = props.text.readable or props.text.literal
			end
			if props.Visible then
				properties.Visible = props.Visible.readable or props.Visible.literal
			end
			return world.create(if kind == "Stack" then "Frame" else "TextLabel")(name)(properties)
		end
	end
	return toy
end

local function sample(): Design.Document
	local value = makeDoc("Scores", library, "Stack", {
		{ id = "title", kind = "readable", type = "string", preview = "High scores" },
		{ id = "rows", kind = "readable", type = "list", preview = rowsPreview, fields = rowFields },
		{ id = "showClose", kind = "value", type = "boolean", preview = true },
	}, { { id = "onClose" } })
	local title, list, row, close
	value, title = Doc.insert(value, library, "n1", "Label")
	value = Doc.change(value, library, title, "text", { input = "title" })
	value, list = Doc.insert(value, library, "n1", "List")
	value = Doc.bind(value, library, list, { from = "rows", key = "id" })
	value, row = Doc.insert(value, library, list, "Label")
	value = Doc.change(value, library, row, "text", { item = "name" })
	value, close = Doc.insert(value, library, "n1", "Button")
	value = Doc.change(value, library, close, "onActivate", { output = "onClose", args = { "back" } })
	value = Doc.change(value, library, "n1", "Visible", { input = "showClose" })
	return Doc.change(value, library, "n1", "gap", { token = "space.m" })
end

local function refused(callback: () -> ()): boolean
	return not pcall(callback)
end

describe("Compose Design documents", function()
	it("binds an event field to a writable cell input and still refuses other inputs", function()
		local value = makeDoc("Back", library, "Button", {
			{ id = "back", kind = "cell", type = "boolean", required = true },
			{ id = "shown", kind = "readable", type = "boolean", preview = true },
		})
		value = Doc.change(value, library, "n1", "onActivate", { input = "back" })
		local code = roundTrip(value)
		expect(code):toContain "onActivate = props.back"
		expect(refused(function()
			Doc.change(value, library, "n1", "onActivate", { input = "shown" })
		end)):toBe(true)
	end)

	it("preserves ordered row and event arguments, false values and the current row key", function()
		local value = makeDoc("Editable", library, "List", {
			{ id = "rows", kind = "readable", type = "list", fields = rowFields },
		}, { { id = "onChange", args = { "boolean", "string", "string" } } })
		value = Doc.bind(value, library, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, library, "n1", "Button")
		local arguments: { Design.ActionArgument } = { { event = 2 }, { item = "id" }, { event = 1 } }
		value = Doc.change(value, library, "n2", "onActivate", { output = "onChange", arguments = arguments })
		table.clear(built)
		local received: { { Design.Literal } } = {}
		Core.withRootOwner(function()
			Design.render(value, library, {
				outputs = {
					onChange = function(args: { Design.Literal })
						table.insert(received, args)
					end,
				},
			})
			local row = Core.cell<<Design.Row>> { id = "first", name = "Ada" }
			assert(built[#built].props.render.template)(row)
			local callback = assert(built[#built].props.onActivate.callback)
			callback("new", false)
			row:set { id = "second", name = "Bo" }
			callback("edited", true)
			expect(received):toEqual { { false, "first", "new" }, { true, "second", "edited" } }
			expect(function()
				callback "missing"
			end):toThrow "Missing action argument 1"
		end)
		local badArgs: { { args: { Design.ActionArgument }, err: string } } = {
			{ args = { { event = 1 } }, err = "output arity" },
			{ args = { { event = 0 }, { item = "id" }, { event = 1 } }, err = "positive contiguous" },
			{ args = { { event = 2 }, { item = "id" }, { event = 2 } }, err = "conflicting types" },
			{ args = { { event = 2 }, { item = "missing" }, { event = 1 } }, err = "must match output type" },
			{ args = { { item = "id" }, { event = 1 }, { event = 2 } }, err = "must match output type" },
			{ args = { { event = 3 }, { item = "id" }, { item = "name" } }, err = "positive contiguous" },
		}
		for _, case in badArgs do
			expect(function()
				Doc.change(value, library, "n2", "onActivate", { output = "onChange", arguments = case.args })
			end):toThrow(case.err)
		end
	end)

	it("validates imported interfaces and forwards outputs without owning their readable sources", function()
		local value = makeDoc("Action", library, "Button", {
			{ id = "name", kind = "value", type = "string", required = true },
			{ id = "text", kind = "readable", type = "string", required = true },
		}, { { id = "onAction", args = { "number" } } })
		value.root.nameInput = "name"
		value = Doc.change(value, library, "n1", "label", { input = "text" })
		value = Doc.change(value, library, "n1", "onActivate", { output = "onAction", args = { 7 } })
		local source = Core.cell(Design.emit(value, library))
		local imported = Design.imports(library, { Action = { source = source, call = "Action" } })
		local assembly = makeDoc("Assembly", imported, "Action", {
			{ id = "title", kind = "readable", type = "string" },
			{ id = "staticTitle", kind = "value", type = "string" },
		}, { { id = "onChoose", args = { "number" } } })
		expect(function()
			Doc.change(assembly, imported, "n1", "text", { input = "staticTitle" })
		end):toThrow "needs its declared input kind"
		expect(function()
			Doc.change(assembly, imported, "n1", "text", { literal = "Text" })
		end):toThrow "needs a readable or cell input"
		assembly = Doc.change(assembly, imported, "n1", "text", { input = "title" })
		assembly = Doc.change(assembly, imported, "n1", "onAction", { output = "onChoose" })
		local title = Core.cell<<Design.Literal?>> "Hello"
		local received: { Design.Literal } = {}
		local button = builtNode(Design.render(assembly, imported, {
			bindings = { title = { readable = title } },
			outputs = {
				onChoose = function(args: { Design.Literal })
					received = args
				end,
			},
		}))
		expect(button.name):toBe "Action"
		expect(button.props.label.readable):toBe(title)
		assert(button.props.onActivate.callback)()
		expect(received):toEqual { 7 }
		roundTrip(assembly, imported)
		local changed = Doc.copy(value)
		changed.contract.inputs[2].required = nil
		source:set(Design.emit(changed, library))
		expect(function()
			Design.render(assembly, imported)
		end):toThrow "Imported Design contract changed"
		expect(function()
			local missing = Design.emit(Doc.new("Missing", library, "Stack"), library)
			Design.imports(library, { Missing = { source = Core.cell(missing), call = "Missing" } })
		end):toThrow "need a root name input"
		expect(function()
			Design.imports(
				library,
				{ First = { source = source, call = "Same" }, Second = { source = source, call = "Same" } }
			)
		end):toThrow "calls must be distinct"
		title:set "Still borrowed"
		expect(title:peek()):toBe "Still borrowed"
	end)

	it("retains enum selected row roots and disposes removed alternatives", function()
		local world = Support.world()
		local toy = hostToy(world, true)
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "kind", type = "string", options = { "frame", "notice" } },
			{ id = "name", type = "string" },
		}
		local value =
			makeDoc("Rows", toy, "Stack", { { id = "rows", kind = "readable", type = "list", fields = fields } })
		value = Doc.insert(value, toy, "n1", "Stack")
		value = Doc.bind(value, toy, "n1", { from = "rows", key = "id" })
		value = Doc.setRowVariant(value, toy, "n2", {
			item = "kind",
			cases = { { value = "notice", kind = "Label", props = { text = { item = "name" } }, children = {} } },
		})
		local rows = Core.cell<<{ Design.Row }>> {
			{ id = "a", kind = "frame", name = "A" },
			{ id = "b", kind = "notice", name = "B" },
		}
		local dispose, root = world.runtime.mount(function(): Core.Node
			return Support.node(Design.render(value, toy, { bindings = { rows = { rows = rows } } }))
		end, world.root)
		local before = world.host.childrenOf(root)
		expect(world.host.kindOf(before[1])):toBe "Frame"
		expect(world.host.kindOf(before[2])):toBe "TextLabel"
		rows:set { { id = "b", kind = "notice", name = "Updated" } }
		world.settle()
		expect(world.host.childrenOf(root)):toEqual { before[2] }
		expect(world.host.propertyOf(before[2], "Text")):toBe "Updated"
		expect(world.host.isAlive(before[1])):toBe(false)
		dispose()
		expect(world.host.isAlive(before[2])):toBe(false)
		expect(world.host.liveSubscriptions()):toBe(0)
		rows:set {}
		expect(rows:peek()):toEqual {}
		world.runtime:dispose()
	end)

	it("selects independent root trees and builds only the selected content", function()
		local value = makeDoc("Content", library, "Stack", {
			{ id = "presentation", kind = "value", type = "string", required = true, options = { "inline", "panel" } },
		})
		value = Doc.insert(value, library, "n1", "Stack")
		value = Doc.insert(value, library, "n2", "Label")
		value.nextId = 5
		value = Doc.setRootVariant(value, library, {
			input = "presentation",
			value = "panel",
			kind = "Panel",
			props = { title = { literal = "Separate" } },
			children = {
				{ id = "n4", kind = "Label", name = "Plain", props = { text = { literal = "Plain" } }, children = {} },
			},
		})
		table.clear(built)
		local inline = builtNode(Design.render(value, library, { inputs = { presentation = "inline" } }))
		expect(inline.children[1].kind):toBe "Stack"
		expect(#built):toBe(3)
		table.clear(built)
		local panel = builtNode(Design.render(value, library, { inputs = { presentation = "panel" } }))
		expect(#built):toBe(1)
		expect(panel.name):toBe(inline.name)
		local plain = builtNode(assert(panel.props.content.slot)())
		expect(plain.name):toBe "Plain"
		expect(plain.props.text.literal):toBe "Plain"
		expect(#built):toBe(2)
		local copy = Doc.copy(value)
		assert(copy.rootVariant).children = {}
		expect(#assert(assert(value.rootVariant).children)):toBe(1)
	end)

	it("selects row kinds props and trees from a declared enum field", function()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "kind", type = "string", options = { "button", "notice", "stack" } },
			{ id = "name", type = "string" },
		}
		local value = makeDoc("Rows", library, "List", {
			{ id = "rows", kind = "readable", type = "list", fields = fields, required = true },
		})
		value = Doc.bind(value, library, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, library, "n1", "Button")
		value = Doc.change(value, library, "n2", "label", { item = "name" })
		value.nextId = 4
		value = Doc.setRowVariant(value, library, "n2", {
			item = "kind",
			cases = {
				{ value = "notice", kind = "Label", props = { text = { item = "name" } }, children = {} },
				{
					value = "stack",
					kind = "Stack",
					props = {},
					children = { { id = "n3", kind = "Label", name = "Nested", props = {}, children = {} } },
				},
			},
		})
		local list = builtNode(Design.render(value, library))
		local render = assert(list.props.render.template)
		for _, kind in { "button", "notice", "stack" } do
			local row = builtNode(render(Core.cell<<Design.Row>> { id = kind, kind = kind, name = "Prepared" }))
			expect(row.name):toBe "Button"
			if kind == "button" then
				expect(row.kind):toBe "Button"
				expect(assert(row.props.label.readable):peek()):toBe "Prepared"
			elseif kind == "notice" then
				expect(row.kind):toBe "Label"
				expect(assert(row.props.text.readable):peek()):toBe "Prepared"
			else
				expect(row.kind):toBe "Stack"
				expect(row.children[1].name):toBe "Nested"
			end
		end
		for _, rowFunctions in { false, true } do
			local _, parsed = roundTrip(value, library, { rowFunctions = rowFunctions })
			expect(parsed):toEqual(value)
		end
		local invalid = Doc.copy(value)
		assert(invalid.root.children[1].rowVariant).item = "name"
		expect(function()
			Doc.validate(invalid, library)
		end):toThrow "text enum"
		invalid = Doc.copy(value)
		assert(invalid.root.children[1].rowVariant).cases[1].value = "unknown"
		expect(function()
			Doc.validate(invalid, library)
		end):toThrow "enum options"
	end)

	it("updates prepared input and item tags and releases their watches", function()
		local toy = table.clone(library)
		local applied: { { string } } = {}
		toy.tags = {
			call = "UI.tag",
			apply = function(_node: unknown, tags: { string })
				table.insert(applied, tags)
			end,
		}
		local value = makeDoc("Tags", toy, "List", {
			{ id = "paint", kind = "readable", type = "string", required = true },
			{
				id = "rows",
				kind = "readable",
				type = "list",
				fields = { { id = "id", type = "string" }, { id = "paint", type = "list", luauType = "Tags" } },
			},
		})
		value = Doc.bind(value, toy, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, toy, "n1", "Label")
		value = Doc.bindTags(value, toy, "n1", { input = "paint" })
		value = Doc.bindTags(value, toy, "n2", { item = "paint" })
		local owner = Core.createOwner()
		local paint = Core.cell<<Design.Literal?>> "compact"
		local item = Core.cell<<Design.Row>> { id = "a", paint = { "incoming", "accent" } }
		Core.withOwner(owner, function()
			local list = builtNode(Design.render(value, toy, { bindings = { paint = { readable = paint } } }))
			assert(list.props.render.template)(item)
		end)
		expect(applied):toEqual { { "compact" }, { "incoming", "accent" } }
		paint:set "wide"
		item:set { id = "a", paint = { "outgoing" } }
		expect(applied[3]):toEqual { "wide" }
		expect(applied[4]):toEqual { "outgoing" }
		Core.owner.dispose(owner)
		paint:set "borrowed"
		item:set { id = "a", paint = {} }
		expect(#applied):toBe(4)
		expect(paint:peek()):toBe "borrowed"
		local invalid = Doc.copy(value)
		invalid.root.tagBinding = { item = "paint" }
		expect(function()
			Doc.validate(invalid, toy)
		end):toThrow()
	end)

	it("keeps slot factories in layout order and unwinds failed slot builds", function()
		local world = Support.world()
		local toy = hostToy(world)
		local value =
			makeDoc("Layout", toy, "Stack", { { id = "body", kind = "value", type = "slot", required = true } })
		value = Doc.insert(value, toy, "n1", "Stack")
		value = Doc.rename(value, toy, "n2", "Before")
		value = Doc.insertSlot(value, toy, "n1", "body")
		value = Doc.insert(value, toy, "n1", "Stack")
		value = Doc.rename(value, toy, "n4", "After")
		local calls, cleanups, fail = 0, 0, false
		local context: Design.RenderContext = {
			slots = {
				body = function(): unknown
					calls += 1
					Core.cleanup(function()
						cleanups += 1
					end)
					local node = world.create "Frame" "Supplied" {}
					if fail then
						error("slot failure", 0)
					end
					return node
				end,
			},
		}
		local function mountDoc(ctx: Design.RenderContext?): (() -> (), Core.Node)
			return world.runtime.mount(function(): Core.Node
				return Support.node(Design.render(value, toy, ctx))
			end, world.root)
		end
		local dispose, root = mountDoc(context)
		expect(calls):toBe(1)
		local children = world.host.childrenOf(root)
		expect(#children):toBe(3)
		expect(world.host.nameOf(children[1])):toBe "Before"
		expect(world.host.nameOf(children[2])):toBe "Supplied"
		expect(world.host.nameOf(children[3])):toBe "After"
		dispose()
		expect(cleanups):toBe(1)
		value.contract.inputs[1].required = nil
		local disposeOptional, optional = mountDoc()
		expect(#world.host.childrenOf(optional)):toBe(2)
		expect(calls):toBe(1)
		disposeOptional()
		value.contract.inputs[1].required = true
		expect(function()
			mountDoc()
		end):toThrow "required slot"
		expect(world.host.liveNodes()):toBe(1)
		fail = true
		expect(function()
			mountDoc(context)
		end):toThrow "slot failure"
		expect(calls):toBe(2)
		expect(cleanups):toBe(2)
		expect(world.host.liveNodes()):toBe(1)
		world.runtime:dispose()
	end)

	it("reads inputs inside page records beside lazy document content", function()
		local toy = cloneWithKinds(library, {
			Book = {
				fields = { pages = { type = "value" } },
				children = "none",
				call = "UI.Book",
				build = builder "Book",
			},
		})
		local value =
			makeDoc("Pages", toy, "Book", { { id = "title", kind = "value", type = "string", required = true } })
		value.root.children = { { id = "n2", kind = "Label", name = "Content", props = {}, children = {} } }
		value.nextId = 3
		value = Doc.change(
			value,
			toy,
			"n1",
			"pages",
			{ literal = { { label = { ["$input"] = "title" }, content = { ["$template"] = "n2" } } } }
		)
		table.clear(built)
		local book = builtNode(Design.render(value, toy, { inputs = { title = "Prepared title" } }))
		expect(#built):toBe(1)
		local page = Support.record(Support.record(book.props.pages.value)[1])
		expect(page.label):toBe "Prepared title"
		local content = page.content
		assert(type(content) == "function")
		expect(builtNode(Support.invoke(content)).name):toBe "Content"
		expect(#built):toBe(2)
		local invalid = Doc.copy(value)
		invalid.root.props.pages = { literal = { { label = { ["$input"] = "unknown" } } } }
		expect(function()
			Doc.validate(invalid, toy)
		end):toThrow "record input"
	end)

	it("retains nested keyed row ownership when an outer row replaces its qualified list", function()
		local world = Support.world()
		local toy = hostToy(world, true)
		local pageFields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{
				id = "rows",
				type = "list",
				fields = { { id = "id", type = "string" }, { id = "visible", type = "boolean" } },
			},
		}
		local value = makeDoc("Nested", toy, "Stack", {
			{ id = "pages", kind = "readable", type = "list", fields = pageFields, required = true },
		})
		local page, row
		value, page = Doc.insert(value, toy, "n1", "Stack")
		value = Doc.bind(value, toy, "n1", { from = "pages", key = "id" })
		value, row = Doc.insert(value, toy, page, "Stack")
		value = Doc.bind(value, toy, page, { from = "pages.rows", key = "id" })
		value = Doc.change(value, toy, row, "Visible", { item = "visible" })
		local first: Design.Row = { id = "a", visible = true }
		local second: Design.Row = { id = "b", visible = false }
		local pages = Core.cell<<{ Design.Row }>> { { id = "page", rows = { first, second } } }
		local dispose, root = world.runtime.mount(function(): Core.Node
			return Support.node(Design.render(value, toy, { bindings = { pages = { rows = pages } } }))
		end, world.root)
		world.settle()
		local pageNode = world.host.childrenOf(root)[1]
		local before = world.host.childrenOf(pageNode)
		expect(#before):toBe(2)
		local changed: Design.Row = { id = "b", visible = true }
		pages:set { { id = "page", rows = { changed } } }
		world.settle()
		expect(world.host.childrenOf(root)[1]):toBe(pageNode)
		expect(world.host.childrenOf(pageNode)):toEqual { before[2] }
		expect(world.host.propertyOf(before[2], "Visible")):toBe(true)
		expect(world.host.isAlive(before[1])):toBe(false)
		pages:set {}
		world.settle()
		expect(world.host.isAlive(pageNode)):toBe(false)
		expect(world.host.isAlive(before[2])):toBe(false)
		dispose()
		pages:set { { id = "borrowed", rows = {} } }
		expect(#pages:peek()):toBe(1)
		expect(world.host.liveNodes()):toBe(1)
		expect(world.host.liveSubscriptions()):toBe(0)
		world.runtime:dispose()
	end)

	it("selects static root kinds with one direct name and shared content", function()
		local value = makeDoc("Details", library, "Stack", {
			{
				id = "presentation",
				kind = "value",
				type = "string",
				options = { "inline", "panel" },
				required = true,
				preview = "inline",
			},
			{ id = "name", kind = "value", type = "string", required = true },
			{ id = "rows", kind = "readable", type = "list", fields = rowFields },
		})
		value = Doc.nameFromInput(value, library, "n1", "name")
		local content, label, flash, list
		value, content = Doc.insert(value, library, "n1", "Stack")
		value, label = Doc.insert(value, library, content, "Label")
		value, flash = Doc.insert(value, library, content, "Flash")
		value = Doc.change(value, library, flash, "target", { node = label })
		value, list = Doc.insert(value, library, content, "List")
		value = Doc.bind(value, library, list, { from = "rows", key = "id" })
		value = Doc.insert(value, library, list, "Label")
		value = Doc.setRootVariant(value, library, {
			input = "presentation",
			value = "panel",
			kind = "Panel",
			props = { title = { literal = "Details" } },
		})
		local code, parsed = roundTrip(value)
		hasAll(code, { 'presentation: "inline" | "panel"', "local function rootContent(): Instance" })
		expect(parsed):toEqual(value)
		local _, parsedNamed = roundTrip(value, library, { rowFunctions = true })
		expect(parsedNamed):toEqual(value)
		local inline = builtNode(Design.render(value, library, { inputs = { name = "Direct" } }))
		expect(inline.kind):toBe "Stack"
		expect(inline.name):toBe "Direct"
		expect(inline.children[1].children[1].kind):toBe "Label"
		local panel = builtNode(
			Design.render(
				value,
				library,
				{ bindings = { presentation = { value = "panel" } }, inputs = { name = "Direct" } }
			)
		)
		expect(panel.kind):toBe "Panel"
		expect(panel.name):toBe "Direct"
		expect(panel.props.title.literal):toBe "Details"
		expect(panel.children):toEqual {}
		local shared = builtNode(assert(panel.props.content.slot)())
		expect(shared.children[1].kind):toBe "Label"
		expect(assert(shared.children[2].props.target.node):peek()):toBe(shared.children[1])
		local invalid = Doc.copy(value)
		invalid.contract.inputs[1].kind = "readable"
		expect(function()
			Doc.validate(invalid, library)
		end):toThrow "static text enum"
		invalid = Doc.copy(value)
		assert(invalid.rootVariant).value = "unknown"
		expect(function()
			Doc.validate(invalid, library)
		end):toThrow "enum option"
		expect(function()
			Design.render(value, library, { inputs = { presentation = "unknown" } })
		end):toThrow "enum option"
	end)

	it("passes live rows to template kinds without snapshotting them", function()
		local rows = Core.cell { ada }
		table.clear(built)
		Design.render(sample(), library, {
			bindings = { rows = { rows = rows } },
			token = function(_name: string): Design.Literal
				return 8
			end,
		})
		local source = assert(findBuilt("List").props.from.rows)
		expect(#source:peek()):toBe(1)
		rows:set { bo, ada }
		expect(#source:peek()):toBe(2)
		expect(source:peek()[1].name):toBe "Bo"
	end)

	it("round trips host input types and nested row shapes with typed outputs and slots", function()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "name", type = "string" },
			{ id = "size", type = "record", luauType = "Vector2" },
			{ id = "children", type = "list", fields = { { id = "label", type = "string" } } },
		}
		local value = Doc.setContract(sample(), library, {
			inputs = {
				{ id = "title", kind = "readable", type = "string", luauType = "UI.Caption" },
				{ id = "showClose", kind = "value", type = "boolean" },
				{ id = "geometry", kind = "readable", type = "record", luauType = "UDim2" },
				{ id = "overlay", kind = "value", type = "slot" },
				{ id = "rows", kind = "readable", type = "list", fields = fields },
			},
			outputs = { { id = "onClose", args = { "number" } }, { id = "onPick", row = "rows" } },
		})
		local code = roundTrip(value)
		hasAll(code, {
			"title: Toy.Readable<UI.Caption>?",
			"geometry: Toy.Readable<UDim2>?",
			"overlay: (() -> Instance)?",
			"size: Vector2, children: { { label: string } }",
			"onPick: ((RowsItem) -> ())?",
		})
		local bad = Doc.copy(value)
		bad.contract.inputs[1].luauType = "UI..Caption"
		expect(function()
			Doc.validate(bad, library)
		end):toThrow()
	end)

	it("rejects values the kind and contract do not declare", function()
		local value = sample()
		local cases: { { id: string, prop: string, val: Design.Value, fail: boolean } } = {
			{ id = "n2", prop = "text", val = { input = "missing" }, fail = true },
			{ id = "n2", prop = "text", val = { item = "name" }, fail = true },
			{ id = "n2", prop = "tone", val = { literal = "loud" }, fail = true },
			{ id = "n2", prop = "text", val = { token = "space.m" }, fail = true },
			{ id = "n5", prop = "label", val = { output = "onClose" }, fail = true },
			{ id = "n2", prop = "text", val = { literal = "a", input = "title" }, fail = true },
			{ id = "n5", prop = "onActivate", val = { output = "onClose" }, fail = false },
		}
		for _, case in cases do
			expect(refused(function()
				Doc.change(value, library, case.id, case.prop, case.val)
			end)):toBe(case.fail)
		end
	end)

	it("reads back every literal it writes", function()
		local nested: Design.Row = { nested = true }
		local words: Design.Row = { "a", nested }
		local record: Design.Row = { top = 4, ["two words"] = words }
		local components: Design.Row = { 0, 10, 0, -20 }
		local values: { Design.Literal } = { -4.5, 'line\n"quoted"', false, components, record }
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
		local panel = library.kinds.Panel
		local labelProps: { [string]: Design.Literal } = { text = "Seeded" }
		panel.seeds = { { kind = "Label", props = labelProps } }
		local value, id = Doc.insert(Doc.new("Seeds", library, "Stack"), library, "n1", "Panel")
		panel.seeds = nil
		local inserted = findNode(value.root, id)
		expect(#inserted.children):toBe(1)
		expect(inserted.children[1].kind):toBe "Label"
		expect(inserted.children[1].props.text.literal):toBe "Seeded"
	end)

	it("applies a field only when the fields it requires allow it", function()
		local label = library.kinds.Label
		local fields = label.fields
		local titles: { Design.Literal } = { "title" }
		label.fields = table.clone(fields)
		label.fields.emphasis = { type = "boolean", requires = { tone = titles } }
		local value, id = Doc.insert(Doc.new("Needs", library, "Stack"), library, "n1", "Label")
		expect(function()
			Doc.change(value, library, id, "emphasis", { literal = true })
		end):toThrow "emphasis applies only when tone is title"
		value = Doc.change(value, library, id, "tone", { literal = "title" })
		value = Doc.change(value, library, id, "emphasis", { literal = true })
		expect(findNode(value.root, id).props.emphasis.literal):toBe(true)
		value = Doc.change(value, library, id, "tone", { literal = "body" })
		expect(findNode(value.root, id).props.emphasis):toBe(nil)
		label.fields = fields
	end)

	it("tags nodes for style rules and reads the tags back", function()
		local applied: { [unknown]: { string } } = {}
		library.tags = {
			call = "UI.tag",
			apply = function(node: unknown, tags: { string })
				applied[node] = tags
			end,
		}
		local value, id = Doc.insert(Doc.new("Tags", library, "Stack"), library, "n1", "Label")
		value = Doc.tag(value, library, id, { "amigos-stat", "amigos-feature" })
		expect(function()
			Doc.tag(value, library, id, { "not a tag" })
		end):toThrow()
		local code, parsed = roundTrip(value)
		expect(code):toContain "UI.tag("
		expect(table.concat(assert(findNode(parsed.root, id).tags), " ")):toBe "amigos-stat amigos-feature"
		Design.render(parsed, library)
		local tagged = 0
		for _, tags in applied do
			if table.concat(tags, " ") == "amigos-stat amigos-feature" then
				tagged += 1
			end
		end
		expect(tagged):toBe(1)
		library.tags = nil
	end)

	it("moves a bound value with a motion role and reads the role back", function()
		local moved: { string } = {}
		library.motion = {
			call = "UI.follow",
			roles = { "move", "fade" },
			animate = function(
				source: Core.ReadOnlyValue<Design.Literal?>,
				role: string
			): Core.ReadOnlyValue<Design.Literal?>
				table.insert(moved, role)
				return source
			end,
		}
		local value, id = Doc.insert(Doc.new("Moving", library, "Stack"), library, "n1", "Stack")
		value = Doc.setState(value, library, { { id = "spread", type = "number", initial = 8 } })
		value = Doc.change(value, library, id, "gap", { state = "spread", motion = "move" })
		expect(function()
			Doc.change(value, library, id, "gap", { state = "spread", motion = "bounce" })
		end):toThrow "gap moves with unknown motion role bounce"
		expect(function()
			Doc.change(value, library, id, "gap", { literal = 4, motion = "move" })
		end):toThrow "gap moves only when it follows an input, state or item"
		local code, parsed = roundTrip(value)
		expect(code):toContain 'gap = UI.follow(state.spread, "move")'
		local gap = findNode(parsed.root, id).props.gap
		expect(gap.motion):toBe "move"
		expect(gap.state):toBe "spread"
		Design.render(parsed, library)
		expect(table.concat(moved, " ")):toBe "move"
		library.motion = nil
	end)

	it("keeps sequences as design data and plays them from events", function()
		local plays: { string } = {}
		library.sequence = {
			call = "UI.sequence",
			toward = "UI.toward",
			build = function(
				sequence: Design.Sequence,
				states: { [string]: Core.Value<Design.Literal?> },
				outputs: { [string]: () -> () }
			): Design.Player
				return {
					play = function()
						table.insert(plays, sequence.id)
						for _, step in sequence.steps do
							if step.state ~= nil and step.to ~= nil then
								states[step.state]:set(step.to)
							end
							if step.output ~= nil then
								outputs[step.output]()
							end
						end
					end,
				}
			end,
		}
		local value, id =
			Doc.insert(makeDoc("Reveal", library, "Stack", {}, { { id = "onRevealed" } }), library, "n1", "Button")
		local glow: { Design.State } = {
			{ id = "glow", type = "number", initial = 0 },
			{ id = "open", type = "boolean", initial = false },
		}
		value = Doc.setState(value, library, glow)
		expect(function()
			Doc.setSequences(value, library, { { id = "reveal", steps = { { state = "missing", to = 1 } } } })
		end):toThrow "Sequence reveal moves unknown state missing"
		local sequences: { Design.Sequence } = {
			{
				id = "reveal",
				steps = {
					{ duration = "glide", easing = "standard", state = "glow", to = 1 },
					{ delay = "short", state = "open", to = true, output = "onRevealed" },
				},
			},
			{ id = "intro", autoplay = true, steps = { { duration = "glide", state = "glow", to = 0.5 } } },
		}
		value = Doc.setSequences(value, library, sequences)
		value = Doc.change(value, library, id, "onActivate", { play = "reveal" })
		expect(function()
			Doc.change(value, library, id, "label", { play = "reveal" })
		end):toThrow "label cannot play a sequence"
		local code, parsed = roundTrip(value)
		hasAll(code, {
			"onActivate = sequences.reveal.play",
			'{ duration = "glide", easing = "standard", sample = UI.toward(state.glow, 1) },',
			'\t\t\t\t{\n\t\t\t\t\tdelay = "short",\n\t\t\t\t\tonStart = function()\n\t\t\t\t\t\tstate.open:set(true)\n\t\t\t\t\tend,\n\t\t\t\t\tonEnd = props.onRevealed,\n\t\t\t\t},',
			"sequences.intro.play()",
		})
		expect(parsed.sequences):toEqual(sequences)
		expect(parsed.state):toEqual(glow)
		local revealed = 0
		table.clear(built)
		Design.render(parsed, library, {
			outputs = {
				onRevealed = function(_: { Design.Literal })
					revealed += 1
				end,
			},
		})
		expect(table.concat(plays, " ")):toBe "intro"
		assert(findBuilt("Button").props.onActivate.callback, "the Button gets a play callback")()
		expect(table.concat(plays, " ")):toBe "intro reveal"
		expect(revealed):toBe(1)
		library.sequence = nil
	end)

	it("binds a row's own list and shows row content by an item field", function()
		library.show = "Toy.show"
		local pageFields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "sent", type = "boolean" },
			{
				id = "rows",
				type = "list",
				fields = { { id = "id", type = "string" }, { id = "label", type = "string" } },
			},
		}
		local first: Design.Row = { id = "a", label = "Alpha" }
		local second: Design.Row = { id = "b", label = "Beta" }
		local entries: Design.Row = { first, second }
		local sentPage: Design.Row = { id = "p1", sent = true, rows = entries }
		local quietPage: Design.Row = { id = "p2", sent = false, rows = entries }
		local pages: Design.Row = { sentPage, quietPage }
		local value = makeDoc("Board", library, "Stack", {
			{ id = "pages", kind = "readable", type = "list", preview = pages, fields = pageFields },
		})
		local outer, page, sent, inner, entry
		value, outer = Doc.insert(value, library, "n1", "List")
		value = Doc.bind(value, library, outer, { from = "pages", key = "id" })
		value, page = Doc.insert(value, library, outer, "Stack")
		value, sent = Doc.insert(value, library, page, "Label")
		value = Doc.change(value, library, sent, "text", { literal = "Sent" })
		value = Doc.showWhen(value, library, sent, "sent")
		value, inner = Doc.insert(value, library, page, "List")
		value = Doc.bind(value, library, inner, { from = "rows", key = "id" })
		value, entry = Doc.insert(value, library, inner, "Label")
		value = Doc.change(value, library, entry, "text", { item = "label" })
		local code = roundTrip(value)
		hasAll(code, { "use(current).rows", "use(current).sent == true" })
		value = Doc.bind(value, library, inner, { from = "pages.rows", key = "id" })
		local qualCode, qualParsed = roundTrip(value)
		hasAll(qualCode, { "local row_pages = current", "use(row_pages).rows" })
		expect(qualParsed):toEqual(value)
		roundTrip(value, library, { rowFunctions = true })
		local current, innerId: string = value, inner
		expect(function()
			Doc.bind(current, library, innerId, { from = "other.rows", key = "id" })
		end):toThrow "unknown input"
		expect(function()
			Doc.bind(current, library, "n1", { from = "pages.rows", key = "id" })
		end):toThrow "repeat"
		table.clear(built)
		Design.render(value, library)
		local lists: { Built } = {}
		for _, record in built do
			if record.kind == "List" then
				table.insert(lists, record)
			end
		end
		table.clear(built)
		for _, record in lists do
			local renderProp = record.props.render
			local template = if renderProp then renderProp.template else nil
			if template then
				template(Core.cell(sentPage))
				template(Core.cell(quietPage))
			end
		end
		local shown, innerRows = 0, 0
		for _, record in built do
			local textProp = record.props.text
			if record.kind == "Label" and textProp ~= nil and textProp.literal == "Sent" then
				shown += 1
			elseif record.kind == "List" then
				innerRows += #assert(record.props.from.rows):peek()
			end
		end
		expect(shown):toBe(1)
		expect(innerRows):toBe(4)
		library.show = nil
	end)

	it("renders column cells and row actions for each item of a repeated list", function()
		local toy = cloneWithKinds(library, {
			Table = {
				fields = {
					columns = { type = "value", luauType = "{ Toy.Column<$Item, $Key> }" },
					actions = { type = "value", perRow = true, luauType = "Toy.Actions" },
				},
				children = "template",
				source = "from",
				key = "key",
				call = "UI.Table",
				build = builder "Table",
			},
		})
		local alpha: Design.Row = { id = "a", label = "Alpha", score = 3 }
		local preview: Design.Row = { alpha }
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "label", type = "string" },
			{ id = "score", type = "number" },
		}
		local value = makeDoc("Cells", toy, "Stack", {
			{ id = "rows", kind = "readable", type = "list", preview = preview, fields = fields },
		}, { { id = "onChoose", row = "rows" } })
		local tableId, cellId, scoreId
		value, tableId = Doc.insert(value, toy, "n1", "Table")
		value = Doc.bind(value, toy, tableId, { from = "rows", key = "id" })
		value, cellId = Doc.insert(value, toy, tableId, "Label")
		value = Doc.change(value, toy, cellId, "text", { item = "label" })
		value, scoreId = Doc.insert(value, toy, tableId, "Label")
		value = Doc.change(value, toy, scoreId, "text", { item = "score" })
		local columns: Design.Row = {
			{ id = "label", render = { ["$template"] = cellId } },
			{ id = "score", render = { ["$template"] = scoreId } },
		}
		local actions: Design.Row = {
			{ id = "choose", label = "Choose", onActivate = { ["$output"] = "onChoose", ["$row"] = true } },
		}
		value = Doc.change(value, toy, tableId, "columns", { literal = columns })
		value = Doc.change(value, toy, tableId, "actions", { literal = actions })
		local code = roundTrip(value, toy)
		hasAll(code, {
			"props.onChoose(current:peek())",
			"tostring(use(current).score)",
			"Columns: { Toy.Column<RowsItem, string> } = {",
			"onChoose: ((RowsItem) -> ())?",
			"actions = function(current: Toy.Readable<RowsItem>): Toy.Actions",
		})
		local _, itemTypes = string.gsub(code, "type %w+Item = ", "")
		expect(itemTypes):toBe(1)
		local chosen: { Design.Literal } = {}
		table.clear(built)
		Design.render(value, toy, {
			outputs = {
				onChoose = function(args: { Design.Literal })
					table.insert(chosen, args[1])
				end,
			},
		})
		local made = findBuilt "Table"
		expect(#made.children):toBe(0)
		table.clear(built)
		local cells = Support.record(made.props.columns.value)
		Support.invoke(Support.read(cells[1], "render"), Core.cell(alpha))
		expect(built[1].kind):toBe "Label"
		table.clear(built)
		Support.invoke(Support.read(cells[2], "render"), Core.cell(alpha))
		expect(assert(built[1].props.text.readable):peek()):toBe "3"
		local rowChoices = Support.record(Support.invoke(made.props.actions.value, Core.cell(alpha)))
		Support.invoke(Support.read(rowChoices[1], "onActivate"))
		expect(chosen[1]):toBe(alpha)
	end)

	it("builds a value field's authored node once before its receiver and remaps copied children", function()
		local extended = Design.extend(library, {
			kinds = {
				Trailing = {
					fields = { item = { type = "value" } },
					children = "none",
					call = "UI.Trailing",
					build = builder "Trailing",
				},
			},
		})
		local value, receiver = Doc.insert(Doc.new("Navigation", extended, "Stack"), extended, "n1", "Trailing")
		local child
		value, child = Doc.content(value, extended, receiver, "item", "Label")
		expect(function()
			Doc.change(value, extended, receiver, "item", { literal = { ["$template"] = child, extra = true } })
		end):toThrow "marker holds only $template"
		table.clear(built)
		local root = builtNode(Design.render(value, extended))
		expect(#built):toBe(3)
		expect(built[1].kind):toBe "Label"
		expect(#root.children[1].children):toBe(0)
		expect(root.children[1].props.item.value):toBe(built[1])
		roundTrip(value, extended)
		local session = Design.session(extended, value)
		session.select(receiver)
		session.copy()
		session.select "n1"
		session.paste()
		local pasted = session.document:peek().root.children[2]
		expect(pasted.props.item.literal):toEqual { ["$template"] = pasted.children[1].id }
		expect(pasted.children[1].id == child):toBe(false)
		value = Doc.change(value, extended, receiver, "item", nil)
		expect(#findNode(value.root, receiver).children):toBe(0)
	end)

	it("holds a content field's subtree as a child and writes it as a builder", function()
		local button = table.clone(library.kinds.Button)
		button.fields = table.clone(button.fields)
		button.fields.icon = { type = "content" }
		local toy = cloneWithKinds(library, { Button = button })
		local value, buttonId = Doc.insert(Doc.new("Content", toy, "Stack"), toy, "n1", "Button")
		local glyphId
		value, glyphId = Doc.content(value, toy, buttonId, "icon", "Label")
		value = Doc.change(value, toy, glyphId, "text", { literal = "Menu" })
		local code = roundTrip(value, toy)
		expect(code):toContain "icon = function()"
		table.clear(built)
		Design.render(value, toy)
		local icon = findBuilt("Button").props.icon.value
		expect(type(icon)):toBe "function"
		table.clear(built)
		Support.invoke(icon)
		expect(built[1].kind):toBe "Label"
		value = Doc.change(value, toy, buttonId, "icon", nil)
		expect(#findNode(value.root, buttonId).children):toBe(0)
	end)

	it("writes tokens as a table path when the library names a path prefix", function()
		local toy = table.clone(library)
		toy.token = "T."
		local value = Doc.change(Doc.new("Tokens", toy, "Stack"), toy, "n1", "gap", { token = "space.md" })
		local code, parsed = roundTrip(value, toy)
		expect(code):toContain "gap = T.space.md,"
		expect(parsed.root.props.gap.token):toBe "space.md"
	end)

	it("undoes and redoes whole edits", function()
		local first = sample()
		local history = Design.history(first)
		history.commit(Doc.remove(first, library, "n2"))
		expect(#history.current().root.children):toBe(2)
		expect(history.undo()):toBe(true)
		expect(history.current()):toBe(first)
		expect(history.redo()):toBe(true)
		expect(#history.current().root.children):toBe(2)
		expect(history.redo()):toBe(false)
	end)

	it("isolates nested literals and output arguments across document edits", function()
		local value = sample()
		local nested: Design.Row = { 1, false }
		value = Doc.change(value, library, "n5", "onActivate", { output = "onClose", args = { nested } })
		local changed = Doc.change(value, library, "n1", "gap", { literal = 8 })
		local original = assert(value.root.children[3].props.onActivate.args)[1]
		local copied = assert(changed.root.children[3].props.onActivate.args)[1]
		assert(type(original) == "table" and type(copied) == "table")
		copied[1] = 9
		expect(original):toEqual { 1, false }
		expect(nested):toEqual { 1, false }
	end)

	it("emits typed source and reads the same design back", function()
		local value = sample()
		value.contract.inputs[1].required = false
		value.contract.inputs[3].preview = false
		local code, parsed = roundTrip(value)
		hasAll(code, { "export type Props", "title: Toy.Readable<string>?", "return use(current).name\n" })
		expect(parsed.contract.inputs[1].required):toBeNil()
		expect(parsed.contract.inputs[3].preview):toBe(false)
		expect(parsed.root.children[2].bind):toEqual { from = "rows", key = "id" }
		expect(parsed.root.children[3].props.onActivate.output):toBe "onClose"
		expect(parsed.root.children[3].props.onActivate.args):toEqual { "back" }
		expect(parsed.root.props.gap.token):toBe "space.m"
	end)

	it("renders bindings, outputs, tokens and keyed templates", function()
		local closed: { { Design.Literal } } = {}
		table.clear(built)
		Core.withRootOwner(function()
			Design.render(sample(), library, {
				outputs = {
					onClose = function(args: { Design.Literal })
						table.insert(closed, args)
					end,
				},
				token = function(name: string): Design.Literal
					return if name == "space.m" then 12 else 0
				end,
			})
			local byKind: { [string]: Built } = {}
			for _, record in built do
				byKind[record.kind] = byKind[record.kind] or record
			end
			expect(byKind.Stack.props.gap.literal):toBe(12)
			expect(byKind.Stack.props.Visible.literal):toBe(true)
			expect(byKind.Label.props.text.literal):toBe "High scores"
			local rows = byKind.List.props.from
			expect(rows.key):toBe "id"
			expect(#assert(rows.rows):peek()):toBe(2)
			local sampleRow: Design.Row = { id = "c", name = "Cy" }
			assert(byKind.List.props.render.template)(Core.cell(sampleRow))
			expect(assert(built[#built].props.text.readable):peek()):toBe "Cy"
			assert(byKind.Button.props.onActivate.callback)()
			expect(closed):toEqual { { "back" } }
		end)
	end)

	it("switches between prepared slot inputs and authored content without duplicate properties", function()
		local panelKind = table.clone(library.kinds.Panel)
		panelKind.fields = { content = { type = "content" }, icon = { type = "content" } }
		local extended = cloneWithKinds(library, { Panel = panelKind })
		local value = makeDoc("Prepared", extended, "Panel", {
			{ id = "body", kind = "value", type = "slot", required = true },
		})
		value = Doc.insert(value, extended, "n1", "Label")
		local iconId
		value, iconId = Doc.content(value, extended, "n1", "icon", "Label")
		value = Doc.change(value, extended, "n1", "content", { input = "body" })
		expect(#value.root.children):toBe(1)
		expect(value.root.children[1].id):toBe(iconId)
		local calls = 0
		local panel = builtNode(Design.render(value, extended, {
			slots = {
				body = function(): unknown
					calls += 1
					return "Prepared"
				end,
			},
		}))
		expect(calls):toBe(0)
		expect(assert(panel.props.content.slot)()):toBe "Prepared"
		expect(calls):toBe(1)
		expect(roundTrip(value, extended)):toContain "content = props.body"
		value = Doc.change(value, extended, "n1", "icon", nil)
		value = Doc.insert(value, extended, "n1", "Label")
		expect(value.root.props.content):toBe(nil)
		roundTrip(value, extended)
		value = Doc.content(value, extended, "n1", "content", "Label")
		expect(#value.root.children):toBe(1)
		roundTrip(value, extended)
	end)

	it("builds slot content only when the slot is called and reads it back from source", function()
		local value, body = Doc.insert(Doc.new("Panel", library, "Panel"), library, "n1", "Label")
		value = Doc.change(value, library, body, "text", { literal = "Inside" })
		expect(function()
			Doc.insert(value, library, "n1", "Label")
		end):toThrow()
		table.clear(built)
		local panel = builtNode(Design.render(value, library))
		expect(#built):toBe(1)
		expect(#panel.children):toBe(0)
		local inside = builtNode(assert(panel.props.content.slot)())
		expect(inside.kind):toBe "Label"
		expect(inside.props.text.literal):toBe "Inside"
		local code = Design.emit(value, library)
		expect(code):toContain 'content = function()\n\t\t\treturn UI.Label "Label" {'
		local parsed = Design.parse(code, library)
		expect(parsed.root.children[1].kind):toBe "Label"
		expect(parsed.root.children[1].props.text.literal):toBe "Inside"
	end)

	it("passes item fields as output arguments from a row template", function()
		local value = makeDoc("Pick", library, "Stack", {
			{ id = "rows", kind = "readable", type = "list", preview = rowsPreview, fields = rowFields },
		}, { { id = "onPick" } })
		local list, row
		value, list = Doc.insert(value, library, "n1", "List")
		value = Doc.bind(value, library, list, { from = "rows", key = "id" })
		value, row = Doc.insert(value, library, list, "Button")
		value = Doc.change(value, library, row, "onActivate", { output = "onPick", fields = { "id" } })
		local picker: string, current = row, value
		expect(function()
			Doc.change(current, library, picker, "onActivate", { output = "onPick", fields = { "missing" } })
		end):toThrow "unknown item field missing"
		local picked: { Design.Literal } = {}
		table.clear(built)
		Design.render(value, library, {
			outputs = {
				onPick = function(args: { Design.Literal })
					table.insert(picked, args[1])
				end,
			},
		})
		local button = builtNode(assert(findBuilt("List").props.render.template)(Core.cell(bo)))
		assert(button.props.onActivate.callback)()
		expect(picked):toEqual { "b" }
		local code = Design.emit(value, library)
		expect(code):toContain "props.onPick(current:peek().id)"
		expect(Design.parse(code, library)):toEqual(value)
	end)

	it("references another node by id through render and source", function()
		local value = Doc.new("Pulse", library, "Stack")
		local label, flash
		value, label = Doc.insert(value, library, "n1", "Label")
		value, flash = Doc.insert(value, library, "n1", "Flash")
		value = Doc.change(value, library, flash, "target", { node = label })
		local current, flashId: string = value, flash
		expect(function()
			Doc.change(current, library, flashId, "target", { node = "n99" })
		end):toThrow "references unknown node n99"
		expect(function()
			Doc.change(current, library, flashId, "target", { literal = "n2" })
		end):toThrow "references another node"
		table.clear(built)
		Design.render(value, library)
		expect(assert(findBuilt("Flash").props.target.node):peek()):toBe(findBuilt "Label")
		local code = Design.emit(value, library)
		hasAll(code, {
			"local refs: { [string]: Toy.Cell<Instance?> } = { " .. label .. " = Toy.cell<<Instance?>>(nil) }",
			"local function capture(id: string, node: Instance): Instance",
			`capture(\n\t\t\t"{label}",\n\t\t\tUI.Label "Label"`,
			`assert(use(refs.{label}), "Node reference is not captured")`,
		})
		expect(Design.parse(code, library)):toEqual(value)
	end)

	it("reads forward captures after construction and rejects uncaptured node references", function()
		local value = Doc.new("Forward", library, "Stack")
		local flash, label
		value, flash = Doc.insert(value, library, "n1", "Flash")
		value, label = Doc.insert(value, library, "n1", "Label")
		value = Doc.change(value, library, flash, "target", { node = label })
		local root = builtNode(Design.render(value, library))
		expect(assert(root.children[1].props.target.node):peek()):toBe(root.children[2])
		local missing = builtNode(Design.render(value, library, {
			exclude = function(node: Design.Node): boolean
				return node.id == label
			end,
		}))
		expect(function()
			assert(missing.children[1].props.target.node):peek()
		end):toThrow "Node reference is not captured"
		value = Doc.setContract(value, library, {
			inputs = { { id = "selected", kind = "value", type = "string", required = true } },
			outputs = {},
		})
		value = Doc.change(value, library, flash, "target", { nodeFrom = "selected", nodes = { label } })
		local unknown = builtNode(Design.render(value, library, { inputs = { selected = "Missing" } }))
		expect(function()
			assert(unknown.children[1].props.target.node):peek()
		end):toThrow "Node reference is not captured"
	end)

	it("names built nodes and names template rows from an item field", function()
		local value = makeDoc("Roster", library, "Stack", {
			{ id = "rows", kind = "readable", type = "list", preview = rowsPreview, fields = rowFields },
		})
		local list, row
		value, list = Doc.insert(value, library, "n1", "List")
		value = Doc.bind(value, library, list, { from = "rows", key = "id" })
		value, row = Doc.insert(value, library, list, "Label")
		value = Doc.nameFrom(value, library, row, "name")
		local named: string, current = row, value
		expect(function()
			Doc.nameFrom(current, library, named, "missing")
		end):toThrow "unknown item field missing"
		expect(function()
			Doc.nameFrom(current, library, "n1", "name")
		end):toThrow "outside a collection template"
		table.clear(built)
		local root = builtNode(Design.render(value, library))
		expect(root.name):toBe(value.root.name)
		expect(builtNode(assert(findBuilt("List").props.render.template)(Core.cell(bo))).name):toBe "Bo"
		local code = Design.emit(value, library)
		expect(code):toContain "UI.Label(tostring(current:peek().name)) {"
		expect(Design.parse(code, library)):toEqual(value)
	end)

	it("emits a named component and reads it back", function()
		local value = sample()
		local code = Design.emit(value, library, { name = "Scores" })
		hasAll(code, { "local function Scores(UI: Toy.Controls, props: Props): Instance", "\nreturn Scores\n" })
		expect(Design.parse(code, library)):toEqual(Design.parse(Design.emit(value, library), library))
		expect(function()
			Design.emit(value, library, { name = "not a name" })
		end):toThrow "identifier"
	end)

	it("extends a library with game kinds and their prelude", function()
		local extended = Design.extend(library, {
			kinds = {
				Tile = {
					fields = { label = { type = "string" } },
					children = "none",
					call = "Chrome.Tile",
					build = builder "Tile",
				},
			},
			prelude = { 'local Chrome = require("Chrome")', 'local Toy = require("Toy")' },
		})
		expect(extended.kinds.Tile.call):toBe "Chrome.Tile"
		expect(extended.kinds.Label ~= nil):toBe(true)
		expect(library.kinds.Tile):toBe(nil)
		expect(#extended.prelude):toBe(2)
		local value = Doc.insert(Doc.new("Tiles", extended, "Stack"), extended, "n1", "Tile")
		local code = Design.emit(value, extended)
		expect(code):toContain 'Chrome.Tile "Tile"'
		expect(Design.parse(code, extended).root.children[1].kind):toBe "Tile"
		local perCall: Design.EmitOptions =
			{ name = "Tiles", controls = "local UI = Toy.controls()", localControls = true }
		local scoped = roundTrip(value, extended, perCall)
		hasAll(
			scoped,
			{ "local function Tiles(props: Props): Instance\n\tlocal UI = Toy.controls()", 'Chrome.Tile "Tile"' }
		)
		expect(function()
			Design.extend(library, { kinds = { Label = library.kinds.Label } })
		end):toThrow "already has a kind named Label"
	end)

	it("edits through a session that tracks selection, problems and history", function()
		withSession(sample(), function(session)
			session.select "n2"
			expect(session.insert "Label"):toBe(true)
			local inserted = session.selected:peek()
			local _, parent = Doc.find(session.document:peek().root, inserted)
			expect(assert(parent).id):toBe "n1"
			expect(session.change("text", { input = "missing" })):toBe(false)
			expect(session.problem:peek() ~= nil):toBe(true)
			expect(session.remove()):toBe(true)
			expect(session.selected:peek()):toBe "n1"
			expect(session.canUndo:peek()):toBe(true)
			expect(session.undo()):toBe(true)
			expect(Doc.find(session.document:peek().root, inserted) ~= nil):toBe(true)
			session.select "n3"
			session.selectRelative "child"
			expect(session.selected:peek()):toBe "n4"
			session.selectRelative "parent"
			session.selectRelative "next"
			expect(session.selected:peek()):toBe "n5"
		end)
	end)

	it("applies several property changes as one undo step", function()
		withSession(sample(), function(session)
			session.select "n1"
			local initial = session.document:peek().root
			expect(session.changeMany { gap = { literal = 12 }, Visible = { literal = false } }):toBe(true)
			local root = session.document:peek().root
			expect(root.props.gap.literal):toBe(12)
			expect(root.props.Visible.literal):toBe(false)
			expect(session.undo()):toBe(true)
			local restored = session.document:peek().root
			expect(restored == initial):toBe(true)
			expect(session.changeMany { missing = { literal = 1 } }):toBe(false)
			expect(session.document:peek().root == restored):toBe(true)
		end)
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
				if source.text ~= expected then
					return false
				end
				source.text = generated
				return true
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
		withSession(Doc.new("Leaves", library, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			session.select "n1"
			expect(session.insert "Label"):toBe(true)
			local last = session.selected:peek()
			session.select(inner)
			library.kinds.Stack.leaf = true
			expect(session.insert "Button"):toBe(true)
			library.kinds.Stack.leaf = nil
			local root = session.document:peek().root
			expect(#root.children):toBe(3)
			expect(root.children[1].id):toBe(inner)
			expect(root.children[2].kind):toBe "Button"
			expect(root.children[3].id):toBe(last)
			expect(#root.children[1].children):toBe(0)
			session.select(root.children[2].id)
			expect(session.insert "Label"):toBe(true)
			expect(session.document:peek().root.children[3].kind):toBe "Label"
			expect(#session.document:peek().root.children):toBe(4)
		end)
	end)
end)

describe("Compose Design clipboard and reorder", function()
	it("copies a subtree, pastes it after a control or into a container, and shifts nodes among siblings", function()
		withSession(Doc.new("Clip", library, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			expect(session.insert "Label"):toBe(true)
			session.select(inner)
			expect(session.copy()):toBe(true)
			session.select "n1"
			expect(session.paste()):toBe(true)
			local root = session.document:peek().root
			expect(#root.children):toBe(2)
			expect(root.children[2].kind):toBe "Stack"
			expect(#root.children[2].children):toBe(1)
			expect(root.children[2].id ~= inner):toBe(true)
			expect(root.children[2].children[1].id ~= root.children[1].children[1].id):toBe(true)
			local pasted = session.selected:peek()
			expect(pasted):toBe(root.children[2].id)
			expect(session.shift(-1)):toBe(true)
			root = session.document:peek().root
			expect(root.children[1].id):toBe(pasted)
			expect(session.shift(-1)):toBe(false)
			session.select(root.children[1].children[1].id)
			expect(session.copy()):toBe(true)
			expect(session.paste()):toBe(true)
			expect(#session.document:peek().root.children[1].children):toBe(2)
			session.select "n1"
			expect(session.copy()):toBe(false)
		end)
	end)
end)

describe("Compose Design source link", function()
	it("imports linked source and writes visual edits back", function()
		withSession(Doc.new("Empty", library, "Stack"), function(session)
			local code = Design.emit(sample(), library)
			local file = memory(code)
			local link = Design.link(session, file.store)
			expect(link.status:peek()):toBe "synchronized"
			expect(session.document:peek().name):toBe "Scores"
			expect(file.source.text):toBe(code)
			session.select "n1"
			expect(session.change("gap", { literal = 12 })):toBe(true)
			expect(file.source.text ~= code):toBe(true)
			expect(Design.parse(file.source.text, library).root.props.gap.literal):toBe(12)
			link.dispose()
		end)
	end)

	it("follows source edits and refuses to overwrite a changed file", function()
		withSession(sample(), function(session)
			local file = memory(Design.emit(sample(), library))
			local link = Design.link(session, file.store)
			file.edit(Design.emit(Doc.rename(sample(), library, "n1", "Board"), library))
			expect(session.document:peek().root.name):toBe "Board"
			local external = file.source.text
			file.source.text = external .. "\n"
			session.select "n1"
			session.change("gap", { literal = 3 })
			expect(link.status:peek()):toBe "conflict"
			expect(file.source.text):toBe(external .. "\n")
			expect(session.problem:peek() ~= nil):toBe(true)
			expect(link.import()):toBe(true)
			expect(link.status:peek()):toBe "synchronized"
			link.dispose()
		end)
	end)

	it("keeps custom source untouched", function()
		withSession(sample(), function(session)
			local file = memory "return 1"
			local link = Design.link(session, file.store)
			session.select "n1"
			session.change("gap", { literal = 5 })
			expect(link.status:peek()):toBe "custom"
			expect(file.source.text):toBe "return 1"
			link.dispose()
		end)
	end)
end)

local function outputCall(name: string): Design.Literal
	local record: { [string | number]: Design.Literal } = {}
	record["$output"] = name
	return record
end

describe("Compose Design views as code", function()
	local function viewLibrary(extraKinds: { [string]: Design.Kind }?): Design.Library
		local copied = if extraKinds then cloneWithKinds(library, extraKinds) else table.clone(library)
		copied.show = "Toy.show"
		copied.keyed = "Toy.keyed"
		return copied
	end

	local function view(): (Design.Document, Design.Library)
		local toy = viewLibrary()
		local value = makeDoc("ChooseGame", toy, "Stack", {
			{ id = "name", kind = "value", type = "string", required = true },
			{ id = "games", kind = "readable", type = "list", fields = rowFields, preview = rowsPreview },
			{ id = "offered", kind = "readable", type = "boolean", preview = false },
		}, { { id = "onPick", args = { "string" } } })
		value = Doc.setState(value, toy, { { id = "expanded", type = "boolean", initial = true } })
		value = Doc.nameFromInput(value, toy, "n1", "name")
		local games, row, offer, toggle
		value, games = Doc.insert(value, toy, "n1", "Stack")
		value, row = Doc.insert(value, toy, games, "Label")
		value = Doc.bind(value, toy, games, { from = "games", key = "id" })
		value = Doc.change(value, toy, row, "text", { item = "name" })
		value, offer = Doc.insert(value, toy, "n1", "Label")
		value = Doc.showWhen(value, toy, offer, "offered")
		value, toggle = Doc.insert(value, toy, "n1", "Stack")
		return Doc.change(value, toy, toggle, "Visible", { state = "expanded" }), toy
	end

	it("emits a props-only view with typed contract, state and conditional rows", function()
		local value, toy = view()
		local opts: Design.EmitOptions = {
			name = "ChooseGame",
			controls = "local UI = Toy.controls()",
			propsType = "Types.ChooseGameProps",
			prelude = { 'local Types = require("Types")' },
		}
		local code, parsed = roundTrip(value, toy, opts)
		hasAll(code, {
			"local function ChooseGame(props: Types.ChooseGameProps): Instance",
			"local UI = Toy.controls()",
			"UI.Stack(props.name) ",
			"local state = { expanded = Toy.cell(true) }",
			"from = props.games,\n",
			"Toy.show(props.offered, function()\n",
			"Visible = state.expanded",
		})
		expect(string.find(code, "export type Props", 1, true)):toBe(nil)
		expect(parsed.root.name):toBe(value.root.name)
		expect(parsed.root.nameInput):toBe "name"
		local callback =
			string.gsub(code, "Toy.show%(props.offered,", "Toy.show(function() return props.offered == true end,")
		expect(Design.parse(callback, toy)):toEqual(parsed)
		expect(assert(parsed.root.children[1].bind).from):toBe "games"
		expect(parsed.root.children[2].when):toBe "offered"
		expect(parsed.state and parsed.state[1].id):toBe "expanded"
	end)

	it("types required inputs, list rows and output arguments in the emitted props", function()
		local value, toy = view()
		hasAll(Design.emit(value, toy), {
			"\tname: string,",
			"export type GamesItem = { id: string, name: string }\n",
			"games: Toy.Readable<{ GamesItem }>?",
			"onPick: ((string) -> ())?",
		})
	end)

	it("renders bound rows, conditional nodes, state and input names", function()
		local value, toy = view()
		table.clear(built)
		local root = builtNode(Design.render(value, toy, { inputs = { name = "Picker", offered = false } }))
		expect(root.name):toBe "Picker"
		expect(#root.children):toBe(2)
		expect(#root.children[1].children):toBe(2)
		local visible = root.children[2].props.Visible.readable
		expect(visible ~= nil and visible:peek()):toBe(true)
	end)

	it("writes Roblox datatype literals as constructors and reads them back", function()
		local toy = viewLibrary {
			Box = {
				fields = {
					Size = { type = "datatype", datatype = "UDim2" },
					AutomaticSize = { type = "datatype", datatype = "Enum.AutomaticSize" },
					TextColor3 = { type = "color", datatype = "Color3" },
				},
				children = "none",
				call = "UI.Box",
				build = builder "Box",
			},
		}
		local value, box = Doc.insert(Doc.new("Sized", toy, "Stack"), toy, "n1", "Box")
		local size: Design.Literal = { 1, 0, 0, 48 }
		value = Doc.change(value, toy, box, "Size", { literal = size })
		value = Doc.change(value, toy, box, "AutomaticSize", { literal = "Y" })
		value = Doc.change(value, toy, box, "TextColor3", { literal = "#986325" })
		local code = roundTrip(value, toy)
		hasAll(code, {
			"Size = UDim2.new(1, 0, 0, 48)",
			"AutomaticSize = Enum.AutomaticSize.Y",
			'TextColor3 = Color3.fromHex "986325"',
		})
		local short: Design.Literal = { 1, 0 }
		expect(refused(function()
			Doc.change(value, toy, box, "Size", { literal = short })
		end)):toBe(true)
	end)

	it("names row functions, mixes rows with static children and keeps the header used", function()
		local value, toy = view()
		value = Doc.bind(value, toy, "n2", { from = "games", key = "id", row = "n3" })
		local archived
		value, archived = Doc.insert(value, toy, "n2", "Label")
		value = Doc.change(value, toy, archived, "text", { literal = "Archived" })
		local code, parsed = roundTrip(value, toy, { name = "ChooseGame", rowFunctions = true })
		hasAll(code, {
			"local _design = ",
			"export type GamesItem = { id: string, name: string }\n",
			"local function LabelRow(current: Toy.Readable<GamesItem>)",
			"key = function(row: GamesItem): string\n",
			"render = LabelRow,",
			'UI.Label "Label" {',
		})
		expect(#parsed.root.children[1].children):toBe(2)
		table.clear(built)
		local root = builtNode(Design.render(value, toy, { inputs = { name = "Picker" } }))
		expect(#root.children[1].children):toBe(3)
	end)

	it("preserves dynamic row names through inline and named source round trips", function()
		for _, templated in { false, true } do
			local value, toy = view()
			local row, index = "n3", 1
			if templated then
				value, toy, row, index = sample(), library, "n4", 2
			end
			value = Doc.rename(value, toy, row, "Letter Row!")
			value = Doc.nameFrom(value, toy, row, "id")
			for _, rowFunctions in { false, true } do
				local _, parsed = roundTrip(value, toy, { rowFunctions = rowFunctions })
				expect(parsed.root.children[index].children[1].name):toBe "Letter Row!"
				expect(parsed.root.children[index].children[1].nameField):toBe "id"
			end
		end
	end)

	it("keeps fallback names for optional inputs", function()
		local value, toy = view()
		local contract = Doc.copy(value).contract
		contract.inputs[1].required = nil
		value = Doc.setContract(value, toy, contract)
		expect(roundTrip(value, toy)):toContain 'UI.Stack(props.name or "Stack") '
	end)

	it("binds outputs inside literal records and accepts declared extra literal kinds", function()
		local toy = viewLibrary {
			Menu = {
				fields = {
					items = { type = "value", also = { "table" } },
					gap = { type = "choice", options = { "s", "m" }, also = { "number" } },
				},
				children = "none",
				call = "UI.Menu",
				build = builder "Menu",
			},
		}
		local value, menu =
			Doc.insert(makeDoc("Report", toy, "Stack", {}, { { id = "onReport", args = {} } }), toy, "n1", "Menu")
		local item: { [string | number]: Design.Literal } = { label = "Report", onSelect = outputCall "onReport" }
		local items: Design.Literal = { item }
		value = Doc.change(value, toy, menu, "items", { literal = items })
		value = Doc.change(value, toy, menu, "gap", { literal = 12 })
		local code = roundTrip(value, toy)
		hasAll(code, { "onSelect = function(...)\n", "gap = 12" })
		table.clear(built)
		Design.render(value, toy, { outputs = { onReport = function() end } })
		expect(type(built[1].props.items.value)):toBe "table"
		local missing: Design.Literal = { outputCall "onMissing" }
		expect(refused(function()
			Doc.change(value, toy, menu, "items", { literal = missing })
		end)):toBe(true)
		expect(refused(function()
			Doc.change(value, toy, menu, "gap", { literal = true })
		end)):toBe(true)
	end)

	it("types table literals, creates controls per call and calls cells without parentheses", function()
		local toy = viewLibrary {
			Picker = {
				fields = { options = { type = "value", also = { "table" }, luauType = "{ Toy.Option<string> }" } },
				children = "none",
				call = "UI.Picker",
				build = builder "Picker",
			},
		}
		local value, picker = Doc.insert(Doc.new("Settings", toy, "Stack"), toy, "n1", "Picker")
		value = Doc.rename(value, toy, picker, "Difficulty")
		local first: { [string | number]: Design.Literal } = { value = "Medium", label = "Standard" }
		local choices: Design.Literal = { first }
		value = Doc.change(value, toy, picker, "options", { literal = choices })
		value = Doc.setState(value, toy, { { id = "detent", type = "string", initial = "hug" } })
		value = Doc.change(value, toy, "n1", "gap", { literal = 4 })
		value = Doc.change(value, toy, picker, "options", { literal = choices })
		local options: Design.EmitOptions =
			{ name = "Settings", controls = "local UI = Toy.controls()", localControls = true }
		local code = roundTrip(value, toy, options)
		hasAll(code, {
			"local function Settings(props: Props): Instance\n\tlocal UI = Toy.controls()\n",
			'local difficultyOptions: { Toy.Option<string> } = { { label = "Standard", value = "Medium" } }',
			"options = difficultyOptions,",
		})
		local stateful, label = Doc.insert(value, toy, "n1", "Label")
		stateful = Doc.change(stateful, toy, label, "text", { state = "detent" })
		expect(Design.emit(stateful, toy, options)):toContain 'local state = { detent = Toy.cell "hug" }'
	end)

	it("keeps static children beside a template row", function()
		local value = sample()
		value = Doc.bind(value, library, "n3", { from = "rows", key = "id", row = "n4" })
		local empty
		value, empty = Doc.insert(value, library, "n3", "Label")
		value = Doc.change(value, library, empty, "text", { literal = "No rows yet" })
		local code, parsed = roundTrip(value)
		expect(code):toContain 'text = "No rows yet"'
		expect(#parsed.root.children[2].children):toBe(2)
		table.clear(built)
		Design.render(value, library, {
			token = function(_name: string): Design.Literal
				return 8
			end,
		})
		expect(#findBuilt("List").children):toBe(1)
	end)

	it("follows a node chosen by name through state", function()
		local toy = viewLibrary()
		local value =
			Doc.setState(Doc.new("Lucky", toy, "Stack"), toy, { { id = "source", type = "string", initial = "Stage" } })
		local stage: string, rewards: string, flash: string
		value, stage = Doc.insert(value, toy, "n1", "Label")
		value = Doc.rename(value, toy, stage, "Stage")
		value, rewards = Doc.insert(value, toy, "n1", "Label")
		value = Doc.rename(value, toy, rewards, "Rewards")
		value, flash = Doc.insert(value, toy, "n1", "Flash")
		value = Doc.change(value, toy, flash, "target", { nodeFrom = "source", nodes = { stage, rewards } })
		local code = roundTrip(value, toy)
		hasAll(code, {
			"local named: { [string]: Toy.Readable<Instance?> } = { Rewards = refs.n3, Stage = refs.n2 }",
			"local chosen = named[use(state.source)]",
		})
		table.clear(built)
		Design.render(value, toy)
		local target: Built? = nil
		local chosen: unknown = nil
		for _, record in built do
			if record.kind == "Flash" then
				local resolved = record.props.target.node
				chosen = if resolved then resolved:peek() else nil
			elseif record.name == "Stage" then
				target = record
			end
		end
		expect(chosen == target and target ~= nil):toBe(true)
		expect(refused(function()
			Doc.change(value, toy, flash, "target", { nodeFrom = "missing", nodes = { stage } })
		end)):toBe(true)
	end)

	it("refuses conditions, names and state the contract cannot back", function()
		local value, toy = view()
		expect(refused(function()
			Doc.showWhen(value, toy, "n4", "name")
		end)):toBe(true)
		expect(refused(function()
			Doc.nameFromInput(value, toy, "n1", "games")
		end)):toBe(true)
		expect(refused(function()
			Doc.change(value, toy, "n2", "gap", { state = "missing" })
		end)):toBe(true)
		expect(refused(function()
			Doc.showWhen(value, library, "n4", "offered")
		end)):toBe(true)
	end)
end)

describe("Compose Design selection sets", function()
	local function siblings(): Design.Document
		local value = Doc.new("Selection", library, "Stack")
		for _ = 1, 4 do
			value = Doc.insert(value, library, "n1", "Label")
		end
		return value
	end

	it("toggles, ranges and clears an ordered selection without adding history", function()
		withSession(siblings(), function(session)
			session.select "n2"
			session.select("n4", "toggle")
			expect(session.selection:peek()):toEqual { "n2", "n4" }
			session.select("n2", "toggle")
			expect(session.selection:peek()):toEqual { "n4" }
			session.select "n2"
			session.select("n5", "range")
			expect(session.selection:peek()):toEqual { "n2", "n3", "n4", "n5" }
			session.select("n3", "range")
			expect(session.selection:peek()):toEqual { "n2", "n3" }
			session.selectMany { "n5", "missing", "n2", "n2" }
			expect(session.selection:peek()):toEqual { "n2", "n5" }
			session.selectMany {}
			expect(session.selected:peek()):toBe ""
			expect(session.selection:peek()):toEqual {}
			expect(session.canUndo:peek()):toBe(false)
		end)
	end)

	it("changes every selected node atomically and restores the selection through undo and redo", function()
		withSession(siblings(), function(session)
			session.selectMany { "n2", "n4" }
			local before = session.document:peek()
			expect(session.change("text", { literal = "Together" })):toBe(true)
			local after = session.document:peek()
			expect(after.root.children[1].props.text.literal):toBe "Together"
			expect(after.root.children[3].props.text.literal):toBe "Together"
			expect(after.root.children[2].props.text.literal):toBe "Label"
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(before)
			expect(session.selection:peek()):toEqual { "n2", "n4" }
			expect(session.canUndo:peek()):toBe(false)
			expect(session.redo()):toBe(true)
			expect(session.document:peek()):toBe(after)
			session.selectMany { "n2", "n1" }
			expect(session.change("text", { literal = "Refused" })):toBe(false)
			expect(session.document:peek()):toBe(after)
		end)
	end)

	it("duplicates, copies, pastes and deletes forests in one step per command", function()
		withSession(siblings(), function(session)
			session.selectMany { "n2", "n4" }
			local before = session.document:peek()
			expect(session.duplicate()):toBe(true)
			expect(#session.document:peek().root.children):toBe(6)
			expect(session.selection:peek()):toEqual { "n6", "n7" }
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(before)
			expect(session.selection:peek()):toEqual { "n2", "n4" }
			expect(session.redo()):toBe(true)
			expect(session.copy()):toBe(true)
			session.select "n1"
			local copied = session.document:peek()
			expect(session.paste()):toBe(true)
			expect(#session.document:peek().root.children):toBe(8)
			expect(#session.selection:peek()):toBe(2)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(copied)
			expect(session.redo()):toBe(true)
			local pasted = session.document:peek()
			expect(session.remove()):toBe(true)
			expect(#session.document:peek().root.children):toBe(6)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(pasted)
			expect(#session.selection:peek()):toBe(2)
			expect(session.redo()):toBe(true)
			expect(#session.document:peek().root.children):toBe(6)
		end)
	end)

	it("moves and reorders selected siblings in document order with atomic refusals", function()
		withSession(siblings(), function(session)
			session.selectMany { "n4", "n3" }
			local before = session.document:peek()
			expect(session.shift(-1)):toBe(true)
			local moved = session.document:peek()
			expect(moved.root.children[1].id):toBe "n3"
			expect(moved.root.children[2].id):toBe "n4"
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(before)
			expect(session.redo()):toBe(true)
			expect(session.shift(-1)):toBe(false)
			expect(session.document:peek()):toBe(moved)
			expect(session.move("n3", "n1", 3)):toBe(true)
			expect(session.document:peek().root.children[3].id):toBe "n3"
			expect(session.document:peek().root.children[4].id):toBe "n4"
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(moved)
			expect(session.redo()):toBe(true)
			expect(session.move("n3", "n4")):toBe(false)
			expect(session.document:peek().root.children[3].id):toBe "n3"
		end)
	end)

	it("wraps noncontiguous siblings at the first position and unwraps in order", function()
		withSession(siblings(), function(session)
			session.selectMany { "n4", "n2" }
			local before = session.document:peek()
			expect(session.wrap()):toBe(true)
			local wrapped = session.document:peek()
			local container = wrapped.root.children[1]
			expect(container.kind):toBe "Stack"
			expect(container.children[1].id):toBe "n2"
			expect(container.children[2].id):toBe "n4"
			expect(wrapped.root.children[2].id):toBe "n3"
			expect(session.selection:peek()):toEqual { container.id }
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(before)
			expect(session.selection:peek()):toEqual { "n2", "n4" }
			expect(session.redo()):toBe(true)
			expect(session.unwrap()):toBe(true)
			expect(session.selection:peek()):toEqual { "n2", "n4" }
			expect(session.document:peek().root.children[2].id):toBe "n4"
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(wrapped)
			expect(session.redo()):toBe(true)
			roundTrip(session.document:peek())
		end)
	end)

	it("normalizes overlapping selections and refuses invalid wrap and unwrap without history", function()
		local value, container = Doc.insert(siblings(), library, "n1", "Stack")
		local child: string
		value, child = Doc.insert(value, library, container, "Label")
		withSession(value, function(session)
			session.selectMany { container, child }
			expect(session.copy()):toBe(true)
			expect(session.remove()):toBe(true)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(value)
			session.selectMany { "n2", child }
			expect(session.wrap()):toBe(false)
			expect(session.document:peek()):toBe(value)
			expect(session.canUndo:peek()):toBe(false)
			session.select "n2"
			expect(session.unwrap()):toBe(false)
			session.select "n1"
			expect(session.wrap()):toBe(false)
			expect(session.unwrap()):toBe(false)
			expect(session.document:peek()):toBe(value)
		end)
	end)

	it("remaps references across a copied selection and keeps failed group edits out of history", function()
		local value, target = Doc.insert(siblings(), library, "n1", "Flash")
		value = Doc.change(value, library, target, "target", { node = "n2" })
		withSession(value, function(session)
			session.selectMany { "n2", target }
			expect(session.duplicate()):toBe(true)
			local selection = session.selection:peek()
			expect(assert(Doc.find(session.document:peek().root, selection[2]), "Flash").props.target.node):toBe(
				selection[1]
			)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(value)
			expect(session.copy()):toBe(true)
			session.select "n1"
			expect(session.paste()):toBe(true)
			selection = session.selection:peek()
			expect(assert(Doc.find(session.document:peek().root, selection[2]), "Flash").props.target.node):toBe(
				selection[1]
			)
			expect(session.undo()):toBe(true)
			session.selectMany { "n2", target }
			expect(session.remove()):toBe(true)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(value)
			session.select "n2"
			expect(session.remove()):toBe(false)
			expect(session.document:peek()):toBe(value)
			expect(session.canUndo:peek()):toBe(false)
		end)
	end)

	it("keeps hidden and locked flags in the header across edits, history and source round trips", function()
		withSession(siblings(), function(session)
			local before = session.document:peek()
			expect(session.hide("n3", true)):toBe(true)
			local hidden = session.document:peek()
			expect(session.lock("n3", true)):toBe(true)
			expect(session.undo()):toBe(true)
			expect(session.document:peek()):toBe(hidden)
			expect(session.redo()):toBe(true)
			session.select "n3"
			expect(session.rename "HiddenLabel"):toBe(true)
			local _, parsed = roundTrip(session.document:peek())
			expect(parsed.root.children[2].hidden):toBe(true)
			expect(parsed.root.children[2].locked):toBe(true)
			expect(parsed.root.children[2].name):toBe "HiddenLabel"
			expect(parsed.root.children[2].props.text.literal):toBe "Label"
			table.clear(built)
			Design.render(parsed, library)
			expect(#built):toBe(5)
			table.clear(built)
			Design.render(parsed, library, {
				exclude = function(node: Design.Node): boolean
					return node.hidden == true
				end,
			})
			expect(#built):toBe(4)
			for _ = 1, 3 do
				expect(session.undo()):toBe(true)
			end
			expect(session.document:peek()):toBe(before)
		end)
	end)

	it("attaches editor flags to their content fields when source orders templates differently", function()
		local extended = Design.extend(library, {
			kinds = {
				Pair = {
					fields = { left = { type = "content" }, right = { type = "content" } },
					children = "list",
					call = "UI.Pair",
					build = builder "Pair",
				},
			},
		})
		local value, right = Doc.content(Doc.new("Slots", extended, "Pair"), extended, "n1", "right", "Label")
		local left: string
		value, left = Doc.content(value, extended, "n1", "left", "Label")
		value = Doc.rename(value, extended, right, "Right")
		value = Doc.rename(value, extended, left, "Left")
		withSession(value, function(session)
			expect(session.hide(right, true)):toBe(true)
			expect(session.lock(left, true)):toBe(true)
			local _, parsed = roundTrip(session.document:peek(), extended)
			for _, node in parsed.root.children do
				expect(node.hidden == true):toBe(node.name == "Right")
				expect(node.locked == true):toBe(node.name == "Left")
			end
		end, extended)
	end)
end)

return nil
