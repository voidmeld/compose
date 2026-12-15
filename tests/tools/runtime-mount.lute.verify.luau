--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local Test = require "../harness"
local TemporaryDirectory = require "@verify/src/checks/temporary-directory"
local Walk = require "@verify/src/checks/walk"

local describe, it, expect = Test.describe, Test.it, Test.expect

local MOUNTED = "packages/facet/vendor/compose"

local function documented(): string
	local guide = fs.readFileToString "docs/roblox.md"
	return assert(
		string.match(guide, "### Mount only the runtime.-```json\n(.-)\n```"),
		"docs/roblox.md shows the runtime mount project"
	)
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

local function mounted(map: string): { [string]: true }
	local found: { [string]: true } = {}
	for name in string.gmatch(map, MOUNTED .. '/([^/"]+)') do
		found[name] = true
	end
	return found
end

describe("the documented runtime mount", function()
	it("leaves only the runtime surfaces of src in a place", function()
		local map = sourcemap(documented())
		expect(mounted(map)):toEqual { core = true, roblox = true, design = true, ["design-editor"] = true }
		expect(string.find(map, '"name":"checks"', 1, true)):toBeNil()
		expect(string.find(map, '"name":"test-scene"', 1, true)):toBeNil()
		expect(string.find(map, MOUNTED .. "/core/init.luau", 1, true) ~= nil):toBe(true)
	end)

	it("ships the lint rule and test scene when the project ignores nothing", function()
		local project = string.gsub(documented(), '"globIgnorePaths": %b[],%s*', "")
		local map = sourcemap(project)
		expect(mounted(map).checks):toBe(true)
		expect(mounted(map)["test-scene"]):toBe(true)
	end)

	it("keeps the test scene module when the project ignores only the folder contents", function()
		local project = string.gsub(documented(), '%s*"[^"]*/checks",', "")
		project = string.gsub(project, '%s*"[^"]*/test%-scene",', "")
		local map = sourcemap(project)
		expect(string.find(map, '"name":"test-scene"', 1, true) ~= nil):toBe(true)
		expect(string.find(map, MOUNTED .. "/test-scene/roblox.luau", 1, true)):toBeNil()
	end)
end)

return nil
