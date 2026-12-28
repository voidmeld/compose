--!strict

local fs = require "@std/fs"
local process = require "@lute/process"
local system = require "@lute/system"

local DIRECTORY = ".lute/tmp/compose-gate"

local SOURCE_TREES = {
	"pkg.luau",
	".config.luau",
	"src",
	"authoring",
	"checks",
	"design-editor",
	"test-scene",
	"tests",
	"tools",
	"bench",
	"examples",
	"verification",
}

local TYPED_TREES = {
	"pkg.luau",
	".config.luau",
	"lint.config.luau",
	"src",
	"authoring",
	"checks",
	"design-editor",
	"test-scene",
	"tests",
	"tools",
	"bench",
	"examples",
}

local USAGE =
	"usage: lute run tools/gate.luau [--native] [--only producer]... [--tier name]... [--case id]... [--file spec]... [--name text] [--rerun] [--explain id] [--list]"
local native = false
local flags: { string } = {}
for position = 2, #process.args do
	if process.args[position] == "--native" then
		native = true
	else
		table.insert(flags, process.args[position])
	end
end

for _, tree in { SOURCE_TREES, TYPED_TREES } do
	for _, target in tree do
		if not fs.exists(target) then
			print(("gate: requires missing target %s"):format(target))
			process.exit(1)
		end
	end
end

local complete = #flags == 0
if complete then
	local status = process.run { "git", "status", "--porcelain" }
	if not status.ok or string.match(status.stdout, "%S") ~= nil then
		print "gate: full candidate requires a clean committed HEAD; use focused checks while editing, then commit locally before the full gate and push"
		process.exit(1)
	end
end
local installed = process.run { "lute", "pkg", "install", "--vendor", "--locked" }
if not installed.ok then
	print("gate: lute pkg install --vendor --locked failed\n" .. installed.stdout .. installed.stderr)
	process.exit(1)
end
local Lock = require "../pkg.lock"
local VERIFY_ROOT = ".lpm/" .. Lock.devDependencies.verify

local Gate = require "@verify/src/gate"
local Lute = require "@verify/src/lute"
local resources = require "./lib/gate-resources"
local Manifest = require "../tests/manifest"

local specs = table.clone(Manifest)
assert(#specs > 0, "the test manifest names no specification")
local processLimit = math.max(1, system.threadCount())

local function check(id: string, why: string, argv: { string }, targets: { string }?, tier: string?): Gate.ProducerDraft
	local full = table.clone(argv)
	if targets ~= nil then
		table.move(targets, 1, #targets, #full + 1, full)
	end
	return { id = id, kind = "command", argv = full, why = why, tier = tier or "fast" }
end

local function script(id: string, why: string, path: string, ...: string): Gate.ProducerDraft
	return check(id, why, { "lute", "run", path, ... })
end

local function slow(producer: Gate.ProducerDraft): Gate.ProducerDraft
	producer.tier = "slow"
	producer.deadlineSeconds = 1800
	producer.exclusive = true
	return producer
end

local ANALYZE = {
	"luau-lsp",
	"analyze",
	"--flag:LuauSolverV2=true",
	"--platform=standard",
	"--ignore=**/.lute/**",
	"--ignore=**/.lpm/**",
	"--ignore=**/build/**",
}

local deferrals: { [string]: string } = {}
if not native then
	deferrals["roblox-engine"] = "the portable gate does not run Studio; use --native"
	deferrals["roblox-heartbeat"] = "the portable gate does not run Studio; use --native"
end
if process.env.CI == "true" then
	deferrals["clean-clone"] = "CI already runs the gate in a fresh checkout of HEAD"
end

local draft: Gate.Draft = {
	id = "compose-gate",
	producers = {
		check("format", "source is formatted exactly as stylua.toml specifies", { "stylua", "--check" }, SOURCE_TREES),
		script(
			"type-policy",
			"strict maintained Luau has no explicit any or type assertions",
			"tools/check-no-any.luau"
		),
		script("environments", "production code preserves safe environments", "tools/check-environments.luau"),
		script(
			"spec-style",
			"specifications declare compact describe, it and expect bindings once, except raw harness API subjects",
			"tools/check-spec-style.luau"
		),
		script(
			"comments",
			"source contains only permitted tool directives, never explanatory comments",
			"tools/check-code-comments.luau"
		),
		script("agentic", "agent instructions satisfy the repository policy", "tools/check-agentic.luau"),
		script("bloat", "files and trees stay within their recorded line ceilings", "tools/check-bloat.luau"),
		script("lint", "all maintained files pass the configured lint rules", "tools/run-lint.luau"),
		check(
			"types",
			"every portable package, test, tool, benchmark, example, and configuration type-checks strictly under the current type solver",
			ANALYZE,
			TYPED_TREES
		),
		script(
			"test-manifest",
			"the committed run manifest is the corpus on disk, so what runs is a reviewed artefact",
			"tools/check-test-manifest.luau"
		),
		{
			id = "tests",
			kind = "tests",
			worker = "tests/worker.luau",
			locators = specs,
			isolate = true,
			workers = resources(processLimit, system.totalMemory(), #specs),
			sourceDeadlineSeconds = 600,
			tier = "fast",
			why = "unit, property, lifecycle failure-injection, adapter contract and example tests pass",
			deadlineSeconds = 1800,
		},
		slow(
			script(
				"benchmark-parity",
				"every benchmark workload and scenario builds the same observable tree in every framework",
				"bench/run.luau",
				"--verify",
				"--suite",
				"all"
			)
		),
		check(
			"verify-check",
			"every specification satisfies the Verify consumer rules, and a portable one is portable",
			{
				"lute",
				"run",
				VERIFY_ROOT .. "/tools/verify-check.luau",
				"--ruleset",
				"roblox",
				"tests",
				"verification",
			}
		),
		script(
			"roblox-only",
			"native verification type-checks with Solver V2 and the pinned Roblox declarations",
			"tools/check-roblox-only.luau"
		),
		script(
			"boundary",
			"src/core names nothing Roblox-specific and takes no ambient clock",
			"tools/check-boundary.luau"
		),
		script(
			"provenance",
			"no foreign source tree, no dependency descriptor, and the licence inventory is complete",
			"tools/check-provenance.luau"
		),
		script(
			"leakage",
			"checks that no content from a consumer repository leaked into this repository",
			"tools/check-leakage.luau"
		),
		script(
			"public-surface",
			"the documented public API and the exported public API are the same set",
			"tools/check-public-surface.luau"
		),
		script(
			"production-surface",
			"no Verify framework, specification or test-harness source reaches a built production artefact",
			"tools/check-production-surface.luau"
		),
		{
			id = "roblox-engine",
			kind = "native",
			exclusive = true,
			argv = {
				"lute",
				"run",
				VERIFY_ROOT .. "/tools/run.luau",
				"--entry",
				"verification/roblox/entry.luau",
				"--host",
				"studio",
				"--context",
				"Client",
				"--deadline",
				"300",
			},
			requires = { "native-studio" },
			tier = "native",
			why = "the engine checks run in a launched Studio Play client and report through the standard report",
		},
		{
			id = "roblox-heartbeat",
			kind = "native",
			exclusive = true,
			argv = {
				"lute",
				"run",
				VERIFY_ROOT .. "/tools/run.luau",
				"--entry",
				"verification/roblox/entry.luau",
				"--host",
				"studio",
				"--context",
				"Server",
				"--case",
				"spring-heartbeat",
				"--deadline",
				"300",
			},
			requires = { "native-studio" },
			tier = "native",
			why = "the server frame source still settles springs on Heartbeat",
		},
		{
			id = "clean-clone",
			exclusive = true,
			kind = "command",
			argv = { "lute", "run", "tools/check-clean-clone.luau" },
			why = "a fresh clone of HEAD builds and tests with no working-tree state",
			tier = "slow",
			deadlineSeconds = 1800,
		},
	},
	policy = {
		concurrency = math.min(3, processLimit),
		commandDeadlineSeconds = 900,
		deadlineSeconds = 3600,
		deferrals = deferrals,
	},
}

local exitCode = Lute.gate.cli(draft, flags, {
	usage = USAGE,
	options = {
		directory = DIRECTORY,
		processLimit = processLimit,
		capabilities = if native then { "native-studio" } else {},
	},
})
if exitCode ~= 0 then
	process.exit(exitCode)
end
