--!strict

local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document

local received: { [string]: Design.Resolved } = {}

local function build(props: { [string]: Design.Resolved }, _children: { unknown }, _name: string): unknown
	received = props
	return props
end

local function token(name: string): Design.DatatypeComponent
	return { token = name }
end

local function components(...: Design.DatatypeComponent): Design.Literal
	return Design.datatype.literal { ... }
end

local style: { [string | number]: Design.Literal } = { inset = 0, enabled = false }
local defaults: { [string]: Design.Literal } = { Visible = true, Style = style }

local library: Design.Library = {
	name = "Geometry",
	parameter = "UI",
	parameterType = "Controls",
	prelude = {},
	returnType = "GuiObject",
	readable = "Compose.ReadOnlyValue",
	cell = "Compose.Cell",
	token = "T.",
	kinds = {
		Box = {
			fields = {
				Size = { type = "datatype", datatype = "UDim2", tokens = true },
				Position = { type = "datatype", datatype = "UDim2", tokens = true },
				Padding = { type = "datatype", datatype = "UDim", tokens = true },
				Anchor = { type = "datatype", datatype = "Vector2", tokens = true },
				Point = { type = "datatype", datatype = "Vector3", tokens = true },
				Bounds = { type = "datatype", datatype = "Rect", tokens = true },
				Range = { type = "datatype", datatype = "NumberRange", tokens = true },
				Visible = { type = "boolean", default = true },
				Style = { type = "value", default = style },
				Text = { type = "string" },
			},
			defaults = defaults,
			children = "list",
			call = "UI.Box",
			build = build,
		},
	},
}

local function boxWith(field: string, literal: Design.Literal, lib: Design.Library?): Design.Document
	local target = lib or library
	return Doc.change(Doc.new("Component", target, "Box"), target, "n1", field, { literal = literal })
end

local function roundTrip(value: Design.Document, lib: Design.Library?): (string, Design.Document)
	local target = lib or library
	local code = Design.emit(value, target)
	local parsed = Design.parse(code, target)
	expect(Design.emit(parsed, target)):toBe(code)
	return code, parsed
end

local function zeroToken(_name: string): Design.Literal
	return 0
end

local function screen(): Design.Document
	local value = Doc.change(Doc.new("Screen", library, "Box"), library, "n1", "Size", { literal = { 1, 0, 1, 0 } })
	for index = 1, 12 do
		local id
		value, id = Doc.insert(value, library, "n1", "Box")
		value = Doc.change(value, library, id, "Size", { literal = { 0, 240, 0, 48 } })
		value = Doc.change(value, library, id, "Anchor", { literal = { 0, 0 } })
		value = Doc.change(value, library, id, "Text", { literal = `Choice {index}` })
	end
	return value
end

describe("Design datatype components", function()
	local inputCases: { { field: string, components: { Design.DatatypeComponent }, expression: string } } = {
		{
			field = "Size",
			components = { 1, { input = "offset" }, 0, { input = "rise" } },
			expression = "UDim2.new(1, props.offset, 0, use(props.rise))",
		},
		{
			field = "Position",
			components = { 0, { input = "offset" }, 0, { input = "rise" } },
			expression = "UDim2.fromOffset(props.offset, use(props.rise))",
		},
		{
			field = "Size",
			components = { { input = "rise" }, 0, 1, 0 },
			expression = "UDim2.fromScale(use(props.rise), 1)",
		},
		{ field = "Padding", components = { 0, { input = "rise" } }, expression = "UDim.new(0, use(props.rise))" },
		{ field = "Anchor", components = { { input = "offset" }, 1 }, expression = "Vector2.new(props.offset, 1)" },
		{
			field = "Point",
			components = { 1, { input = "rise" }, 3 },
			expression = "Vector3.new(1, use(props.rise), 3)",
		},
		{
			field = "Bounds",
			components = { 0, 0, { input = "rise" }, 48 },
			expression = "Rect.new(0, 0, use(props.rise), 48)",
		},
		{
			field = "Range",
			components = { { input = "rise" }, 48 },
			expression = "NumberRange.new(use(props.rise), 48)",
		},
	}
	for _, case in inputCases do
		it(`round trips input components in {case.expression}`, function()
			local value = Doc.setContract(Doc.new("Inputs", library, "Box"), library, {
				inputs = {
					{ id = "offset", kind = "value", type = "number", required = true },
					{ id = "rise", kind = "cell", type = "number", required = true },
				},
				outputs = {},
			})
			value = Doc.change(value, library, "n1", case.field, { literal = Design.datatype.literal(case.components) })
			value = Doc.change(value, library, "n1", "Visible", nil)
			value = Doc.change(value, library, "n1", "Style", nil)
			local code, parsed = roundTrip(value)
			expect(code):toContain(case.expression)
			expect(parsed):toEqual(value)
		end)
	end

	it("resolves mixed input and token components reactively while preserving borrowed sources", function()
		local value = Doc.setContract(Doc.new("Inputs", library, "Box"), library, {
			inputs = {
				{ id = "offset", kind = "value", type = "number", required = true, preview = 12 },
				{ id = "rise", kind = "readable", type = "number", required = true, preview = -24 },
			},
			outputs = {},
		})
		value = Doc.change(
			value,
			library,
			"n1",
			"Position",
			{ literal = components(0, { input = "offset" }, token "gap", { input = "rise" }) }
		)
		Design.render(value, library, { token = zeroToken })
		expect(received.Position.literal):toEqual { 0, 12, 0, -24 }
		local rise = Core.cell<<Design.Literal?>>(0)
		Design.render(
			value,
			library,
			{ bindings = { offset = { value = 8 }, rise = { readable = rise } }, token = zeroToken }
		)
		local position = assert(received.Position.readable)
		expect(position:peek()):toEqual { 0, 8, 0, 0 }
		rise:set(-32)
		expect(position:peek()):toEqual { 0, 8, 0, -32 }
		expect(rise:peek()):toBe(-32)
		expect(function()
			Design.render(value, library, { inputs = { offset = "bad" }, token = zeroToken })
		end):toThrow "numeric token or input"
	end)

	it("rejects unknown, optional, nonnumeric and compound input components", function()
		local value = Doc.setContract(Doc.new("Inputs", library, "Box"), library, {
			inputs = {
				{ id = "optional", kind = "value", type = "number" },
				{ id = "text", kind = "value", type = "string", required = true },
			},
			outputs = {},
		})
		for _, input in { "missing", "optional", "text" } do
			expect(function()
				Doc.change(value, library, "n1", "Padding", { literal = components(0, { input = input }) })
			end):toThrow "input"
		end
		local invalid = Design.parseLiteral '{ 0, { input = "optional", token = "gap" } }'
		expect(function()
			Doc.change(value, library, "n1", "Padding", { literal = invalid })
		end):toThrow "components"
	end)

	local cases: { { field: string, expression: string, components: Design.Literal } } = {
		{
			field = "Size",
			expression = "UDim2.new(1, 0, 0, T.size.pill)",
			components = components(1, 0, 0, token "size.pill"),
		},
		{
			field = "Size",
			expression = "UDim2.fromOffset(T.size.zoomButton, T.size.zoomButton)",
			components = components(0, token "size.zoomButton", 0, token "size.zoomButton"),
		},
		{
			field = "Size",
			expression = "UDim2.fromScale(1, T.size.ratio)",
			components = components(1, 0, token "size.ratio", 0),
		},
		{ field = "Size", expression = "UDim2.fromOffset(24, 48)", components = { 0, 24, 0, 48 } },
		{ field = "Size", expression = "UDim2.fromScale(1, 1)", components = { 1, 0, 1, 0 } },
		{ field = "Size", expression = "UDim2.new(1, 2, 3, 4)", components = { 1, 2, 3, 4 } },
		{ field = "Padding", expression = "UDim.new(0, T.size.pill)", components = components(0, token "size.pill") },
		{ field = "Padding", expression = "UDim.new(0.5, 8)", components = { 0.5, 8 } },
		{
			field = "Anchor",
			expression = "Vector2.new(T.size.ratio, 1)",
			components = components(token "size.ratio", 1),
		},
		{ field = "Anchor", expression = "Vector2.new(0.5, 1)", components = { 0.5, 1 } },
		{ field = "Anchor", expression = "Vector2.one", components = { 1, 1 } },
		{ field = "Anchor", expression = "Vector2.zero", components = { 0, 0 } },
		{ field = "Point", expression = "Vector3.one", components = { 1, 1, 1 } },
		{ field = "Point", expression = "Vector3.zero", components = { 0, 0, 0 } },
		{
			field = "Point",
			expression = "Vector3.new(1, T.size.pill, 3)",
			components = components(1, token "size.pill", 3),
		},
		{
			field = "Bounds",
			expression = "Rect.new(0, 0, T.size.pill, 48)",
			components = components(0, 0, token "size.pill", 48),
		},
		{
			field = "Range",
			expression = "NumberRange.new(T.size.pill, 48)",
			components = components(token "size.pill", 48),
		},
	}
	for _, case in cases do
		it(`round trips {case.expression}`, function()
			local code, parsed = roundTrip(boxWith(case.field, case.components))
			expect(code):toContain(`{case.field} = {case.expression},`)
			expect(parsed.root.props[case.field].literal):toEqual(case.components)
		end)
	end

	it("normalizes long constructors without losing numeric or token components", function()
		local value = boxWith("Size", components(0, 24, 0, token "size.minimumTouch"))
		local code = Design.emit(value, library)
		local long = string.gsub(
			code,
			"UDim2%.fromOffset%(24, T%.size%.minimumTouch%)",
			"UDim2.new(0, 24, 0, T.size.minimumTouch)"
		)
		expect(Design.parse(long, library).root.props.Size.literal):toEqual(value.root.props.Size.literal)
		expect(Design.emit(Design.parse(long, library), library)):toBe(code)
		local scaleCode = Design.emit(Doc.change(value, library, "n1", "Size", { literal = { 1, 0, 1, 0 } }), library)
		local scaleLong = string.gsub(scaleCode, "UDim2%.fromScale%(1, 1%)", "UDim2.new(1, 0, 1, 0)")
		expect(Design.emit(Design.parse(scaleLong, library), library)):toBe(scaleCode)
	end)

	it("uses resolver calls for components and leaves zero valued tokens intact", function()
		local toy = table.clone(library)
		toy.token = "UI.token"
		local literal = components(token "size.zero", 8, 0, 48)
		local code, parsed = roundTrip(boxWith("Size", literal, toy), toy)
		expect(code):toContain 'UDim2.new(UI.token "size.zero", 8, 0, 48)'
		expect(parsed.root.props.Size.literal):toEqual(literal)
	end)

	it("resolves numeric components without changing the document or plain value tables", function()
		local value = boxWith("Size", components(1, 0, 0, token "size.minimumTouch"))
		value = Doc.change(
			value,
			library,
			"n1",
			"Style",
			{ literal = Design.parseLiteral '{ token = "size.minimumTouch" }' }
		)
		local code = Design.emit(value, library)
		Design.render(value, library, {
			token = function(name: string): Design.Literal
				expect(name):toBe "size.minimumTouch"
				return 48
			end,
		})
		expect(received.Size.literal):toEqual { 1, 0, 0, 48 }
		expect(received.Style.literal):toEqual { token = "size.minimumTouch" }
		expect(Design.emit(value, library)):toBe(code)
		Design.render(value, library, {
			token = function(_name: string): Design.Literal
				return 99
			end,
			resolveToken = function(_name: string): Design.Resolved
				return { value = 44 }
			end,
		})
		expect(received.Size.literal):toEqual { 1, 0, 0, 44 }
	end)

	it("preserves reactive token components and rejects missing or nonnumeric resolutions", function()
		local value = boxWith("Size", components(1, 0, 0, token "size.pill"))
		local height = Core.cell<<Design.Literal?>>(48)
		Design.render(value, library, {
			resolveToken = function(_name: string): Design.Resolved
				return { readable = height }
			end,
		})
		local size = assert(received.Size.readable)
		expect(size:peek()):toEqual { 1, 0, 0, 48 }
		height:set(64)
		expect(size:peek()):toEqual { 1, 0, 0, 64 }
		expect(function()
			Design.render(value, library)
		end):toThrow "supply a token resolver"
		expect(function()
			Design.render(value, library, {
				token = function(_name: string): Design.Literal
					return "large"
				end,
			})
		end):toThrow "numeric token"
	end)

	it("validates component shape, token permissions and constructor arity", function()
		local value = Doc.new("Component", library, "Box")
		for _, text in
			{
				"{ 1, 2 }",
				'{ 1, 0, 0, "size.pill" }',
				"{ 1, 0, 0, { token = 123 } }",
				'{ 1, 0, 0, { token = "size.pill", extra = 1 } }',
				"{ 1, 0, 0, false }",
				"{ 1, 0, 0, 48, extra = 0 }",
			}
		do
			expect(function()
				Doc.change(value, library, "n1", "Size", { literal = Design.parseLiteral(text) })
			end):toThrow "components"
		end
		local toy = table.clone(library)
		toy.kinds = table.clone(library.kinds)
		toy.kinds.Box = table.clone(library.kinds.Box)
		toy.kinds.Box.fields = table.clone(library.kinds.Box.fields)
		toy.kinds.Box.fields.Size = { type = "datatype", datatype = "UDim2" }
		expect(function()
			Doc.change(value, toy, "n1", "Size", { literal = components(1, 0, 0, token "size.pill") })
		end):toThrow "components"
	end)

	it("omits literals equal to their field defaults and keeps them unset when parsing", function()
		local value = Doc.new("Component", library, "Box")
		local code, parsed = roundTrip(value)
		expect(string.find(code, "Visible =", 1, true)):toBeNil()
		expect(string.find(code, "Style =", 1, true)):toBeNil()
		expect(parsed.root.props.Visible):toBeNil()
		value = Doc.change(value, library, "n1", "Visible", { literal = false })
		value = Doc.change(
			value,
			library,
			"n1",
			"Style",
			{ literal = Design.parseLiteral "{ inset = 1, enabled = false }" }
		)
		local changed = roundTrip(value)
		expect(changed):toContain "Visible = false"
		expect(changed):toContain "Style ="
	end)

	it("keeps seeded kind defaults that the called control does not apply", function()
		local seeded: { [string]: Design.Literal } = { Text = "Seed" }
		local toy = Design.extend(library, {
			kinds = {
				Seeded = {
					fields = { Text = { type = "string" } },
					defaults = seeded,
					children = "none",
					call = "UI.Seeded",
					build = build,
				},
			},
		})
		expect(roundTrip(Doc.new("Seeded", toy, "Seeded"), toy)):toContain 'Text = "Seed"'
	end)

	it("keeps a representative screen within its recorded emitted byte budget", function()
		local code = roundTrip(screen())
		expect(#code <= 1545):toBe(true)
	end)

	it("omits redundant template wrapper defaults and keeps nondefault keys", function()
		local wrapperDefaults: { [string]: Design.Literal } = { Visible = true }
		local fields: { Design.ItemField } = { { id = "name", type = "string" }, { id = "id", type = "string" } }
		local toy = Design.extend(library, {
			kinds = {
				Rows = {
					fields = {
						from = { type = "value" },
						key = { type = "string", default = "name" },
						Visible = { type = "boolean", default = true },
					},
					defaults = wrapperDefaults,
					children = "template",
					source = "from",
					key = "key",
					template = "render",
					call = "UI.Rows",
					build = build,
				},
			},
		})
		local value = Doc.setContract(Doc.new("Rows", toy, "Rows"), toy, {
			inputs = { { id = "rows", kind = "readable", type = "list", fields = fields } },
			outputs = {},
		})
		value = Doc.bind(value, toy, "n1", { from = "rows", key = "name" })
		value = Doc.insert(value, toy, "n1", "Box")
		local code, parsed = roundTrip(value, toy)
		expect(string.find(code, "key =", 1, true)):toBeNil()
		expect(string.find(code, "Visible =", 1, true)):toBeNil()
		expect(assert(parsed.root.bind).key):toBe "name"
		value = Doc.bind(value, toy, "n1", { from = "rows", key = "id" })
		local changed = Design.emit(value, toy)
		expect(changed):toContain 'key = "id"'
		expect(assert(Design.parse(changed, toy).root.bind).key):toBe "id"
	end)
end)

return nil
