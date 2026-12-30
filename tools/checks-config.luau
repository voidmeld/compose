--!strict

local fs = require "@std/fs"

local Policy = require "./checks-policy"
local Repository = require "@verify/src/checks/repository"
local Clone = require "@verify/src/checks/clean-clone"
local Comments = require "@verify/src/checks/comments"
local Manifest = require "@verify/src/checks/manifest"
local Provenance = require "@verify/src/checks/provenance"
local Surface = require "@verify/src/checks/surface"

local function package(prefix: string, entry: string, load: () -> unknown)
	return { prefix = prefix, entry = entry, load = load }
end

local function apiPages(): { string }
	local pages = { "docs/api.md" }
	if fs.exists "docs/api" then
		for _, entry in fs.listDirectory "docs/api" do
			table.insert(pages, "docs/api/" .. entry.name)
		end
	end
	table.sort(pages)
	return pages
end

local config: {
	boundary: Repository.Boundary,
	leakage: Repository.Scan,
	provenance: Provenance.Config,
	comments: Comments.Config,
	manifest: Manifest.Config,
	publicSurface: Surface.Config,
	cleanClone: Clone.Config,
	noAny: Repository.Selection,
	specStyle: Repository.Selection,
} =
	{
		boundary = { root = "src/core", allowMissing = true, rules = Policy.boundary },
		leakage = {
			suffixes = { ".luau", ".lua", ".md", ".json", ".toml", ".txt", ".yml", ".yaml" },
			exclude = { [Policy.selfPath] = true, LICENSE = true },
			rules = Policy.leakage,
			allowedLiterals = {},
		},
		provenance = {
			forbiddenPaths = {
				"vendor",
				"third_party",
				"third-party",
				"node_modules",
				"Packages",
				"DevPackages",
				"bench/frameworks",
			},
			license = "LICENSE",
			licensePrefix = "MIT License\n",
			licenseFragments = {
				"Copyright (c) 2026 voidmeld",
				"Permission is hereby granted, free of charge, to any person obtaining a copy",
			},
			lock = "pkg.lock.luau",
			dependencyCommand = { "lute", "pkg", "install", "--locked" },
			root = ".",
			skip = { ".git/", "build/", "bench/results/", ".lute/", ".lpm/" },
			suffixes = { ".luau", ".lua", ".md", ".toml", ".json", ".yml", ".yaml", ".sh", ".py" },
			descriptors = {
				"manifest.json",
				"package.json",
				"package-lock.json",
				"wally.toml",
				"wally.lock",
				"rotriever.toml",
			},
			noticeNames = { "LICENSE", "LICENCE", "LICENSE.md", "LICENCE.md", "COPYING", "NOTICE", "NOTICE.md" },
			expectedNotices = { LICENSE = "Compose's MIT license grant" },
			scriptExceptions = {},
			forbiddenSuffixes = { ".py" },
			justifiedSuffixes = { ".sh" },
		},
		comments = {
			roots = {
				"authoring",
				"bench",
				"checks",
				"design-editor",
				"examples",
				"src",
				"test-scene",
				"tests",
				"tools",
				"verification",
			},
			files = { "pkg.luau", "pkg.lock.luau", ".config.luau", "lint.config.luau" },
			configFiles = { ".styluaignore", "rokit.toml", "stylua.toml" },
			allowed = { "^%-%-![A-Za-z]+", "^%-%-# selene" },
			lineDirectives = true,
		},
		manifest = { path = "tests/manifest.luau", rules = { { root = "tests", pattern = "%.verify%.luau$" } } },
		publicSurface = {
			docs = apiPages(),
			undocumented = {
				["Compose.__resetForTests"] = "test seam, named with a reserved prefix",
				["ComposeRoblox.__resetForTests"] = "test seam, named with a reserved prefix",
			},
			packages = {
				package("Compose", "src/core/init.luau", function()
					return require "../src/core"
				end),
				package("TestScene", "test-scene/init.luau", function()
					return require "../test-scene"
				end),
				package("ComposeRoblox", "src/roblox/init.luau", function()
					return require "../src/roblox"
				end),
				package("Design", "src/design/init.luau", function()
					return require "../src/design"
				end),
				package("DesignEditor", "design-editor/init.luau", function()
					return require "../design-editor"
				end),
				package("RobloxEmulator", "test-scene/roblox.luau", function()
					return require "../test-scene/roblox"
				end),
				package("Author", "authoring/init.luau", function()
					return require "../authoring"
				end),
			},
		},
		cleanClone = {
			prefix = "compose-clean-clone",
			command = { "lute", "run", "tools/gate.luau", "--tier", "fast" },
			requiredPaths = { "pkg.lock.luau" },
		},
		noAny = { untracked = true, exclude = { ["pkg.lock.luau"] = true } },
		specStyle = { untracked = true },
	}

return config
