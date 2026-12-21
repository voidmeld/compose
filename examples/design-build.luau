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
	local value = Design.document.new("Sign", cards, "Stack")
	value = Design.document.setContract(value, cards, {
		inputs = { { id = "title", kind = "readable", type = "string", required = true, preview = "Workshop" } },
		outputs = {},
	})
	local title, note
	value, title = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.rename(value, cards, title, "Title")
	value = Design.document.change(value, cards, title, "text", { input = "title" })
	value, note = Design.document.insert(value, cards, "n1", "Label")
	value = Design.document.rename(value, cards, note, "Note")
	return Design.document.change(value, cards, note, "text", { literal = "Open daily" })
end

local function run(): string
	local runtime = Compose.createRuntime(TestScene.create().adapter)
	local cards = Cards.library(runtime)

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
	local checkedIn: DesignViews.DesignSource = {
		source = Design.emit(base, cards),
		variants = { Design.variants.emit(festive) },
	}

	local function plan(designs: { DesignViews.DesignSource }): Author.OutputSpec
		return {
			directory = DIRECTORY,
			prune = true,
			files = DesignViews.designViews { library = cards, designs = designs },
		}
	end

	if fs.exists(DIRECTORY) then
		fs.removeDirectory(DIRECTORY, { recursive = true })
	end
	local missing = Author.bake.outputs(plan { checkedIn }, "check")
	local built = Author.bake.outputs(plan { checkedIn }, "write")
	local fresh = Author.bake.outputs(plan { checkedIn }, "check")

	local edited = Design.document.change(base, cards, "n3", "text", { literal = "Closed Mondays" })
	local stale =
		Author.bake.outputs(plan { { source = Design.emit(edited, cards), variants = checkedIn.variants } }, "check")

	local festiveView = fs.readFileToString(DIRECTORY .. "/SignFestive.luau")
	assert(string.find(festiveView, 'UI.Label "Ribbon"', 1, true), "the variant view holds the inserted node")
	assert(string.find(festiveView, "Open late tonight", 1, true), "the variant view holds the override")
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
