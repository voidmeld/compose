--!strict

local fs = require "@std/fs"

local Diagnostics = require "./diagnostics"
local Digest = require "./digest"
local Set = require "./set"
local desc = Diagnostics.describe

type Entry = Set.Entry
type EntrySet = Set.EntrySet

export type AttributeValue = string | number | boolean
export type MappingRow = { field: string, attribute: string, optional: boolean? }
export type AttributeMapping = { MappingRow }
export type PlannedAttribute = { key: string, value: AttributeValue }
export type AttributePlan = { PlannedAttribute }
export type RegistrySpec = { name: string, set: EntrySet, mapping: AttributeMapping }
export type DataValue = string | number | boolean | { DataValue } | { [string]: DataValue }
export type DataRecord = { [string]: unknown }
export type DataSpec = { name: string, idKey: string, entries: { DataRecord } }

local function fail(code: string, summary: string, fields: Diagnostics.Fields): never
	return Diagnostics.raise("bake/" .. code, summary, fields)
end

local function need(
	code: string,
	summary: string,
	expected: string?,
	actual: string?,
	key: string?,
	index: number?
): never
	return Diagnostics.need("bake/" .. code, summary, expected, actual, key, index)
end

local function attributePlan(entry: Entry, mapping: AttributeMapping): AttributePlan
	local plan: AttributePlan = {}
	for _, row in mapping do
		local value = entry[row.field]
		if value == nil then
			if row.optional == true then
				continue
			end
			fail("missing-field", ("entry has no %q field to bake"):format(row.field), {
				key = row.field,
				expected = ("a value for attribute %q"):format(row.attribute),
				fix = "add the field, or mark the mapping row optional",
			})
		end
		if
			(type(value) ~= "string" and type(value) ~= "number" and type(value) ~= "boolean")
			or not Diagnostics.isScalar(value)
		then
			return fail("not-attribute-shaped", ("field %q cannot become an attribute"):format(row.field), {
				key = row.field,
				actual = Diagnostics.describe(value),
				expected = "a string, finite number, or boolean",
				contract = "an attribute carries a scalar, never a structure",
			})
		end
		table.insert(plan, { key = row.attribute, value = value })
	end
	return plan
end

local function isDataValue(value: unknown): boolean
	if Diagnostics.isScalar(value) then
		return true
	end
	if type(value) ~= "table" then
		return false
	end
	local total = 0
	for _ in value do
		total += 1
	end
	local isArray = #value == total
	for key, item in value do
		if (not isArray and type(key) ~= "string") or not isDataValue(item) then
			return false
		end
	end
	return true
end

local function renderDataValue(value: unknown, indent: string): string
	if type(value) == "string" or type(value) == "number" or type(value) == "boolean" then
		return Diagnostics.renderScalar(value)
	end
	local candidate = assert(Diagnostics.fields(value))
	local total = 0
	for _ in candidate do
		total += 1
	end
	local childIndent, pieces: { string } = indent .. "\t", {}
	if #candidate == total then
		if total == 0 then
			return "{}"
		end
		for index = 1, total do
			pieces[index] = childIndent .. renderDataValue(candidate[index], childIndent) .. ","
		end
	else
		local keys: { string } = {}
		for key in candidate do
			assert(type(key) == "string")
			table.insert(keys, key)
		end
		table.sort(keys)
		for index, key in keys do
			pieces[index] = childIndent .. ("[%q] = %s,"):format(key, renderDataValue(candidate[key], childIndent))
		end
	end
	return "{\n" .. table.concat(pieces, "\n") .. "\n" .. indent .. "}"
end

local function writeIfNeeded(outPath: string?, source: string): string
	if outPath ~= nil then
		fs.writeStringToFile(outPath, source)
	end
	return source
end

local DATA_HEAD = [[--!strict

export type DataValue = string | number | boolean | { DataValue } | { [string]: DataValue }

export type Record = { [string]: DataValue }

local RECORDS: { [string]: Record } = {]]

local function dataModule(spec: DataSpec, outPath: string?): string
	if type(spec) ~= "table" then
		need(
			"not-a-spec",
			"Author.bake.dataModule was not given a spec table",
			"a table with name, idKey, and entries",
			desc(spec)
		)
	end
	if type(spec.name) ~= "string" or spec.name == "" then
		need("missing-name", "the spec has no name", "a non-empty string", desc(spec.name))
	end
	if type(spec.idKey) ~= "string" or spec.idKey == "" then
		need(
			"missing-id-key",
			"the spec has no idKey",
			"the name of the record field that carries the identity",
			desc(spec.idKey)
		)
	end
	if type(spec.entries) ~= "table" then
		need("missing-entries", "the spec has no entries array", "an array of plain record tables", desc(spec.entries))
	end

	local ids: { string } = {}
	local byId: { [string]: DataRecord } = {}
	for index, entry in ipairs(spec.entries) do
		if type(entry) ~= "table" then
			need(
				"entry-not-a-table",
				("entry %d is not a table"):format(index),
				"a plain record table",
				desc(entry),
				nil,
				index
			)
		end
		local id = entry[spec.idKey]
		if type(id) ~= "string" or id == "" then
			return fail("entry-missing-id", ("entry %d has no %q id field"):format(index, spec.idKey), {
				index = index,
				key = spec.idKey,
				actual = Diagnostics.describe(id),
				expected = "a non-empty string",
				contract = "a data module dispatches on ids of its own",
			})
		end
		if byId[id] ~= nil then
			fail("duplicate-id", ("id %q appears more than once in %q"):format(id, spec.name), {
				entryId = id,
				contract = "a data module dispatches on unique ids",
				fix = "remove or rename the duplicate entry",
			})
		end
		for key, fieldValue in entry do
			if type(key) ~= "string" then
				fail("not-data-shaped", ("entry %q has a non-string field key"):format(id), {
					entryId = id,
					actual = Diagnostics.describe(key),
					expected = "a string field name",
				})
			end
			if not isDataValue(fieldValue) then
				fail("not-data-shaped", ("field %q of entry %q cannot become data"):format(key, id), {
					entryId = id,
					key = key,
					actual = Diagnostics.describe(fieldValue),
					expected = "a string, finite number, boolean, or nested table of them",
					contract = "a data record carries plain data, never a function or userdata",
				})
			end
		end
		byId[id] = entry
		table.insert(ids, id)
	end
	table.sort(ids)

	local lines: { string } = { DATA_HEAD }
	for _, id in ids do
		table.insert(lines, ("\t[%q] = %s,"):format(id, renderDataValue(byId[id], "\t")))
	end
	table.insert(lines, "}\n\nreturn RECORDS\n")
	return writeIfNeeded(outPath, table.concat(lines, "\n"))
end

local REGISTRY_HEAD = [[export type AttributeValue = string | number | boolean

--- One baked attribute write, in plan order.
export type PlannedAttribute = { key: string, value: AttributeValue }

--- The host-specific setter the application supplies. This module plans
--- attribute writes; it never performs one itself.
export type SetAttribute = (node: unknown, key: string, value: AttributeValue) -> ()

--- The public mount-point surface this module touches: `parent`, the node the
--- slot belongs to. Structurally compatible with Compose's MountPoint.
export type MountPoint = { parent: unknown }

export type Directive = (mountPoint: MountPoint) -> ()

local SET_NAME = "%s"

--- Every entry's attribute plan, keyed by id: the attribute-to-entry join.
local PLAN: { [string]: { PlannedAttribute } } = {]]

local REGISTRY_TAIL = [[}

--- The plan for `id`. Refuses an id the registry was not baked with, because a
--- silent nil here is how an authored entry disappears without a trace.
local function planFor(id: string): { PlannedAttribute }
	local plan = PLAN[id]
	if plan == nil then
		error(("%s[registry/unknown-id]: %%q is not an id in set %%q"):format(id, SET_NAME), 2)
	end
	return plan
end

--- An attribute-setter directive: mounted into a slot, it applies the entry's
--- plan to the slot's parent node through the supplied setter, in plan order.
local function apply(id: string, setAttribute: SetAttribute): Directive
	local plan = planFor(id)
	return function(mountPoint: MountPoint)
		for _, planned in plan do
			setAttribute(mountPoint.parent, planned.key, planned.value)
		end
	end
end

return {
	setName = SET_NAME,
	plan = PLAN,
	planFor = planFor,
	apply = apply,
}
]]

local REGISTRY_HEADER = [=[--!strict
--[[
	GENERATED FILE -- do not edit; regenerate instead.

	generator: Author.bake.registryModule (authoring/bake.luau)
	set: %s
	set digest: %s
	mapping digest: %s
	body digest: %s
]]

]=]

local function registryModule(spec: RegistrySpec, outPath: string?): string
	local set = spec.set
	local ids, entryOf = Diagnostics.indexById(set.entries, function(entry: Entry): string
		return set:idOf(entry)
	end, function(id: string): never
		return fail("duplicate-id", ("id %q appears more than once in set %q"):format(id, set.name), {
			set = set.name,
			entryId = id,
			contract = "a registry dispatches on unique ids",
			fix = "run Author.validate with unique = true and fix the authored data",
		})
	end)

	local mappingEntries: { Entry } = {}
	for _, row in spec.mapping do
		local entry: Entry = { field = row.field, attribute = row.attribute, optional = row.optional }
		table.insert(mappingEntries, entry)
	end
	local mappingDigest = Digest.digest(Set.set { name = "mapping", idKey = "attribute", entries = mappingEntries })

	local bodyLines: { string } = { REGISTRY_HEAD:format(set.name) }
	for _, id in ids do
		table.insert(bodyLines, ("\t[%q] = {"):format(id))
		for _, planned in attributePlan(entryOf[id], spec.mapping) do
			table.insert(
				bodyLines,
				("\t\t{ key = %q, value = %s },"):format(planned.key, Diagnostics.renderScalar(planned.value))
			)
		end
		table.insert(bodyLines, "\t},")
	end
	table.insert(bodyLines, REGISTRY_TAIL:format(spec.name))
	local body = table.concat(bodyLines, "\n")
	return writeIfNeeded(
		outPath,
		REGISTRY_HEADER:format(set.name, Digest.digest(set), mappingDigest, Digest.digestText(body)) .. body
	)
end

return { attributePlan = attributePlan, registryModule = registryModule, dataModule = dataModule }
