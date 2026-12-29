--!strict
local fs, process, Test = require "@std/fs", require "@lute/process", require "../harness"
local TemporaryDirectory, Walk = require "@verify/src/checks/temporary-directory", require "@verify/src/checks/walk"
local describe, it, expect = Test.describe, Test.it, Test.expect
local DEFERRED = { "source", "source-read", "history", "session", "link", "imports", "document-copy", "patterns" }
local PRELUDE =
	'--!strict\nlocal Design = require "./src/design"\nlocal library: Design.Library = { name = "Toy", parameter = "UI", parameterType = "nil", prelude = {}, returnType = "unknown", readable = "Readable", cell = "Cell", kinds = { Box = { fields = { label = { type = "string" } }, children = "list", call = "UI.Box", build = function(p: { [string]: Design.Resolved }, c: { unknown }, n: string): unknown return { name = n, label = p.label and p.label.literal, children = c } end } } }\nlocal document: Design.Document = { schema = "compose-design/1", name = "Probe", library = "Toy", nextId = 3, contract = { inputs = {}, outputs = {} }, root = { id = "n1", kind = "Box", name = "Box", props = { label = { literal = "hi" } }, children = { { id = "n2", kind = "Box", name = "Inner", props = {}, children = {} } } } }\n'
local PROBE =
	'Design.document.validate(document, library)\nassert(type(Design.render(document, library)) == "table")\nprint "rendered"\nlocal store = { read = function() return "" end, write = function() return true end, watch = function() return function() end end }\nfor _, e in { { "emit", function() Design.emit(document, library) end }, { "parse", function() Design.parse("", library) end }, { "literal", function() Design.literal(1) end }, { "parseLiteral", function() Design.parseLiteral "1" end }, { "history", function() Design.history(document) end }, { "session", function() Design.session(library, document) end }, { "link", function() Design.link(Design.session(library, document), store) end }, { "imports", function() Design.imports(library, {}) end }, { "copy", function() Design.document.copy(document) end } } do local ok, err = pcall(e[2]) print(`{e[1]}: {if ok then "ok" else tostring(err)}`) end\n'
local LOAD =
	'local source = Design.emit(document, library)\nassert(Design.emit(Design.parse(source, library), library) == source and Design.parseLiteral(Design.literal { 1, "two" })[2] == "two" and Design.history(document).current() == document)\nlocal session = Design.session(library, document)\nassert(session.document:peek().root.id == "n1")\nlocal link = Design.link(session, { read = function() return source end, write = function() return true end, watch = function() return function() end end })\nassert(link.status:peek() == "synchronized")\nlink.dispose()\nassert(Design.imports(library, {}).kinds.Box ~= nil and Design.document.copy(document) ~= document)\nprint "fields work"\n'
local EXPECT =
	"emit:source parse:source literal:source parseLiteral:source history:history session:session link:session imports:imports copy:document-copy"
local function run(script: string, stub: boolean): string
	return TemporaryDirectory.run(TemporaryDirectory.root(), "compose-design-loading", function(root): string
		fs.writeStringToFile(root .. "/rokit.toml", fs.readFileToString "rokit.toml")
		for _, pkg in { "src/core", "src/design" } do
			for _, path in Walk.paths(pkg, { ".luau" }) do
				local target = root .. "/" .. path
				fs.createDirectory(assert(string.match(target, "^(.*)/")), { makeParents = true })
				fs.writeStringToFile(target, fs.readFileToString(path))
			end
		end
		if stub then
			for _, name in DEFERRED do
				fs.writeStringToFile(root .. "/src/design/" .. name .. ".luau", `error("loaded {name}", 0)`)
			end
		end
		fs.writeStringToFile(root .. "/consumer.luau", PRELUDE .. script)
		local r = process.run({ "lute", "run", "consumer.luau" }, { cwd = root })
		return r.stdout .. r.stderr
	end)
end
describe("loading the design module", function()
	it("validates and renders a document without loading authoring modules", function()
		local output = run(PROBE, true)
		expect(output):toContain "rendered"
		for k, mod in string.gmatch(EXPECT, "(%a+):([%a%-]+)") do
			expect(output):toContain(`{k}: loaded {mod}`)
		end
	end)
	it("loads each deferred module when its field is first used", function()
		expect(run(LOAD, false)):toContain "fields work"
	end)
end)
return nil
