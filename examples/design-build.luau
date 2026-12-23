--!strict

local fs = require "@std/fs"

local Author = require "../authoring"
local Cards = require "./cards"
local Compose = require "../src/core"
local Design = require "../src/design"
local DesignViews = require "../authoring/design-views"
local TestScene = require "../test-scene"

local DIRECTORY = ".worker-tmp/design-build-example"

local function sign(cards: Design.Library): Design.Document
	local doc = Design.document
	local v = doc.setContract(doc.new("Sign", cards, "Stack"), cards, {
		inputs = { { id = "title", kind = "readable", type = "string", required = true, preview = "Workshop" } },
		outputs = {},
	})
	v = Cards.addNode(v, cards, "n1", "Label", "Title", "text", { input = "title" })
	return (Cards.addNode(v, cards, "n1", "Label", "Note", "text", { literal = "Open daily" }))
end

local function run(): string
	local cards = Cards.library(Compose.createRuntime(TestScene.create().adapter))
	local base = sign(cards)
	local festive: Design.Variant = {
		schema = "compose-design-variant/1",
		name = "SignFestive",
		change = { ["/Note"] = { props = { text = { literal = "Open late tonight" } } } },
		insert = {
			{
				into = "/",
				node = {
					id = "",
					kind = "Label",
					name = "Ribbon",
					props = { text = { literal = "Festival" } },
					children = {},
				},
			},
		},
	}
	local checkedIn: DesignViews.DesignSource =
		{ source = Design.emit(base, cards), variants = { Design.variants.emit(festive) } }

	local function checkOutputs(designs: { DesignViews.DesignSource }, mode: Author.OutputMode): Author.OutputReport
		return Author.bake.outputs({
			directory = DIRECTORY,
			prune = true,
			files = DesignViews.designViews { library = cards, designs = designs },
		}, mode)
	end

	if fs.exists(DIRECTORY) then
		fs.removeDirectory(DIRECTORY, { recursive = true })
	end
	local missing, built, fresh =
		checkOutputs({ checkedIn }, "check"), checkOutputs({ checkedIn }, "write"), checkOutputs({ checkedIn }, "check")
	local edited = Design.document.change(base, cards, "n3", "text", { literal = "Closed Mondays" })
	local stale = checkOutputs({ { source = Design.emit(edited, cards), variants = checkedIn.variants } }, "check")

	local festiveView = fs.readFileToString(DIRECTORY .. "/SignFestive.luau")
	assert(string.find(festiveView, 'UI.Label "Ribbon"', 1, true), "missing inserted node")
	assert(string.find(festiveView, "Open late tonight", 1, true), "missing override")
	fs.removeDirectory(DIRECTORY, { recursive = true })

	return ("missing %d, written %d, then stale %d; a base edit makes %d stale"):format(
		#missing.stale,
		#built.written,
		#fresh.stale,
		#stale.stale
	)
end

return {
	name = "design-build",
	what = "generating view modules for a base design and its variant into a build directory, with a stale check",
	expected = "missing 2, written 2, then stale 0; a base edit makes 1 stale",
	run = run,
}
