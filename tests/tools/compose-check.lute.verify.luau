--!strict

local Support = require "../support"
local Test = require "../harness"
local fs = require "@std/fs"
local process = require "@lute/process"
local readableRules = require "../../tools/lib/readable-rules"
local consumerRules = require "../../tools/lib/consumer-rules"
local Author = require "../../authoring"
local Walk = require "@verify/src/checks/walk"

local describe, it, expect = Test.describe, Test.it, Test.expect

local STAGE = "build/compose-check-spec"

local function stage(files: { [string]: string })
	process.run { "rm", "-rf", STAGE }
	process.run { "mkdir", "-p", STAGE }
	for name, contents in files do
		local full = STAGE .. "/" .. name
		local directory = string.match(full, "^(.*)/[^/]+$")
		if directory ~= nil then
			process.run { "mkdir", "-p", directory }
		end
		fs.writeStringToFile(full, contents)
	end
end

local function run(extra: { string }?, root: string?): (boolean, string)
	local argv = { "lute", "run", "tools/compose-check.luau", "--root", root or STAGE }
	if extra ~= nil then
		for _, argument in extra do
			table.insert(argv, argument)
		end
	end
	local result = process.run(argv)
	return result.ok, result.stdout .. result.stderr
end

local function check(files: { [string]: string }, extra: { string }?, root: string?): (boolean, string)
	stage(files)
	local ok, output = run(extra, root)
	process.run { "rm", "-rf", STAGE }
	return ok, output
end

local function generatedRegistrySource(): string
	return Author.bake.registryModule {
		name = "PropRegistry",
		set = Author.set {
			name = "props",
			idKey = "id",
			entries = { { id = "torch", model = "TorchA" } },
		},
		mapping = {
			{ field = "id", attribute = "PropId" },
			{ field = "model", attribute = "PropModel" },
		},
	}
end

type Source = string | { [string]: string }
type Options = { extra: { string }?, root: string?, excludes: { string }? }

local function expects(name: string, source: Source, passes: boolean, contains: { string }, options: Options?)
	it(name, function()
		local files = if type(source) == "string" then { ["screen.luau"] = source } else source
		local settings: Options = options or {}
		local ok, output = check(files, settings.extra, settings.root)
		expect(ok):toBe(passes)
		for _, fragment in contains do
			expect(output):toContain(fragment)
		end
		for _, fragment in settings.excludes or {} do
			expect(string.find(output, fragment, 1, true)):toBe(nil)
		end
	end)
end

local function clean(name: string, source: Source, options: Options?)
	expects(name, source, true, { "nothing found" }, options)
end

local function warns(name: string, source: Source, contains: { string }, options: Options?)
	expects(name, source, true, contains, options)
end

local function rejects(name: string, source: Source, contains: { string }, options: Options?)
	expects(name, source, false, contains, options)
end

describe("compose-check", function()
	clean(
		"accepts ordinary calls whose argument is named scope",
		"local scope = {}\nlocal refused = Generate.isRefusal(scope)\nreturn json.serialize(scope), refused\n"
	)
	rejects(
		"reports an invalid cell destructuring with a code and a fix, and exits non-zero",
		"local level, setter = Compose.cell(0)\n",
		{ "CMP016", "certain", "Compose.cell(x)", "screen.luau:1" }
	)
	warns(
		"marks the heuristic rule as likely and does not fail on it alone",
		"local label = title(use)\n",
		{ "CMP011", "likely", "false positive" }
	)
	clean(
		"does not report a reactive body called with the reader",
		"local rows = render(use)\nlocal value = source(use)\n"
	)
	clean(
		"recognizes unique immutable local function calls without body naming conventions",
		"return function()\n\tlocal function measure(use: Reader): number return use(size) end\n\tlocal function extent(use) return measure(use) + 8 end\n\tlocal props = { Height = extent, Width = measure }\n\treturn function(use) return extent(use), measure(use), props end\nend\n",
		{ extra = { "--code", "CMP011" } }
	)
	warns(
		"does not bind masked declarations from comments and strings",
		'local text = "local function measure(use) return 0 end"\n-- local function measure(use) return 0 end\nreturn measure(use)\n',
		{ "CMP011" },
		{ extra = { "--code", "CMP011" } }
	)
	rejects(
		"reports every occurrence, not just the first",
		"local a, setA = Compose.cell(0)\nlocal b, setB = Compose.cell(0)\n",
		{ "screen.luau:1", "screen.luau:2" }
	)
	clean(
		"skips a vendored copy of Compose",
		{ ["vendor/compose/thing.luau"] = "local value, setter = Compose.cell(0)\n" }
	)
	rejects(
		"filters to one code",
		"title(use)\nlocal value, setter = Compose.cell(0)\n",
		{ "CMP016" },
		{ extra = { "--code", "CMP016" }, excludes = { "CMP011" } }
	)
	rejects(
		"requires option tables for structure through documented aliases",
		"local C = require(Packages.compose.core)\nlocal keyed = C.keyed\nlocal ordered = C.OrderedCollection\nkeyed(entries, Row, keyOf)\nordered(items, Row)\n",
		{ "CMP017", "screen.luau:4", "screen.luau:5" }
	)
	rejects(
		"rejects unknown keyed and ordered option fields",
		"local keyed = Compose.keyed\nlocal ordered = Compose.OrderedCollection\nlocal a = keyed { from = rows, keyOf = id, render = Row }\nlocal b = ordered { from = rows, magic = 2, render = Row }\n",
		{ "CMP018", "keyOf", "magic" }
	)
	rejects(
		"rejects unknown options on every high-level composition primitive",
		'Compose.OrderedCollection { from = rows, render = Row, magic = true }\nCompose.TileCollection { viewport = camera, tileSize = size, read = tileAt, render = Tile, wrap = true }\nCompose.LayerStack { from = layers, render = Layer, retain = "all" }\nCompose.MountBudget { from = work, mountsPerFrame = 2, render = Item, defer = true }\nCompose.createFocusScope { from = actions, select = keyOf }\nCompose.createPool { create = make, destroy = drop, capacity = 4 }\n',
		{ "magic", "wrap", "retain", "defer", "select", "capacity" }
	)
	clean(
		"accepts canonical high-level composition forms",
		'local OrderedCollection = Compose.OrderedCollection\nOrderedCollection { from = rows, key = keyOf, render = Row }\nCompose.TileCollection { viewport = camera, tileSize = size, read = tileAt, render = Tile, overscan = 1 }\nCompose.LayerStack { from = layers, key = keyOf, retention = "all", render = Layer }\nCompose.MountBudget { from = work, key = keyOf, priority = priorityOf, mountsPerFrame = 2, render = Item }\nCompose.createFocusScope { from = actions, key = keyOf, disabled = disabled, position = positionOf, wrap = true }\nCompose.createPool { create = make, reset = reset, destroy = drop, maxRetained = 4 }\n'
	)
	rejects(
		"rejects missing required high-level options",
		"Compose.MountBudget { from = work, render = Item }\nCompose.createPool { create = make, destroy = drop }\n",
		{ "CMP025", "mountsPerFrame", "maxRetained" }
	)
	clean(
		"reads options past an if-expression in an option body",
		'Compose.keyed {\n\tfrom = function(use) local root = readSource(use, getRoot) return if root ~= nil then { root } else {} end,\n\tkey = function(root) return root end,\n\trender = function(rootCell) local mode = if big then "Frame" else "TextLabel" return create(mode) { Name = "BodyMount" } end,\n}\n'
	)
	clean(
		"keeps a component body intact past nested statement ifs and generic-type annotations",
		"local function Screen(runtime, Compose, props)\n\tif props.ready then if props.visible then prime() end end\n\tlocal latest: Source<Fired?>\n\tif props.fired ~= nil then latest = props.fired end\n\tlocal count = Compose.cell(0)\n\treturn count\nend\nreturn Screen\n"
	)
	warns(
		"still reports a module-scope cell after an else-nested if closes",
		"local function Screen(runtime, Compose, props)\n\tif props.ready then return props.value else if props.fallback then return 0 end end\n\treturn 1\nend\nlocal tally = Compose.cell(0)\nreturn { Screen = Screen, tally = tally }\n",
		{ "CMP030" }
	)
	clean(
		"recognises tooling by the scanned path including the root",
		{ ["lute/shared/sets.luau"] = 'local Author = require("@root/vendor/compose-authoring/authoring")\n' },
		{ root = STAGE .. "/lute" }
	)
	rejects(
		"rejects imports through internal Compose modules",
		"local Cell = require(Packages.compose.core.reactive.cell)\n",
		{ "CMP019", "documented package entry point" }
	)
	rejects(
		"rejects the authoring package required from runtime code",
		'local Author = require(Packages["compose-authoring"])\n',
		{ "CMP032", "certain", "screen.luau:1" }
	)
	clean(
		"does not reject the authoring package required from a build tool",
		{ ["tools/generate.luau"] = 'local Author = require(Packages["compose-authoring"])\n' }
	)
	clean(
		"does not reject the authoring package required from a spec",
		{ ["generate.spec.luau"] = 'local Author = require(Packages["compose-authoring"])\n' }
	)
	clean("does not reject the authoring package required from a Verify specification", {
		["generate.verify.luau"] = 'local Author = require(Packages["compose-authoring"])\n',
		["engine.roblox.verify.luau"] = 'local Author = require(Packages["compose-authoring"])\n',
	})
	warns(
		"marks re-owned nested mount disposers as likely",
		"local cleanup = Compose.cleanup\ncleanup(runtime.mount(App, target))\nOwners.own(owner, runtime.mountFragment(Roots, target))\n",
		{ "CMP020", "likely" }
	)
	rejects(
		"finds callback children and uncalled directive aliases",
		'local create = runtime.create\nlocal Frame = create "Frame"\nlocal show = Compose.show\nFrame { function() return Child {} end, show }\n',
		{ "CMP022", "CMP023" }
	)
	clean(
		"accepts namespace constructors with node children and called directives",
		'local Host = runtime.constructors\nlocal show = Compose.show\nreturn Host.Frame "Panel" { Host.TextLabel { Text = "Hello" }, runtime.constructors.Frame { Name = "Child" }, show { when = visible, render = Child } }\n'
	)
	warns(
		"suggests direct bindings for identity wrappers without failing",
		"local node = Label { Text = function(use) return use(title) end }\n",
		{ "CMP024", "Property = value" }
	)
	clean(
		"does not suggest an invalid direct binding for a generic collection source",
		"keyed { from = function(use) return use(alerts) end, render = AlertRow }\n"
	)
	warns(
		"flags colon-called runtime operations and directives returned from mount",
		"local keyed = Compose.keyed\nlocal dispose = runtime:mountFragment(Roots, target)\nruntime.mount(function() return keyed { from = rows, key = keyOf, render = Row } end, target)\n",
		{ "CMP026", "CMP027", "likely" }
	)
	rejects(
		"rejects dot-called runtime controls as certain",
		"local runtime = ComposeRoblox.createRuntime(host)\nlocal rt = Compose.createRuntime(host)\nruntime.watch(function(use) print(use(hp)) end)\nrt.settle()\n",
		{ "CMP028", "certain", "runtime:watch(...)", "rt:settle(...)" }
	)
	clean(
		"leaves module-table watch and colon-called runtime controls alone",
		"local watch = Compose.watch\nCompose.watch(function(use) print(use(hp)) end)\nruntime:watch(function(use) print(use(hp)) end)\nruntime:batch(function() step() end)\nruntime:settle()\n"
	)
	warns(
		"marks a peek inside a reactive body as likely",
		"local function Screen()\n\tCompose.watch(function(use) label.Text = tostring(level:peek()) end)\n\tlocal total = Compose.formula(function(use) return score:peek() + use(bonus) end)\n\treturn total\nend\n",
		{ "CMP029", "likely", "use(value)" }
	)
	warns(
		"still reports the legal write-own-cell peek, as likely with its caveat",
		"local function accumulate()\n\tCompose.watch(function(use) totalCell:set(totalCell:peek() + use(delta)) end)\nend\n",
		{ "CMP029", "writing a cell this same watch" }
	)
	clean("does not report a peek outside a reactive body", "local function report() return level:peek() end\n")
	warns(
		"marks reactive state created at module scope as likely",
		"local count = Compose.cell(0)\nlocal doubled = Compose.formula(function(use) return use(count) * 2 end)\n",
		{ "CMP030", "likely", "module scope" }
	)
	clean(
		"does not report a shared cell at module scope, which is the sanctioned form",
		'local C = require(Packages.compose.core)\nlocal presses = Compose.sharedCell(0)\nlocal anchor = C.sharedCell "north"\nreturn { presses = presses, anchor = anchor }\n'
	)
	warns(
		"still reports a plain module-scope cell next to a shared one, and names the fix",
		"local presses = Compose.sharedCell(0)\nlocal tally = Compose.cell(0)\nreturn { presses = presses, tally = tally }\n",
		{ "CMP030", "screen.luau:2", "Compose.sharedCell" },
		{ excludes = { "screen.luau:1" } }
	)
	clean(
		"does not report reactive state created inside a mount body",
		'runtime.mount(function()\n\tlocal count = Compose.cell(0)\n\tlocal caption = Compose.formula(function(use) return ("%d items"):format(use(count)) end)\n\treturn Frame { Text = caption }\nend, target)\n'
	)
	warns(
		"suggests formula for a cell written from a watch in the same scope",
		"local function Screen()\n\tlocal doubled = Compose.cell(0)\n\tCompose.watch(function(use) doubled:set(use(count) * 2) end)\nend\n",
		{ "CMP031", "likely", "formula(function(use)" }
	)
	clean(
		"accepts the canonical accumulator form",
		"local accumulator = Compose.accumulator\nlocal function Hud()\n\tlocal timings = accumulator { from = castFired, reduce = function(previous, event) return withCast(previous, event) end, initial = {} }\n\tlocal sticky = Compose.accumulator { from = progression, reduce = function(previous, level) return if level > previous.level then { level = level, at = now() } else previous end, initial = { level = 0, at = 0 }, equals = sameReveal }\n\treturn timings, sticky\nend\n"
	)
	rejects(
		"rejects unknown and missing accumulator options",
		"local function Hud() return Compose.accumulator { from = castFired, reducer = merge } end\n",
		{ "CMP018", "reducer", "CMP025", "reduce" }
	)
	warns(
		"still reports the hand-rolled event merge the accumulator replaces",
		"local function Hud()\n\tlocal timings = Compose.cell({})\n\tCompose.watch(function(use) timings:set(merge(timings:peek(), use(castFired))) end)\n\treturn timings\nend\n",
		{ "CMP031", "CMP029", "Compose.accumulator" }
	)
	clean(
		"leaves unrelated and cross-scope cells and watches alone",
		"local function a() local left = Compose.cell(0) Compose.watch(function(use) print(use(right)) end) return left end\nlocal function b() return Compose.cell(0) end\nlocal function c(speed) Compose.watch(function(use) speed:set(use(target)) end) end\n"
	)
	clean(
		"leaves canonical aliased structure and public imports alone",
		'local C = require(Packages.compose.core)\nlocal Roblox = require(Packages.compose.roblox)\nlocal keyed, ordered, show = C.keyed, C.OrderedCollection, C.show\nlocal Frame = Roblox.create "Frame"\nlocal a = keyed { from = rows, key = function(row) return row.id end, render = function(row) if row.visible then for _, child in row.children do consume(child, row) end end return Row { row } end }\nlocal b = ordered { from = rows, key = keyOf, render = Row }\nlocal c = Frame { Text = title, show(visible, function() return Child {} end) }\n'
	)
	clean("does not inspect strings, comments, dependencies, or worktrees", {
		["screen.luau"] = [====[
local prose = [==[local value, setter = Compose.cell(0) keyed(rows, Row)]==]
-- local value, setter = Compose.cell(0)
--[=[Owners.own(owner, runtime.mount(App, target))]=]
return prose
]====],
		["Packages/dependency.luau"] = "local value, setter = Compose.cell(0)\n",
		[".worktrees/candidate.luau"] = "local value, setter = Compose.cell(0)\n",
	})
	clean(
		"does not suggest a direct binding when the body transforms it",
		"local node = Label { Text = function(use) return format(use(title)) end }\n"
	)
	it("keeps cell formula unknown shadowed and reassigned calls diagnostic", function()
		for _, source in
			{
				"local measure = Compose.cell(0)\nreturn measure(use)",
				"local measure = Compose.formula(function(use) return use(size) end)\nreturn measure(use)",
				"return measure(use)",
				"local function measure(use) return use(size) end\nmeasure = other\nreturn measure(use)",
				"local function measure(use) return use(size) end\nfunction measure(use) return use(size) end\nreturn measure(use)",
				"local function measure(use) return use(size) end\nreturn function(measure, use) return measure(use) end",
				"local function measure(use) return use(size) end\ndo local measure = other return measure(use) end",
				"local function measure(use) return use(size) end\nfor measure in values do measure(use) end",
				"local function measure(use) return use(size) end\nlocal function measure(use) return 0 end\nreturn measure(use)",
				"return function() local function measure(use) return use(size) end end\nreturn measure(use)",
				"if ready then local function measure(use) return use(size) end else measure(use) end",
				"do local function measure(use) return use(size) end end\nreturn measure(use)",
				"repeat local function measure(use) return use(size) end until done\nreturn measure(use)",
				"for i = 1, 2 do local function measure(use) return use(size) end end\nreturn measure(use)",
				"local function measure(use) return use(size) end\nreturn object.measure(use)",
				"local function measure(use) return use(size) end\nreturn object:measure(use)",
				"local function measure(use) return use(size) end\nreturn function(measure: (Reader) -> number, use) return measure(use) end",
			}
		do
			local lastCall = 0
			for at in string.gmatch(source, "()%f[%w_]measure%(use%)") do
				lastCall = Support.numberValue(tonumber(at))
			end
			expect(lastCall > 0):toBe(true)
			expect(consumerRules.boundLocalFunctionCalls(consumerRules.mask(source))[lastCall]):toBe(nil)
			local ok, output = check({ ["screen.luau"] = source }, { "--code", "CMP011" })
			expect(ok):toBe(true)
			expect(output):toContain "CMP011"
		end
	end)
	it("writes JSON with the same findings", function()
		stage { ["screen.luau"] = "local value, setter = Compose.cell(0)\n" }
		local report = "build/compose-check-spec.json"
		local ok = run { "--json", report }
		local contents = fs.readFileToString(report)
		process.run { "rm", "-rf", STAGE }
		process.run { "rm", "-f", report }
		expect(ok):toBe(false)
		for _, fragment in { '"schemaVersion": 1', '"code": "CMP016"', '"confidence": "certain"', '"line": 1' } do
			expect(contents):toContain(fragment)
		end
	end)
	for _, constructor in
		{
			"Host.Frame",
			"Host.Frame(",
			"runtime.constructors.Frame",
			"runtime.constructors.Frame(",
			"Cached",
			"Cached(",
		}
	do
		it("checks callback children and directives in " .. constructor, function()
			local ok, output = check {
				["screen.luau"] = "local Host = runtime.constructors\nlocal Cached = Host.Frame\nlocal show = Compose.show\n"
					.. constructor
					.. " { function() return Child {} end, show }"
					.. (if string.sub(constructor, -1) == "(" then ', "Panel")\n' else "\n"),
			}
			expect(ok):toBe(false)
			expect(output):toContain "CMP022"
			expect(output):toContain "CMP023"
		end)
	end
	for _, declaration in { "return function(Host: unknown)", "local function Panel(Host: unknown)" } do
		it("checks injected constructors in " .. declaration, function()
			local source = declaration
				.. "\nlocal Frame = Host.Frame\nreturn Frame { function() return Child {} end, Compose.show }\nend\n"
			local findings = consumerRules.scan(source, "screen.luau")
			expect({ #findings, findings[1].code, findings[2].code }):toEqual { 2, "CMP022", "CMP023" }
		end)
		it("accepts injected node children and called directives in " .. declaration, function()
			local source = declaration
				.. ' return Host.Frame "Panel" { Host.TextLabel { Text = "Hello" }, Compose.show { when = visible, render = Child } } end'
			expect(consumerRules.scan(source, "screen.luau")):toEqual {}
		end)
	end
	it("preserves masking offsets and findings through long literals and indexed expressions", function()
		local source = "local payload = [==[\n"
			.. string.rep("0123456789abcdef", 1024)
			.. "\nCompose.keyed {}\n]==]\n"
			.. "--[=[ Compose.keyed {} ]=]\n"
			.. 'local value = rows[index]\nlocal escaped = "a\\"b"\n'
			.. "local Host = runtime.constructors\nHost.Frame { Compose.show }\n"
		local masked = consumerRules.mask(source)
		expect(#masked):toBe(#source)
		local findings = consumerRules.scan(source, "screen.luau", masked)
		expect(findings):toEqual(consumerRules.scan(source, "screen.luau"))
		expect({ #findings, findings[1].code }):toEqual { 1, "CMP023" }
		expect(string.sub(source, findings[1].offset)):toContain "Compose.show"
	end)
	it("stays silent on a pristine generated registry module", function()
		local ok, output = check { ["generated/prop-registry.luau"] = generatedRegistrySource() }
		expect(ok):toBe(true)
		expect(output):toContain "nothing found"
	end)
	it("flags a generated registry module hand-edited after baking", function()
		local tampered = string.gsub(generatedRegistrySource(), '"TorchA"', '"TorchB"', 1)
		local ok, output = check { ["generated/prop-registry.luau"] = tampered }
		expect(ok):toBe(true)
		for _, fragment in { "CMP033", "likely", "generated/prop-registry.luau:5" } do
			expect(output):toContain(fragment)
		end
	end)
	it("never modifies the tree it is pointed at", function()
		stage {
			["screen.luau"] = "Compose.cell(0)\nlocal x = name(scope)\n",
			["nested/other.luau"] = "local value, setter = Compose.cell(0)\n",
		}
		local before = Walk.files(STAGE, { "" })
		run()
		run { "--code", "CMP016" }
		local after = Walk.files(STAGE, { "" })
		process.run { "rm", "-rf", STAGE }
		expect(#before > 0):toBe(true)
		expect(after):toEqual(before)
	end)
	it("says so rather than raising when the root does not exist", function()
		local ok, output = run(nil, "build/compose-check-nowhere")
		expect(ok):toBe(false)
		expect(output):toContain "no such directory"
	end)
	it("assigns a diagnostic code to each readable contract rule", function()
		expect(#readableRules.rules > 0):toBe(true)
		for _, rule in readableRules.rules do
			expect(string.match(rule.code, "^CMP%d%d%d$")):toBe(rule.code)
		end
	end)
end)

return nil
