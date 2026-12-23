--!strict

local Test = require "../harness"
local fs = require "@std/fs"
local process = require "@lute/process"
local readableRules = require "../../tools/lib/readable-rules"
local consumerRules = require "../../tools/lib/consumer-rules"
local Author = require "../../authoring"
local Walk = require "@verify/src/checks/walk"

local function numberValue(value: unknown, ...: unknown): number
	assert(type(value) == "number")
	return value
end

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

type Case = {
	name: string,
	source: string?,
	files: { [string]: string }?,
	extra: { string }?,
	root: string?,
	ok: boolean?,
	contains: { string },
	excludes: { string }?,
}

local cases: { Case } = {
	{
		name = "accepts ordinary calls whose argument is named scope",
		source = "local scope = {}\nlocal refused = Generate.isRefusal(scope)\nreturn json.serialize(scope), refused\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "reports an invalid cell destructuring with a code and a fix, and exits non-zero",
		source = "local level, setter = Compose.cell(0)\n",
		ok = false,
		contains = { "CMP016", "certain", "Compose.cell(x)", "screen.luau:1" },
	},
	{
		name = "marks the heuristic rule as likely and does not fail on it alone",
		source = "local label = title(use)\n",
		ok = true,
		contains = { "CMP011", "likely", "false positive" },
	},
	{
		name = "does not report a reactive body called with the reader",
		source = "local rows = render(use)\nlocal value = source(use)\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "recognizes unique immutable local function calls without body naming conventions",
		source = "return function()\n\tlocal function measure(use: Reader): number return use(size) end\n\tlocal function extent(use) return measure(use) + 8 end\n\tlocal props = { Height = extent, Width = measure }\n\treturn function(use) return extent(use), measure(use), props end\nend\n",
		extra = { "--code", "CMP011" },
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "does not bind masked declarations from comments and strings",
		source = 'local text = "local function measure(use) return 0 end"\n-- local function measure(use) return 0 end\nreturn measure(use)\n',
		extra = { "--code", "CMP011" },
		contains = { "CMP011" },
	},
	{
		name = "reports every occurrence, not just the first",
		source = "local a, setA = Compose.cell(0)\nlocal b, setB = Compose.cell(0)\n",
		ok = false,
		contains = { "screen.luau:1", "screen.luau:2" },
	},
	{
		name = "skips a vendored copy of Compose",
		files = { ["vendor/compose/thing.luau"] = "local value, setter = Compose.cell(0)\n" },
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "filters to one code",
		source = "title(use)\nlocal value, setter = Compose.cell(0)\n",
		extra = { "--code", "CMP016" },
		contains = { "CMP016" },
		excludes = { "CMP011" },
	},
	{
		name = "requires option tables for structure through documented aliases",
		source = "local C = require(Packages.compose.core)\nlocal keyed = C.keyed\nlocal ordered = C.OrderedCollection\nkeyed(entries, Row, keyOf)\nordered(items, Row)\n",
		ok = false,
		contains = { "CMP017", "screen.luau:4", "screen.luau:5" },
	},
	{
		name = "rejects unknown keyed and ordered option fields",
		source = "local keyed = Compose.keyed\nlocal ordered = Compose.OrderedCollection\nlocal a = keyed { from = rows, keyOf = id, render = Row }\nlocal b = ordered { from = rows, magic = 2, render = Row }\n",
		ok = false,
		contains = { "CMP018", "keyOf", "magic" },
	},
	{
		name = "rejects unknown options on every high-level composition primitive",
		source = 'Compose.OrderedCollection { from = rows, render = Row, magic = true }\nCompose.TileCollection { viewport = camera, tileSize = size, read = tileAt, render = Tile, wrap = true }\nCompose.LayerStack { from = layers, render = Layer, retain = "all" }\nCompose.MountBudget { from = work, mountsPerFrame = 2, render = Item, defer = true }\nCompose.createFocusScope { from = actions, select = keyOf }\nCompose.createPool { create = make, destroy = drop, capacity = 4 }\n',
		ok = false,
		contains = { "magic", "wrap", "retain", "defer", "select", "capacity" },
	},
	{
		name = "accepts canonical high-level composition forms",
		source = 'local OrderedCollection = Compose.OrderedCollection\nOrderedCollection { from = rows, key = keyOf, render = Row }\nCompose.TileCollection { viewport = camera, tileSize = size, read = tileAt, render = Tile, overscan = 1 }\nCompose.LayerStack { from = layers, key = keyOf, retention = "all", render = Layer }\nCompose.MountBudget { from = work, key = keyOf, priority = priorityOf, mountsPerFrame = 2, render = Item }\nCompose.createFocusScope { from = actions, key = keyOf, disabled = disabled, position = positionOf, wrap = true }\nCompose.createPool { create = make, reset = reset, destroy = drop, maxRetained = 4 }\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "rejects missing required high-level options",
		source = "Compose.MountBudget { from = work, render = Item }\nCompose.createPool { create = make, destroy = drop }\n",
		ok = false,
		contains = { "CMP025", "mountsPerFrame", "maxRetained" },
	},
	{
		name = "reads options past an if-expression in an option body",
		source = 'Compose.keyed {\n\tfrom = function(use) local root = readSource(use, getRoot) return if root ~= nil then { root } else {} end,\n\tkey = function(root) return root end,\n\trender = function(rootCell) local mode = if big then "Frame" else "TextLabel" return create(mode) { Name = "BodyMount" } end,\n}\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "keeps a component body intact past nested statement ifs and generic-type annotations",
		source = "local function Screen(runtime, Compose, props)\n\tif props.ready then if props.visible then prime() end end\n\tlocal latest: Source<Fired?>\n\tif props.fired ~= nil then latest = props.fired end\n\tlocal count = Compose.cell(0)\n\treturn count\nend\nreturn Screen\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "still reports a module-scope cell after an else-nested if closes",
		source = "local function Screen(runtime, Compose, props)\n\tif props.ready then return props.value else if props.fallback then return 0 end end\n\treturn 1\nend\nlocal tally = Compose.cell(0)\nreturn { Screen = Screen, tally = tally }\n",
		contains = { "CMP030" },
	},
	{
		name = "recognises tooling by the scanned path including the root",
		files = { ["lute/shared/sets.luau"] = 'local Author = require("@root/vendor/compose-authoring/authoring")\n' },
		root = STAGE .. "/lute",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "rejects imports through internal Compose modules",
		source = "local Cell = require(Packages.compose.core.reactive.cell)\n",
		ok = false,
		contains = { "CMP019", "documented package entry point" },
	},
	{
		name = "rejects the authoring package required from runtime code",
		source = 'local Author = require(Packages["compose-authoring"])\n',
		ok = false,
		contains = { "CMP032", "certain", "screen.luau:1" },
	},
	{
		name = "does not reject the authoring package required from a build tool",
		files = { ["tools/generate.luau"] = 'local Author = require(Packages["compose-authoring"])\n' },
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "does not reject the authoring package required from a spec",
		files = { ["generate.spec.luau"] = 'local Author = require(Packages["compose-authoring"])\n' },
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "does not reject the authoring package required from a Verify specification",
		files = {
			["generate.verify.luau"] = 'local Author = require(Packages["compose-authoring"])\n',
			["engine.roblox.verify.luau"] = 'local Author = require(Packages["compose-authoring"])\n',
		},
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "marks re-owned nested mount disposers as likely",
		source = "local cleanup = Compose.cleanup\ncleanup(runtime.mount(App, target))\nOwners.own(owner, runtime.mountFragment(Roots, target))\n",
		ok = true,
		contains = { "CMP020", "likely" },
	},
	{
		name = "finds callback children and uncalled directive aliases",
		source = 'local create = runtime.create\nlocal Frame = create "Frame"\nlocal show = Compose.show\nFrame { function() return Child {} end, show }\n',
		ok = false,
		contains = { "CMP022", "CMP023" },
	},
	{
		name = "accepts namespace constructors with node children and called directives",
		source = 'local Host = runtime.constructors\nlocal show = Compose.show\nreturn Host.Frame "Panel" { Host.TextLabel { Text = "Hello" }, runtime.constructors.Frame { Name = "Child" }, show { when = visible, render = Child } }\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "suggests direct bindings for identity wrappers without failing",
		source = "local node = Label { Text = function(use) return use(title) end }\n",
		ok = true,
		contains = { "CMP024", "Property = value" },
	},
	{
		name = "does not suggest an invalid direct binding for a generic collection source",
		source = "keyed { from = function(use) return use(alerts) end, render = AlertRow }\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "flags colon-called runtime operations and directives returned from mount",
		source = "local keyed = Compose.keyed\nlocal dispose = runtime:mountFragment(Roots, target)\nruntime.mount(function() return keyed { from = rows, key = keyOf, render = Row } end, target)\n",
		ok = true,
		contains = { "CMP026", "CMP027", "likely" },
	},
	{
		name = "rejects dot-called runtime controls as certain",
		source = "local runtime = ComposeRoblox.createRuntime(host)\nlocal rt = Compose.createRuntime(host)\nruntime.watch(function(use) print(use(hp)) end)\nrt.settle()\n",
		ok = false,
		contains = { "CMP028", "certain", "runtime:watch(...)", "rt:settle(...)" },
	},
	{
		name = "leaves module-table watch and colon-called runtime controls alone",
		source = "local watch = Compose.watch\nCompose.watch(function(use) print(use(hp)) end)\nruntime:watch(function(use) print(use(hp)) end)\nruntime:batch(function() step() end)\nruntime:settle()\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "marks a peek inside a reactive body as likely",
		source = "local function Screen()\n\tCompose.watch(function(use) label.Text = tostring(level:peek()) end)\n\tlocal total = Compose.formula(function(use) return score:peek() + use(bonus) end)\n\treturn total\nend\n",
		ok = true,
		contains = { "CMP029", "likely", "use(value)" },
	},
	{
		name = "still reports the legal write-own-cell peek, as likely with its caveat",
		source = "local function accumulate()\n\tCompose.watch(function(use) totalCell:set(totalCell:peek() + use(delta)) end)\nend\n",
		ok = true,
		contains = { "CMP029", "writing a cell this same watch" },
	},
	{
		name = "does not report a peek outside a reactive body",
		source = "local function report() return level:peek() end\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "marks reactive state created at module scope as likely",
		source = "local count = Compose.cell(0)\nlocal doubled = Compose.formula(function(use) return use(count) * 2 end)\n",
		ok = true,
		contains = { "CMP030", "likely", "module scope" },
	},
	{
		name = "does not report a shared cell at module scope, which is the sanctioned form",
		source = 'local C = require(Packages.compose.core)\nlocal presses = Compose.sharedCell(0)\nlocal anchor = C.sharedCell "north"\nreturn { presses = presses, anchor = anchor }\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "still reports a plain module-scope cell next to a shared one, and names the fix",
		source = "local presses = Compose.sharedCell(0)\nlocal tally = Compose.cell(0)\nreturn { presses = presses, tally = tally }\n",
		ok = true,
		contains = { "CMP030", "screen.luau:2", "Compose.sharedCell" },
		excludes = { "screen.luau:1" },
	},
	{
		name = "does not report reactive state created inside a mount body",
		source = 'runtime.mount(function()\n\tlocal count = Compose.cell(0)\n\tlocal caption = Compose.formula(function(use) return ("%d items"):format(use(count)) end)\n\treturn Frame { Text = caption }\nend, target)\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "suggests formula for a cell written from a watch in the same scope",
		source = "local function Screen()\n\tlocal doubled = Compose.cell(0)\n\tCompose.watch(function(use) doubled:set(use(count) * 2) end)\nend\n",
		ok = true,
		contains = { "CMP031", "likely", "formula(function(use)" },
	},
	{
		name = "accepts the canonical accumulator form",
		source = "local accumulator = Compose.accumulator\nlocal function Hud()\n\tlocal timings = accumulator { from = castFired, reduce = function(previous, event) return withCast(previous, event) end, initial = {} }\n\tlocal sticky = Compose.accumulator { from = progression, reduce = function(previous, level) return if level > previous.level then { level = level, at = now() } else previous end, initial = { level = 0, at = 0 }, equals = sameReveal }\n\treturn timings, sticky\nend\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "rejects unknown and missing accumulator options",
		source = "local function Hud() return Compose.accumulator { from = castFired, reducer = merge } end\n",
		ok = false,
		contains = { "CMP018", "reducer", "CMP025", "reduce" },
	},
	{
		name = "still reports the hand-rolled event merge the accumulator replaces",
		source = "local function Hud()\n\tlocal timings = Compose.cell({})\n\tCompose.watch(function(use) timings:set(merge(timings:peek(), use(castFired))) end)\n\treturn timings\nend\n",
		ok = true,
		contains = { "CMP031", "CMP029", "Compose.accumulator" },
	},
	{
		name = "leaves unrelated and cross-scope cells and watches alone",
		source = "local function a() local left = Compose.cell(0) Compose.watch(function(use) print(use(right)) end) return left end\nlocal function b() return Compose.cell(0) end\nlocal function c(speed) Compose.watch(function(use) speed:set(use(target)) end) end\n",
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "leaves canonical aliased structure and public imports alone",
		source = 'local C = require(Packages.compose.core)\nlocal Roblox = require(Packages.compose.roblox)\nlocal keyed, ordered, show = C.keyed, C.OrderedCollection, C.show\nlocal Frame = Roblox.create "Frame"\nlocal a = keyed { from = rows, key = function(row) return row.id end, render = function(row) if row.visible then for _, child in row.children do consume(child, row) end end return Row { row } end }\nlocal b = ordered { from = rows, key = keyOf, render = Row }\nlocal c = Frame { Text = title, show(visible, function() return Child {} end) }\n',
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "does not inspect strings, comments, dependencies, or worktrees",
		files = {
			["screen.luau"] = [====[
local prose = [==[local value, setter = Compose.cell(0) keyed(rows, Row)]==]
-- local value, setter = Compose.cell(0)
--[=[Owners.own(owner, runtime.mount(App, target))]=]
return prose
]====],
			["Packages/dependency.luau"] = "local value, setter = Compose.cell(0)\n",
			[".worktrees/candidate.luau"] = "local value, setter = Compose.cell(0)\n",
		},
		ok = true,
		contains = { "nothing found" },
	},
	{
		name = "does not suggest a direct binding when the body transforms it",
		source = "local node = Label { Text = function(use) return format(use(title)) end }\n",
		ok = true,
		contains = { "nothing found" },
	},
}

describe("compose-check", function()
	for _, case in cases do
		it(case.name, function()
			local files = case.files or { ["screen.luau"] = assert(case.source) }
			local ok, output = check(files, case.extra, case.root)
			if case.ok ~= nil then
				expect(ok):toBe(case.ok)
			end
			for _, fragment in case.contains do
				expect(output):toContain(fragment)
			end
			if case.excludes ~= nil then
				for _, fragment in case.excludes do
					expect(string.find(output, fragment, 1, true) == nil):toBe(true)
				end
			end
		end)
	end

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
				lastCall = numberValue(tonumber(at))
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
