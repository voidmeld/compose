--!strict

local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"
local makeDoc = require "./make-document"

local Doc, expect = Design.document, Test.expect

export type Props = { [string]: Design.Resolved }
export type Built = { kind: string, props: Props, children: { Built }, name: string }
export type Values = { [string]: Design.Value }
export type Draft = {
	library: Design.Library,
	doc: Design.Document,
	add: (parent: string, kind: string, props: Values?, name: string?, at: number?) -> string,
	content: (id: string, key: string, kind: string) -> string,
	set: (id: string, props: Values) -> (),
	unset: (id: string, key: string) -> (),
	refuse: (message: string?, id: string, key: string, value: Design.Value) -> (),
	bind: (id: string, from: string, key: string, row: string?) -> (),
	list: (parent: string, from: string, kind: string?) -> string,
	show: (id: string, condition: string?, options: { string }?) -> (),
	rename: (id: string, name: string) -> (),
	nameFrom: (id: string, field: string) -> (),
	nameInput: (id: string, input: string) -> (),
	rootVariant: (variant: Design.RootVariant) -> (),
	rowVariant: (id: string, item: string, ...Design.VariantCase) -> (),
	state: (state: { Design.State }) -> (),
	contract: (inputs: { Design.Input }, outputs: { Design.Output }?) -> (),
	invalid: (message: string?, damage: (Design.Document) -> ()) -> (),
	render: (context: Design.RenderContext?) -> Built,
	source: (options: Design.EmitOptions?) -> (string, Design.Document),
	emits: (parts: { string }, options: Design.EmitOptions?) -> (Design.Document, string),
	faithful: (options: Design.EmitOptions?) -> string,
}

local built: { Built } = {}

local function builtNode(value: unknown): Built
	for _, record in built do
		if record == value then
			return record
		end
	end
	error("Expected a node made by this fixture", 0)
end

local function build(kind: string): (props: Props, children: { unknown }, name: string) -> unknown
	return function(props: Props, children: { unknown }, name: string): unknown
		local nodes: { Built } = {}
		for _, child in children do
			table.insert(nodes, builtNode(child))
		end
		local record: Built = { kind = kind, props = props, children = nodes, name = name }
		table.insert(built, record)
		return record
	end
end

local function kind(
	name: string,
	fields: { [string]: Design.Field },
	children: ("none" | "list" | "template" | "slot")?,
	defaults: { [string]: Design.Literal }?
): Design.Kind
	return {
		fields = fields,
		defaults = defaults,
		children = children or "none",
		call = `UI.{name}`,
		build = build(name),
	}
end

local function library(kinds: { [string]: Design.Kind }): Design.Library
	return {
		name = "Toy",
		parameter = "UI",
		parameterType = "Toy.Controls",
		prelude = { 'local Toy = require("Toy")' },
		returnType = "Instance",
		readable = "Toy.Readable",
		cell = "Toy.Cell",
		newCell = "Toy.cell",
		kinds = kinds,
	}
end

local function withKinds(base: Design.Library, kinds: { [string]: Design.Kind }): Design.Library
	local copy = table.clone(base)
	copy.kinds = table.clone(base.kinds)
	for name, added in kinds do
		copy.kinds[name] = added
	end
	return copy
end

local function roundTrip(
	doc: Design.Document,
	target: Design.Library,
	options: Design.EmitOptions?
): (string, Design.Document)
	local code = Design.emit(doc, target, options)
	local parsed = Design.parse(code, target)
	expect(Design.emit(parsed, target, options)):toBe(code)
	return code, parsed
end

local function render(doc: Design.Document, target: Design.Library, context: Design.RenderContext?): Built
	table.clear(built)
	return builtNode(Design.render(doc, target, context))
end

local function edit(doc: Design.Document, target: Design.Library): Draft
	local draft = { library = target, doc = doc }
	function draft.set(id: string, props: Values)
		for key, value in props do
			draft.doc = Doc.change(draft.doc, target, id, key, value)
		end
	end
	function draft.add(parent: string, kindName: string, props: Values?, name: string?, at: number?): string
		local id
		draft.doc, id = Doc.insert(draft.doc, target, parent, kindName, at)
		if name then
			draft.rename(id, name)
		end
		draft.set(id, props or {})
		return id
	end
	function draft.content(id: string, key: string, kindName: string): string
		local child
		draft.doc, child = Doc.content(draft.doc, target, id, key, kindName)
		return child
	end
	function draft.unset(id: string, key: string)
		draft.doc = Doc.change(draft.doc, target, id, key, nil)
	end
	function draft.refuse(message: string?, id: string, key: string, value: Design.Value)
		expect(function()
			Doc.change(draft.doc, target, id, key, value)
		end):toThrow(message)
	end
	function draft.bind(id: string, from: string, key: string, row: string?)
		draft.doc = Doc.bind(draft.doc, target, id, { from = from, key = key, row = row })
	end
	function draft.list(parent: string, from: string, kindName: string?): string
		local id = draft.add(parent, kindName or "List")
		draft.bind(id, from, "id")
		return id
	end
	function draft.show(id: string, condition: string?, options: { string }?)
		draft.doc = Doc.showWhen(draft.doc, target, id, condition, options)
	end
	function draft.rename(id: string, name: string)
		draft.doc = Doc.rename(draft.doc, target, id, name)
	end
	function draft.nameFrom(id: string, field: string)
		draft.doc = Doc.nameFrom(draft.doc, target, id, field)
	end
	function draft.nameInput(id: string, input: string)
		draft.doc = Doc.nameFromInput(draft.doc, target, id, input)
	end
	function draft.rootVariant(variant: Design.RootVariant)
		draft.doc = Doc.setRootVariant(draft.doc, target, variant)
	end
	function draft.rowVariant(id: string, item: string, ...: Design.VariantCase)
		draft.doc = Doc.setRowVariant(draft.doc, target, id, { item = item, cases = { ... } })
	end
	function draft.state(state: { Design.State })
		draft.doc = Doc.setState(draft.doc, target, state)
	end
	function draft.contract(inputs: { Design.Input }, outputs: { Design.Output }?)
		draft.doc = Doc.setContract(draft.doc, target, { inputs = inputs, outputs = outputs or {} })
	end
	function draft.invalid(message: string?, damage: (Design.Document) -> ())
		local copy = Doc.copy(draft.doc)
		damage(copy)
		expect(function()
			Doc.validate(copy, target)
		end):toThrow(message)
	end
	function draft.render(context: Design.RenderContext?): Built
		return render(draft.doc, target, context)
	end
	function draft.source(options: Design.EmitOptions?): (string, Design.Document)
		return roundTrip(draft.doc, target, options)
	end
	function draft.emits(parts: { string }, options: Design.EmitOptions?): (Design.Document, string)
		local code, parsed = draft.source(options)
		for _, part in parts do
			expect(code):toContain(part)
		end
		return parsed, code
	end
	function draft.faithful(options: Design.EmitOptions?): string
		local code, parsed = draft.source(options)
		expect(parsed):toEqual(draft.doc)
		return code
	end
	return draft
end

return {
	built = built,
	builtNode = builtNode,
	edit = edit,
	draft = function(
		name: string,
		target: Design.Library,
		root: string,
		inputs: { Design.Input }?,
		outputs: { Design.Output }?
	): Draft
		return edit(makeDoc(name, target, root, inputs, outputs), target)
	end,
	find = function(kindName: string): Built
		for index = #built, 1, -1 do
			if built[index].kind == kindName then
				return built[index]
			end
		end
		error(`No {kindName} was built`, 0)
	end,
	kind = kind,
	library = library,
	listInput = function(
		id: string,
		fields: { Design.ItemField },
		required: boolean?,
		preview: Design.Literal?
	): Design.Input
		return { id = id, kind = "readable", type = "list", fields = fields, required = required, preview = preview }
	end,
	node = function(
		id: string,
		kindName: string,
		name: string,
		props: Values?,
		children: { Design.Node }?
	): Design.Node
		return { id = id, kind = kindName, name = name, props = props or {}, children = children or {} }
	end,
	nodeAt = function(root: Design.Node, id: string): Design.Node
		local found = Doc.find(root, id)
		return assert(found)
	end,
	open = function(resolved: Design.Resolved): Built
		return builtNode(assert(resolved.slot)())
	end,
	peek = function(resolved: Design.Resolved): Design.Literal?
		return assert(resolved.readable):peek()
	end,
	prop = function(record: Built, key: string): Design.Resolved?
		return record.props[key]
	end,
	render = render,
	roundTrip = roundTrip,
	withKinds = withKinds,
	row = function(list: Built, item: Design.Row): Built
		return builtNode(assert(list.props.render.template)(Core.cell(item)))
	end,
}
