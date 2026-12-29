--!strict
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local projectTree, record, expectThrows = Author.projectTree, Support.record, Support.invalidCall
local REPLICATED, SERVER, WORKSPACE, SHARED_BRANCH =
	{ "ReplicatedStorage" }, { "ServerScriptService" }, { "Workspace" }, { "ReplicatedStorage", "Shared" }
local function rojoMap(v: { [string]: Author.RojoValue }): { [string]: Author.RojoValue }
	return v
end
local function rojo(v: Author.RojoValue): Author.RojoValue
	return v
end
local function mount(at: { string }, name: string, path: string): Author.Mount
	return { at = at, name = name, path = path }
end
local function target(name: string, var: string?, id: Author.Identity?, doc: string?): Author.Target
	return { name = name, document = doc or `build/{name}.project.json`, variant = var, identity = id }
end
local function releaseTarget(): { Author.Target }
	return { target("alpha", "release") }
end
local SHARED, BOOT = mount(REPLICATED, "Shared", "source/shared"), mount(SERVER, "Boot", "source/server/boot.luau")
local function plan(
	m: { Author.Mount }?,
	t: { Author.Target }?,
	v: { Author.Variant }?,
	p: ("alias-only" | "any")?
): Author.Plan
	return { mounts = m or { SHARED, BOOT }, targets = t or { target "alpha" }, variants = v, requirePolicy = p }
end
local function child(tree: Author.ProjectNode, k1: string, k2: string): unknown
	return record(tree[k1])[k2]
end
local function expectEqual(a: unknown, b: unknown)
	expect(a):toEqual(b)
end
local function refuses(name: string, msg: string, subject: Author.Plan)
	it(name, function()
		expectThrows(msg, projectTree, subject)
	end)
end

describe("Author.projectTree", function()
	local reader: Author.Mount = {
		at = SHARED_BRANCH,
		name = "Reader",
		path = "source/shared/reader.luau",
		siblings = { "source/shared/writer.luau" },
	}
	local placeholder: Author.Mount = { at = REPLICATED, name = "Placeholder", className = "Folder" }
	it("builds one document per target with the declared branches", function()
		local r = projectTree(plan())
		local rs = { ["$className"] = "Folder", Shared = { ["$path"] = "source/shared" } }
		local ss = { ["$className"] = "Folder", Boot = { ["$path"] = "source/server/boot.luau" } }
		expectEqual(
			{ r.manifest.targets[1].paths, r.order },
			{ { "source/server/boot.luau", "source/shared" }, { "alpha" } }
		)
		expectEqual(r.documents.alpha, {
			name = "alpha",
			tree = { ["$className"] = "DataModel", ReplicatedStorage = rs, ServerScriptService = ss },
		})
	end)
	it("gives the same digest for the same plan and a different one for a changed plan", function()
		local first, changed = projectTree(plan()), plan()
		table.insert(changed.mounts, mount(REPLICATED, "Extra", "source/extra.luau"))
		local d = first.manifest.digest
		expectEqual({ projectTree(plan()).manifest.digest, projectTree(changed).manifest.digest == d }, { d, false })
	end)
	it("accepts a mount whose sibling is mounted beside it", function()
		local r = projectTree(plan { reader, mount(SHARED_BRANCH, "Writer", "source/shared/writer.luau") })
		expect(#r.manifest.targets[1].paths):toEqual(2)
	end)
	it("allows a relative require when the plan asks for it", function()
		local m: Author.Mount = { at = REPLICATED, name = "Shared", path = "source/shared", requires = { "./thing" } }
		expectEqual(projectTree(plan({ m }, nil, nil, "any")).order, { "alpha" })
	end)
	it("stamps a per-target identity as an injected value", function()
		local vals = rojoMap { commit = "abc123", clean = true }
		local r =
			projectTree(plan(nil, { target("alpha", nil, { at = REPLICATED, name = "BuildIdentity", values = vals }) }))
		local node = child(r.documents.alpha.tree, "ReplicatedStorage", "BuildIdentity")
		expectEqual(node, { ["$className"] = "Configuration", ["$attributes"] = vals })
		expectEqual(r.manifest.targets[1].identityValues, vals)
	end)
	it("mounts a generated identity module when the target names its path", function()
		local id: Author.Identity = {
			at = REPLICATED,
			name = "BuildIdentity",
			path = "build/generated/alpha-identity.luau",
			values = { commit = "abc123" },
		}
		local r = projectTree(plan(nil, { target("alpha", nil, id) }))
		expectEqual(child(r.documents.alpha.tree, "ReplicatedStorage", "BuildIdentity"), { ["$path"] = id.path })
	end)
	it("gives two targets different identities from one mount plan", function()
		local a = target("alpha", nil, { at = REPLICATED, name = "BuildIdentity", values = { commit = "aaa" } })
		local b = target("beta", nil, { at = REPLICATED, name = "BuildIdentity", values = { commit = "bbb" } })
		local r = projectTree(plan(nil, { a, b }))
		local ia = record(child(r.documents.alpha.tree, "ReplicatedStorage", "BuildIdentity"))["$attributes"]
		local ib = record(child(r.documents.beta.tree, "ReplicatedStorage", "BuildIdentity"))["$attributes"]
		expectEqual(
			{ ia, ib, child(r.documents.alpha.tree, "ReplicatedStorage", "Shared") },
			{ { commit = "aaa" }, { commit = "bbb" }, { ["$path"] = "source/shared" } }
		)
	end)
	it("drops a variant-excluded path and keeps the rest", function()
		local r =
			projectTree(plan(nil, releaseTarget(), { { name = "release", excludePrefixes = { "source/server/" } } }))
		expectEqual(
			{ r.manifest.targets[1].paths, r.documents.alpha.tree.ServerScriptService == nil },
			{ { "source/shared" }, true }
		)
	end)
	it("drops an exact and a suffix exclusion", function()
		local m = {
			SHARED,
			mount(REPLICATED, "Probe", "source/shared/Probe.client.luau"),
			mount(REPLICATED, "Fixture", "source/fixture.luau"),
		}
		local v: { Author.Variant } = {
			{ name = "release", excludeExact = { "source/fixture.luau" }, excludeSuffixes = { "Probe.client.luau" } },
		}
		expectEqual(projectTree(plan(m, releaseTarget(), v)).manifest.targets[1].paths, { "source/shared" })
	end)
	it("adds a variant-only mount and variant properties", function()
		local v: { Author.Variant } = {
			{
				name = "release",
				mounts = { mount(REPLICATED, "Release", "source/release.luau") },
				properties = { Workspace = rojoMap { StreamingEnabled = true } },
			},
		}
		local r = projectTree(plan(nil, releaseTarget(), v))
		local got = {
			child(r.documents.alpha.tree, "ReplicatedStorage", "Release"),
			record(r.documents.alpha.tree.Workspace)["$properties"],
		}
		expectEqual(got, { { ["$path"] = "source/release.luau" }, { StreamingEnabled = true } })
	end)
	it("leaves the base plan untouched when one target takes a variant", function()
		local r = projectTree(
			plan(
				nil,
				{ target "alpha", target("beta", "release") },
				{ { name = "release", excludePrefixes = { "source/server/" } } }
			)
		)
		expectEqual({ #r.manifest.targets[1].paths, #r.manifest.targets[2].paths }, { 2, 1 })
	end)
	it("keeps properties, attributes, and the unknown-instance flag on a mount", function()
		local m: Author.Mount = {
			at = WORKSPACE,
			name = "Terrain",
			className = "Terrain",
			properties = rojoMap { WaterWaveSize = 0.15 },
			attributes = rojoMap { zone = "north" },
			ignoreUnknownInstances = true,
		}
		local want = {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.15 },
			["$attributes"] = { zone = "north" },
			["$ignoreUnknownInstances"] = true,
		}
		expectEqual(child(projectTree(plan { m }).documents.alpha.tree, "Workspace", "Terrain"), want)
	end)
	it("accepts a scalar, a numeric array, and a nested single-key typed value as properties", function()
		local props = rojoMap {
			Anchored = true,
			BrickColor = { BrickColor = "Really red" },
			Color = { Color3 = { 1, 0, 0 } },
			CFrame = { CFrame = { 0, 5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 } },
		}
		local r =
			projectTree(plan { { at = WORKSPACE, name = "Spawn", className = "SpawnLocation", properties = props } })
		expectEqual(record(record(child(r.documents.alpha.tree, "Workspace", "Spawn"))["$properties"]), props)
	end)
	it("drops a pathless mount and its subtree by tree location", function()
		local m = { SHARED, placeholder, mount({ "ReplicatedStorage", "Placeholder" }, "Deep", "source/deep.luau") }
		local v: { Author.Variant } =
			{ { name = "release", excludeAt = { { at = REPLICATED, name = "Placeholder" } } } }
		local r = projectTree(plan(m, releaseTarget(), v))
		expectEqual(
			{ child(r.documents.alpha.tree, "ReplicatedStorage", "Placeholder") == nil, r.manifest.targets[1].paths },
			{ true, { "source/shared" } }
		)
	end)
	it("keeps other pathless mounts when excludeAt names a different location", function()
		local v: { Author.Variant } = { { name = "release", excludeAt = { { at = REPLICATED, name = "Other" } } } }
		expectEqual(
			child(
				projectTree(plan({ SHARED, placeholder }, releaseTarget(), v)).documents.alpha.tree,
				"ReplicatedStorage",
				"Placeholder"
			),
			{ ["$className"] = "Folder" }
		)
	end)
	it("replaces a base mount's properties and identity value at the same location", function()
		local base: Author.Mount = {
			at = WORKSPACE,
			name = "Terrain",
			className = "Terrain",
			properties = rojoMap { WaterWaveSize = 0.15 },
			attributes = rojoMap { zone = "north" },
		}
		local repl: Author.Mount = {
			at = WORKSPACE,
			name = "Terrain",
			className = "Terrain",
			properties = rojoMap { WaterWaveSize = 0.4 },
			attributes = rojoMap { zone = "south" },
			replace = true,
		}
		local r = projectTree(
			plan({ base }, { target "alpha", target("beta", "release") }, { { name = "release", mounts = { repl } } })
		)
		expectEqual(child(r.documents.beta.tree, "Workspace", "Terrain"), {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.4 },
			["$attributes"] = { zone = "south" },
		})
		expectEqual(child(r.documents.alpha.tree, "Workspace", "Terrain"), {
			["$className"] = "Terrain",
			["$properties"] = { WaterWaveSize = 0.15 },
			["$attributes"] = { zone = "north" },
		})
	end)

	local function terrain(props: { [string]: Author.RojoValue }?, rep: boolean?): Author.Mount
		return { at = WORKSPACE, name = "Terrain", className = "Terrain", properties = props, replace = rep }
	end
	local req: Author.Mount =
		{ at = REPLICATED, name = "Shared", path = "source/shared", requires = { "@app/config", "../other/thing" } }
	refuses("refuses a mount whose script parent sibling is not mounted beside it", "writer.luau", plan { reader })
	refuses(
		"refuses a sibling mounted under another branch",
		"beside",
		plan { reader, mount(SERVER, "Writer", "source/shared/writer.luau") }
	)
	refuses("refuses a bare relative require", "bare-relative-require", plan { req })
	refuses("refuses an unknown variant", "missing", plan(nil, { target("alpha", "missing") }))
	refuses(
		"refuses two mounts at one tree location",
		"Shared",
		plan { SHARED, mount(REPLICATED, "Shared", "source/other") }
	)
	refuses(
		"refuses two targets with one name",
		"alpha",
		plan(nil, { target "alpha", target("alpha", nil, nil, "build/other.project.json") })
	)
	refuses(
		"refuses a mount that carries neither path nor className",
		"Shared",
		plan { { at = REPLICATED, name = "Shared" } }
	)
	refuses("refuses a plan that mounts nothing", "mounts nothing", plan {})
	refuses("refuses a plan with no target", "no target", plan(nil, {}))
	refuses(
		"refuses a property value that is not property shaped",
		"property",
		plan { terrain { size = rojo { width = 1, height = 2 } } }
	)
	refuses(
		"refuses a non-finite number anywhere in a property value",
		"property",
		plan { terrain { Color = rojo { Color3 = { 1, math.nan, 0 } } } }
	)
	refuses(
		"refuses a replace mount with no base mount at its location",
		"replace-without-base",
		plan(nil, releaseTarget(), { { name = "release", mounts = { terrain(nil, true) } } })
	)
	refuses(
		"still refuses two mounts at one tree location when replace is absent",
		"duplicate-mount",
		plan(nil, releaseTarget(), { { name = "release", mounts = { mount(REPLICATED, "Shared", "source/other") } } })
	)
	refuses(
		"refuses an improperly shaped value inside variant properties too",
		"property",
		plan(
			nil,
			releaseTarget(),
			{ { name = "release", properties = { Workspace = { Color = rojo { r = 1, g = 0 } } } } }
		)
	)
end)

return nil
