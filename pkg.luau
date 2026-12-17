--!strict

return {
	package = {
		name = "voidmeld/compose",
		version = "0.8.10",
		files = {
			"src/**",
			"authoring/**",
			"checks/**",
			"design-editor/**",
			"test-scene/**",
			"docs/**",
			"/.agents/skills/compose/**",
			"/default.project.json",
			"/README.md",
			"/CHANGELOG.md",
			"/LICENSE",
			"!**/*.verify.luau",
		},
		metadata = {
			description = "A reactive UI and scene library for Roblox, written in strict Luau.",
			license = "MIT",
			repository = "https://github.com/voidmeld/compose",
			exports = {
				Compose = "src/core",
				ComposeRoblox = "src/roblox",
				TestScene = "test-scene",
				RobloxEmulator = "test-scene/roblox.luau",
				Design = "src/design",
				DesignEditor = "design-editor",
				Author = "authoring",
			},
		},
		dependencies = {},
		dev_dependencies = {
			verify = {
				sourceKind = "github",
				source = "https://github.com/voidmeld/verify",
				rev = "v0.15.0",
			},
		},
	},
}
