--!strict
local Author = require "../../authoring"
local Test = require "../harness"
local Work = require "../support/work"

local describe, it, expect = Test.describe, Test.it, Test.expect
local work = Work.create "authoring"
local loadAuthor: (string) -> typeof(Author) = work.load
local Counted = loadAuthor "authoring"
local SMALL, LARGE, ZONES = 1000, 2000, 24
local ROLES, TAGS = { "panel", "prop", "marker", "item" }, { "low", "medium", "high" }
local alloc: (number, Author.Entry?) -> { Author.Entry } = table.create
local function mapping(f: string, a: string): Author.MappingRow
	return { field = f, attribute = a }
end
local ATTRIBUTE_MAPPING: Author.AttributeMapping = {
	mapping("id", "Id"),
	mapping("role", "Role"),
	mapping("model", "Model"),
	mapping("zone", "Zone"),
	mapping("tag", "Tag"),
}

local function zoneEntries(): { Author.Entry }
	local out: { Author.Entry } = alloc(ZONES)
	for i = 1, ZONES do
		out[i] = { id = ("zone.%04d"):format(i), name = ("Zone %d"):format(i) }
	end
	return out
end
local function propEntries(count: number, collide: boolean?): { Author.Entry }
	local state, out: { Author.Entry } = 20260830, alloc(count)
	for i = 1, count do
		state = (state * 16807) % 2147483647
		local role, z, tag = ROLES[(i % #ROLES) + 1], ((i - 1) % ZONES) + 1, TAGS[(i % #TAGS) + 1]
		local id = if collide then "panel.z01.e00001" else ("%s.z%02d.e%05d"):format(role, z, i)
		local model = ("Model_%04d"):format(math.floor((state / 2147483647) * 9999))
		out[i] = { id = id, role = role, model = model, zone = ("zone.%04d"):format(z), tag = tag }
	end
	return out
end
local function rules(zones: Author.EntrySet): Author.Rules
	local refs: { Author.RefRule } = { { field = "zone", into = zones }, { field = "tag", oneOf = TAGS } }
	return { idPattern = "^%l+%.%l%w*%.%l%w*$", unique = true, required = { "model", "role" }, refs = refs }
end
local function makeSet(name: string, entries: { Author.Entry }): Author.EntrySet
	return Counted.set { name = name, idKey = "id", entries = entries }
end
local function boundedIt(label: string, perEntry: number, prepare: (number) -> () -> ())
	it(label, function()
		local small, large = work.count(prepare(SMALL)).steps, work.count(prepare(LARGE)).steps
		expect(small):toBeGreaterThan(SMALL)
		expect(small):toBeLessThan(SMALL * perEntry + 1)
		expect(large):toBeLessThan(2 * small + 1)
	end)
end

describe("authoring bake-time cost", function()
	boundedIt("Author.set does a bounded amount of work for each entry", 2, function(n)
		local e = propEntries(n)
		return function()
			expect(#makeSet("props", e).entries):toBe(n)
		end
	end)
	boundedIt("Author.validate does a bounded amount of work for each entry", 15, function(n)
		local p, r = makeSet("props", propEntries(n)), rules(makeSet("zones", zoneEntries()))
		return function()
			expect((Counted.validate(p, r))):toBe(true)
		end
	end)
	boundedIt(
		"Author.validate does a bounded amount of work for each reference into a set of the same size",
		8,
		function(n)
			local p = makeSet("props", propEntries(n))
			local r: Author.Rules = { refs = { { field = "id", into = p } } }
			return function()
				expect((Counted.validate(p, r))):toBe(true)
			end
		end
	)
	boundedIt("Author.validate does a bounded amount of work for each entry when every id collides", 20, function(n)
		local p, r = makeSet("props", propEntries(n, true)), rules(makeSet("zones", {}))
		return function()
			local ok, v = Counted.validate(p, r)
			expect({ ok, #v }):toEqual { false, 2 * n - 1 }
		end
	end)
	boundedIt("Author.digest does a bounded amount of work for each entry", 270, function(n)
		local p = makeSet("props", propEntries(n))
		return function()
			expect(#Counted.digest(p)):toBe(16)
		end
	end)
	boundedIt("Author.coverage does a bounded amount of work for each entry", 5, function(n)
		local p, keys = makeSet("props", propEntries(n)), {}
		for i, entry in p.entries do
			keys[i] = p:idOf(entry)
		end
		return function()
			expect(#Counted.coverage(p, keys).missingIds):toBe(0)
		end
	end)
	boundedIt("Author.bake.attributePlan does a bounded amount of work for each entry", 16, function(n)
		local e = propEntries(n)
		return function()
			local total = 0
			for _, entry in e do
				total += #Counted.bake.attributePlan(entry, ATTRIBUTE_MAPPING)
			end
			expect(total):toBe(n * #ATTRIBUTE_MAPPING)
		end
	end)
	boundedIt("Author.bake.registryModule does a bounded amount of work for each entry", 800, function(n)
		local spec = { name = "PropRegistry", set = makeSet("props", propEntries(n)), mapping = ATTRIBUTE_MAPPING }
		return function()
			expect(#Counted.bake.registryModule(spec)):toBeGreaterThan(0)
		end
	end)
end)

return nil
