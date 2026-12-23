--!strict

local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function rojoMap(value: { [string]: Author.RojoValue }): { [string]: Author.RojoValue }
	return value
end

local function rojo(value: Author.RojoValue): Author.RojoValue
	return value
end

local function plan(overrides: {
	mounts: { Author.Mount }?,
	targets: { Author.Target }?,
	variants: { Author.Variant }?,
	requirePolicy: ("alias-only" | "any")?,
}?): Author.Plan
	local base: Author.Plan = {
		mounts = if overrides and overrides.mounts
			then overrides.mounts
			else {
				{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
				{ at = { "ServerScriptService" }, name = "Boot", path = "source/server/boot.luau" },
			},
		targets = if overrides and overrides.targets
			then overrides.targets
			else { { name = "alpha", document = "build/alpha.project.json" } },
		variants = if overrides then overrides.variants else nil,
		requirePolicy = if overrides then overrides.requirePolicy else nil,
	}
	return base
end

local function releaseTarget(): { Author.Target }
	return { { name = "alpha", document = "build/alpha.project.json", variant = "release" } }
end

describe("Author.projectTree", function()
	it("builds one document per target with the declared branches", function()
		local result = Author.projectTree(plan())
		expect(result.manifest.targets[1].paths):toEqual { "source/server/boot.luau", "source/shared" }
		expect(result.order):toEqual { "alpha" }
		expect(result.documents.alpha):toEqual {
			name = "alpha",
			tree = {
				["$className"] = "DataModel",
				ReplicatedStorage = {
					["$className"] = "Folder",
					Shared = { ["$path"] = "source/shared" },
				},
				ServerScriptService = {
					["$className"] = "Folder",
					Boot = { ["$path"] = "source/server/boot.luau" },
				},
			},
		}
	end)

	it("gives the same digest for the same plan and a different one for a changed plan", function()
		local first = Author.projectTree(plan())
		expect(Author.projectTree(plan()).manifest.digest):toEqual(first.manifest.digest)
		local changed = plan()
		table.insert(changed.mounts, { at = { "ReplicatedStorage" }, name = "Extra", path = "source/extra.luau" })
		expect(Author.projectTree(changed).manifest.digest == first.manifest.digest):toEqual(false)
	end)

	it("accepts a mount whose sibling is mounted beside it", function()
		local result = Author.projectTree(plan {
			mounts = {
				{
					at = { "ReplicatedStorage", "Shared" },
					name = "Reader",
					path = "source/shared/reader.luau",
					siblings = { "source/shared/writer.luau" },
				},
				{ at = { "ReplicatedStorage", "Shared" }, name = "Writer", path = "source/shared/writer.luau" },
			},
		})
		expect(#result.manifest.targets[1].paths):toEqual(2)
	end)

	it("allows a relative require when the plan asks for it", function()
		local subject = plan {
			requirePolicy = "any",
			mounts = {
				{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared", requires = { "./thing" } },
			},
		}
		expect(Author.projectTree(subject).order):toEqual { "alpha" }
	end)

	it("stamps a per-target identity as an injected value", function()
		local result = Author.projectTree(plan {
			targets = {
				{
					name = "alpha",
					document = "build/alpha.project.json",
					identity = {
						at = { "ReplicatedStorage" },
						name = "BuildIdentity",
						values = { commit = "abc123", clean = true },
					},
				},
			},
		})
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).BuildIdentity):toEqual {
			["$className"] = "Configuration",
			["$attributes"] = { commit = "abc123", clean = true },
		}
		expect(result.manifest.targets[1].identityValues):toEqual { commit = "abc123", clean = true }
	end)

	it("mounts a generated identity module when the target names its path", function()
		local result = Author.projectTree(plan {
			targets = {
				{
					name = "alpha",
					document = "build/alpha.project.json",
					identity = {
						at = { "ReplicatedStorage" },
						name = "BuildIdentity",
						path = "build/generated/alpha-identity.luau",
						values = { commit = "abc123" },
					},
				},
			},
		})
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).BuildIdentity):toEqual {
			["$path"] = "build/generated/alpha-identity.luau",
		}
	end)

	it("gives two targets different identities from one mount plan", function()
		local result = Author.projectTree(plan {
			targets = {
				{
					name = "alpha",
					document = "build/alpha.project.json",
					identity = { at = { "ReplicatedStorage" }, name = "BuildIdentity", values = { commit = "aaa" } },
				},
				{
					name = "beta",
					document = "build/beta.project.json",
					identity = { at = { "ReplicatedStorage" }, name = "BuildIdentity", values = { commit = "bbb" } },
				},
			},
		})
		expect(
			(Support.record((Support.record(result.documents.alpha.tree.ReplicatedStorage)).BuildIdentity))["$attributes"]
		):toEqual { commit = "aaa" }
		expect(
			(Support.record((Support.record(result.documents.beta.tree.ReplicatedStorage)).BuildIdentity))["$attributes"]
		):toEqual { commit = "bbb" }
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).Shared):toEqual {
			["$path"] = "source/shared",
		}
	end)

	it("drops a variant-excluded path and keeps the rest", function()
		local result = Author.projectTree(plan {
			variants = { { name = "release", excludePrefixes = { "source/server/" } } },
			targets = releaseTarget(),
		})
		expect(result.manifest.targets[1].paths):toEqual { "source/shared" }
		expect(result.documents.alpha.tree.ServerScriptService):toEqual(nil)
	end)

	it("drops an exact and a suffix exclusion", function()
		local subject = plan {
			mounts = {
				{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
				{ at = { "ReplicatedStorage" }, name = "Probe", path = "source/shared/Probe.client.luau" },
				{ at = { "ReplicatedStorage" }, name = "Fixture", path = "source/fixture.luau" },
			},
			variants = {
				{
					name = "release",
					excludeExact = { "source/fixture.luau" },
					excludeSuffixes = { "Probe.client.luau" },
				},
			},
			targets = releaseTarget(),
		}
		expect(Author.projectTree(subject).manifest.targets[1].paths):toEqual { "source/shared" }
	end)

	it("adds a variant-only mount and variant properties", function()
		local result = Author.projectTree(plan {
			variants = {
				{
					name = "release",
					mounts = { { at = { "ReplicatedStorage" }, name = "Release", path = "source/release.luau" } },
					properties = { Workspace = rojoMap { StreamingEnabled = true } },
				},
			},
			targets = releaseTarget(),
		})
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).Release):toEqual {
			["$path"] = "source/release.luau",
		}
		expect((Support.record(result.documents.alpha.tree.Workspace))["$properties"]):toEqual {
			StreamingEnabled = true,
		}
	end)

	it("leaves the base plan untouched when one target takes a variant", function()
		local result = Author.projectTree(plan {
			variants = { { name = "release", excludePrefixes = { "source/server/" } } },
			targets = {
				{ name = "alpha", document = "build/alpha.project.json" },
				{ name = "beta", document = "build/beta.project.json", variant = "release" },
			},
		})
		expect({ #result.manifest.targets[1].paths, #result.manifest.targets[2].paths }):toEqual { 2, 1 }
	end)

	it("keeps properties, attributes, and the unknown-instance flag on a mount", function()
		local subject = plan {
			mounts = {
				{
					at = { "Workspace" },
					name = "Terrain",
					className = "Terrain",
					properties = rojoMap { WaterWaveSize = 0.15 },
					attributes = rojoMap { zone = "north" },
					ignoreUnknownInstances = true,
				},
			},
		}
		expect((Support.record(Author.projectTree(subject).documents.alpha.tree.Workspace)).Terrain):toEqual {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.15 },
			["$attributes"] = { zone = "north" },
			["$ignoreUnknownInstances"] = true,
		}
	end)

	it("accepts a scalar, a numeric array, and a nested single-key typed value as properties", function()
		local props = rojoMap {
			Anchored = true,
			BrickColor = { BrickColor = "Really red" },
			Color = { Color3 = { 1, 0, 0 } },
			CFrame = { CFrame = { 0, 5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 } },
		}
		local subject = plan {
			mounts = { { at = { "Workspace" }, name = "Spawn", className = "SpawnLocation", properties = props } },
		}
		local actual = Support.record(
			(Support.record((Support.record(Author.projectTree(subject).documents.alpha.tree.Workspace)).Spawn))["$properties"]
		)
		expect(actual):toEqual(props)
	end)

	it("drops a pathless mount and its subtree by tree location", function()
		local result = Author.projectTree(plan {
			mounts = {
				{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
				{ at = { "ReplicatedStorage" }, name = "Placeholder", className = "Folder" },
				{ at = { "ReplicatedStorage", "Placeholder" }, name = "Deep", path = "source/deep.luau" },
			},
			variants = {
				{ name = "release", excludeAt = { { at = { "ReplicatedStorage" }, name = "Placeholder" } } },
			},
			targets = releaseTarget(),
		})
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).Placeholder):toEqual(nil)
		expect(result.manifest.targets[1].paths):toEqual { "source/shared" }
	end)

	it("keeps other pathless mounts when excludeAt names a different location", function()
		local result = Author.projectTree(plan {
			mounts = {
				{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
				{ at = { "ReplicatedStorage" }, name = "Placeholder", className = "Folder" },
			},
			variants = { { name = "release", excludeAt = { { at = { "ReplicatedStorage" }, name = "Other" } } } },
			targets = releaseTarget(),
		})
		expect((Support.record(result.documents.alpha.tree.ReplicatedStorage)).Placeholder):toEqual {
			["$className"] = "Folder",
		}
	end)

	it("replaces a base mount's properties and identity value at the same location", function()
		local result = Author.projectTree(plan {
			mounts = {
				{
					at = { "Workspace" },
					name = "Terrain",
					className = "Terrain",
					properties = rojoMap { WaterWaveSize = 0.15 },
					attributes = rojoMap { zone = "north" },
				},
			},
			variants = {
				{
					name = "release",
					mounts = {
						{
							at = { "Workspace" },
							name = "Terrain",
							className = "Terrain",
							properties = rojoMap { WaterWaveSize = 0.4 },
							attributes = rojoMap { zone = "south" },
							replace = true,
						},
					},
				},
			},
			targets = {
				{ name = "alpha", document = "build/alpha.project.json" },
				{ name = "beta", document = "build/beta.project.json", variant = "release" },
			},
		})
		expect((Support.record(result.documents.beta.tree.Workspace)).Terrain):toEqual {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.4 },
			["$attributes"] = { zone = "south" },
		}
		expect((Support.record(result.documents.alpha.tree.Workspace)).Terrain):toEqual {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.15 },
			["$attributes"] = { zone = "north" },
		}
	end)

	local refusals: { { name: string, subject: Author.Plan, message: string } } = {
		{
			name = "refuses a mount whose script parent sibling is not mounted beside it",
			subject = plan {
				mounts = {
					{
						at = { "ReplicatedStorage", "Shared" },
						name = "Reader",
						path = "source/shared/reader.luau",
						siblings = { "source/shared/writer.luau" },
					},
				},
			},
			message = "writer.luau",
		},
		{
			name = "refuses a sibling mounted under another branch",
			subject = plan {
				mounts = {
					{
						at = { "ReplicatedStorage", "Shared" },
						name = "Reader",
						path = "source/shared/reader.luau",
						siblings = { "source/shared/writer.luau" },
					},
					{ at = { "ServerScriptService" }, name = "Writer", path = "source/shared/writer.luau" },
				},
			},
			message = "beside",
		},
		{
			name = "refuses a bare relative require",
			subject = plan {
				mounts = {
					{
						at = { "ReplicatedStorage" },
						name = "Shared",
						path = "source/shared",
						requires = { "@app/config", "../other/thing" },
					},
				},
			},
			message = "bare-relative-require",
		},
		{
			name = "refuses an unknown variant",
			subject = plan {
				targets = { { name = "alpha", document = "build/alpha.project.json", variant = "missing" } },
			},
			message = "missing",
		},
		{
			name = "refuses two mounts at one tree location",
			subject = plan {
				mounts = {
					{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
					{ at = { "ReplicatedStorage" }, name = "Shared", path = "source/other" },
				},
			},
			message = "Shared",
		},
		{
			name = "refuses two targets with one name",
			subject = plan {
				targets = {
					{ name = "alpha", document = "build/alpha.project.json" },
					{ name = "alpha", document = "build/other.project.json" },
				},
			},
			message = "alpha",
		},
		{
			name = "refuses a mount that carries neither path nor className",
			subject = plan { mounts = { { at = { "ReplicatedStorage" }, name = "Shared" } } },
			message = "Shared",
		},
		{
			name = "refuses a plan that mounts nothing",
			subject = plan { mounts = {} },
			message = "mounts nothing",
		},
		{
			name = "refuses a plan with no target",
			subject = plan { targets = {} },
			message = "no target",
		},
		{
			name = "refuses a property value that is not property shaped",
			subject = plan {
				mounts = {
					{
						at = { "Workspace" },
						name = "Terrain",
						className = "Terrain",
						properties = { size = rojo { width = 1, height = 2 } },
					},
				},
			},
			message = "property",
		},
		{
			name = "refuses a non-finite number anywhere in a property value",
			subject = plan {
				mounts = {
					{
						at = { "Workspace" },
						name = "Terrain",
						className = "Terrain",
						properties = { Color = rojo { Color3 = { 1, math.nan, 0 } } },
					},
				},
			},
			message = "property",
		},
		{
			name = "refuses a replace mount with no base mount at its location",
			subject = plan {
				variants = {
					{
						name = "release",
						mounts = { { at = { "Workspace" }, name = "Terrain", className = "Terrain", replace = true } },
					},
				},
				targets = releaseTarget(),
			},
			message = "replace-without-base",
		},
		{
			name = "still refuses two mounts at one tree location when replace is absent",
			subject = plan {
				variants = {
					{
						name = "release",
						mounts = { { at = { "ReplicatedStorage" }, name = "Shared", path = "source/other" } },
					},
				},
				targets = releaseTarget(),
			},
			message = "duplicate-mount",
		},
		{
			name = "refuses an improperly shaped value inside variant properties too",
			subject = plan {
				variants = { { name = "release", properties = { Workspace = { Color = rojo { r = 1, g = 0 } } } } },
				targets = releaseTarget(),
			},
			message = "property",
		},
	}
	for _, case in refusals do
		it(case.name, function()
			expect(function()
				Author.projectTree(case.subject)
			end):toThrow(case.message)
		end)
	end
end)

return nil
