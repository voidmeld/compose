--!strict

local fs = require "@std/fs"

local Author = require "../../authoring"
local Design = require "../../src/design"
local DesignViews = require "../../authoring/design-views"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local ROOT = ".worker-tmp/outputs-spec"

local function fresh(name: string): string
	local directory = `{ROOT}/{name}`
	if fs.exists(directory) then
		fs.removeDirectory(directory, { recursive = true })
	end
	return directory
end

describe("Author.bake.outputs", function()
	it("reports every planned file as stale before the first write and writes nothing while checking", function()
		local directory = fresh "check"
		local report = Author.bake.outputs(
			{ directory = directory, files = { ["a.luau"] = "A", ["views/b.luau"] = "B" } },
			"check"
		)
		expect(report.stale):toEqual { "a.luau", "views/b.luau" }
		expect(report.written):toEqual {}
		expect(fs.exists(directory)):toBe(false)
	end)

	it("writes changed files only, creates folders, and then reports nothing stale", function()
		local directory = fresh "write"
		local files = { ["a.luau"] = "A", ["views/b.luau"] = "B" }
		expect(Author.bake.outputs({ directory = directory, files = files }).written):toEqual { "a.luau", "views/b.luau" }
		expect(fs.readFileToString(directory .. "/views/b.luau")):toBe "B"
		local second = Author.bake.outputs { directory = directory, files = files }
		expect(second.written):toEqual {}
		expect(second.unchanged):toBe(2)
		files["a.luau"] = "A2"
		expect(Author.bake.outputs({ directory = directory, files = files }, "check").stale):toEqual { "a.luau" }
		expect(Author.bake.outputs({ directory = directory, files = files }).written):toEqual { "a.luau" }
		expect(fs.readFileToString(directory .. "/a.luau")):toBe "A2"
	end)

	it("lists files the plan no longer names and removes them only when it writes with prune", function()
		local directory = fresh "prune"
		Author.bake.outputs { directory = directory, files = { ["a.luau"] = "A", ["old/b.luau"] = "B" } }
		local plan: Author.OutputSpec = { directory = directory, files = { ["a.luau"] = "A" }, prune = true }
		expect(Author.bake.outputs(plan, "check").extra):toEqual { "old/b.luau" }
		expect(fs.exists(directory .. "/old/b.luau")):toBe(true)
		expect(Author.bake.outputs(plan).extra):toEqual { "old/b.luau" }
		expect(fs.exists(directory .. "/old/b.luau")):toBe(false)
		expect(Author.bake.outputs(plan, "check").extra):toEqual {}
		local kept = Author.bake.outputs({ directory = directory, files = {} }, "check")
		expect(kept.extra):toEqual {}
	end)

	it("removes folders that pruning leaves empty and keeps the others", function()
		local directory = fresh "folders"
		Author.bake.outputs {
			directory = directory,
			files = { ["old/deep/a.luau"] = "A", ["kept/b.luau"] = "B", ["kept/c.luau"] = "C" },
		}
		Author.bake.outputs { directory = directory, files = { ["kept/b.luau"] = "B" }, prune = true }
		expect(fs.exists(directory .. "/old")):toBe(false)
		expect(fs.exists(directory .. "/kept/b.luau")):toBe(true)
		expect(fs.exists(directory .. "/kept/c.luau")):toBe(false)
	end)

	it("refuses to write through a symbolic link inside the directory", function()
		local directory = fresh "links"
		local outside = fresh "links-outside"
		fs.createDirectory(directory, { makeParents = true })
		fs.createDirectory(outside, { makeParents = true })
		fs.symbolicLink("../links-outside", directory .. "/escape")
		local modes: { Author.OutputMode } = { "write", "check" }
		for _, mode in modes do
			expect(function()
				Author.bake.outputs({ directory = directory, files = { ["escape/a.luau"] = "A" } }, mode)
			end):toThrow "passes through a symbolic link"
		end
		expect(fs.exists(outside .. "/a.luau")):toBe(false)
		fs.remove(directory .. "/escape")
	end)

	it("names a spec that is not a table", function()
		expect(function()
			Support.invoke(Author.bake.outputs, nil)
		end):toThrow "bake/not-a-spec"
	end)

	it("refuses a path that leaves the directory and a spec without one", function()
		for _, path in { "../a.luau", "/a.luau", "a//b.luau", "./a.luau", "" } do
			expect(function()
				Author.bake.outputs { directory = fresh "refuse", files = { [path] = "A" } }
			end):toThrow "bake/bad-output"
		end
		expect(function()
			Author.bake.outputs { directory = "", files = {} }
		end):toThrow "bake/missing-directory"
	end)
end)

describe("authoring/design-views", function()
	local library: Design.Library = {
		name = "Toy",
		parameter = "UI",
		parameterType = "Toy.Controls",
		prelude = { 'local Toy = require("Toy")' },
		returnType = "Instance",
		readable = "Toy.Readable",
		cell = "Toy.Cell",
		kinds = {
			Group = {
				fields = {},
				children = "list",
				call = "UI.Group",
				build = function(): unknown
					return {}
				end,
			},
			Label = {
				fields = { text = { type = "string" } },
				children = "none",
				call = "UI.Label",
				build = function(): unknown
					return {}
				end,
			},
		},
	}

	local function sources(): DesignViews.DesignSource
		local base = Design.document.new("Sign", library, "Group")
		local label
		base, label = Design.document.insert(base, library, "n1", "Label")
		base = Design.document.change(base, library, label, "text", { literal = "Open" })
		local variant: Design.Variant = {
			schema = "compose-design-variant/1",
			name = "SignClosed",
			change = { ["/Label"] = { props = { text = { literal = "Closed" } } } },
		}
		return { source = Design.emit(base, library), variants = { Design.variants.emit(variant) } }
	end

	it("plans one emitted view for each base design and each variant", function()
		local entry = sources()
		local files = DesignViews.designViews { library = library, designs = { entry } }
		expect(files["Sign.luau"]):toBe(entry.source)
		expect(files["SignClosed.luau"]):toContain 'text = "Closed"'
		expect(Design.parse(files["SignClosed.luau"], library).name):toBe "SignClosed"
		local named = DesignViews.designViews { library = library, designs = { entry }, extension = ".view.luau" }
		expect(named["Sign.view.luau"]):toBe(entry.source)
	end)

	it("refuses two views with one name, and a variant that no longer fits its base", function()
		local entry = sources()
		expect(function()
			DesignViews.designViews { library = library, designs = { entry, entry } }
		end):toThrow "bake/duplicate-id"
		local unnamed: Design.Variant = { schema = "compose-design-variant/1" }
		expect(function()
			DesignViews.designViews {
				library = library,
				designs = { { source = entry.source, variants = { Design.variants.emit(unnamed) } } },
			}
		end):toThrow "bake/duplicate-id"
		local lost: Design.Variant = {
			schema = "compose-design-variant/1",
			name = "SignLost",
			remove = { "/Missing" },
		}
		expect(function()
			DesignViews.designViews {
				library = library,
				designs = { { source = entry.source, variants = { Design.variants.emit(lost) } } },
			}
		end):toThrow "A variant removes unknown node /Missing"
	end)
end)

return nil
