--!strict

local Author = require "../../authoring"
local Test = require "../harness"
local Work = require "../support/work"

local describe, it, expect = Test.describe, Test.it, Test.expect

local work = Work.create "authoring"
local loadAuthor: (string) -> typeof(Author) = work.load
local Counted = loadAuthor "authoring"
local SMALL = 1000
local LARGE = 2 * SMALL

local function sequence(seed: number)
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	return function(): number
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
end

local SEED = 20260830
local ROLES = { "panel", "prop", "marker", "item" }
local TAGS = { "low", "medium", "high" }
local ZONE_COUNT = 24

local function zoneEntries(): { Author.Entry }
	local allocateEntries: (number, Author.Entry?) -> { Author.Entry } = table.create
	local entries: { Author.Entry } = allocateEntries(ZONE_COUNT)
	for index = 1, ZONE_COUNT do
		entries[index] = { id = ("zone.%04d"):format(index), name = ("Zone %d"):format(index) }
	end
	return entries
end

local function propEntries(count: number, collideIds: boolean?): { Author.Entry }
	local next = sequence(SEED)
	local allocateEntries: (number, Author.Entry?) -> { Author.Entry } = table.create
	local entries: { Author.Entry } = allocateEntries(count)
	for index = 1, count do
		local role = ROLES[(index % #ROLES) + 1]
		local zoneIndex = ((index - 1) % ZONE_COUNT) + 1
		local tag = TAGS[(index % #TAGS) + 1]
		local id = if collideIds == true then "panel.z01.e00001" else ("%s.z%02d.e%05d"):format(role, zoneIndex, index)
		entries[index] = {
			id = id,
			role = role,
			model = ("Model_%04d"):format(math.floor(next() * 9999)),
			zone = ("zone.%04d"):format(zoneIndex),
			tag = tag,
		}
	end
	return entries
end

local ATTRIBUTE_MAPPING: Author.AttributeMapping = {
	{ field = "id", attribute = "Id" },
	{ field = "role", attribute = "Role" },
	{ field = "model", attribute = "Model" },
	{ field = "zone", attribute = "Zone" },
	{ field = "tag", attribute = "Tag" },
}

local function rules(zones: Author.EntrySet): Author.Rules
	local refs: { Author.RefRule } = {
		{ field = "zone", into = zones },
		{ field = "tag", oneOf = TAGS },
	}
	return {
		idPattern = "^%l+%.%l%w*%.%l%w*$",
		unique = true,
		required = { "model", "role" },
		refs = refs,
	}
end

local function expectBounded(perEntry: number, prepare: (count: number) -> () -> ())
	local small, large = work.count(prepare(SMALL)).steps, work.count(prepare(LARGE)).steps
	expect(small):toBeGreaterThan(SMALL)
	expect(small):toBeLessThan(SMALL * perEntry + 1)
	expect(large):toBeLessThan(2 * small + 1)
end

local function zonesOf(entries: { Author.Entry }): Author.EntrySet
	return Counted.set { name = "zones", idKey = "id", entries = entries }
end

local function propsOf(count: number, collideIds: boolean?): Author.EntrySet
	return Counted.set { name = "props", idKey = "id", entries = propEntries(count, collideIds) }
end

describe("authoring bake-time cost", function()
	it("Author.set does a bounded amount of work for each entry", function()
		expectBounded(2, function(count)
			local entries = propEntries(count)
			return function()
				expect(#Counted.set({ name = "props", idKey = "id", entries = entries }).entries):toBe(count)
			end
		end)
	end)

	it("Author.validate does a bounded amount of work for each entry", function()
		expectBounded(15, function(count)
			local props, declared = propsOf(count), rules(zonesOf(zoneEntries()))
			return function()
				expect((Counted.validate(props, declared))):toBe(true)
			end
		end)
	end)

	it("Author.validate does a bounded amount of work for each reference into a set of the same size", function()
		expectBounded(8, function(count)
			local props = propsOf(count)
			local declared: Author.Rules = { refs = { { field = "id", into = props } } }
			return function()
				expect((Counted.validate(props, declared))):toBe(true)
			end
		end)
	end)

	it("Author.validate does a bounded amount of work for each entry when every id collides", function()
		expectBounded(20, function(count)
			local props, declared = propsOf(count, true), rules(zonesOf {})
			return function()
				local ok, violations = Counted.validate(props, declared)
				expect(ok):toBe(false)
				expect(#violations):toBe(2 * count - 1)
			end
		end)
	end)

	it("Author.digest does a bounded amount of work for each entry", function()
		expectBounded(270, function(count)
			local props = propsOf(count)
			return function()
				expect(#Counted.digest(props)):toBe(16)
			end
		end)
	end)

	it("Author.coverage does a bounded amount of work for each entry", function()
		expectBounded(5, function(count)
			local props = propsOf(count)
			local keys: { string } = {}
			for index, entry in props.entries do
				keys[index] = props:idOf(entry)
			end
			return function()
				expect(#Counted.coverage(props, keys).missingIds):toBe(0)
			end
		end)
	end)

	it("Author.bake.attributePlan does a bounded amount of work for each entry", function()
		expectBounded(16, function(count)
			local entries = propEntries(count)
			return function()
				local total = 0
				for _, entry in entries do
					total += #Counted.bake.attributePlan(entry, ATTRIBUTE_MAPPING)
				end
				expect(total):toBe(count * #ATTRIBUTE_MAPPING)
			end
		end)
	end)

	it("Author.bake.registryModule does a bounded amount of work for each entry", function()
		expectBounded(800, function(count)
			local spec = { name = "PropRegistry", set = propsOf(count), mapping = ATTRIBUTE_MAPPING }
			return function()
				expect(#Counted.bake.registryModule(spec)):toBeGreaterThan(0)
			end
		end)
	end)
end)

return nil
