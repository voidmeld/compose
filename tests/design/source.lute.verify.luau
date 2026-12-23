--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document

local function build(_props: { [string]: Design.Resolved }, _children: { unknown }, _name: string): unknown
	return nil
end

local function templateKind(call: string): Design.Kind
	return {
		fields = {},
		children = "template",
		source = "from",
		key = "key",
		template = "render",
		call = call,
		build = build,
	}
end

local library: Design.Library = {
	name = "Typed",
	parameter = "UI",
	parameterType = "Controls",
	prelude = {
		'local Core = require "../src/core"',
		"type Target = { name: string }",
		"type Tags = { string }",
		'type Choice = { id: string, kind: "button" | "notice" | "stack", text: string, tags: Tags }',
		"type PageRecord = { label: string, content: () -> Target }",
		"type Row = { id: string }",
		"type Page = { id: string, rows: { Row } }",
		"type Dimension = { x: number, y: number }",
		"type Child = Target | Core.Directive | (() -> Target)",
		"type Controls = {",
		"\tBox: (string) -> ({ [number]: Child?, Size: Core.Input<Dimension>? }) -> Target,",
		"\tButton: (string) -> ({ label: Core.Input<string> }) -> Target,",
		"\tNotice: (string) -> ({ text: Core.Input<string> }) -> Target,",
		"\tBook: (string) -> ({ pages: { PageRecord } }) -> Target,",
		"\ttag: (Target, Core.Input<string | Tags>) -> Target,",
		"\tFlash: (string) -> ({ target: Core.Source<Target> }) -> Target,",
		"\tTrailing: (string) -> ({ item: Target }) -> Target,",
		"\tPanel: (string) -> ({ content: () -> Target }) -> Target,",
		"\tPages: (\n\t\tstring\n\t) -> ({ from: Core.Source<{ Page }>, key: string, render: (Core.ReadOnlyValue<Page>) -> Target }) -> Target,",
		"\tRows: (\n\t\tstring\n\t) -> ({ from: Core.Source<{ Row }>, key: string, render: (Core.ReadOnlyValue<Row>) -> Target }) -> Target,",
		"\tChoices: (\n\t\tstring\n\t) -> ({ from: Core.Source<{ Choice }>, key: string, render: (Core.ReadOnlyValue<Choice>) -> Target }) -> Target,",
		"}",
	},
	returnType = "Target",
	readable = "Core.ReadOnlyValue",
	cell = "Core.Value",
	newCell = "Core.cell",
	tags = { call = "UI.tag", apply = function() end },
	kinds = {
		Box = {
			fields = { Size = { type = "datatype", datatype = "UDim2" } },
			children = "list",
			call = "UI.Box",
			build = build,
		},
		Flash = { fields = { target = { type = "node" } }, children = "none", call = "UI.Flash", build = build },
		Trailing = {
			fields = { item = { type = "value", luauType = "Target" } },
			children = "none",
			call = "UI.Trailing",
			build = build,
		},
		Button = { fields = { label = { type = "string" } }, children = "none", call = "UI.Button", build = build },
		Notice = { fields = { text = { type = "string" } }, children = "none", call = "UI.Notice", build = build },
		Book = {
			fields = { pages = { type = "value", luauType = "{ PageRecord }" } },
			children = "none",
			call = "UI.Book",
			build = build,
		},
		Panel = { fields = {}, children = "slot", slot = "content", call = "UI.Panel", build = build },
		Pages = templateKind "UI.Pages",
		Rows = templateKind "UI.Rows",
		Choices = templateKind "UI.Choices",
	},
}

local function writeTmp(name: string, content: string): string
	fs.createDirectory(".worker-tmp", { makeParents = true })
	local path = ".worker-tmp/" .. name
	fs.writeStringToFile(path, content)
	return path
end

local function analyze(code: string)
	local path = writeTmp("design-source-emitted.luau", code)
	local result = process.run { "luau-lsp", "analyze", "--flag:LuauSolverV2=true", "--platform=standard", path }
	expect(string.find(result.stdout .. result.stderr, "TypeError", 1, true)):toBeNil()
	expect(result.ok):toBe(true)
end

local SORTED_REQUIRES = table.concat({
	'syntax = "Luau"',
	'indent_type = "Tabs"',
	"indent_width = 4",
	"column_width = 120",
	'quote_style = "AutoPreferDouble"',
	'call_parentheses = "Input"',
	'collapse_simple_statement = "Never"',
	"",
	"[sort_requires]",
	"enabled = true",
	"",
}, "\n")

local function formatted(code: string, arguments: { string }): string
	local path = writeTmp("design-source-format.luau", code)
	local argv = { "stylua" }
	table.move(arguments, 1, #arguments, 2, argv)
	table.insert(argv, path)
	expect(process.run(argv).ok):toBe(true)
	return fs.readFileToString(path)
end

local function sortedRequires(code: string): string
	return formatted(code, { "--config-path", writeTmp("design-source-sorted-requires.toml", SORTED_REQUIRES) })
end

local function canonical(code: string)
	expect(formatted(code, {})):toBe(code)
	expect(sortedRequires(code)):toBe(code)
end

local function runTmp(name: string, source: string)
	local ran = process.run { "lute", "run", writeTmp(name, source) }
	expect(ran.ok, ran.stdout .. ran.stderr):toBe(true)
end

local function cloneLibrary(extra: {
	prelude: { string }?,
	appendPrelude: { string }?,
	parameterType: string?,
	returnType: string?,
	token: string?,
	keyed: string?,
	sequence: typeof(library.sequence),
	kinds: { [string]: Design.Kind }?,
	buttonFields: { [string]: Design.Field }?,
}): Design.Library
	local copy = table.clone(library)
	if extra.prelude then
		copy.prelude = extra.prelude
	elseif extra.appendPrelude then
		copy.prelude = table.clone(library.prelude)
		for _, line in extra.appendPrelude do
			table.insert(copy.prelude, line)
		end
	end
	if extra.parameterType then
		copy.parameterType = extra.parameterType
	end
	if extra.returnType then
		copy.returnType = extra.returnType
	end
	if extra.token then
		copy.token = extra.token
	end
	if extra.keyed then
		copy.keyed = extra.keyed
	end
	if extra.sequence then
		copy.sequence = extra.sequence
	end
	if extra.kinds or extra.buttonFields then
		copy.kinds = table.clone(library.kinds)
		if extra.buttonFields then
			copy.kinds.Button = table.clone(library.kinds.Button)
			copy.kinds.Button.fields = extra.buttonFields
		end
		if extra.kinds then
			for k, v in extra.kinds do
				copy.kinds[k] = v
			end
		end
	end
	return copy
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

local function checkRoundTrip(
	value: Design.Document,
	lib: Design.Library,
	opts: Design.EmitOptions?,
	flags: { equal: boolean?, canonical: boolean?, analyze: boolean? }?
): (string, Design.Document)
	local code = Design.emit(value, lib, opts)
	local parsed = Design.parse(code, lib)
	if not flags or flags.equal ~= false then
		expect(parsed):toEqual(value)
	end
	expect(Design.emit(parsed, lib, opts)):toBe(code)
	if not flags or flags.canonical ~= false then
		canonical(code)
	end
	if not flags or flags.analyze ~= false then
		analyze(code)
	end
	return code, parsed
end

local function expectParseThrows(code: string, message: string, lib: Design.Library?)
	expect(function()
		Design.parse(code, lib or library)
	end):toThrow(message)
end

local function variantLibrary(): Design.Library
	return cloneLibrary {
		kinds = {
			Sheet = {
				fields = { header = { type = "value", luauType = "Target" } },
				children = "list",
				call = "UI.Sheet",
				build = build,
			},
		},
		prelude = {
			'local Core = require "../src/core"',
			"type Target = { name: string }",
			"type ButtonTarget = { name: string, pressed: boolean }",
			"type NoticeTarget = { name: string, text: string }",
			'type Choice = { id: string, kind: "button" | "notice", text: string }',
			"type Controls = {",
			"\tBox: (string) -> ({ [number]: (Target | (() -> Target))? }) -> Target,",
			"\tButton: (string) -> ({ label: Core.Input<string> }) -> ButtonTarget,",
			"\tNotice: (string) -> ({ text: Core.Input<string> }) -> NoticeTarget,",
			"\tSheet: (string) -> ({ [number]: (Target | (() -> Target))?, header: Target? }) -> Target,",
			"\tChoices: (\n\t\tstring\n\t) -> ({ from: Core.Source<{ Choice }>, key: string, render: (Core.ReadOnlyValue<Choice>) -> Target }) -> Target,",
			"}",
		},
	}
end

describe("Design emitted source", function()
	it("names the caller input form for computed metric calls", function()
		local metrics = cloneLibrary {
			buttonFields = { textSize = { type = "number", tokens = true } },
			token = "UI.token",
		}
		local value = Doc.change(Doc.new("Metrics", metrics, "Button"), metrics, "n1", "textSize", { literal = 17 })
		local code = Design.emit(value, metrics)
		for _, call in { 'Metrics.size(UI, 17, "control")', "Metrics.size(UI, 48)" } do
			local custom = string.gsub(code, "textSize = 17", function(): string
				return "textSize = " .. call
			end)
			expectParseThrows(
				custom,
				"Metrics.size is custom code; compute it in the caller and bind props.<input> or a library token",
				metrics
			)
		end
		value = Doc.change(value, metrics, "n1", "textSize", { token = "controlSize" })
		local tokenCode = Design.emit(value, metrics)
		expect(Design.emit(Design.parse(tokenCode, metrics), metrics)):toBe(tokenCode)
	end)

	it("names typed readable inputs for environment layout functions", function()
		local value = makeDoc("Layout", library, "Box", {
			{ id = "size", kind = "readable", type = "record", luauType = "Dimension", required = true },
		})
		value = Doc.change(value, library, "n1", "Size", { input = "size" })
		local code = Design.emit(value, library)
		local msg =
			"Layout functions use a typed readable input: compute the value in the caller and bind props.<input>"
		for _, binding in
			{
				"function(use: Core.Use): Dimension return use(environment.safeInsets) end",
				"function(use) return UDim2.fromOffset(use(environment.safeInsets).left, 0) end",
				"function(use: Core.Use): Dimension local insets = use(environment.safeInsets) return UDim2.fromOffset(insets.left, insets.top) end",
				"function(use: Core.Use): Dimension refreshLayout() return use(environment.safeInsets) end",
			}
		do
			local custom = string.gsub(code, "Size = props.size", function(): string
				return "Size = " .. binding
			end)
			expectParseThrows(custom, msg)
		end
		for _, helper in { "Position", "Size", "frame" } do
			for _, declaration in
				{
					`local function {helper}(use) return use(environment.safeInsets) end`,
					`local function {helper}(use: Core.Use): Dimension return use(environment.safeInsets) end`,
					`local {helper}: (Core.Use) -> Dimension = function(use) return use(environment.safeInsets) end`,
				}
			do
				local custom = string.gsub(code, "\n\treturn UI.Box", function(): string
					return `\n\t{declaration}\n\treturn UI.Box`
				end)
				expectParseThrows(custom, msg)
			end
		end
		expect(Design.emit(Design.parse(code, library), library)):toBe(code)
		analyze(code)
	end)

	it("reads declared row parameters in button glyphs and item fields", function()
		local content = cloneLibrary {
			buttonFields = { label = { type = "string" }, item = { type = "string" }, glyph = { type = "content" } },
		}
		local value = makeDoc("Buttons", content, "Choices", {
			{
				id = "rows",
				kind = "readable",
				type = "list",
				required = true,
				fields = { { id = "id", type = "string" }, { id = "text", type = "string" } },
			},
		})
		value = Doc.bind(value, content, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, content, "n1", "Button")
		value = Doc.change(value, content, "n2", "label", { item = "text" })
		value = Doc.change(value, content, "n2", "item", { item = "id" })
		local glyph
		value, glyph = Doc.content(value, content, "n2", "glyph", "Notice")
		value = Doc.change(value, content, glyph, "text", { item = "text" })
		for _, named in { false, true } do
			local options: Design.EmitOptions = { rowFunctions = named }
			local code = Design.emit(value, content, options)
			local custom =
				string.gsub(string.gsub(code, "current", "entry"), "function%(use%)", "function(use: Core.Use): string")
			local parsed = Design.parse(custom, content)
			expect(parsed):toEqual(value)
			expect(Design.emit(parsed, content, options)):toBe(code)
			local edited = Doc.change(parsed, content, glyph, "text", { literal = "Edited" })
			expect(Design.parse(Design.emit(edited, content, options), content)):toEqual(edited)
			expect(edited.root.children[1].props.item):toEqual { item = "id" }
			expectParseThrows(
				string.gsub(custom, "entry", "props"),
				"Row parameters must not shadow Design inputs",
				content
			)
		end
	end)

	it("names the current item form for external row lookups", function()
		local code = [[
local _design = { name = "Rows", contract = { inputs = {}, outputs = {} } }
return function(UI, props)
    return UI.Button "Row" {
        label = function(use) return use(external).label end,
    }
end
]]
		expectParseThrows(
			code,
			"Item bindings read the declared row parameter; use function(use) return use(current).field end and prepare computed fields in the caller"
		)
	end)

	it("round trips readable button row inputs and glyph content", function()
		local content = cloneLibrary {
			buttonFields = { label = { type = "string" }, row = { type = "value" }, glyph = { type = "content" } },
			kinds = {
				AsyncImage = {
					fields = {
						Visible = { type = "boolean" },
						failureLabel = { type = "string" },
						source = { type = "string" },
					},
					children = "none",
					call = "UI.AsyncImage",
					build = build,
				},
			},
		}
		local value = makeDoc("Reward", content, "Button", {
			{ id = "label", kind = "readable", type = "string", required = true },
			{ id = "image", kind = "readable", type = "image", required = true },
			{ id = "hasImage", kind = "cell", type = "boolean", required = true },
		})
		value = Doc.change(value, content, "n1", "label", { input = "label" })
		value = Doc.change(value, content, "n1", "row", { literal = { title = { ["$input"] = "label" } } })
		local glyph
		value, glyph = Doc.content(value, content, "n1", "glyph", "AsyncImage")
		value = Doc.rename(value, content, glyph, "ItemIconImage")
		value = Doc.change(value, content, glyph, "Visible", { input = "hasImage" })
		value = Doc.change(value, content, glyph, "failureLabel", { literal = "" })
		value = Doc.change(value, content, glyph, "source", { input = "image" })
		local code = Design.emit(value, content)
		expect(Design.emit(Design.parse(code, content), content)):toBe(code)
		local custom = string.gsub(code, "label = props.label", "label = function(use) return use(props.label) end")
		custom = string.gsub(custom, "source = props.image", "source = function(use) return use(props.image) end")
		custom =
			string.gsub(custom, "Visible = props.hasImage", "Visible = function(use) return use(props.hasImage) end")
		local parsed = Design.parse(custom, content)
		expect(parsed):toEqual(value)
		expect(Design.emit(parsed, content)):toBe(code)
		local edited = Doc.change(parsed, content, glyph, "failureLabel", { literal = "Missing" })
		expect(Design.parse(Design.emit(edited, content), content)):toEqual(edited)
		local static = Doc.copy(value)
		static.contract.inputs[1].kind = "value"
		local staticCode = string.gsub(
			Design.emit(static, content),
			"label = props.label",
			"label = function(use) return use(props.label) end"
		)
		expectParseThrows(staticCode, "Input formulas read a declared readable or cell input", content)
	end)

	it("restores the enclosing row after nested row content", function()
		local code = [[
local _design = {
    name = "Nested",
    contract = {
        inputs = {
            { id = "pages", kind = "readable", type = "list", required = true, fields = {
                { id = "id", type = "string" },
                { id = "rows", type = "list", fields = { { id = "id", type = "string" } } },
            } },
        },
        outputs = {},
    },
}
return function(UI, props)
    return UI.Pages "Pages" {
        from = props.pages,
        key = "id",
        render = function(page)
            return UI.Box "Page" {
                UI.Rows "Rows" {
                    from = function(use) return use(page).rows end,
                    key = "id",
                    render = function(entry)
                        return UI.Button "Item" { label = function(use) return use(entry).id end }
                    end,
                },
                UI.Button "PageId" { label = function(use) return use(page).id end },
            }
        end,
    }
end
]]
		local parsed = Design.parse(code, library)
		expect(Design.parse(Design.emit(parsed, library), library)):toEqual(parsed)
		expect(parsed.root.children[1].children[2].props.label):toEqual { item = "id" }
		expectParseThrows(
			string.gsub(code, "use%(entry%)", "use(page)"),
			"Item bindings read the declared row parameter"
		)
	end)

	it("preserves static type import paths and deduplicates library declarations", function()
		local value = Doc.new("Imports", library, "Button")
		for _, declaration in
			{
				'local Roles = require "./button-roles"',
				"local Roles = require(script.Parent.Button)",
				'local Roles = require(script.Parent["button-roles"])',
				'local Roles = require(game:GetService("ReplicatedStorage").Controls.Button)',
			}
		do
			local code = Design.emit(value, library, { prelude = { declaration } })
			local parsed = Design.parse(code, library)
			expect(parsed.typeImports):toEqual { declaration }
			expect(Design.emit(parsed, library)):toBe(code)
			canonical(code)
		end
		local code = Design.emit(value, library)
		local parenthesized = string.gsub(code, 'require "../src/core"', 'require("../src/core")')
		expect(Design.parse(parenthesized, library).typeImports):toBeNil()
		expect(Design.emit(Design.parse(parenthesized, library), library)):toBe(code)
		local configured = cloneLibrary { appendPrelude = { "local Config = require(resolveConfig())" } }
		local configuredCode = Design.emit(value, configured)
		expect(Design.parse(configuredCode, configured).typeImports):toBeNil()
		expect(Design.emit(Design.parse(configuredCode, configured), configured)):toBe(configuredCode)
		for _, declaration in
			{
				"local Roles = require(resolveRoles())",
				'local Roles = require(script:FindFirstChild("Roles"))',
				'local Roles = require("./button-roles").choose()',
			}
		do
			local custom = string.gsub(code, "export type Props", declaration .. "\n\nexport type Props", 1)
			expectParseThrows(custom, "Type imports require a static module path")
		end
	end)

	it("emits import declarations in the order a formatter that sorts requires keeps", function()
		local ordered = cloneLibrary {
			prelude = {
				'local Players = game:GetService "Players"',
				'local Assets = game:GetService "AssetService"',
				'local Core = require "../src/core"',
				"type Target = { name: string }",
				"type Controls = { Box: (string) -> ({ [number]: Target? }) -> Target }",
				'local Zone = require "./zone"',
			},
		}
		local supplied = {
			'local Roles = require "./roles"',
			"local Buttons = require(script.Parent.Buttons)",
			'local _internal = require "./internal"',
			'local alpha = require(game:GetService("ReplicatedStorage").alpha)',
			'local B9 = require "./b9"',
			'local B10 = require "./b10"',
		}
		local header = table.concat({
			"--!strict",
			"",
			'local Assets = game:GetService "AssetService"',
			'local Players = game:GetService "Players"',
			'local Core = require "../src/core"',
			"type Target = { name: string }",
			"type Controls = { Box: (string) -> ({ [number]: Target? }) -> Target }",
			'local B10 = require "./b10"',
			'local B9 = require "./b9"',
			"local Buttons = require(script.Parent.Buttons)",
			'local Roles = require "./roles"',
			'local Zone = require "./zone"',
			'local _internal = require "./internal"',
			'local alpha = require(game:GetService("ReplicatedStorage").alpha)',
			"",
			"",
		}, "\n")
		local code = Design.emit(Doc.new("Ordered", ordered, "Box"), ordered, { prelude = supplied })
		expect(string.sub(code, 1, #header)):toBe(header)
		canonical(code)
		local parsed = Design.parse(code, ordered)
		expect(Design.emit(parsed, ordered)):toBe(code)
		expect(Design.emit(parsed, ordered, { prelude = supplied })):toBe(code)
		local unsorted = table.clone(ordered.prelude)
		table.move(supplied, 1, #supplied, #unsorted + 1, unsorted)
		local previous = "--!strict\n\n" .. table.concat(unsorted, "\n") .. "\n\n" .. string.sub(code, #header + 1)
		expect(previous == code):toBe(false)
		expect(sortedRequires(previous)):toBe(code)
		expect(Design.emit(Design.parse(previous, ordered), ordered)):toBe(code)

		local dependent = cloneLibrary {
			prelude = {
				'local Packages = require "./packages"',
				"",
				"local Core = require(Packages.Core)",
				'local Late = require "./late"',
				'local Inner = require("./inner").inner',
				'local Early = require "./early"',
				"type Target = { name: string }",
				"type Controls = { Box: (string) -> ({ [number]: Target? }) -> Target }",
			},
		}
		local kept = Design.emit(Doc.new("Kept", dependent, "Box"), dependent)
		local keptHeader = "--!strict\n\n" .. table.concat(dependent.prelude, "\n") .. "\n\n"
		expect(string.sub(kept, 1, #keptHeader)):toBe(keptHeader)
		canonical(kept)
		expect(Design.emit(Design.parse(kept, dependent), dependent)):toBe(kept)
	end)

	it("emits sequence steps and an empty prelude with formatter stable bytes", function()
		local sequenced = cloneLibrary {
			appendPrelude = {
				"type Player = { play: () -> () }",
				"type Step = {\n\tdelay: string?,\n\tduration: string?,\n\teasing: string?,\n\tsample: (() -> ())?,\n\tonStart: (() -> ())?,\n\tonEnd: (() -> ())?,\n}",
				"type Sequenced = Controls & {\n\tsequence: ({ steps: { Step } }) -> Player,\n\ttoward: (Core.Value<number>, number) -> () -> (),\n}",
			},
			parameterType = "Sequenced",
			sequence = {
				call = "UI.sequence",
				toward = "UI.toward",
				build = function(): Design.Player
					return { play = function() end }
				end,
			},
		}
		local value = makeDoc("Reveal", sequenced, "Box", {}, { { id = "onRevealed" } })
		value = Doc.setState(value, sequenced, {
			{ id = "glow", type = "number", initial = 0 },
			{ id = "open", type = "boolean", initial = false },
		})
		value = Doc.setSequences(value, sequenced, {
			{
				id = "reveal",
				autoplay = true,
				steps = {
					{ duration = "glide", easing = "standard", state = "glow", to = 1 },
					{ delay = "short", state = "open", to = true, output = "onRevealed" },
					{
						delay = "aDelayTokenWithALongName",
						duration = "aDurationTokenWithALongName",
						easing = "anEasingTokenWithALongName",
						state = "glow",
						to = 0.5,
						output = "onRevealed",
					},
				},
			},
		})
		checkRoundTrip(value, sequenced)

		local bare = cloneLibrary { prelude = {} }
		local plain = Design.emit(Doc.new("Bare", bare, "Box"), bare)
		expect(string.sub(plain, 1, 28)):toBe "--!strict\n\nexport type Props"
		expect(Design.emit(Design.parse(plain, bare), bare)):toBe(plain)
		canonical(plain)
	end)

	it("keeps public role type imports through linked edits and reactive control updates", function()
		writeTmp("button-roles.luau", '--!strict\n\nexport type ButtonRole = "ordinary" | "primary"\n\nreturn {}\n')
		writeTmp(
			"role-controls.luau",
			[[
--!strict

local Core = require "../src/core"
local Roles = require "./button-roles"

export type Target = { name: string, role: Roles.ButtonRole }
export type Controls = { Button: (string) -> ({ role: Core.ReadOnlyValue<Roles.ButtonRole> }) -> Target }

local calls = 0
local controls: Controls = {
	Button = function(name: string)
		return function(props: { role: Core.ReadOnlyValue<Roles.ButtonRole> }): Target
			calls += 1
			local target: Target = { name = name, role = props.role:peek() }
			Core.watch(function(use: Core.Use)
				target.role = use(props.role)
			end)
			return target
		end
	end,
}

return { controls = controls, calls = function(): number return calls end }
]]
		)
		local controls: Design.Library = {
			name = "Roles",
			parameter = "UI",
			parameterType = "Facade.Controls",
			prelude = { 'local Core = require "../src/core"', 'local Facade = require "./role-controls"' },
			returnType = "Facade.Target",
			readable = "Core.ReadOnlyValue",
			cell = "Core.Value",
			kinds = {
				Button = {
					fields = { role = { type = "choice", options = { "ordinary", "primary" } } },
					children = "none",
					call = "UI.Button",
					build = build,
				},
			},
		}
		local value = makeDoc("Action", controls, "Button", {
			{ id = "role", kind = "readable", type = "string", luauType = "Roles.ButtonRole", required = true },
		})
		value = Doc.change(value, controls, "n1", "role", { input = "role" })
		local declaration = 'local Roles = require "./button-roles"'
		local code = Design.emit(value, controls, { prelude = { declaration } })
		local parsed = Design.parse(code, controls)
		expect(parsed.typeImports):toEqual { declaration }
		expect(parsed.root.kind):toBe "Button"
		expect(parsed.root.props.role.input):toBe "role"
		expect(Design.emit(parsed, controls)):toBe(code)
		expect(Design.emit(parsed, controls, { prelude = { declaration } })):toBe(code)
		local copied = Doc.copy(parsed)
		table.clear(assert(copied.typeImports))
		expect(parsed.typeImports):toEqual { declaration }
		Core.withRootOwner(function()
			local session = Design.session(controls, value)
			local link = Design.link(session, {
				read = function(): string
					return code
				end,
				write = function(expected: string, generated: string): boolean
					expect(expected):toBe(code)
					code = generated
					return true
				end,
				watch = function(_callback: () -> ()): () -> ()
					return function() end
				end,
			})
			expect(link.status:peek()):toBe "synchronized"
			session.select "n1"
			expect(session.rename "Confirm"):toBe(true)
			expect(link.status:peek()):toBe "synchronized"
			expect(Design.parse(code, controls).root.name):toBe "Confirm"
			expect(Design.emit(Design.parse(code, controls), controls)):toBe(code)
			link.dispose()
		end)
		canonical(code)
		analyze(code)
		writeTmp("role-design.luau", code)
		local runner = [[
--!strict

local Core = require "../src/core"
local Roles = require "./button-roles"
local Facade = require "./role-controls"
local action = require "./role-design"

local role = Core.cell<<Roles.ButtonRole>>("ordinary")
local owner = Core.createRootOwner(function()
	local target = action(Facade.controls, { role = role })
	assert(target.name == "Confirm" and target.role == "ordinary")
	assert(Facade.calls() == 1)
	role:set "primary"
	assert(target.role == "primary")
	assert(Facade.calls() == 1)
end)
owner.dispose()
role:set "ordinary"
role:dispose()
]]
		analyze(runner)
		runTmp("role-design-run.luau", runner)
	end)

	it("types and round trips ordered row actions and executes the emitted callbacks", function()
		local typed = cloneLibrary {
			prelude = {
				'local Core = require "../src/core"',
				"type Row = { id: string }",
				"type Target = { name: string }",
				"type InputProps = { onChange: (string) -> (), onFocus: () -> (), onMixed: (string, boolean) -> () }",
				"type Controls = {",
				"\tInput: (string) -> (InputProps) -> Target,",
				"\tRows: (\n\t\tstring\n\t) -> ({ from: Core.Source<{ Row }>, key: string, render: (Core.ReadOnlyValue<Row>) -> Target }) -> Target,",
				"}",
			},
			kinds = {
				Input = {
					fields = {
						onChange = { type = "event" },
						onFocus = { type = "event" },
						onMixed = { type = "event" },
					},
					children = "none",
					call = "UI.Input",
					build = build,
				},
			},
		}
		local value = makeDoc("Editable", typed, "Rows", {
			{
				id = "rows",
				kind = "readable",
				type = "list",
				required = true,
				fields = { { id = "id", type = "string" } },
			},
		}, {
			{ id = "onChange", args = { "string", "string" } },
			{ id = "onFocus", args = { "string" } },
			{ id = "onMixed", args = { "boolean", "string", "string" } },
		})
		value = Doc.bind(value, typed, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, typed, "n1", "Input")
		local actions: { [string]: { Design.ActionArgument } } = {
			onChange = { { item = "id" }, { event = 1 } },
			onFocus = { { item = "id" } },
			onMixed = { { event = 2 }, { item = "id" }, { event = 1 } },
		}
		for name, arguments in actions do
			value = Doc.change(value, typed, "n2", name, { output = name, arguments = arguments })
		end
		local code = checkRoundTrip(value, typed, nil, { equal = false })
		writeTmp("typed-row.luau", code)
		runTmp(
			"typed-row-run.luau",
			[[
--!strict
local Core = require "../src/core"
local editable = require "./typed-row"
local calls = {}
local row = Core.cell { id = "stable" }
local input
editable({
    Rows = function(name)
        return function(props)
            props.render(row)
            return { name = name }
        end
    end,
    Input = function(name)
        return function(props)
            input = props
            return { name = name }
        end
    end,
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
		)
	end)

	it("round trips typed imported components with named slots without expanding their trees", function()
		local nested = makeDoc("Reusable", library, "Box", {
			{ id = "name", kind = "value", type = "string", required = true },
			{ id = "text", kind = "readable", type = "string", required = true },
			{ id = "body", kind = "value", type = "slot" },
		})
		nested.root.nameInput = "name"
		nested = Doc.insert(nested, library, "n1", "Button")
		nested = Doc.change(nested, library, "n2", "label", { input = "text" })
		nested = Doc.insertSlot(nested, library, "n1", "body")
		local nestedCode = checkRoundTrip(nested, library, nil, { equal = false })
		local imported = Design.imports(library, {
			Reusable = {
				source = Core.cell(nestedCode),
				call = "ReusableRow",
				prelude = {
					"local function ReusableRow(",
					"\t_ui: Controls,",
					"\tprops: { name: string, text: Core.ReadOnlyValue<string>, body: (() -> Target)? }",
					"): Target",
					"\treturn { name = props.name }",
					"end",
				},
			},
		})
		local assembly = makeDoc("Assembly", imported, "Box", {
			{ id = "text", kind = "readable", type = "string", required = true },
		})
		for _, name in { "Left", "Right" } do
			local id
			assembly, id = Doc.insert(assembly, imported, "n1", "Reusable")
			assembly = Doc.rename(assembly, imported, id, name)
			assembly = Doc.change(assembly, imported, id, "text", { input = "text" })
			assembly = Doc.content(assembly, imported, id, "body", "Box")
		end
		local code = checkRoundTrip(assembly, imported, nil, { equal = false })
		expect(string.find(code, "ReusableRow(UI, {", 1, true) ~= nil):toBe(true)
		expect(string.find(code, "label =", 1, true)):toBeNil()
		local rows = makeDoc("Rows", imported, "Choices", {
			{ id = "text", kind = "readable", type = "string", required = true },
			{
				id = "rows",
				kind = "readable",
				type = "list",
				required = true,
				fields = {
					{ id = "id", type = "string" },
					{ id = "kind", type = "string", options = { "button", "notice", "stack" } },
					{ id = "text", type = "string" },
					{ id = "tags", type = "list", luauType = "Tags" },
				},
			},
		})
		rows = Doc.bind(rows, imported, "n1", { from = "rows", key = "id" })
		rows = Doc.insert(rows, imported, "n1", "Reusable")
		rows = Doc.change(rows, imported, "n2", "text", { input = "text" })
		rows.root.children[1].nameField = "id"
		for _, named in { false, true } do
			checkRoundTrip(rows, imported, { rowFunctions = named }, { equal = false })
		end
	end)

	it("strictly types one authored node passed directly to a value field", function()
		local value, child = Doc.content(Doc.new("Navigation", library, "Trailing"), library, "n1", "item", "Button")
		value = Doc.change(value, library, child, "label", { literal = "Next" })
		local code = checkRoundTrip(value, library, nil, { equal = false })
		expect(string.find(code, 'item = UI.Button "Button"', 1, true) ~= nil):toBe(true)
	end)

	it("strictly types native constructors with prepared static and reactive input components", function()
		local value = makeDoc("Components", library, "Box", {
			{ id = "offset", kind = "value", type = "number", required = true },
			{ id = "rise", kind = "readable", type = "number", required = true },
		})
		value = Doc.change(
			value,
			library,
			"n1",
			"Size",
			{ literal = Design.datatype.literal { 1, { input = "offset" }, 0, { input = "rise" } } }
		)
		local options: Design.EmitOptions = {
			prelude = {
				"local UDim2 = { new = function(_xs: number, xo: number, _ys: number, yo: number): Dimension return { x = xo, y = yo } end }",
			},
		}
		checkRoundTrip(value, library, options, { canonical = false })
	end)

	it("strictly types qualified outer row lists in inline and named row functions", function()
		local pageFields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "rows", type = "list", fields = { { id = "id", type = "string" } } },
		}
		local value = makeDoc("Nested", library, "Pages", {
			{ id = "pages", kind = "readable", type = "list", fields = pageFields, required = true },
		})
		value = Doc.bind(value, library, "n1", { from = "pages", key = "id" })
		local page, rows
		value, page = Doc.insert(value, library, "n1", "Box")
		value, rows = Doc.insert(value, library, page, "Rows")
		value = Doc.bind(value, library, rows, { from = "pages.rows", key = "id" })
		value = Doc.insert(value, library, rows, "Box")
		for _, rowFunctions in { false, true } do
			checkRoundTrip(value, library, { rowFunctions = rowFunctions }, { equal = false, canonical = false })
		end
	end)

	it("strictly types both static root wrappers around one shared content function", function()
		local value = makeDoc("Roots", library, "Box", {
			{ id = "presentation", kind = "value", type = "string", options = { "inline", "panel" }, required = true },
		})
		value = Doc.insert(value, library, "n1", "Box")
		value =
			Doc.setRootVariant(value, library, { input = "presentation", value = "panel", kind = "Panel", props = {} })
		checkRoundTrip(value, library, nil, { canonical = false })
	end)

	it("strictly types forward node references and selected node bindings without casts", function()
		local value = makeDoc("References", library, "Box", {
			{ id = "selected", kind = "readable", type = "string", required = true },
		})
		local flash, target, selected
		value, flash = Doc.insert(value, library, "n1", "Flash")
		value, target = Doc.insert(value, library, "n1", "Box")
		value, selected = Doc.insert(value, library, "n1", "Flash")
		value = Doc.change(value, library, flash, "target", { node = target })
		value = Doc.change(value, library, selected, "target", { nodeFrom = "selected", nodes = { target } })
		local code = checkRoundTrip(value, library, nil, { canonical = false })
		expect(string.find(code, "::", 1, true)):toBeNil()
	end)

	it("emits narrowed native anchors with exact identity and formatter stable bytes", function()
		local typed = cloneLibrary {
			appendPrelude = {
				"type NativeControls = Controls & {\n\tCallout: (string) -> ({ anchor: Target, onRetire: (() -> ())? }) -> Target,\n}",
			},
			parameterType = "NativeControls",
			kinds = {
				Callout = {
					fields = { anchor = { type = "node", reference = "native" }, onRetire = { type = "event" } },
					children = "none",
					call = "UI.Callout",
					build = build,
				},
			},
		}
		local value = makeDoc("Anchored", typed, "Box", { { id = "selected", kind = "value", type = "string" } }, {
			{ id = "onRetire", args = {} },
		})
		local trigger, callout
		value, trigger = Doc.insert(value, typed, "n1", "Button")
		value = Doc.change(value, typed, trigger, "label", { literal = "Help" })
		value, callout = Doc.insert(value, typed, "n1", "Callout")
		value = Doc.change(value, typed, callout, "anchor", { node = trigger })
		value = Doc.change(value, typed, callout, "onRetire", { output = "onRetire" })
		local code = checkRoundTrip(value, typed)
		expect(string.find(code, `assert(refs.{trigger}:peek(), "Node reference is not captured")`, 1, true) ~= nil):toBe(
			true
		)
		expect(string.find(code, "::", 1, true)):toBeNil()
		writeTmp("native-anchor.luau", code)
		expectParseThrows(
			(string.gsub(code, '"Node reference is not captured"', '"Missing"')),
			"assert their capture",
			typed
		)
		writeTmp("native-anchor-missing.luau", Design.emit(Doc.move(value, typed, callout, "n1", 1), typed))
		runTmp(
			"native-anchor-run.luau",
			[[
--!strict
local anchored = require "./native-anchor"
local missing = require "./native-anchor-missing"
local trigger = { name = "trigger" }
local calls, retired = 0, 0
local controls = {
    Box = function(name)
        return function() return { name = name } end
    end,
    Button = function()
        return function() return trigger end
    end,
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
		)
		local current, calloutId: string, triggerId: string = value, callout, trigger
		expect(function()
			Doc.change(current, typed, calloutId, "anchor", { nodeFrom = "selected", nodes = { triggerId } })
		end):toThrow "direct node reference"
		local parent = "n1"
		for _ = 1, 10 do
			value, parent = Doc.insert(value, typed, parent, "Box")
		end
		value = Doc.move(value, typed, callout, parent)
		checkRoundTrip(value, typed, nil, { equal = false })
	end)

	it("emits two typed reference cells with formatter stable bytes", function()
		local typed = cloneLibrary { returnType = "CapturedTarget", appendPrelude = { "type CapturedTarget = Target" } }
		local value = Doc.new("References", typed, "Box")
		for _ = 1, 2 do
			local flash, target
			value, flash = Doc.insert(value, library, "n1", "Flash")
			value, target = Doc.insert(value, library, "n1", "Box")
			value = Doc.change(value, library, flash, "target", { node = target })
		end
		checkRoundTrip(value, typed)
	end)

	it("strictly types distinct root content trees with formatter stable bytes", function()
		local value = makeDoc("Roots", library, "Box", {
			{ id = "presentation", kind = "value", type = "string", options = { "inline", "panel" }, required = true },
		})
		value = Doc.insert(value, library, "n1", "Box")
		value = Doc.insert(value, library, "n2", "Box")
		value.nextId = 5
		value = Doc.setRootVariant(value, library, {
			input = "presentation",
			value = "panel",
			kind = "Panel",
			props = {},
			children = {
				{ id = "n4", kind = "Box", name = "Plain", props = {}, children = {}, hidden = true, locked = true },
			},
		})
		checkRoundTrip(value, library)
	end)

	it("strictly types enum row roots and bound item tags in inline and named rows", function()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "kind", type = "string", options = { "button", "notice", "stack" } },
			{ id = "text", type = "string" },
			{ id = "tags", type = "list", luauType = "Tags" },
		}
		local value = makeDoc("Rows", library, "Choices", {
			{ id = "rows", kind = "readable", type = "list", fields = fields, required = true },
		})
		value = Doc.bind(value, library, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, library, "n1", "Button")
		value = Doc.change(value, library, "n2", "label", { item = "text" })
		value.root.children[1].nameField = "id"
		value = Doc.bindTags(value, library, "n2", { item = "tags" })
		value.nextId = 4
		value = Doc.setRowVariant(value, library, "n2", {
			item = "kind",
			cases = {
				{ value = "notice", kind = "Notice", props = { text = { item = "text" } }, children = {} },
				{
					value = "stack",
					kind = "Box",
					props = {},
					children = {
						{ id = "n3", kind = "Box", name = "Content", props = {}, children = {}, hidden = true },
					},
				},
			},
		})
		for _, tagField in { "tags", "text" } do
			value = Doc.bindTags(value, library, "n2", { item = tagField })
			for _, rowFunctions in { false, true } do
				checkRoundTrip(value, library, { rowFunctions = rowFunctions })
			end
		end
	end)

	it("annotates a row function whose variants build different kinds so strict analysis accepts it", function()
		local mixed = variantLibrary()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "kind", type = "string", options = { "button", "notice" } },
			{ id = "text", type = "string" },
		}
		local value = makeDoc("Mixed", mixed, "Choices", {
			{ id = "rows", kind = "readable", type = "list", fields = fields, required = true },
		})
		value = Doc.bind(value, mixed, "n1", { from = "rows", key = "id" })
		value = Doc.insert(value, mixed, "n1", "Button")
		value = Doc.change(value, mixed, "n2", "label", { item = "text" })
		value = Doc.setRowVariant(value, mixed, "n2", {
			item = "kind",
			cases = { { value = "notice", kind = "Notice", props = { text = { item = "text" } }, children = {} } },
		})
		for _, rowFunctions in { true, false } do
			local code = checkRoundTrip(value, mixed, { rowFunctions = rowFunctions })
			expect(code):toContain "RowsItem>): Target\n"
		end
	end)

	it("keeps a template prop on either root when root variants share their content", function()
		local mixed = variantLibrary()
		local inputs: { Design.Input } = {
			{ id = "presentation", kind = "value", type = "string", options = { "inline", "sheet" }, required = true },
		}
		for _, sheetFirst in { false, true } do
			local value = makeDoc("Shared", mixed, "Sheet", inputs)
			local content, body, heading
			value, content = Doc.insert(value, mixed, "n1", "Box")
			value, body = Doc.insert(value, mixed, content, "Notice")
			value = Doc.change(value, mixed, body, "text", { literal = "Body" })
			value, heading = Doc.content(value, mixed, "n1", "header", "Notice")
			value = Doc.rename(value, mixed, heading, "Heading")
			value = Doc.change(value, mixed, heading, "text", { literal = "Title" })
			local props: { [string]: Design.Value } = {}
			if not sheetFirst then
				props = value.root.props
				value.root.props = {}
				value.root.kind = "Box"
			end
			value = Doc.setRootVariant(value, mixed, {
				input = "presentation",
				value = "sheet",
				kind = if sheetFirst then "Box" else "Sheet",
				props = props,
			})
			local code, parsed = checkRoundTrip(value, mixed, nil, { equal = false })
			expect(code):toContain 'header = UI.Notice "Heading"'
			expect(code):toContain "rootContent(),"
			type Built = { kind: string, name: string, children: { Built }, header: Built? }
			local made: { Built } = {}
			local function find(v: unknown): Built?
				for _, record in made do
					if record == v then
						return record
					end
				end
				return nil
			end
			local recording = table.clone(mixed)
			recording.kinds = {}
			for name, kind in mixed.kinds do
				local copied = table.clone(kind)
				copied.build = function(
					built: { [string]: Design.Resolved },
					children: { unknown },
					label: string
				): unknown
					local nodes: { Built } = {}
					for _, child in children do
						local found = find(child)
						if found then
							table.insert(nodes, found)
						end
					end
					local header = built.header
					local record: Built = {
						kind = name,
						name = label,
						children = nodes,
						header = if header then find(header.value) else nil,
					}
					table.insert(made, record)
					return record
				end
				recording.kinds[name] = copied
			end
			for _, option in { "inline", "sheet" } do
				local rendered = assert(find(Design.render(parsed, recording, { inputs = { presentation = option } })))
				local sheet = (option == "sheet") ~= sheetFirst
				expect(rendered.kind):toBe(if sheet then "Sheet" else "Box")
				expect(#rendered.children):toBe(1)
				expect(rendered.children[1].kind):toBe "Box"
				local header = rendered.header
				expect(if header then header.name else nil):toBe(if sheet then "Heading" else nil)
			end
		end
	end)

	it("strictly types input tags and caller slots at their layout positions", function()
		local value = makeDoc("Slots", library, "Box", {
			{ id = "body", kind = "value", type = "slot", required = true },
			{ id = "paint", kind = "readable", type = "string", required = true },
		})
		value = Doc.insert(value, library, "n1", "Box")
		value = Doc.insertSlot(value, library, "n1", "body")
		value = Doc.insert(value, library, "n1", "Box")
		value = Doc.bindTags(value, library, "n1", { input = "paint" })
		for _, list in { false, true } do
			value.contract.inputs[2].type = if list then "list" else "string"
			value.contract.inputs[2].luauType = if list then "Tags" else nil
			for _, required in { true, false } do
				value.contract.inputs[1].required = if required then true else nil
				checkRoundTrip(value, library)
			end
		end
	end)

	it("types native slot results independently of the UI root and preserves optional factories", function()
		local typed = cloneLibrary {
			appendPrelude = {
				"type Model = { parts: number }",
				"type StageControls = Controls & {\n\tStage: (string) -> ({ model: (() -> Model)?, content: () -> Model }) -> Target,\n}",
			},
			parameterType = "StageControls",
			kinds = {
				Stage = {
					fields = { model = { type = "content" }, content = { type = "content" } },
					children = "none",
					call = "UI.Stage",
					build = build,
				},
			},
		}
		local value = makeDoc("Stage", typed, "Box", {
			{ id = "model", kind = "value", type = "slot", luauType = "Model" },
			{ id = "content", kind = "value", type = "slot", luauType = "Model", required = true },
		})
		value = Doc.insert(value, typed, "n1", "Stage")
		value = Doc.change(value, typed, "n2", "model", { input = "model" })
		value = Doc.change(value, typed, "n2", "content", { input = "content" })
		local code = checkRoundTrip(value, typed)
		expect(string.find(code, "model: (() -> Model)?", 1, true) ~= nil):toBe(true)
		expect(string.find(code, "content: () -> Model", 1, true) ~= nil):toBe(true)
		local bad = Doc.copy(value)
		bad.contract.inputs[1].kind = "readable"
		expect(function()
			Doc.validate(bad, typed)
		end):toThrow "must be a value"
		bad = Doc.copy(value)
		bad.contract.inputs[1].luauType = "Model | Target"
		expect(function()
			Doc.validate(bad, typed)
		end):toThrow()
	end)

	it("passes a plain list to keyed through a readable body", function()
		local typed = cloneLibrary { keyed = "Core.keyed" }
		local value = makeDoc("List", typed, "Box", {
			{
				id = "items",
				kind = "value",
				type = "list",
				fields = { { id = "id", type = "string" } },
				required = true,
			},
		})
		value = Doc.insert(value, typed, "n1", "Box")
		value = Doc.bind(value, typed, "n1", { from = "items", key = "id" })
		for _, named in { false, true } do
			local code = checkRoundTrip(value, typed, { rowFunctions = named }, { equal = false })
			expect(string.find(code, "from = function()", 1, true) ~= nil):toBe(true)
		end
	end)

	it("emits one named row for a list inside a page factory", function()
		local value = makeDoc("Catalog", library, "Book", {
			{
				id = "items",
				kind = "readable",
				type = "list",
				fields = { { id = "id", type = "string" } },
				required = true,
			},
		})
		value.root.children = {
			{
				id = "n2",
				name = "Content",
				kind = "Rows",
				props = {},
				bind = { from = "items", key = "id" },
				children = { { id = "n3", name = "Entry", kind = "Box", props = {}, children = {} } },
			},
		}
		value.nextId = 4
		value = Doc.change(value, library, "n1", "pages", {
			literal = { { label = "Entries", content = { ["$template"] = "n2" } } },
		})
		local code = checkRoundTrip(value, library, { rowFunctions = true }, { equal = false })
		local _, count = string.gsub(code, "local function EntryRow", "")
		expect(count):toBe(1)
	end)

	it("strictly types input labels beside document owned page factories", function()
		local value = makeDoc("Pages", library, "Book", {
			{ id = "title", kind = "value", type = "string", required = true },
		})
		value.root.children = { { id = "n2", name = "Page", kind = "Box", props = {}, children = {} } }
		value.nextId = 3
		value = Doc.change(value, library, "n1", "pages", {
			literal = { { label = { ["$input"] = "title" }, content = { ["$template"] = "n2" } } },
		})
		checkRoundTrip(value, library)
	end)
end)

return nil
