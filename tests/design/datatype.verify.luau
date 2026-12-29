--!strict

local Design = require "../../src/design"
local Core = require "../../src/core"
local Fixture = require "./design-support"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local kind, built = Fixture.kind, Fixture.built

type Component = Design.DatatypeComponent
local components = Design.datatype.literal
local gap, pill, ratio = { token = "gap" }, { token = "size.pill" }, { token = "size.ratio" }
local zoom, touch = { token = "size.zoomButton" }, { token = "size.minimumTouch" }
local offset, rise = { input = "offset" }, { input = "rise" }

local style: { [string | number]: Design.Literal } = { inset = 0, enabled = false }
local boxFields: { [string]: Design.Field } = {
	Visible = { type = "boolean", default = true },
	Style = { type = "value", default = style },
	Text = { type = "string" },
}
local datatypes: { [string]: string } = {
	Size = "UDim2",
	Position = "UDim2",
	Padding = "UDim",
	Anchor = "Vector2",
	Point = "Vector3",
	Bounds = "Rect",
	Range = "NumberRange",
}
for field, datatype in datatypes do
	boxFields[field] = { type = "datatype", datatype = datatype, tokens = true }
end

local library = Fixture.library { Box = kind("Box", boxFields, "list", { Visible = true, Style = style }) }
library.name, library.parameterType, library.returnType = "Geometry", "Controls", "GuiObject"
library.readable, library.cell, library.newCell = "Compose.ReadOnlyValue", "Compose.Cell", nil
library.prelude, library.token = {}, "T."

local function box(inputs: { Design.Input }?, target: Design.Library?): Fixture.Draft
	return Fixture.draft("Component", target or library, "Box", inputs)
end

local function boxWith(field: string, literal: Design.Literal, target: Design.Library?): Fixture.Draft
	local draft = box(nil, target)
	draft.set("n1", { [field] = { literal = literal } })
	return draft
end

local function numberInput(id: string, inputKind: "value" | "readable" | "cell", preview: number?): Design.Input
	return { id = id, kind = inputKind, type = "number", required = true, preview = preview }
end

local function received(): Fixture.Props
	return built[#built].props
end

local function resolvesTo(value: Design.Literal): (name: string) -> Design.Literal
	return function(_name: string): Design.Literal
		return value
	end
end

local function omits(code: string, ...: string)
	for _, text in { ... } do
		expect(string.find(code, text, 1, true)):toBeNil()
	end
end

describe("Design datatype components", function()
	local function roundTripsInputs(expression: string, field: string, ...: Component)
		local literal = components { ... }
		it(`round trips input components in {expression}`, function()
			local draft = box { numberInput("offset", "value"), numberInput("rise", "cell") }
			draft.set("n1", { [field] = { literal = literal } })
			draft.unset("n1", "Visible")
			draft.unset("n1", "Style")
			expect(draft.faithful()):toContain(expression)
		end)
	end
	roundTripsInputs("UDim2.new(1, props.offset, 0, use(props.rise))", "Size", 1, offset, 0, rise)
	roundTripsInputs("UDim2.fromOffset(props.offset, use(props.rise))", "Position", 0, offset, 0, rise)
	roundTripsInputs("UDim2.fromScale(use(props.rise), 1)", "Size", rise, 0, 1, 0)
	roundTripsInputs("UDim.new(0, use(props.rise))", "Padding", 0, rise)
	roundTripsInputs("Vector2.new(props.offset, 1)", "Anchor", offset, 1)
	roundTripsInputs("Vector3.new(1, use(props.rise), 3)", "Point", 1, rise, 3)
	roundTripsInputs("Rect.new(0, 0, use(props.rise), 48)", "Bounds", 0, 0, rise, 48)
	roundTripsInputs("NumberRange.new(use(props.rise), 48)", "Range", rise, 48)

	it("resolves mixed input and token components reactively while preserving borrowed sources", function()
		local draft = box { numberInput("offset", "value", 12), numberInput("rise", "readable", -24) }
		draft.set("n1", { Position = { literal = components { 0, offset, gap, rise } } })
		local token = resolvesTo(0)
		draft.render { token = token }
		expect(received().Position.literal):toEqual { 0, 12, 0, -24 }
		local source = Core.cell<<Design.Literal?>>(0)
		draft.render { bindings = { offset = { value = 8 }, rise = { readable = source } }, token = token }
		local position = assert(received().Position.readable)
		expect(position:peek()):toEqual { 0, 8, 0, 0 }
		source:set(-32)
		expect(position:peek()):toEqual { 0, 8, 0, -32 }
		expect(source:peek()):toBe(-32)
		expect(function()
			draft.render { inputs = { offset = "bad" }, token = token }
		end):toThrow "numeric token or input"
	end)
	it("rejects unknown, optional, nonnumeric and compound input components", function()
		local draft = box {
			{ id = "optional", kind = "value", type = "number" },
			{ id = "text", kind = "value", type = "string", required = true },
		}
		for _, input in { "missing", "optional", "text" } do
			draft.refuse("input", "n1", "Padding", { literal = components { 0, { input = input } } })
		end
		local compound = Design.parseLiteral '{ 0, { input = "optional", token = "gap" } }'
		draft.refuse("components", "n1", "Padding", { literal = compound })
	end)
	local function roundTrips(expression: string, field: string, ...: Component)
		local literal = components { ... }
		it(`round trips {expression}`, function()
			local parsed = boxWith(field, literal).emits { `{field} = {expression},` }
			expect(parsed.root.props[field].literal):toEqual(literal)
		end)
	end
	roundTrips("UDim2.new(1, 0, 0, T.size.pill)", "Size", 1, 0, 0, pill)
	roundTrips("UDim2.fromOffset(T.size.zoomButton, T.size.zoomButton)", "Size", 0, zoom, 0, zoom)
	roundTrips("UDim2.fromScale(1, T.size.ratio)", "Size", 1, 0, ratio, 0)
	roundTrips("UDim2.fromOffset(24, 48)", "Size", 0, 24, 0, 48)
	roundTrips("UDim2.fromScale(1, 1)", "Size", 1, 0, 1, 0)
	roundTrips("UDim2.new(1, 2, 3, 4)", "Size", 1, 2, 3, 4)
	roundTrips("UDim.new(0, T.size.pill)", "Padding", 0, pill)
	roundTrips("UDim.new(0.5, 8)", "Padding", 0.5, 8)
	roundTrips("Vector2.new(T.size.ratio, 1)", "Anchor", ratio, 1)
	roundTrips("Vector2.new(0.5, 1)", "Anchor", 0.5, 1)
	roundTrips("Vector2.one", "Anchor", 1, 1)
	roundTrips("Vector2.zero", "Anchor", 0, 0)
	roundTrips("Vector3.one", "Point", 1, 1, 1)
	roundTrips("Vector3.zero", "Point", 0, 0, 0)
	roundTrips("Vector3.new(1, T.size.pill, 3)", "Point", 1, pill, 3)
	roundTrips("Rect.new(0, 0, T.size.pill, 48)", "Bounds", 0, 0, pill, 48)
	roundTrips("NumberRange.new(T.size.pill, 48)", "Range", pill, 48)

	it("normalizes long constructors without losing numeric or token components", function()
		local draft = boxWith("Size", components { 0, 24, 0, touch })
		local function normalizes(short: string, long: string): Design.Document
			local code = Design.emit(draft.doc, library)
			local pattern = string.gsub(short, "[%.%(%)]", "%%%0")
			local lengthened, replaced = string.gsub(code, pattern, long)
			expect(replaced):toBe(1)
			local parsed = Design.parse(lengthened, library)
			expect(Design.emit(parsed, library)):toBe(code)
			return parsed
		end
		local parsed =
			normalizes("UDim2.fromOffset(24, T.size.minimumTouch)", "UDim2.new(0, 24, 0, T.size.minimumTouch)")
		expect(parsed.root.props.Size.literal):toEqual(draft.doc.root.props.Size.literal)
		draft.set("n1", { Size = { literal = { 1, 0, 1, 0 } } })
		normalizes("UDim2.fromScale(1, 1)", "UDim2.new(1, 0, 1, 0)")
	end)
	it("uses resolver calls for components and leaves zero valued tokens intact", function()
		local toy = table.clone(library)
		toy.token = "UI.token"
		local literal = components { { token = "size.zero" }, 8, 0, 48 }
		local parsed = boxWith("Size", literal, toy).emits { 'UDim2.new(UI.token "size.zero", 8, 0, 48)' }
		expect(parsed.root.props.Size.literal):toEqual(literal)
	end)
	it("resolves numeric components without changing the document or plain value tables", function()
		local draft = boxWith("Size", components { 1, 0, 0, touch })
		draft.set("n1", { Style = { literal = Design.parseLiteral '{ token = "size.minimumTouch" }' } })
		local code = Design.emit(draft.doc, library)
		local function token(name: string): Design.Literal
			expect(name):toBe "size.minimumTouch"
			return 48
		end
		draft.render { token = token }
		expect(received().Size.literal):toEqual { 1, 0, 0, 48 }
		expect(received().Style.literal):toEqual { token = "size.minimumTouch" }
		expect(Design.emit(draft.doc, library)):toBe(code)
		local function resolveToken(_name: string): Design.Resolved
			return { value = 44 }
		end
		draft.render { token = resolvesTo(99), resolveToken = resolveToken }
		expect(received().Size.literal):toEqual { 1, 0, 0, 44 }
	end)
	it("preserves reactive token components and rejects missing or nonnumeric resolutions", function()
		local draft = boxWith("Size", components { 1, 0, 0, pill })
		local height = Core.cell<<Design.Literal?>>(48)
		local function resolveToken(_name: string): Design.Resolved
			return { readable = height }
		end
		draft.render { resolveToken = resolveToken }
		local size = assert(received().Size.readable)
		expect(size:peek()):toEqual { 1, 0, 0, 48 }
		height:set(64)
		expect(size:peek()):toEqual { 1, 0, 0, 64 }
		Support.invalidCall("supply a token resolver", draft.render)
		Support.invalidCall("numeric token", draft.render, { token = resolvesTo "large" })
	end)
	it("validates component shape, token permissions and constructor arity", function()
		local malformed = {
			"{ 1, 2 }",
			'{ 1, 0, 0, "size.pill" }',
			"{ 1, 0, 0, { token = 123 } }",
			'{ 1, 0, 0, { token = "size.pill", extra = 1 } }',
			"{ 1, 0, 0, false }",
			"{ 1, 0, 0, 48, extra = 0 }",
		}
		for _, text in malformed do
			box().refuse("components", "n1", "Size", { literal = Design.parseLiteral(text) })
		end
		local fields = table.clone(boxFields)
		fields.Size = { type = "datatype", datatype = "UDim2" }
		local toy = table.clone(library)
		toy.kinds = { Box = kind("Box", fields, "list", library.kinds.Box.defaults) }
		box(nil, toy).refuse("components", "n1", "Size", { literal = components { 1, 0, 0, pill } })
	end)
	it("omits literals equal to their field defaults and keeps them unset when parsing", function()
		local draft = box()
		local code, parsed = draft.source()
		omits(code, "Visible =", "Style =")
		expect(parsed.root.props.Visible):toBeNil()
		local changed = Design.parseLiteral "{ inset = 1, enabled = false }"
		draft.set("n1", { Visible = { literal = false }, Style = { literal = changed } })
		draft.emits { "Visible = false", "Style =" }
	end)
	it("keeps seeded kind defaults that the called control does not apply", function()
		local seeded = kind("Seeded", { Text = { type = "string" } }, "none", { Text = "Seed" })
		local toy = Design.extend(library, { kinds = { Seeded = seeded } })
		Fixture.draft("Seeded", toy, "Seeded").emits { 'Text = "Seed"' }
	end)
	it("keeps a representative screen within its recorded emitted byte budget", function()
		local draft = Fixture.draft("Screen", library, "Box")
		draft.set("n1", { Size = { literal = { 1, 0, 1, 0 } } })
		for index = 1, 12 do
			draft.add("n1", "Box", {
				Size = { literal = { 0, 240, 0, 48 } },
				Anchor = { literal = { 0, 0 } },
				Text = { literal = `Choice {index}` },
			})
		end
		local code = draft.source()
		expect(#code <= 1545):toBe(true)
	end)
	it("omits redundant template wrapper defaults and keeps nondefault keys", function()
		local rows = kind("Rows", {
			from = { type = "value" },
			key = { type = "string", default = "name" },
			Visible = { type = "boolean", default = true },
		}, "template", { Visible = true })
		rows.source, rows.key, rows.template = "from", "key", "render"
		local toy = Design.extend(library, { kinds = { Rows = rows } })
		local fields: { Design.ItemField } = { { id = "name", type = "string" }, { id = "id", type = "string" } }
		local draft = Fixture.draft("Rows", toy, "Rows", { Fixture.listInput("rows", fields) })
		draft.bind("n1", "rows", "name")
		draft.add("n1", "Box")
		local code, parsed = draft.source()
		omits(code, "key =", "Visible =")
		expect(assert(parsed.root.bind).key):toBe "name"
		draft.bind("n1", "rows", "id")
		local changed = Design.emit(draft.doc, toy)
		expect(changed):toContain 'key = "id"'
		expect(assert(Design.parse(changed, toy).root.bind).key):toBe "id"
	end)
end)

return nil
