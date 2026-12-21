--!strict

local Author = require "../authoring"

local function run(): string
	local props = Author.set {
		name = "props",
		idKey = "id",
		entries = {
			{ id = "lamp", model = "wall-lamp", tier = 2 },
			{ id = "crate", model = "crate-a" },
		},
	}
	local ok, violations = Author.validate(props, {
		idPattern = "^%l[%l%d%-]*$",
		unique = true,
		required = { "model" },
	})
	assert(ok, `{#violations} content violations`)

	local mapping: Author.AttributeMapping = {
		{ field = "id", attribute = "PropId" },
		{ field = "model", attribute = "PropModel" },
		{ field = "tier", attribute = "PropTier", optional = true },
	}
	local plan = Author.bake.attributePlan(props.entries[1], mapping)
	local registry = Author.bake.registryModule { name = "PropRegistry", set = props, mapping = mapping }
	local data = Author.bake.dataModule { name = "Props", idKey = "id", entries = props.entries }

	assert(string.find(registry, Author.digest(props), 1, true), "the registry header records the set digest")
	local committed = registry
	local fresh = Author.bake.registryModule { name = "PropRegistry", set = props, mapping = mapping }
	assert(committed == fresh, "an unchanged set bakes the same bytes, so a byte comparison is the stale check")

	local edited = Author.set {
		name = "props",
		idKey = "id",
		entries = {
			{ id = "lamp", model = "wall-lamp", tier = 3 },
			{ id = "crate", model = "crate-a" },
		},
	}
	local stale = Author.bake.registryModule { name = "PropRegistry", set = edited, mapping = mapping } ~= committed
	assert(stale, "a changed entry changes the baked bytes")

	return ("%d attributes, registry %s, data %s, stale after edit %s"):format(
		#plan,
		tostring(string.find(registry, "GENERATED FILE", 1, true) ~= nil),
		tostring(string.find(data, '["lamp"]', 1, true) ~= nil),
		tostring(stale)
	)
end

return {
	name = "author-bake",
	what = "validating a content set, baking a registry and a data module, and detecting stale output by bytes",
	expected = "3 attributes, registry true, data true, stale after edit true",
	run = run,
}
