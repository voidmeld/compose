--!strict

local Core = require "../../src/core"
local Design = require "../../src/design"
local Support = require "../support"
local Fixture = require "./design-support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc, Variants = Design.document, Design.variants
local kind, node, nodeAt = Fixture.kind, Fixture.node, Fixture.nodeAt
local SCHEMA: "compose-design-variant/1" = "compose-design-variant/1"

local library = Fixture.library {
	Group = kind("Group", { gap = { type = "number" } }, "list"),
	Block = kind(
		"Block",
		{ color = { type = "string" }, height = { type = "number" }, material = { type = "string" } }
	),
	Flash = kind("Flash", { target = { type = "node" } }),
}
library.show, library.keyed = "Toy.show", "Toy.keyed"
local idField: Design.ItemField = { id = "id", type = "string" }

local function emit(doc: Design.Document): string
	return Design.emit(doc, library)
end

local function reread(doc: Design.Document): Design.Document
	return Design.parse(emit(doc), library)
end

local function apply(doc: Design.Document, variant: Design.Variant): Design.Document
	return Variants.apply(doc, variant, library)
end

local function branch(doc: Design.Document): Fixture.Draft
	return Fixture.edit(doc, library)
end

local function empty(name: string): Fixture.Draft
	return Fixture.draft(name, library, "Group")
end

local function block(draft: Fixture.Draft, parent: string, name: string, color: string): string
	return draft.add(parent, "Block", { color = { literal = color }, height = { literal = 4 } }, name)
end

local function recolored(doc: Design.Document, id: string, color: string): Design.Document
	return Doc.change(doc, library, id, "color", { literal = color })
end

local function rebuilds(base: Design.Document, variant: Design.Variant, edited: Design.Document)
	expect(emit(apply(base, variant))):toBe(emit(edited))
end

local function refuses(base: Design.Document, variant: Design.Variant, message: string?)
	expect(function()
		apply(base, variant)
	end):toThrow(message)
end

local function changeAt(variant: Design.Variant, path: string): Design.VariantChange
	return assert(variant.change)[path]
end

local function childNames(doc: Design.Document): string
	local found: { string } = {}
	for _, child in doc.root.children do
		table.insert(found, child.name)
	end
	return table.concat(found, " ")
end

local function hallInputs(banner: string): { Design.Input }
	return {
		{ id = "banner", kind = "value", type = "string", required = true, preview = banner },
		{ id = "trim", kind = "value", type = "string", required = true, preview = "oak" },
	}
end

local function hall(): (Design.Document, { [string]: string })
	local draft = Fixture.draft("Hall", library, "Group", hallInputs "blue")
	local walls = draft.add("n1", "Group", nil, "Walls")
	local north, south = block(draft, walls, "North", "grey"), block(draft, walls, "South", "grey")
	local roof = draft.add("n1", "Group", nil, "Roof")
	local thatch, ridge = block(draft, roof, "Thatch", "straw"), block(draft, roof, "Ridge", "oak")
	draft.set(ridge, { material = { literal = "Wood" }, color = { input = "trim" } })
	return draft.doc, { north = north, south = south, thatch = thatch, ridge = ridge }
end

local function northern(): Design.Document
	local base, ids = hall()
	local draft = branch(base)
	draft.contract(hallInputs "red")
	draft.rename(ids.thatch, "Turf")
	draft.set(ids.thatch, { color = { literal = "green" }, height = { literal = 6 } })
	draft.unset(ids.ridge, "material")
	draft.doc = Doc.remove(draft.doc, library, ids.south)
	local standard = draft.add("n1", "Group", nil, "Standard")
	local pole = block(draft, standard, "Pole", "oak")
	draft.set(pole, { color = { input = "banner" } })
	draft.add(standard, "Flash", { target = { node = pole } })
	draft.add(standard, "Flash", { target = { node = ids.north } }, "Glint")
	local renamed = Doc.copy(draft.doc)
	renamed.name = "HallNorthern"
	return Doc.validate(renamed, library)
end

describe("Design variants", function()
	it("applies property overrides, removals and insertions to a copy of the base", function()
		local base = hall()
		local before, gate = emit(base), node("", "Block", "Gate", { color = { literal = "iron" } })
		local resolved = apply(base, {
			schema = SCHEMA,
			name = "HallStone",
			previews = { banner = "gold" },
			remove = { "/Roof/Ridge" },
			change = {
				["/Walls/North"] = { props = { color = { literal = "white" } }, unset = { "height" } },
				["/Roof/Thatch"] = { name = "Slate", props = { color = { input = "trim" } } },
			},
			insert = { { into = "/Walls", first = true, node = gate } },
		})
		expect(emit(base)):toBe(before)
		expect({ resolved.name, resolved.contract.inputs[1].preview }):toEqual { "HallStone", "gold" }
		local walls, roof = resolved.root.children[1].children, resolved.root.children[2].children
		expect({ walls[1].name, walls[2].name, walls[3].name }):toEqual { "Gate", "North", "South" }
		expect({ walls[2].props, #roof, roof[1].name }):toEqual { { color = { literal = "white" } }, 1, "Slate" }
		expect(roof[1].props):toEqual { color = { input = "trim" }, height = { literal = 4 } }
	end)
	it("records a variant as the difference from its base and rebuilds it exactly", function()
		local base, edited = hall(), northern()
		local variant = Variants.diff(base, edited)
		expect({ variant.name, variant.previews }):toEqual { "HallNorthern", { banner = "red" } }
		expect(variant.contract):toBe(nil)
		expect({ variant.remove, Support.fieldCount(assert(variant.change)) }):toEqual { { "/Walls/South" }, 2 }
		local turf = changeAt(variant, "/Roof/Thatch")
		expect({ turf.name, Support.fieldCount(assert(turf.props)) }):toEqual { "Turf", 2 }
		expect(changeAt(variant, "/Roof/Ridge").unset):toEqual { "material" }
		local insert = assert(variant.insert)
		expect({ #insert, insert[1].into, insert[1].after }):toEqual { 1, "/", "Roof" }
		expect(variant.expect):toEqual {
			["/"] = "Group",
			["/Roof"] = "Group",
			["/Roof/Ridge"] = "Block",
			["/Roof/Thatch"] = "Block",
			["/Walls"] = "Group",
			["/Walls/North"] = "Block",
			["/Walls/South"] = "Block",
		}
		rebuilds(base, variant, edited)
	end)
	it("matches nodes by name path, so renumbered ids and a grown base keep a variant valid", function()
		local base, edited = hall(), northern()
		local parsedBase = reread(base)
		local variant = Variants.diff(parsedBase, reread(edited))
		rebuilds(parsedBase, variant, edited)
		local grown = branch(base)
		block(grown, "n1", "Porch", "grey")
		local resolved = apply(grown.doc, variant)
		expect(childNames(resolved)):toBe "Walls Roof Standard Porch"
		local standard = resolved.root.children[3].children
		expect(standard[2].props.target.node):toBe(standard[1].id)
		expect(standard[3].props.target.node):toBe(resolved.root.children[1].children[1].id)
	end)
	it("keeps an insertion beside its sibling when the base grows or reorders around it", function()
		local draft = empty "Row"
		local a, b = block(draft, "n1", "A", "oak"), block(draft, "n1", "B", "oak")
		local base = draft.doc
		local function grown(name: string, color: string, at: number): Design.Document
			local copy = branch(base)
			local added = block(copy, "n1", name, color)
			return Doc.move(copy.doc, library, added, "n1", at)
		end
		local variant = Variants.diff(base, grown("Tail", "ash", 2))
		local inserted = assert(variant.insert)[1]
		expect({ inserted.after, childNames(apply(base, variant)) }):toEqual { "A", "A Tail B" }
		expect(childNames(apply(grown("Front", "oak", 1), variant))):toBe "Front A Tail B"
		expect(childNames(apply(Doc.move(base, library, b, "n1", 1), variant))):toBe "B A Tail"
		local removed = Doc.remove(base, library, a)
		refuses(removed, variant, "A variant expects a node at /A, which the base no longer has")
		local missing: Design.VariantInsert = { into = "/", after = "Missing", node = inserted.node }
		local message = "A variant inserts Tail after Missing, which / no longer holds"
		refuses(base, { schema = SCHEMA, insert = { missing } }, message)
	end)
	it("refuses a base whose touched node became ambiguous or changed kind", function()
		local draft = empty "Posts"
		local post = block(draft, "n1", "Post", "oak")
		local base = draft.doc
		local variant = Variants.diff(base, recolored(base, post, "ash"))
		expect(variant.expect):toEqual { ["/"] = "Group", ["/Post"] = "Block" }
		local twin = block(draft, "n1", "Post", "elm")
		local ambiguous =
			"A variant expects Block at /Post, but the base has Block*2; record the variant from the current base"
		refuses(Doc.move(draft.doc, library, twin, "n1", 1), variant, ambiguous)
		local regrouped = branch(Doc.remove(base, library, post))
		regrouped.add("n1", "Group", nil, "Post")
		refuses(regrouped.doc, variant, "A variant expects Block at /Post, but the base has Group")
		local taller = apply(Doc.change(base, library, post, "height", { literal = 9 }), variant)
		expect(taller.root.children[1].props.color.literal):toBe "ash"
	end)
	it("refuses a base that gained a same-named ancestor or a same-named reference target", function()
		local draft = empty "Keep"
		local walls = draft.add("n1", "Group", nil, "Walls")
		local a, c = block(draft, walls, "A", "grey"), block(draft, walls, "C", "grey")
		local roof = draft.add("n1", "Group", nil, "Roof")
		local base = draft.doc
		local edited = branch(recolored(base, a, "white"))
		edited.add(roof, "Flash", { target = { node = c } })
		local variant = Variants.diff(base, edited.doc)
		expect(variant.expect):toEqual {
			["/"] = "Group",
			["/Roof"] = "Group",
			["/Walls"] = "Group",
			["/Walls/A"] = "Block",
			["/Walls/C"] = "Block",
		}
		expect(apply(base, variant).root.children[2].children[1].props.target.node):toBe(c)
		local shadowed = branch(base)
		local outer = shadowed.add("n1", "Group", nil, "Walls")
		shadowed.doc = Doc.move(shadowed.doc, library, outer, "n1", 1)
		block(shadowed, outer, "A", "red")
		block(shadowed, outer, "C", "red")
		refuses(shadowed.doc, variant, "A variant expects Group at /Walls, but the base has Group*2")
		local decoy = block(draft, walls, "C", "red")
		local retargeted = Doc.move(draft.doc, library, decoy, walls, 1)
		refuses(retargeted, variant, "A variant expects Block at /Walls/C, but the base has Block*2")
	end)
	it("refuses an insertion that carries an index", function()
		local insertion: Design.VariantInsert = { into = "/", node = node("", "Block", "B") }
		Support.invoke(rawset, insertion, "at", 1)
		refuses(hall(), { schema = SCHEMA, insert = { insertion } }, "A variant inserts B at an index")
	end)
	it("refuses misspelled fields instead of dropping them", function()
		local rejected: { [string]: string } = {
			["A design variant node change has no field hiden"] = 'change = { ["/A"] = { node = { hiden = true } } }',
			["A design variant cannot clear node field wen"] = 'change = { ["/A"] = { clear = { "wen" } } }',
			["A design variant change has no field prop"] = 'change = { ["/A"] = { prop = {} } }',
			["An inserted node has no field colour"] = 'insert = { { into = "/", node = { kind = "Block", name = "B", colour = "red" } } }',
			["A design variant insertion has no field at"] = 'insert = { { into = "/", at = 2, node = { kind = "Block", name = "B" } } }',
			["A design variant contract field inputs is not a table"] = "contract = { inputs = 3, outputs = {} }",
			["A design variant contract input list holds records"] = "contract = { inputs = { 3 }, outputs = {} }",
			["A design variant contract has inputs and outputs"] = "contract = { inputs = {} }",
		}
		for message, source in rejected do
			Support.invalidCall(message, Variants.parse, `return \{ schema = "{SCHEMA}", {source} }`)
		end
	end)
	it("produces an empty variant for an unchanged design", function()
		local base = hall()
		expect(Variants.diff(base, reread(base))):toEqual { schema = SCHEMA }
	end)
	it("writes a variant as a plain module and reads it back without running it", function()
		local base, edited = hall(), northern()
		local code = Variants.emit(Variants.diff(base, edited))
		expect(string.sub(code, 1, 19)):toBe "--!strict\n\nreturn {"
		local parsed = Variants.parse(code)
		expect(Variants.emit(parsed)):toBe(code)
		rebuilds(base, parsed, edited)
		expect(#code < #emit(edited)):toBe(true)
		local renaming = `--!strict\n\nreturn \{ schema = "{SCHEMA}", rename = \{} }\n`
		Support.invalidCall("A design variant has no field rename", Variants.parse, renaming)
		local unsupported = "--!strict\n\nreturn { schema = 2 }\n"
		Support.invalidCall("Unsupported design variant format", Variants.parse, unsupported)
	end)
	it("reads a hand-written insertion without node ids", function()
		local variant = Variants.parse [[
return {
	schema = "compose-design-variant/1",
	insert = {
		{ into = "/Roof", node = { kind = "Block", name = "Vane", props = { color = { literal = "tin" } }, children = {} } },
	},
}
]]
		local resolved = apply(hall(), variant)
		local vane = resolved.root.children[2].children[3]
		expect(vane.name):toBe "Vane"
		expect(resolved.nextId > assert(tonumber(string.sub(vane.id, 2)))):toBe(true)
	end)
	it("names the path when a variant no longer fits its base", function()
		local base = hall()
		local function refusesChange(message: string?, path: string, props: Fixture.Values)
			refuses(base, { schema = SCHEMA, change = { [path] = { props = props } } }, message)
		end
		refusesChange("A variant changes unknown node /Roof/Tiles", "/Roof/Tiles", { color = { literal = "red" } })
		refuses(base, { schema = SCHEMA, remove = { "/Cellar" } }, "A variant removes unknown node /Cellar")
		refuses(base, { schema = SCHEMA, remove = { "/" } }, "A variant cannot remove the root")
		refusesChange("Block has no property shine", "/Roof/Thatch", { shine = { literal = 1 } })
		refusesChange(nil, "/Roof/Thatch", { color = { input = "missing" } })
	end)
	it("addresses same-named siblings by occurrence and escapes path characters", function()
		local draft = empty "Posts"
		local first, second = block(draft, "n1", "Post", "oak"), block(draft, "n1", "Post", "oak")
		local odd = block(draft, "n1", "a/b#c", "oak")
		local base = draft.doc
		local edited = recolored(recolored(base, second, "ash"), odd, "elm")
		local variant = Variants.diff(base, edited)
		expect(changeAt(variant, "/Post#2").props):toEqual { color = { literal = "ash" } }
		expect(changeAt(variant, "/a~1b~2c").props):toEqual { color = { literal = "elm" } }
		expect({ assert(variant.change)["/Post"] == nil, first ~= second }):toEqual { true, true }
		rebuilds(base, variant, edited)
	end)
	it("keeps unchanged root and row variants out of a variant, and replaces a changed one whole", function()
		local fields: { Design.ItemField } =
			{ idField, { id = "tier", type = "string", options = { "plain", "grand" } } }
		local layouts = { "open", "walled" }
		local market = Fixture.draft("Market", library, "Group", {
			{ id = "layout", kind = "value", type = "string", required = true, options = layouts, preview = "open" },
			Fixture.listInput("stalls", fields, nil, {}),
		})
		local rowId = market.add("n1", "Group", nil, "Stall")
		market.bind("n1", "stalls", "id")
		local post = block(market, rowId, "Post", "oak")
		local function grand(gap: number): Design.Document
			local copy = Doc.copy(market.doc)
			local pillar = node("n4", "Block", "Pillar", { color = { literal = "marble" } })
			local children = { pillar, node("n5", "Flash", "Glint", { target = { node = "n4" } }) }
			local case: Design.VariantCase =
				{ value = "grand", kind = "Group", props = { gap = { literal = gap } }, children = children }
			nodeAt(copy.root, rowId).rowVariant = { item = "tier", cases = { case } }
			copy.nextId = 6
			return Doc.validate(copy, library)
		end
		local base = grand(2)
		market.doc = base
		local parsed = reread(base)
		expect(Variants.diff(base, parsed)):toEqual { schema = SCHEMA }
		local variant = Variants.diff(parsed, recolored(base, post, "ash"))
		expect(Support.fieldCount(assert(variant.change))):toBe(1)
		expect(changeAt(variant, "/Stall/Post").node):toBe(nil)
		local regrouped = grand(6)
		local replaced = Variants.diff(parsed, regrouped)
		local stall = assert(assert(changeAt(replaced, "/Stall").node).rowVariant)
		expect(stall.cases[1].children[2].props.target.node):toBe "/Stall?grand/Pillar"
		market.add(rowId, "Flash", { target = { node = "n4" } })
		local inward = Variants.diff(base, market.doc)
		expect(inward.expect):toEqual {
			["/"] = "Group",
			["/Stall"] = "Group",
			["/Stall/Post"] = "Block",
			["/Stall?grand/Pillar"] = "Block",
		}
		expect(apply(base, inward).root.children[1].children[2].props.target.node):toBe "n4"
		local crowded = Doc.copy(base)
		local jade = node("n6", "Block", "Pillar", { color = { literal = "jade" } })
		table.insert(assert(nodeAt(crowded.root, rowId).rowVariant).cases[1].children, 1, jade)
		crowded.nextId = 7
		local message = "A variant expects Block at /Stall?grand/Pillar, but the base has Block*2"
		refuses(Doc.validate(crowded, library), inward, message)
		local rebuilt = apply(parsed, Variants.parse(Variants.emit(replaced)))
		expect(Variants.diff(regrouped, rebuilt)):toEqual { schema = SCHEMA }
		local children = assert(rebuilt.root.children[1].rowVariant).cases[1].children
		expect(children[2].props.target.node):toBe(children[1].id)
	end)

	type Delta = { source: string, accepts: boolean, writes: { { string } } }
	local function openStore(base: { source: string }, source: string): (Design.LinkStore, Delta)
		local delta: Delta = { source = source, accepts = true, writes = {} }
		local store = Variants.store(function(): string
			return base.source
		end, {
			read = function(): string
				return delta.source
			end,
			write = function(expected: string, generated: string): boolean
				table.insert(delta.writes, { expected, generated })
				local accepted = delta.accepts and expected == delta.source
				delta.source = if accepted then generated else delta.source
				return accepted
			end,
			watch = function(_changed: () -> ()): () -> ()
				return function() end
			end,
		}, library)
		return store, delta
	end

	it("lets a design link edit a variant and store only its difference", function()
		local base = hall()
		local origin = { source = emit(base) }
		local store, delta = openStore(origin, Variants.emit(Variants.diff(base, northern())))
		local opened = Design.parse(store.read(), library)
		expect(Variants.diff(northern(), opened)):toEqual { schema = SCHEMA }
		local session = Design.session(library, opened)
		local link = Design.link(session, store)
		expect(link.status:peek()):toBe "synchronized"
		session.select(session.document:peek().root.children[2].children[1].id)
		expect(session.change("color", { literal = "moss" })):toBe(true)
		expect(assert(changeAt(Variants.parse(delta.source), "/Roof/Thatch").props).color):toEqual { literal = "moss" }
		expect(origin.source):toBe(emit(base))
		expect({ store.read(), link.status:peek() }):toEqual { emit(session.document:peek()), "synchronized" }
		expect(store.write("stale", store.read())):toBe(false)
		link.dispose()
		local before = store.read()
		origin.source = emit(recolored(base, "n3", "chalk"))
		expect({ store.read() ~= before, Variants.parse(delta.source).expect ~= nil }):toEqual { true, true }
		expect(store.read()):toContain '"chalk"'
	end)

	describe("store writes", function()
		local function open(): (Design.LinkStore, Delta, string)
			local base = hall()
			local store, delta = openStore({ source = emit(base) }, Variants.emit(Variants.diff(base, base)))
			return store, delta, emit(northern())
		end
		it("stores the difference between the base and the written design", function()
			local store, delta, generated = open()
			local unchanged = delta.source
			expect(store.write(store.read(), generated)):toBe(true)
			local difference = Variants.emit(Variants.diff(hall(), Design.parse(generated, library)))
			expect({ delta.writes, store.read() }):toEqual { { { unchanged, difference } }, generated }
		end)
		it("refuses a write that did not start from the current design", function()
			local store, delta, generated = open()
			local opened = store.read()
			expect(store.write("stale", generated)):toBe(false)
			delta.source = Variants.emit(Variants.diff(hall(), northern()))
			expect(store.write(opened, opened)):toBe(false)
			expect(delta.writes):toEqual {}
		end)
		it("keeps the current design when the delta refuses the write", function()
			local store, delta, generated = open()
			local opened = store.read()
			delta.accepts = false
			expect({ store.write(opened, generated), #delta.writes, store.read() }):toEqual { false, 1, opened }
			delta.accepts = true
			expect({ store.write(opened, generated), store.read() }):toEqual { true, generated }
		end)
	end)
end)

describe("Design enum conditions", function()
	local function conditional(): (Fixture.Draft, string, string)
		local styles = { "stone", "wood", "turf" }
		local tier: Design.ItemField = { id = "tier", type = "string", options = { "plain", "fine", "grand" } }
		local draft = Fixture.draft("Stall", library, "Group", {
			{ id = "style", kind = "value", type = "string", required = true, options = styles, preview = "stone" },
			Fixture.listInput("stock", { idField, tier }, nil, {}),
			{ id = "plain", kind = "value", type = "string", preview = "x" },
		})
		local awning = block(draft, "n1", "Awning", "red")
		draft.show(awning, "style", { "wood", "turf" })
		local shelf = draft.add("n1", "Group")
		local row = draft.add(shelf, "Group")
		draft.bind(shelf, "stock", "id")
		local ribbon = block(draft, row, "Ribbon", "gold")
		draft.show(ribbon, "tier", { "fine", "grand" })
		return draft, awning, ribbon
	end
	it("shows a node for the listed options of a static enum input", function()
		local draft = conditional()
		local function awnings(style: string?): number
			Core.withRootOwner(function()
				draft.render { inputs = if style then { style = style } else nil }
			end)
			local shown = 0
			for _, record in Fixture.built do
				shown += if record.name == "Awning" then 1 else 0
			end
			return shown
		end
		expect({ awnings(nil), awnings "wood", awnings "turf", awnings "stone" }):toEqual { 0, 1, 1, 0 }
	end)
	it("writes the condition as an enum comparison and reads it back", function()
		local draft, awning, ribbon = conditional()
		local parsed = draft.emits {
			'return props.style == "wood" or props.style == "turf"',
			'return use(current).tier == "fine" or use(current).tier == "grand"',
		}
		expect(nodeAt(draft.doc.root, awning).whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[1].whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[2].children[1].children[1].whenIs):toEqual { "fine", "grand" }
		draft.show(ribbon, nil)
		expect(nodeAt(draft.doc.root, ribbon).whenIs):toBe(nil)
	end)
	it("refuses options outside the enum, every option, and a source that is not an enum", function()
		local draft, awning = conditional()
		local function refusesShow(message: string, source: string, options: { string }?)
			Support.invalidCall(message, draft.show, awning, source, options)
		end
		refusesShow("Awning is shown for distinct options of style", "style", { "wood", "brick" })
		local all = "Awning is shown for some enum options, not all or none"
		refusesShow(all, "style", { "stone", "wood", "turf" })
		refusesShow("which is not a text enum input or item field", "plain", { "x" })
		refusesShow("which is not a true or false input", "style")
	end)
	it("carries an enum condition through a variant", function()
		local draft, awning = conditional()
		local value = draft.doc
		draft.show(awning, "style", { "turf" })
		local variant = Variants.diff(value, draft.doc)
		expect(changeAt(variant, "/Awning").node):toEqual { whenIs = { "turf" } }
		rebuilds(value, variant, draft.doc)
		draft.show(awning, nil)
		expect(changeAt(Variants.diff(value, draft.doc), "/Awning").clear):toEqual { "when", "whenIs" }
	end)
end)

return nil
