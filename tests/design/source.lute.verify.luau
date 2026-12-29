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
local TEXT, CONTENT = Source.TEXT, Source.CONTENT
local library, withKinds, withPrelude, withControls =
	Source.library, Source.withKinds, Source.withPrelude, Source.withControls
local input, swap, expectParseThrows = Source.input, Source.swap, Source.expectParseThrows
local tools = Source.tools "design-source"
local writeTmp, runTmp, checkRoundTrip = tools.writeTmp, tools.runTmp, tools.checkRoundTrip
local analyze, canonical, sortedRequires = tools.analyze, tools.canonical, tools.sortedRequires

local BOX_CONTROLS = "type Controls = { Box: (string) -> ({ [number]: Target? }) -> Target }"

local function reemits(code: string, lib: Design.Library, options: Design.EmitOptions?): Design.Document
	local parsed = Design.parse(code, lib)
	expect(Design.emit(parsed, lib, options)):toBe(code)
	return parsed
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
		local rows = Fixture.listInput("rows", { Source.idField, Source.textField }, true)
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
end)

return nil
