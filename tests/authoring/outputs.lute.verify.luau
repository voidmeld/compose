--!strict
local fs = require "@std/fs"
local Author = require "../../authoring"
local Design = require "../../src/design"
local DesignViews = require "../../authoring/design-views"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bakeOutputs, expectThrows, ROOT = Author.bake.outputs, Support.invalidCall, ".worker-tmp/outputs-spec"
local function fresh(name: string): string
	local dir = `{ROOT}/{name}`
	if fs.exists(dir) then
		fs.removeDirectory(dir, { recursive = true })
	end
	return dir
end
local function expectEqual(a: unknown, b: unknown)
	expect(a):toEqual(b)
end

describe("Author.bake.outputs", function()
	it("reports every planned file as stale before the first write and writes nothing while checking", function()
		local dir = fresh "check"
		local r = bakeOutputs({ directory = dir, files = { ["a.luau"] = "A", ["views/b.luau"] = "B" } }, "check")
		expectEqual({ r.stale, r.written, fs.exists(dir) }, { { "a.luau", "views/b.luau" }, {}, false })
	end)
	it("writes changed files only, creates folders, and then reports nothing stale", function()
		local dir, files = fresh "write", { ["a.luau"] = "A", ["views/b.luau"] = "B" }
		local spec: Author.OutputSpec = { directory = dir, files = files }
		expectEqual(bakeOutputs(spec).written, { "a.luau", "views/b.luau" })
		expect(fs.readFileToString(dir .. "/views/b.luau")):toBe "B"
		local second = bakeOutputs(spec)
		expectEqual({ second.written, second.unchanged }, { {}, 2 })
		files["a.luau"] = "A2"
		expectEqual(bakeOutputs(spec, "check").stale, { "a.luau" })
		expectEqual(bakeOutputs(spec).written, { "a.luau" })
		expect(fs.readFileToString(dir .. "/a.luau")):toBe "A2"
	end)
	it("lists files the plan no longer names and removes them only when it writes with prune", function()
		local dir = fresh "prune"
		bakeOutputs { directory = dir, files = { ["a.luau"] = "A", ["old/b.luau"] = "B" } }
		local plan: Author.OutputSpec = { directory = dir, files = { ["a.luau"] = "A" }, prune = true }
		local c1, e1 = bakeOutputs(plan, "check").extra, fs.exists(dir .. "/old/b.luau")
		local w1, e2 = bakeOutputs(plan).extra, fs.exists(dir .. "/old/b.luau")
		expectEqual({ c1, e1, w1, e2 }, { { "old/b.luau" }, true, { "old/b.luau" }, false })
		expectEqual(
			{ bakeOutputs(plan, "check").extra, bakeOutputs({ directory = dir, files = {} }, "check").extra },
			{ {}, {} }
		)
	end)
	it("removes folders that pruning leaves empty and keeps the others", function()
		local dir = fresh "folders"
		bakeOutputs {
			directory = dir,
			files = { ["old/deep/a.luau"] = "A", ["kept/b.luau"] = "B", ["kept/c.luau"] = "C" },
		}
		bakeOutputs { directory = dir, files = { ["kept/b.luau"] = "B" }, prune = true }
		expectEqual(
			{ fs.exists(dir .. "/old"), fs.exists(dir .. "/kept/b.luau"), fs.exists(dir .. "/kept/c.luau") },
			{ false, true, false }
		)
	end)
	it("refuses to write through a symbolic link inside the directory", function()
		local dir, outside = fresh "links", fresh "links-outside"
		fs.createDirectory(dir, { makeParents = true })
		fs.createDirectory(outside, { makeParents = true })
		fs.symbolicLink("../links-outside", dir .. "/escape")
		for _, mode: Author.OutputMode in { "write", "check" } do
			expectThrows(
				"passes through a symbolic link",
				bakeOutputs,
				{ directory = dir, files = { ["escape/a.luau"] = "A" } },
				mode
			)
		end
		expect(fs.exists(outside .. "/a.luau")):toBe(false)
		fs.remove(dir .. "/escape")
	end)
	it("names a spec that is not a table", function()
		expectThrows("bake/not-a-spec", bakeOutputs, nil)
	end)
	it("refuses a path that leaves the directory and a spec without one", function()
		for _, p in { "../a.luau", "/a.luau", "a//b.luau", "./a.luau", "" } do
			expectThrows("bake/bad-output", bakeOutputs, { directory = fresh "refuse", files = { [p] = "A" } })
		end
		expectThrows("bake/missing-directory", bakeOutputs, { directory = "", files = {} })
	end)
end)

describe("authoring/design-views", function()
	local function kind(name: string, children: "list" | "none", fields: { [string]: Design.Field }): Design.Kind
		return {
			fields = fields,
			children = children,
			call = `UI.{name}`,
			build = function(): unknown
				return {}
			end,
		}
	end
	local library: Design.Library = {
		name = "Toy",
		parameter = "UI",
		parameterType = "Toy.Controls",
		prelude = { 'local Toy = require("Toy")' },
		returnType = "Instance",
		readable = "Toy.Readable",
		cell = "Toy.Cell",
		kinds = { Group = kind("Group", "list", {}), Label = kind("Label", "none", { text = { type = "string" } }) },
	}
	local function sources(variant: Design.Variant): DesignViews.DesignSource
		local base, label =
			Design.document.insert(Design.document.new("Sign", library, "Group"), library, "n1", "Label")
		base = Design.document.change(base, library, label, "text", { literal = "Open" })
		return { source = Design.emit(base, library), variants = { Design.variants.emit(variant) } }
	end
	local closed: Design.Variant = {
		schema = "compose-design-variant/1",
		name = "SignClosed",
		change = { ["/Label"] = { props = { text = { literal = "Closed" } } } },
	}

	it("plans one emitted view for each base design and each variant", function()
		local entry = sources(closed)
		local files = DesignViews.designViews { library = library, designs = { entry } }
		expect(files["Sign.luau"]):toBe(entry.source)
		expect(files["SignClosed.luau"]):toContain 'text = "Closed"'
		expect(Design.parse(files["SignClosed.luau"], library).name):toBe "SignClosed"
		local named = DesignViews.designViews { library = library, designs = { entry }, extension = ".view.luau" }
		expect(named["Sign.view.luau"]):toBe(entry.source)
	end)
	it("refuses two views with one name, and a variant that no longer fits its base", function()
		local function refuses(message: string, designs: { DesignViews.DesignSource })
			expect(function()
				DesignViews.designViews { library = library, designs = designs }
			end):toThrow(message)
		end
		local entry = sources(closed)
		refuses("bake/duplicate-id", { entry, entry })
		refuses("bake/duplicate-id", { sources { schema = "compose-design-variant/1" } })
		refuses(
			"A variant removes unknown node /Missing",
			{ sources { schema = "compose-design-variant/1", name = "SignLost", remove = { "/Missing" } } }
		)
	end)
end)

return nil
