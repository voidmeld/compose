--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local RobloxTypes = require "./roblox-types"

local CACHE = `.lute/roblox-types/{RobloxTypes.version}-{RobloxTypes.sha256}.d.luau`
local SOURCEMAP = ".lute/studio-sourcemap.json"

local function checked(arguments: { string }): boolean
	return process.run(arguments, { stdio = "inherit" }).ok
end

local function analyze(...: string): boolean
	return checked {
		"luau-lsp",
		"analyze",
		"--flag:LuauSolverV2=true",
		"--platform=roblox",
		"--definitions=" .. CACHE,
		...,
	}
end

local function main(): number
	fs.createDirectory(".lute/roblox-types", { makeParents = true })
	if
		not fs.exists(CACHE)
		and not checked {
			"curl",
			"--fail",
			"--silent",
			"--show-error",
			"--location",
			RobloxTypes.url,
			"--output",
			CACHE,
		}
	then
		return 1
	end
	local digest = process.run { "sha256sum", CACHE }
	if not digest.ok or string.match(digest.stdout, "^(%x+)") ~= RobloxTypes.sha256 then
		print "check-roblox-only: downloaded Roblox declarations failed the pinned digest"
		return 1
	end
	if
		not checked { "rojo", "sourcemap", "studio/design/plugin.project.json", "--absolute", "--output", SOURCEMAP }
		or not analyze("--ignore=**/.lute/**", "verification")
		or not analyze("--sourcemap=" .. SOURCEMAP, "studio")
	then
		return 1
	end
	print "check-roblox-only: native verification and the Studio plugin type-check with Solver V2; engine checks have not run"
	return 0
end

local code = main()
if code ~= 0 then
	process.exit(code)
end
return nil
