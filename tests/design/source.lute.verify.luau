--!strict
local fs = require "@std/fs"
local process = require "@lute/process"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Fixture = require "./design-support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc, kind = Design.document, Fixture.kind

type InputKind = "value" | "readable" | "cell"
type Check = "equal" | "canonical"

local CORE = 'local Core = require "../src/core"'
local TARGET = "type Target = { name: string }"
local BOX_CONTROLS = "type Controls = { Box: (string) -> ({ [number]: Target? }) -> Target }"
local ROW_FORMS: { Design.EmitOptions } = { { rowFunctions = false }, { rowFunctions = true } }
local TEXT: Design.Field, CONTENT: Design.Field, EVENT: Design.Field =
	{ type = "string" }, { type = "content" }, { type = "event" }
local idField: Design.ItemField, textField: Design.ItemField =
	{ id = "id", type = "string" }, { id = "text", type = "string" }

local function templateKind(name: string): Design.Kind
	local made = kind(name, {}, "template")
	made.source, made.key, made.template = "from", "key", "render"
	return made
end
local function templateType(name: string, item: string): string
	local props = `from: Core.Source<\{ {item} }>, key: string, render: (Core.ReadOnlyValue<{item}>) -> Target`
	return `\t{name}: (\n\t\tstring\n\t) -> (\{ {props} }) -> Target,`
end

local library = Fixture.library {
	Box = kind("Box", { Size = { type = "datatype", datatype = "UDim2" } }, "list"),
	Flash = kind("Flash", { target = { type = "node" } }),
	Trailing = kind("Trailing", { item = { type = "value", luauType = "Target" } }),
	Button = kind("Button", { label = TEXT }),
	Notice = kind("Notice", { text = TEXT }),
	Book = kind("Book", { pages = { type = "value", luauType = "{ PageRecord }" } }),
	Panel = kind("Panel", {}, "slot"),
	Pages = templateKind "Pages",
	Rows = templateKind "Rows",
	Choices = templateKind "Choices",
}
library.name, library.parameterType, library.returnType = "Typed", "Controls", "Target"
library.readable, library.cell, library.newCell = "Core.ReadOnlyValue", "Core.Value", "Core.cell"
library.tags = { call = "UI.tag", apply = function() end }
library.kinds.Panel.slot = "content"
library.prelude = {
	CORE,
	TARGET,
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
	templateType("Pages", "Page"),
	templateType("Rows", "Row"),
	templateType("Choices", "Choice"),
	"}",
}

local function withKinds(kinds: { [string]: Design.Kind }): Design.Library
	local copy = table.clone(library)
	copy.prelude, copy.kinds = table.clone(library.prelude), table.clone(library.kinds)
	for name, added in kinds do
		copy.kinds[name] = added
	end
	return copy
end
local function withPrelude(prelude: { string }): Design.Library
	local copy = withKinds {}
	copy.prelude = prelude
	return copy
end
local function withControls(name: string, declarations: { string }, kinds: { [string]: Design.Kind }): Design.Library
	local copy = withKinds(kinds)
	copy.parameterType = name
	table.move(declarations, 1, #declarations, #copy.prelude + 1, copy.prelude)
	return copy
end

local function input(
	id: string,
	inputKind: InputKind,
	valueType: Design.InputType,
	luauType: string?,
	options: { string }?
): Design.Input
	return { id = id, kind = inputKind, type = valueType, required = true, luauType = luauType, options = options }
end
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

local function writeTmp(name: string, source: string): string
	fs.createDirectory(".worker-tmp", { makeParents = true })
	local path = ".worker-tmp/" .. name
	fs.writeStringToFile(path, source)
	return path
end
local function analyze(code: string)
	local path = writeTmp("design-source-emitted.luau", code)
	local result = process.run { "luau-lsp", "analyze", "--flag:LuauSolverV2=true", "--platform=standard", path }
	expect(string.find(result.stdout .. result.stderr, "TypeError", 1, true)):toBeNil()
	expect(result.ok):toBe(true)
end

local SORTED_REQUIRES = [[
syntax = "Luau"
indent_type = "Tabs"
indent_width = 4
column_width = 120
quote_style = "AutoPreferDouble"
call_parentheses = "Input"
collapse_simple_statement = "Never"

[sort_requires]
enabled = true
]]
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

local function swap(code: string, pattern: string, replacement: string): string
	return (string.gsub(code, pattern, function(): string
		return replacement
	end))
end
local function reemits(code: string, lib: Design.Library, options: Design.EmitOptions?): Design.Document
	local parsed = Design.parse(code, lib)
	expect(Design.emit(parsed, lib, options)):toBe(code)
	return parsed
end
local function checkRoundTrip(draft: Fixture.Draft, options: Design.EmitOptions?, ...: Check): (string, Design.Document)
	local skipped: { string } = { ... }
	local code, parsed = draft.source(options)
	if not table.find(skipped, "equal") then
		expect(parsed):toEqual(draft.doc)
	end
	if not table.find(skipped, "canonical") then
		canonical(code)
	end
	analyze(code)
	return code, parsed
end
local function expectParseThrows(code: string, message: string, lib: Design.Library?)
	expect(function()
		Design.parse(code, lib or library)
	end):toThrow(message)
end

local noticeRow: Design.VariantCase =
	{ value = "notice", kind = "Notice", props = { text = { item = "text" } }, children = {} }
local function rowVariant(draft: Fixture.Draft, ...: Design.VariantCase)
	draft.doc = Doc.setRowVariant(draft.doc, draft.library, "n2", { item = "kind", cases = { ... } })
end
local function rootVariant(draft: Fixture.Draft, variant: Design.RootVariant)
	draft.doc = Doc.setRootVariant(draft.doc, draft.library, variant)
end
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
	it("names the caller input form for computed metric calls", function()
		local metrics = withKinds { Button = kind("Button", { textSize = { type = "number", tokens = true } }) }
		metrics.token = "UI.token"
		local draft = Fixture.draft("Metrics", metrics, "Button")
		draft.set("n1", { textSize = { literal = 17 } })
		local code = Design.emit(draft.doc, metrics)
		local message =
			"Metrics.size is custom code; compute it in the caller and bind props.<input> or a library token"
		for _, call in { 'Metrics.size(UI, 17, "control")', "Metrics.size(UI, 48)" } do
			expectParseThrows(swap(code, "textSize = 17", `textSize = {call}`), message, metrics)
		end
		draft.set("n1", { textSize = { token = "controlSize" } })
		draft.source()
	end)
	it("names typed readable inputs for environment layout functions", function()
		local draft = Fixture.draft("Layout", library, "Box", { input("size", "readable", "record", "Dimension") })
		draft.set("n1", { Size = { input = "size" } })
		local code = draft.source()
		local message =
			"Layout functions use a typed readable input: compute the value in the caller and bind props.<input>"
		local bindings = {
			"function(use: Core.Use): Dimension return use(environment.safeInsets) end",
			"function(use) return UDim2.fromOffset(use(environment.safeInsets).left, 0) end",
			"function(use: Core.Use): Dimension local insets = use(environment.safeInsets) return UDim2.fromOffset(insets.left, insets.top) end",
			"function(use: Core.Use): Dimension refreshLayout() return use(environment.safeInsets) end",
		}
		for _, binding in bindings do
			expectParseThrows(swap(code, "Size = props.size", `Size = {binding}`), message)
		end
		for _, helper in { "Position", "Size", "frame" } do
			local declarations = {
				`local function {helper}(use) return use(environment.safeInsets) end`,
				`local function {helper}(use: Core.Use): Dimension return use(environment.safeInsets) end`,
				`local {helper}: (Core.Use) -> Dimension = function(use) return use(environment.safeInsets) end`,
			}
			for _, declaration in declarations do
				expectParseThrows(swap(code, "\n\treturn UI.Box", `\n\t{declaration}\n\treturn UI.Box`), message)
			end
		end
		analyze(code)
	end)
	it("reads declared row parameters in button glyphs and item fields", function()
		local glyphs = withKinds { Button = kind("Button", { label = TEXT, item = TEXT, glyph = CONTENT }) }
		local rows = Fixture.listInput("rows", { idField, textField }, true)
		local draft = Fixture.draft("Buttons", glyphs, "Choices", { rows })
		draft.bind("n1", "rows", "id")
		draft.add("n1", "Button", { label = { item = "text" }, item = { item = "id" } })
		local glyph = draft.content("n2", "glyph", "Notice")
		draft.set(glyph, { text = { item = "text" } })
		for _, options in ROW_FORMS do
			local code = Design.emit(draft.doc, glyphs, options)
			local custom = swap(swap(code, "current", "entry"), "function%(use%)", "function(use: Core.Use): string")
			local parsed = Design.parse(custom, glyphs)
			expect(parsed):toEqual(draft.doc)
			expect(Design.emit(parsed, glyphs, options)):toBe(code)
			local edited = Doc.change(parsed, glyphs, glyph, "text", { literal = "Edited" })
			expect(Design.parse(Design.emit(edited, glyphs, options), glyphs)):toEqual(edited)
			expect(edited.root.children[1].props.item):toEqual { item = "id" }
			expectParseThrows(swap(custom, "entry", "props"), "Row parameters must not shadow Design inputs", glyphs)
		end
	end)
	it("names the current item form for external row lookups", function()
		local code = [[
local _design = { name = "Rows", contract = { inputs = {}, outputs = {} } }
return function(UI, props)
    return UI.Button "Row" { label = function(use) return use(external).label end }
end
]]
		expectParseThrows(
			code,
			"Item bindings read the declared row parameter; use function(use) return use(current).field end and prepare computed fields in the caller"
		)
	end)
	it("round trips readable button row inputs and glyph content", function()
		local images = withKinds {
			Button = kind("Button", { label = TEXT, row = { type = "value" }, glyph = CONTENT }),
			AsyncImage = kind("AsyncImage", { Visible = { type = "boolean" }, failureLabel = TEXT, source = TEXT }),
		}
		local draft = Fixture.draft("Reward", images, "Button", {
			input("label", "readable", "string"),
			input("image", "readable", "image"),
			input("hasImage", "cell", "boolean"),
		})
		draft.set("n1", { label = { input = "label" }, row = { literal = { title = { ["$input"] = "label" } } } })
		local glyph = draft.content("n1", "glyph", "AsyncImage")
		draft.rename(glyph, "ItemIconImage")
		draft.set(glyph, { Visible = { input = "hasImage" }, failureLabel = { literal = "" } })
		draft.set(glyph, { source = { input = "image" } })
		local code = draft.source()
		local function formula(source: string, field: string, name: string): string
			return swap(source, `{field} = props.{name}`, `{field} = function(use) return use(props.{name}) end`)
		end
		local custom = formula(formula(code, "label", "label"), "source", "image")
		local parsed = Design.parse(formula(custom, "Visible", "hasImage"), images)
		expect(parsed):toEqual(draft.doc)
		expect(Design.emit(parsed, images)):toBe(code)
		local edited = Doc.change(parsed, images, glyph, "failureLabel", { literal = "Missing" })
		expect(Design.parse(Design.emit(edited, images), images)):toEqual(edited)
		local static = Doc.copy(draft.doc)
		static.contract.inputs[1].kind = "value"
		local message = "Input formulas read a declared readable or cell input"
		expectParseThrows(formula(Design.emit(static, images), "label", "label"), message, images)
	end)
	it("restores the enclosing row after nested row content", function()
		local code = [[
local _design = {
    name = "Nested",
    contract = { inputs = { { id = "pages", kind = "readable", type = "list", required = true, fields = {
        { id = "id", type = "string" },
        { id = "rows", type = "list", fields = { { id = "id", type = "string" } } },
    } } }, outputs = {} },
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
		expectParseThrows(swap(code, "use%(entry%)", "use(page)"), "Item bindings read the declared row parameter")
	end)
	it("preserves static type import paths and deduplicates library declarations", function()
		local value = Doc.new("Imports", library, "Button")
		local static = {
			'local Roles = require "./button-roles"',
			"local Roles = require(script.Parent.Button)",
			'local Roles = require(script.Parent["button-roles"])',
			'local Roles = require(game:GetService("ReplicatedStorage").Controls.Button)',
		}
		for _, declaration in static do
			local code = Design.emit(value, library, { prelude = { declaration } })
			expect(reemits(code, library).typeImports):toEqual { declaration }
			canonical(code)
		end
		local code = Design.emit(value, library)
		local parenthesized = Design.parse(swap(code, 'require "../src/core"', 'require("../src/core")'), library)
		expect(parenthesized.typeImports):toBeNil()
		expect(Design.emit(parenthesized, library)):toBe(code)
		local configured = withControls("Controls", { "local Config = require(resolveConfig())" }, {})
		expect(reemits(Design.emit(value, configured), configured).typeImports):toBeNil()
		local computed = {
			"local Roles = require(resolveRoles())",
			'local Roles = require(script:FindFirstChild("Roles"))',
			'local Roles = require("./button-roles").choose()',
		}
		for _, declaration in computed do
			local custom = string.gsub(code, "export type Props", declaration .. "\n\nexport type Props", 1)
			expectParseThrows(custom, "Type imports require a static module path")
		end
	end)
	it("emits import declarations in the order a formatter that sorts requires keeps", function()
		local ordered = withPrelude {
			'local Players = game:GetService "Players"',
			'local Assets = game:GetService "AssetService"',
			CORE,
			TARGET,
			BOX_CONTROLS,
			'local Zone = require "./zone"',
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
			CORE,
			TARGET,
			BOX_CONTROLS,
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
		expect(Design.emit(reemits(code, ordered), ordered, { prelude = supplied })):toBe(code)
		local unsorted = table.clone(ordered.prelude)
		table.move(supplied, 1, #supplied, #unsorted + 1, unsorted)
		local previous = "--!strict\n\n" .. table.concat(unsorted, "\n") .. "\n\n" .. string.sub(code, #header + 1)
		expect(previous == code):toBe(false)
		expect(sortedRequires(previous)):toBe(code)
		expect(Design.emit(Design.parse(previous, ordered), ordered)):toBe(code)
		local dependent = withPrelude {
			'local Packages = require "./packages"',
			"",
			"local Core = require(Packages.Core)",
			'local Late = require "./late"',
			'local Inner = require("./inner").inner',
			'local Early = require "./early"',
			TARGET,
			BOX_CONTROLS,
		}
		local kept = Design.emit(Doc.new("Kept", dependent, "Box"), dependent)
		local keptHeader = "--!strict\n\n" .. table.concat(dependent.prelude, "\n") .. "\n\n"
		expect(string.sub(kept, 1, #keptHeader)):toBe(keptHeader)
		canonical(kept)
		reemits(kept, dependent)
	end)
	it("emits sequence steps and an empty prelude with formatter stable bytes", function()
		local sequenced = withControls("Sequenced", {
			"type Player = { play: () -> () }",
			"type Step = {\n\tdelay: string?,\n\tduration: string?,\n\teasing: string?,\n\tsample: (() -> ())?,\n\tonStart: (() -> ())?,\n\tonEnd: (() -> ())?,\n}",
			"type Sequenced = Controls & {\n\tsequence: ({ steps: { Step } }) -> Player,\n\ttoward: (Core.Value<number>, number) -> () -> (),\n}",
		}, {})
		sequenced.sequence = {
			call = "UI.sequence",
			toward = "UI.toward",
			build = function(): Design.Player
				return { play = function() end }
			end,
		}
		local draft = Fixture.draft("Reveal", sequenced, "Box", {}, { { id = "onRevealed" } })
		draft.state {
			{ id = "glow", type = "number", initial = 0 },
			{ id = "open", type = "boolean", initial = false },
		}
		local long: Design.SequenceStep = { state = "glow", to = 0.5, output = "onRevealed" }
		long.delay, long.duration = "aDelayTokenWithALongName", "aDurationTokenWithALongName"
		long.easing = "anEasingTokenWithALongName"
		local steps: { Design.SequenceStep } = {
			{ duration = "glide", easing = "standard", state = "glow", to = 1 },
			{ delay = "short", state = "open", to = true, output = "onRevealed" },
			long,
		}
		draft.doc = Doc.setSequences(draft.doc, sequenced, { { id = "reveal", autoplay = true, steps = steps } })
		checkRoundTrip(draft)
		local bare = withPrelude {}
		local plain = Design.emit(Doc.new("Bare", bare, "Box"), bare)
		expect(string.sub(plain, 1, 28)):toBe "--!strict\n\nexport type Props"
		reemits(plain, bare)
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
		local role: Design.Field = { type = "choice", options = { "ordinary", "primary" } }
		local controls = Fixture.library { Button = kind("Button", { role = role }) }
		controls.name, controls.parameterType, controls.returnType = "Roles", "Facade.Controls", "Facade.Target"
		controls.readable, controls.cell, controls.newCell = "Core.ReadOnlyValue", "Core.Value", nil
		controls.prelude = { CORE, 'local Facade = require "./role-controls"' }
		local inputs = { input("role", "readable", "string", "Roles.ButtonRole") }
		local draft = Fixture.draft("Action", controls, "Button", inputs)
		draft.set("n1", { role = { input = "role" } })
		local declaration = 'local Roles = require "./button-roles"'
		local code = Design.emit(draft.doc, controls, { prelude = { declaration } })
		local parsed = reemits(code, controls)
		expect(parsed.typeImports):toEqual { declaration }
		expect({ parsed.root.kind, parsed.root.props.role.input }):toEqual { "Button", "role" }
		expect(Design.emit(parsed, controls, { prelude = { declaration } })):toBe(code)
		local copied = Doc.copy(parsed)
		table.clear(assert(copied.typeImports))
		expect(parsed.typeImports):toEqual { declaration }
		Core.withRootOwner(function()
			local session = Design.session(controls, draft.doc)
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
			expect(reemits(code, controls).root.name):toBe "Confirm"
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
		rootVariant(draft, { input = "presentation", value = "panel", kind = "Panel", props = {} })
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
		rootVariant(
			draft,
			{ input = "presentation", value = "panel", kind = "Panel", props = {}, children = { plain } }
		)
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
		rowVariant(draft, noticeRow, { value = "stack", kind = "Box", props = {}, children = { hidden } })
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
		rowVariant(draft, noticeRow)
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
			rootVariant(draft, { input = "presentation", value = "sheet", kind = other, props = props })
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
