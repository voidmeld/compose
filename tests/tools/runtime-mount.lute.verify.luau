--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Test = require "../harness"
local TemporaryDirectory = require "@verify/src/checks/temporary-directory"
local Walk = require "@verify/src/checks/walk"

local describe, it, expect = Test.describe, Test.it, Test.expect

local MOUNTED = ".lpm/compose/src"

local function documented(): string
	local guide = fs.readFileToString "docs/roblox.md"
	local project = assert(
		string.match(guide, "### Mount `src`.-```json\n(.-)\n```"),
		"docs/roblox.md shows the project that mounts src"
	)
	return (string.gsub(project, "%.lpm/compose@<tag>/src", MOUNTED))
end

local function sourcemap(project: string): string
	return TemporaryDirectory.run(TemporaryDirectory.root(), "compose-runtime-mount", function(root): string
		fs.writeStringToFile(root .. "/rokit.toml", fs.readFileToString "rokit.toml")
		fs.writeStringToFile(root .. "/default.project.json", project)
		for _, path in Walk.paths("src", { ".luau" }) do
			local target = root .. "/" .. MOUNTED .. string.sub(path, 4)
			fs.createDirectory(assert(string.match(target, "^(.*)/")), { makeParents = true })
			fs.writeStringToFile(target, fs.readFileToString(path))
		end
		local result = process.run(
			{ "rojo", "sourcemap", "default.project.json", "--include-non-scripts" },
			{ cwd = root }
		)
		assert(result.ok, result.stderr)
		return result.stdout
	end)
end

describe("the documented mount of src", function()
	it("puts only the runtime surfaces in a place", function()
		local map = sourcemap(documented())
		local found: { [string]: true } = {}
		for name in string.gmatch(map, '%.lpm/compose/src/([^/"]+)') do
			found[name] = true
		end
		expect(found):toEqual { core = true, roblox = true, design = true }
		for _, name in { "checks", "test-scene", "lint-rules", "design-editor" } do
			expect(string.find(map, `"name":"{name}"`, 1, true)):toBeNil()
		end
		expect(string.find(map, MOUNTED .. "/core/init.luau", 1, true) ~= nil):toBe(true)
	end)

	it("keeps the design editor, the test scene and the lint rule beside src", function()
		expect(fs.exists "src/design-editor"):toBe(false)
		expect(fs.exists "src/test-scene"):toBe(false)
		expect(fs.exists "src/checks"):toBe(false)
		expect(fs.exists "design-editor/init.luau"):toBe(true)
		expect(fs.exists "test-scene/init.luau"):toBe(true)
		expect(fs.exists "test-scene/roblox.luau"):toBe(true)
		expect(fs.exists "checks/lint-rules/compose_boundaries.luau"):toBe(true)
	end)
end)

return nil
