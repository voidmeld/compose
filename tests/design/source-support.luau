--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Design = require "../../src/design"
local Fixture = require "./design-support"
local Test = require "../harness"

local expect, kind = Test.expect, Fixture.kind

type InputKind = "value" | "readable" | "cell"
type Check = "equal" | "canonical"

local CORE = 'local Core = require "../src/core"'
local TARGET = "type Target = { name: string }"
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
	local copy = Fixture.withKinds(library, kinds)
	copy.prelude = table.clone(library.prelude)
	return copy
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

local function tools(scope: string)
	local function writeTmp(name: string, source: string): string
		fs.createDirectory(".worker-tmp", { makeParents = true })
		local path = ".worker-tmp/" .. name
		fs.writeStringToFile(path, source)
		return path
	end
	local function analyze(code: string)
		local path = writeTmp(scope .. "-emitted.luau", code)
		local result = process.run { "luau-lsp", "analyze", "--flag:LuauSolverV2=true", "--platform=standard", path }
		expect(string.find(result.stdout .. result.stderr, "TypeError", 1, true)):toBeNil()
		expect(result.ok):toBe(true)
	end
	local function formatted(code: string, arguments: { string }): string
		local path = writeTmp(scope .. "-format.luau", code)
		local argv = { "stylua" }
		table.move(arguments, 1, #arguments, 2, argv)
		table.insert(argv, path)
		expect(process.run(argv).ok):toBe(true)
		return fs.readFileToString(path)
	end
	local function sortedRequires(code: string): string
		return formatted(code, { "--config-path", writeTmp(scope .. "-sorted-requires.toml", SORTED_REQUIRES) })
	end
	local function canonical(code: string)
		expect(formatted(code, {})):toBe(code)
		expect(sortedRequires(code)):toBe(code)
	end
	local function runTmp(name: string, source: string)
		local ran = process.run { "lute", "run", writeTmp(name, source) }
		expect(ran.ok, ran.stdout .. ran.stderr):toBe(true)
	end
	local function checkRoundTrip(
		draft: Fixture.Draft,
		options: Design.EmitOptions?,
		...: Check
	): (string, Design.Document)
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
	return {
		writeTmp = writeTmp,
		analyze = analyze,
		sortedRequires = sortedRequires,
		canonical = canonical,
		runTmp = runTmp,
		checkRoundTrip = checkRoundTrip,
	}
end

return {
	CORE = CORE,
	TARGET = TARGET,
	TEXT = TEXT,
	CONTENT = CONTENT,
	EVENT = EVENT,
	idField = idField,
	textField = textField,
	templateType = templateType,
	library = library,
	withKinds = withKinds,
	tools = tools,
	ROW_FORMS = ROW_FORMS,
	withPrelude = function(prelude: { string }): Design.Library
		local copy = withKinds {}
		copy.prelude = prelude
		return copy
	end,
	withControls = function(name: string, declarations: { string }, kinds: { [string]: Design.Kind }): Design.Library
		local copy = withKinds(kinds)
		copy.parameterType = name
		table.move(declarations, 1, #declarations, #copy.prelude + 1, copy.prelude)
		return copy
	end,
	input = function(
		id: string,
		inputKind: InputKind,
		valueType: Design.InputType,
		luauType: string?,
		options: { string }?
	): Design.Input
		return { id = id, kind = inputKind, type = valueType, required = true, luauType = luauType, options = options }
	end,
	swap = function(code: string, pattern: string, replacement: string): string
		return (string.gsub(code, pattern, function(): string
			return replacement
		end))
	end,
	expectParseThrows = function(code: string, message: string, lib: Design.Library?)
		expect(function()
			Design.parse(code, lib or library)
		end):toThrow(message)
	end,
}
