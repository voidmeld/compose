--!strict
local fs = require "@std/fs"
local luau = require "@lute/luau"
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Bake, expectThrows = Author.bake, Support.invalidCall
local function mapping(f: string, a: string, opt: boolean?): Author.MappingRow
	return { field = f, attribute = a, optional = opt }
end
local MAPPING: Author.AttributeMapping =
	{ mapping("id", "PropId"), mapping("model", "PropModel"), mapping("tier", "PropTier", true) }
local TORCH_PLAN: Author.AttributePlan =
	{ { key = "PropId", value = "torch" }, { key = "PropModel", value = "TorchA" }, { key = "PropTier", value = 2 } }
local function props()
	local e: { Author.Entry } = { { id = "torch", model = "TorchA", tier = 2 }, { id = "crate", model = "CrateA" } }
	return Author.set { name = "props", idKey = "id", entries = e }
end
local function runMod(source: string, name: string)
	return luau.load(luau.compile(source), name)()
end
local function checkOut(outPath: string, source: string)
	expect({ fs.exists(outPath), fs.readFileToString(outPath) }):toEqual { true, source }
	fs.remove(outPath)
end

describe("Author.bake.attributePlan", function()
	it("emits pairs in mapping order, not table order", function()
		expect(Bake.attributePlan(Support.required(props():byId "torch"), MAPPING)):toEqual(TORCH_PLAN)
	end)
	it("skips an optional field the entry does not carry", function()
		local got = Bake.attributePlan(Support.required(props():byId "crate"), MAPPING)
		expect(got):toEqual { { key = "PropId", value = "crate" }, { key = "PropModel", value = "CrateA" } }
	end)
	it("refuses a required field the entry does not carry", function()
		expectThrows("model", Bake.attributePlan, { id = "torch" }, MAPPING)
	end)
	it("refuses a field value that is not attribute-shaped", function()
		expectThrows(
			"attribute",
			Bake.attributePlan,
			{ id = "torch", model = { nested = true } },
			{ mapping("model", "PropModel") }
		)
	end)
end)

describe("Author.bake.registryModule", function()
	local function bake(outPath: string?): string
		return Bake.registryModule({ name = "PropRegistry", set = props(), mapping = MAPPING }, outPath)
	end
	it("names its generator and the inputs digest in the header", function()
		local src = bake()
		for _, needle in { "GENERATED FILE", "Author.bake.registryModule", Author.digest(props()) } do
			expect(src):toContain(needle)
		end
	end)
	it("emits every declared id and attribute key", function()
		local src = bake()
		for _, needle in { '["torch"]', '["crate"]', "PropId", "PropModel", "PropTier" } do
			expect(src):toContain(needle)
		end
	end)
	it("compiles as strict Luau and exports the dispatch surface", function()
		local r = runMod(bake(), "PropRegistry")
		expect({ type(r.plan), type(r.planFor), type(r.apply), r.setName }):toEqual {
			"table",
			"function",
			"function",
			"props",
		}
	end)
	it("applies an entry's attributes to the mount point's parent, in plan order", function()
		local reg, written, parent = runMod(bake(), "PropRegistry"), {}, { name = "slot-parent" }
		reg.apply("torch", function(node: unknown, key: string, value: unknown)
			expect(node):toBe(parent)
			table.insert(written, { key = key, value = value })
		end) { parent = parent }
		expect(written):toEqual(TORCH_PLAN)
	end)
	it("refuses an id the registry was not baked with", function()
		expectThrows("throne", runMod(bake(), "PropRegistry").planFor, "throne")
	end)
	it("writes the source to outPath when one is given", function()
		fs.createDirectory("build/authoring-spec", { makeParents = true })
		checkOut("build/authoring-spec/prop-registry.luau", bake "build/authoring-spec/prop-registry.luau")
	end)
	it("refuses to bake a set whose ids collide", function()
		local dup = Author.set { name = "props", idKey = "id", entries = { { id = "torch" }, { id = "torch" } } }
		expectThrows(
			"torch",
			Bake.registryModule,
			{ name = "PropRegistry", set = dup, mapping = { mapping("id", "PropId") } }
		)
	end)
end)

describe("Author.bake.dataModule", function()
	local function placements(): Author.DataSpec
		local c1 = { terrainRegionId = "region-a", traversalCellId = "cell-3", streamingCellId = "stream-1" }
		local c2 = { terrainRegionId = "region-b", traversalCellId = "cell-9", streamingCellId = "stream-2" }
		local e1: Author.DataRecord =
			{ id = "keep-01", position = { x = 12, y = 0, z = -4 }, cells = c1, active = true }
		local e2: Author.DataRecord =
			{ id = "spawn-02", position = { x = 0, y = 4.5, z = 8 }, cells = c2, active = false }
		return { name = "Placements", idKey = "id", entries = { e1, e2 } }
	end
	local function bake(outPath: string?): string
		return Bake.dataModule(placements(), outPath)
	end
	it("produces byte-identical output across two runs", function()
		expect(bake()):toBe(bake())
	end)
	it("updates the emitted data when an authored value changes", function()
		local before, spec = bake(), placements()
		local pos = Support.record(spec.entries[1].position)
		pos.x = 999
		spec.entries[1].position = pos
		local after = Bake.dataModule(spec)
		expect({ before == after, runMod(after, "Placements")["keep-01"].position.x }):toEqual { false, 999 }
	end)
	it("round-trips a nested record through require", function()
		local r = runMod(bake(), "Placements")
		local k, s = r["keep-01"], r["spawn-02"]
		local c1 = { terrainRegionId = "region-a", traversalCellId = "cell-3", streamingCellId = "stream-1" }
		expect({ k.position, k.cells, k.active }):toEqual { { x = 12, y = 0, z = -4 }, c1, true }
		expect({ s.position.y, s.cells.streamingCellId, s.active }):toEqual { 4.5, "stream-2", false }
	end)
	it("emits ids in sorted order regardless of authored order", function()
		local src = bake()
		local a, b = string.find(src, '["keep-01"]', 1, true), string.find(src, '["spawn-02"]', 1, true)
		expect({ a ~= nil, b ~= nil, Support.numberValue(a) < Support.numberValue(b) }):toEqual { true, true, true }
	end)
	it("writes the source to outPath when one is given", function()
		fs.createDirectory("build/authoring-spec", { makeParents = true })
		checkOut("build/authoring-spec/placements-data.luau", bake "build/authoring-spec/placements-data.luau")
	end)
	local function refuses(name: string, msg: string, entries: { Author.DataRecord })
		it(name, function()
			expectThrows(msg, Bake.dataModule, { name = "Placements", idKey = "id", entries = entries })
		end)
	end
	refuses(
		"refuses a non-serialisable field value",
		"bake/not-data-shaped",
		{ { id = "keep-01", handler = function() end } }
	)
	refuses("refuses ids that collide", "bake/duplicate-id", { { id = "keep-01" }, { id = "keep-01" } })
	refuses(
		"refuses an entry missing its id field",
		"bake/entry-missing-id",
		{ { position = { x = 1, y = 2, z = 3 } } }
	)
end)

return nil
