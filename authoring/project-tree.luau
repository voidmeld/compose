--!strict
local Diagnostics = require "./diagnostics"
local Digest = require "./digest"
local desc = Diagnostics.describe
export type Scalar = string | number | boolean
export type RojoValue = Diagnostics.RojoValue
export type Mount = {
	at: { string },
	name: string,
	path: string?,
	className: string?,
	properties: { [string]: RojoValue }?,
	attributes: { [string]: RojoValue }?,
	ignoreUnknownInstances: boolean?,
	siblings: { string }?,
	requires: { string }?,
	replace: boolean?,
}
export type ExcludeAt = { at: { string }, name: string }
export type Variant = {
	name: string,
	excludeExact: { string }?,
	excludePrefixes: { string }?,
	excludeSuffixes: { string }?,
	excludeAt: { ExcludeAt }?,
	mounts: { Mount }?,
	properties: { [string]: { [string]: RojoValue } }?,
}
export type Identity = { at: { string }, name: string, path: string?, values: { [string]: RojoValue } }
export type Target = { name: string, document: string, variant: string?, identity: Identity? }
export type Plan = {
	className: string?,
	mounts: { Mount },
	variants: { Variant }?,
	targets: { Target },
	requirePolicy: ("alias-only" | "any")?,
}
export type Node = { [string]: RojoValue }
export type Document = { name: string, tree: Node }
export type ManifestEntry = {
	target: string,
	document: string,
	variant: string?,
	paths: { string },
	identityValues: { [string]: RojoValue }?,
}
export type Manifest = { targets: { ManifestEntry }, digest: string }
export type ProjectTree = { documents: { [string]: Document }, order: { string }, manifest: Manifest }

local function fail(code: string, summary: string, fields: Diagnostics.Fields): never
	return Diagnostics.raise("project-tree/" .. code, summary, fields)
end

local function copyRojoValues(source: { [string]: RojoValue }?): { [string]: RojoValue }?
	if source == nil then
		return nil
	end
	local copy: { [string]: RojoValue } = {}
	for key, value in source do
		if not Diagnostics.isRojoValue(value) then
			return fail("not-property-shaped", ("value %q cannot become a property"):format(key), {
				key = key,
				actual = desc(value),
				expected = "a scalar, an array of finite numbers, or a single-key typed value",
			})
		end
		copy[key] = Diagnostics.copyRojoValue(value)
	end
	return copy
end

local function startsWith(text: string, prefix: string): boolean
	return string.sub(text, 1, #prefix) == prefix
end

local function mountLabel(m: Mount): string
	return table.concat(m.at, ".") .. "." .. m.name
end

local function validateMount(m: Mount, i: number)
	if type(m.name) ~= "string" or m.name == "" then
		fail("unnamed-mount", "a mount has no name", { index = i, expected = "a non-empty name" })
	end
	if type(m.at) ~= "table" then
		fail(
			"unplaced-mount",
			("mount %q names no tree location"):format(m.name),
			{ index = i, expected = "at, an array of ancestor names" }
		)
	end
	if m.path == nil and m.className == nil then
		fail(
			"empty-mount",
			("mount %q carries neither path nor className"):format(m.name),
			{ index = i, expected = "a source path, a className, or both" }
		)
	end
end

local function refuseBareRelativeRequires(mounts: { Mount }?)
	local listed: { Mount } = mounts or {}
	for _, m in listed do
		local requires: { string } = m.requires or {}
		for _, req in requires do
			if startsWith(req, "./") or startsWith(req, "../") then
				fail("bare-relative-require", ("mount %q requires %q by relative path"):format(mountLabel(m), req), {
					key = req,
					expected = "an alias-prefixed request",
					contract = "a mounted module keeps its request stable wherever the tree places it",
					fix = "give the request an alias, or set requirePolicy to any",
				})
			end
		end
	end
end

local function excluded(m: Mount, v: Variant?): boolean
	if v == nil then
		return false
	end
	local path = m.path
	if path ~= nil then
		if v.excludeExact ~= nil and table.find(v.excludeExact, path) ~= nil then
			return true
		end
		for _, prefix in v.excludePrefixes or {} do
			if startsWith(path, prefix) then
				return true
			end
		end
		for _, suffix in v.excludeSuffixes or {} do
			if #suffix <= #path and string.sub(path, #path - #suffix + 1) == suffix then
				return true
			end
		end
	end
	if v.excludeAt ~= nil then
		local mountKey = table.concat(m.at, "/") .. "/" .. m.name
		for _, entry in v.excludeAt do
			local entryKey = table.concat(entry.at, "/") .. "/" .. entry.name
			if mountKey == entryKey or startsWith(mountKey, entryKey .. "/") then
				return true
			end
		end
	end
	return false
end

local function selectMounts(plan: Plan, v: Variant?): { Mount }
	local selected: { Mount } = {}
	for i, m in plan.mounts do
		validateMount(m, i)
		if not excluded(m, v) then
			table.insert(selected, m)
		end
	end
	for i, m in if v ~= nil and v.mounts ~= nil then v.mounts else {} do
		validateMount(m, i)
		table.insert(selected, m)
	end
	return selected
end

local function enforceSiblingClosure(mounts: { Mount })
	local placed: { [string]: boolean } = {}
	for _, m in mounts do
		if m.path ~= nil then
			placed[table.concat(m.at, "/") .. "\0" .. m.path] = true
		end
	end
	for _, m in mounts do
		if m.siblings == nil then
			continue
		end
		local parent = table.concat(m.at, "/")
		for _, sibling in m.siblings do
			if not placed[parent .. "\0" .. sibling] then
				fail("unmounted-sibling", ("mount %q needs sibling %q beside it"):format(mountLabel(m), sibling), {
					key = sibling,
					expected = ("a mount of %q under %s"):format(sibling, parent),
					contract = "a module reaches its script parent siblings at runtime",
					fix = "mount the sibling beside this module, or drop it from siblings",
				})
			end
		end
	end
end

local function copyNamed(source: { [string]: RojoValue } | { number }, err: string): { [string]: RojoValue }
	local out: { [string]: RojoValue } = {}
	for k, v in source do
		assert(type(k) == "string", err)
		out[k] = v
	end
	return out
end

local function branch(root: Node, at: { string }, className: string): Node
	local node = root
	for _, name in at do
		local child = node[name]
		if child == nil then
			local created: Node = { ["$className"] = className }
			node[name] = created
			node = created
			continue
		end
		if type(child) ~= "table" then
			return fail(
				"occupied-branch",
				("tree location %q is not a branch"):format(name),
				{ key = name, actual = desc(child), expected = "a branch node" }
			)
		end
		local nextNode = copyNamed(child, "project branches require named fields")
		node[name] = nextNode
		node = nextNode
	end
	return node
end

local function nodeFor(m: Mount): Node
	local node: Node = {}
	if m.path ~= nil then
		node["$path"] = m.path
	end
	if m.className ~= nil then
		node["$className"] = m.className
	end
	local properties, attributes = copyRojoValues(m.properties), copyRojoValues(m.attributes)
	if properties ~= nil then
		node["$properties"] = properties
	end
	if attributes ~= nil then
		node["$attributes"] = attributes
	end
	if m.ignoreUnknownInstances ~= nil then
		node["$ignoreUnknownInstances"] = m.ignoreUnknownInstances
	end
	return node
end

local function documentFor(plan: Plan, target: Target, mounts: { Mount }, variant: Variant?): (Document, { string })
	local root: Node, paths: { string } = { ["$className"] = plan.className or "DataModel" }, {}
	for _, m in mounts do
		local parent = branch(root, m.at, "Folder")
		local existing = parent[m.name]
		if m.replace == true then
			if existing == nil then
				fail(
					"replace-without-base",
					("mount %q replaces nothing"):format(mountLabel(m)),
					{ key = m.name, expected = "a base mount already at this tree location" }
				)
			end
		elseif existing ~= nil then
			fail(
				"duplicate-mount",
				("two mounts claim %q"):format(mountLabel(m)),
				{ key = m.name, expected = "one mount per tree location" }
			)
		end
		parent[m.name] = nodeFor(m)
		if m.path ~= nil then
			table.insert(paths, m.path)
		end
	end
	if target.identity ~= nil then
		local id = target.identity
		local parent = branch(root, id.at, "Folder")
		if parent[id.name] ~= nil then
			fail(
				"occupied-identity",
				("identity %q collides with a mount"):format(id.name),
				{ key = id.name, expected = "a free tree location for the identity" }
			)
		end
		local values = copyRojoValues(id.values)
		if values == nil then
			fail(
				"empty-identity",
				("identity %q stamps no value"):format(id.name),
				{ expected = "at least one identity value" }
			)
		end
		parent[id.name] = if id.path ~= nil
			then { ["$path"] = id.path }
			else { ["$className"] = "Configuration", ["$attributes"] = values }
	end
	if variant ~= nil and variant.properties ~= nil then
		for location, properties in variant.properties do
			local node = branch(root, string.split(location, "."), "Folder")
			local existing = node["$properties"]
			local merged: { [string]: RojoValue } = if type(existing) == "table"
				then copyNamed(existing, "project properties require named fields")
				else {}
			for k, v in copyRojoValues(properties) or {} do
				merged[k] = v
			end
			node["$properties"] = merged
		end
	end
	table.sort(paths)
	return { name = target.name, tree = root }, paths
end

local function variantNamed(plan: Plan, name: string?): Variant?
	if name == nil then
		return nil
	end
	for _, variant in plan.variants or {} do
		if variant.name == name then
			return variant
		end
	end
	return fail(
		"unknown-variant",
		("no variant is named %q"):format(name),
		{ key = name, expected = "a variant declared by the plan" }
	)
end

local function projectTree(plan: Plan): ProjectTree
	if type(plan.mounts) ~= "table" or #plan.mounts == 0 then
		fail("empty-plan", "the plan mounts nothing", { expected = "at least one mount" })
	end
	if type(plan.targets) ~= "table" or #plan.targets == 0 then
		fail("no-targets", "the plan names no target", { expected = "at least one target" })
	end
	if (plan.requirePolicy or "alias-only") == "alias-only" then
		refuseBareRelativeRequires(plan.mounts)
		for _, variant in plan.variants or {} do
			refuseBareRelativeRequires(variant.mounts)
		end
	end
	local documents: { [string]: Document }, order: { string }, entries: { ManifestEntry } = {}, {}, {}
	for _, target in plan.targets do
		if type(target.name) ~= "string" or target.name == "" then
			fail("unnamed-target", "a target has no name", { expected = "a non-empty target name" })
		end
		if documents[target.name] ~= nil then
			fail(
				"duplicate-target",
				("two targets are named %q"):format(target.name),
				{ key = target.name, expected = "one target per name" }
			)
		end
		local variant = variantNamed(plan, target.variant)
		local mounts = selectMounts(plan, variant)
		enforceSiblingClosure(mounts)
		local document, paths = documentFor(plan, target, mounts, variant)
		documents[target.name] = document
		table.insert(order, target.name)
		table.insert(entries, {
			target = target.name,
			document = target.document,
			variant = target.variant,
			paths = paths,
			identityValues = if target.identity ~= nil then copyRojoValues(target.identity.values) else nil,
		})
	end
	return {
		documents = documents,
		order = order,
		manifest = { targets = entries, digest = Digest.digestText(Digest.canonical(entries)) },
	}
end

return { projectTree = projectTree }
