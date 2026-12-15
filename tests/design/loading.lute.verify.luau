--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Test = require "../harness"
local TemporaryDirectory = require "@verify/src/checks/temporary-directory"
local Walk = require "@verify/src/checks/walk"

local describe, it, expect = Test.describe, Test.it, Test.expect

local DEFERRED = { "source", "source-read", "history", "session", "link", "imports", "document-copy", "patterns" }

local PRELUDE = [[
--!strict
local Design = require "./src/design"
local library: Design.Library = {
	name = "Toy",
	parameter = "UI",
	parameterType = "nil",
	prelude = {},
	returnType = "unknown",
	readable = "Readable",
	cell = "Cell",
	kinds = {
		Box = {
			fields = { label = { type = "string" } },
			children = "list",
			call = "UI.Box",
			build = function(props: { [string]: Design.Resolved }, children: { unknown }, name: string): unknown
				return { name = name, label = props.label and props.label.literal, children = children }
			end,
		},
	},
}
local document: Design.Document = {
	schema = "compose-design/1",
	name = "Probe",
	library = "Toy",
	nextId = 3,
	contract = { inputs = {}, outputs = {} },
	root = {
		id = "n1",
		kind = "Box",
		name = "Box",
		props = { label = { literal = "hi" } },
		children = { { id = "n2", kind = "Box", name = "Inner", props = {}, children = {} } },
	},
}
]]

local function run(script: string, stub: boolean): string
	return TemporaryDirectory.run(TemporaryDirectory.root(), "compose-design-loading", function(root): string
		fs.writeStringToFile(root .. "/rokit.toml", fs.readFileToString "rokit.toml")
		for _, package in { "src/core", "src/design" } do
			for _, path in Walk.paths(package, { ".luau" }) do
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
		local result = process.run({ "lute", "run", "consumer.luau" }, { cwd = root })
		return result.stdout .. result.stderr
	end)
end

describe("loading the design module", function()
	it("validates and renders a document without loading authoring modules", function()
		local output = run(
			[[
Design.document.validate(document, library)
local built = Design.render(document, library)
assert(type(built) == "table")
print "rendered"
for _, entry in {
	{ "emit", function() Design.emit(document, library) end },
	{ "parse", function() Design.parse("", library) end },
	{ "literal", function() Design.literal(1) end },
	{ "parseLiteral", function() Design.parseLiteral("1") end },
	{ "history", function() Design.history(document) end },
	{ "session", function() Design.session(library, document) end },
	{ "link", function() Design.link(Design.session(library, document), {
		read = function() return "" end,
		write = function() return true end,
		watch = function() return function() end end,
	}) end },
	{ "imports", function() Design.imports(library, {}) end },
	{ "copy", function() Design.document.copy(document) end },
} do
	local ok, failure = pcall(entry[2])
	print(`{entry[1]}: {if ok then "ok" else tostring(failure)}`)
end
]],
			true
		)
		expect(output):toContain "rendered"
		for _, line in
			{
				"emit: loaded source",
				"parse: loaded source",
				"literal: loaded source",
				"parseLiteral: loaded source",
				"history: loaded history",
				"session: loaded session",
				"link: loaded session",
				"imports: loaded imports",
				"copy: loaded document-copy",
			}
		do
			expect(output):toContain(line)
		end
	end)

	it("loads each deferred module when its field is first used", function()
		local output = run(
			[[
local source = Design.emit(document, library)
assert(Design.emit(Design.parse(source, library), library) == source)
assert(Design.parseLiteral(Design.literal { 1, "two" })[2] == "two")
assert(Design.history(document).current() == document)
local session = Design.session(library, document)
assert(session.document:peek().root.id == "n1")
local link = Design.link(session, {
	read = function() return source end,
	write = function() return true end,
	watch = function() return function() end end,
})
assert(link.status:peek() == "synchronized")
link.dispose()
assert(Design.imports(library, {}).kinds.Box ~= nil)
assert(Design.document.copy(document) ~= document)
print "fields work"
]],
			false
		)
		expect(output):toContain "fields work"
	end)
end)

return nil
