--!strict

local Core = require "../../src/core"
local Design = require "../../src/design"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc, Variants = Design.document, Design.variants
local SCHEMA: "compose-design-variant/1" = "compose-design-variant/1"

type Built = { kind: string, props: { [string]: Design.Resolved }, children: { unknown }, name: string }

local builtNames: { string } = {}

local function builder(
	kind: string
): (props: { [string]: Design.Resolved }, children: { unknown }, name: string) -> unknown
	return function(props: { [string]: Design.Resolved }, children: { unknown }, name: string): unknown
		local record: Built = { kind = kind, props = props, children = children, name = name }
		table.insert(builtNames, name)
		return record
	end
end

local library: Design.Library = {
	name = "Toy",
	parameter = "UI",
	parameterType = "Toy.Controls",
	prelude = { 'local Toy = require("Toy")' },
	returnType = "Instance",
	readable = "Toy.Readable",
	cell = "Toy.Cell",
	newCell = "Toy.cell",
	show = "Toy.show",
	keyed = "Toy.keyed",
	kinds = {
		Group = {
			fields = { gap = { type = "number" } },
			children = "list",
			call = "UI.Group",
			build = builder "Group",
		},
		Block = {
			fields = { color = { type = "string" }, height = { type = "number" }, material = { type = "string" } },
			children = "none",
			call = "UI.Block",
			build = builder "Block",
		},
		Flash = {
			fields = { target = { type = "node" } },
			children = "none",
			call = "UI.Flash",
			build = builder "Flash",
		},
	},
}

local function findNode(root: Design.Node, id: string): Design.Node
	local found = Doc.find(root, id)
	return assert(found)
end

local function emit(doc: Design.Document): string
	return Design.emit(doc, library)
end

local function apply(doc: Design.Document, variant: Design.Variant): Design.Document
	return Variants.apply(doc, variant, library)
end

local function group(value: Design.Document, parent: string, name: string): (Design.Document, string)
	local id
	value, id = Doc.insert(value, library, parent, "Group")
	return Doc.rename(value, library, id, name), id
end

local function block(value: Design.Document, parent: string, name: string, color: string): (Design.Document, string)
	local id
	value, id = Doc.insert(value, library, parent, "Block")
	value = Doc.rename(value, library, id, name)
	value = Doc.change(value, library, id, "color", { literal = color })
	value = Doc.change(value, library, id, "height", { literal = 4 })
	return value, id
end

local function childNames(doc: Design.Document): string
	local found: { string } = {}
	for _, child in doc.root.children do
		table.insert(found, child.name)
	end
	return table.concat(found, " ")
end

local function hall(): (Design.Document, { [string]: string })
	local ids: { [string]: string } = {}
	local value = Doc.setContract(Doc.new("Hall", library, "Group"), library, {
		inputs = {
			{ id = "banner", kind = "value", type = "string", required = true, preview = "blue" },
			{ id = "trim", kind = "value", type = "string", required = true, preview = "oak" },
		},
		outputs = {},
	})
	value, ids.walls = group(value, "n1", "Walls")
	value, ids.north = block(value, ids.walls, "North", "grey")
	value, ids.south = block(value, ids.walls, "South", "grey")
	value, ids.roof = group(value, "n1", "Roof")
	value, ids.thatch = block(value, ids.roof, "Thatch", "straw")
	value, ids.ridge = block(value, ids.roof, "Ridge", "oak")
	value = Doc.change(value, library, ids.ridge, "material", { literal = "Wood" })
	value = Doc.change(value, library, ids.ridge, "color", { input = "trim" })
	return value, ids
end

local function northern(): Design.Document
	local value, ids = hall()
	value = Doc.setContract(value, library, {
		inputs = {
			{ id = "banner", kind = "value", type = "string", required = true, preview = "red" },
			{ id = "trim", kind = "value", type = "string", required = true, preview = "oak" },
		},
		outputs = {},
	})
	value = Doc.rename(value, library, ids.thatch, "Turf")
	value = Doc.change(value, library, ids.thatch, "color", { literal = "green" })
	value = Doc.change(value, library, ids.thatch, "height", { literal = 6 })
	value = Doc.change(value, library, ids.ridge, "material", nil)
	value = Doc.remove(value, library, ids.south)
	local standard, pole, flash
	value, standard = group(value, "n1", "Standard")
	value, pole = block(value, standard, "Pole", "oak")
	value = Doc.change(value, library, pole, "color", { input = "banner" })
	value, flash = Doc.insert(value, library, standard, "Flash")
	value = Doc.change(value, library, flash, "target", { node = pole })
	value, flash = Doc.insert(value, library, standard, "Flash")
	value = Doc.rename(value, library, flash, "Glint")
	value = Doc.change(value, library, flash, "target", { node = ids.north })
	local renamed = Doc.copy(value)
	renamed.name = "HallNorthern"
	return Doc.validate(renamed, library)
end

local function count<V>(map: { [string]: V }?): number
	local total = 0
	for _ in map or {} do
		total += 1
	end
	return total
end

describe("Design variants", function()
	it("applies property overrides, removals and insertions to a copy of the base", function()
		local base = hall()
		local before = emit(base)
		local variant: Design.Variant = {
			schema = SCHEMA,
			name = "HallStone",
			previews = { banner = "gold" },
			remove = { "/Roof/Ridge" },
			change = {
				["/Walls/North"] = { props = { color = { literal = "white" } }, unset = { "height" } },
				["/Roof/Thatch"] = { name = "Slate", props = { color = { input = "trim" } } },
			},
			insert = {
				{
					into = "/Walls",
					first = true,
					node = {
						id = "",
						kind = "Block",
						name = "Gate",
						props = { color = { literal = "iron" } },
						children = {},
					},
				},
			},
		}
		local resolved = apply(base, variant)
		expect(emit(base)):toBe(before)
		expect(resolved.name):toBe "HallStone"
		expect(resolved.contract.inputs[1].preview):toBe "gold"
		local walls, roof = resolved.root.children[1], resolved.root.children[2]
		expect({ walls.children[1].name, walls.children[2].name, walls.children[3].name }):toEqual {
			"Gate",
			"North",
			"South",
		}
		expect(walls.children[2].props.color.literal):toBe "white"
		expect(walls.children[2].props.height):toBe(nil)
		expect(#roof.children):toBe(1)
		expect(roof.children[1].name):toBe "Slate"
		expect(roof.children[1].props.color.input):toBe "trim"
		expect(roof.children[1].props.height.literal):toBe(4)
	end)

	it("records a variant as the difference from its base and rebuilds it exactly", function()
		local base, edited = hall(), northern()
		local variant = Variants.diff(base, edited)
		expect(variant.name):toBe "HallNorthern"
		expect(variant.previews):toEqual { banner = "red" }
		expect(variant.contract):toBe(nil)
		expect(variant.remove):toEqual { "/Walls/South" }
		expect(count(variant.change)):toBe(2)
		local turf = assert(variant.change)["/Roof/Thatch"]
		expect(turf.name):toBe "Turf"
		expect(count(turf.props)):toBe(2)
		expect(assert(variant.change)["/Roof/Ridge"].unset):toEqual { "material" }
		expect(#assert(variant.insert)):toBe(1)
		expect(assert(variant.insert)[1].into):toBe "/"
		expect(assert(variant.insert)[1].after):toBe "Roof"
		expect(variant.expect):toEqual {
			["/"] = "Group",
			["/Roof"] = "Group",
			["/Roof/Ridge"] = "Block",
			["/Roof/Thatch"] = "Block",
			["/Walls"] = "Group",
			["/Walls/North"] = "Block",
			["/Walls/South"] = "Block",
		}
		expect(emit(apply(base, variant))):toBe(emit(edited))
	end)

	it("matches nodes by name path, so renumbered ids and a grown base keep a variant valid", function()
		local base, edited = hall(), northern()
		local parsedBase = Design.parse(emit(base), library)
		local parsedEdited = Design.parse(emit(edited), library)
		local variant = Variants.diff(parsedBase, parsedEdited)
		expect(emit(apply(parsedBase, variant))):toBe(emit(edited))
		local resolved = apply(block(base, "n1", "Porch", "grey"), variant)
		expect(childNames(resolved)):toBe "Walls Roof Standard Porch"
		local standard = resolved.root.children[3]
		expect(standard.children[2].props.target.node):toBe(standard.children[1].id)
		expect(standard.children[3].props.target.node):toBe(resolved.root.children[1].children[1].id)
	end)

	it("keeps an insertion beside its sibling when the base grows or reorders around it", function()
		local base = Doc.new("Row", library, "Group")
		local a: string, b: string
		base, a = block(base, "n1", "A", "oak")
		base, b = block(base, "n1", "B", "oak")
		local edited = Doc.move(block(base, "n1", "Tail", "ash"), library, "n4", "n1", 2)
		local variant = Variants.diff(base, edited)
		expect(assert(variant.insert)[1].after):toBe "A"
		expect(childNames(apply(base, variant))):toBe "A Tail B"
		expect(childNames(apply(Doc.move(block(base, "n1", "Front", "oak"), library, "n4", "n1", 1), variant))):toBe "Front A Tail B"
		expect(childNames(apply(Doc.move(base, library, b, "n1", 1), variant))):toBe "B A Tail"
		expect(function()
			apply(Doc.remove(base, library, a), variant)
		end):toThrow "A variant expects a node at /A, which the base no longer has"
		local leading: Design.Variant = {
			schema = SCHEMA,
			insert = { { into = "/", after = "Missing", node = assert(variant.insert)[1].node } },
		}
		expect(function()
			apply(base, leading)
		end):toThrow "A variant inserts Tail after Missing, which / no longer holds"
	end)

	it("refuses a base whose touched node became ambiguous or changed kind", function()
		local base, post = block(Doc.new("Posts", library, "Group"), "n1", "Post", "oak")
		local variant = Variants.diff(base, Doc.change(base, library, post, "color", { literal = "ash" }))
		expect(variant.expect):toEqual { ["/"] = "Group", ["/Post"] = "Block" }
		local doubled = Doc.move(block(base, "n1", "Post", "elm"), library, "n3", "n1", 1)
		expect(function()
			apply(doubled, variant)
		end):toThrow "A variant expects Block at /Post, but the base has Block*2; record the variant from the current base"
		local regrouped = group(Doc.remove(base, library, post), "n1", "Post")
		expect(function()
			apply(regrouped, variant)
		end):toThrow "A variant expects Block at /Post, but the base has Group"
		expect(
			apply(Doc.change(base, library, post, "height", { literal = 9 }), variant).root.children[1].props.color.literal
		):toBe "ash"
	end)

	it("refuses a base that gained a same-named ancestor or a same-named reference target", function()
		local base = Doc.new("Keep", library, "Group")
		local walls, a, c, roof
		base, walls = group(base, "n1", "Walls")
		base, a = block(base, walls, "A", "grey")
		base, c = block(base, walls, "C", "grey")
		base, roof = group(base, "n1", "Roof")
		local edited, flash =
			Doc.insert(Doc.change(base, library, a, "color", { literal = "white" }), library, roof, "Flash")
		edited = Doc.change(edited, library, flash, "target", { node = c })
		local variant = Variants.diff(base, edited)
		expect(variant.expect):toEqual {
			["/"] = "Group",
			["/Roof"] = "Group",
			["/Walls"] = "Group",
			["/Walls/A"] = "Block",
			["/Walls/C"] = "Block",
		}
		expect(apply(base, variant).root.children[2].children[1].props.target.node):toBe(c)

		local shadowed, outer = group(Doc.copy(base), "n1", "Walls")
		shadowed = Doc.move(shadowed, library, outer, "n1", 1)
		shadowed = block(block(shadowed, outer, "A", "red"), outer, "C", "red")
		expect(function()
			apply(shadowed, variant)
		end):toThrow "A variant expects Group at /Walls, but the base has Group*2"

		local retargeted, decoy = block(base, walls, "C", "red")
		retargeted = Doc.move(retargeted, library, decoy, walls, 1)
		expect(function()
			apply(retargeted, variant)
		end):toThrow "A variant expects Block at /Walls/C, but the base has Block*2"
	end)

	it("refuses an insertion that carries an index", function()
		local variant: Design.Variant = {
			schema = SCHEMA,
			insert = { { into = "/", node = { id = "", kind = "Block", name = "B", props = {}, children = {} } } },
		}
		Support.invoke(rawset, assert(variant.insert)[1], "at", 1)
		expect(function()
			apply(hall(), variant)
		end):toThrow "A variant inserts B at an index"
	end)

	it("refuses misspelled fields instead of dropping them", function()
		local cases = {
			{ 'change = { ["/A"] = { node = { hiden = true } } }', "A design variant node change has no field hiden" },
			{ 'change = { ["/A"] = { clear = { "wen" } } }', "A design variant cannot clear node field wen" },
			{ 'change = { ["/A"] = { prop = {} } }', "A design variant change has no field prop" },
			{
				'insert = { { into = "/", node = { kind = "Block", name = "B", colour = "red" } } }',
				"An inserted node has no field colour",
			},
			{
				'insert = { { into = "/", at = 2, node = { kind = "Block", name = "B" } } }',
				"A design variant insertion has no field at",
			},
			{ "contract = { inputs = 3, outputs = {} }", "A design variant contract field inputs is not a table" },
			{ "contract = { inputs = { 3 }, outputs = {} }", "A design variant contract input list holds records" },
			{ "contract = { inputs = {} }", "A design variant contract has inputs and outputs" },
		}
		for _, case in cases do
			expect(function()
				Variants.parse(`return \{ schema = "{SCHEMA}", {case[1]} }`)
			end):toThrow(case[2])
		end
	end)

	it("produces an empty variant for an unchanged design", function()
		local base = hall()
		expect(Variants.diff(base, Design.parse(emit(base), library))):toEqual { schema = SCHEMA }
	end)

	it("writes a variant as a plain module and reads it back without running it", function()
		local base, edited = hall(), northern()
		local code = Variants.emit(Variants.diff(base, edited))
		expect(string.sub(code, 1, 19)):toBe "--!strict\n\nreturn {"
		local parsed = Variants.parse(code)
		expect(Variants.emit(parsed)):toBe(code)
		expect(emit(apply(base, parsed))):toBe(emit(edited))
		expect(#code < #emit(edited)):toBe(true)
		expect(function()
			Variants.parse '--!strict\n\nreturn { schema = "compose-design-variant/1", rename = {} }\n'
		end):toThrow "A design variant has no field rename"
		expect(function()
			Variants.parse "--!strict\n\nreturn { schema = 2 }\n"
		end):toThrow "Unsupported design variant format"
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
		local cases: { { variant: Design.Variant, err: string? } } = {
			{
				variant = {
					schema = SCHEMA,
					change = { ["/Roof/Tiles"] = { props = { color = { literal = "red" } } } },
				},
				err = "A variant changes unknown node /Roof/Tiles",
			},
			{ variant = { schema = SCHEMA, remove = { "/Cellar" } }, err = "A variant removes unknown node /Cellar" },
			{ variant = { schema = SCHEMA, remove = { "/" } }, err = "A variant cannot remove the root" },
			{
				variant = { schema = SCHEMA, change = { ["/Roof/Thatch"] = { props = { shine = { literal = 1 } } } } },
				err = "Block has no property shine",
			},
			{
				variant = {
					schema = SCHEMA,
					change = { ["/Roof/Thatch"] = { props = { color = { input = "missing" } } } },
				},
			},
		}
		for _, case in cases do
			expect(function()
				apply(base, case.variant)
			end):toThrow(case.err)
		end
	end)

	it("addresses same-named siblings by occurrence and escapes path characters", function()
		local base = Doc.new("Posts", library, "Group")
		local first, second, odd
		base, first = block(base, "n1", "Post", "oak")
		base, second = block(base, "n1", "Post", "oak")
		base, odd = block(base, "n1", "a/b#c", "oak")
		local edited = Doc.change(
			Doc.change(base, library, second, "color", { literal = "ash" }),
			library,
			odd,
			"color",
			{ literal = "elm" }
		)
		local variant = Variants.diff(base, edited)
		expect(assert(variant.change)["/Post#2"].props):toEqual { color = { literal = "ash" } }
		expect(assert(variant.change)["/a~1b~2c"].props):toEqual { color = { literal = "elm" } }
		expect(assert(variant.change)["/Post"]):toBe(nil)
		expect(first ~= second):toBe(true)
		expect(emit(apply(base, variant))):toBe(emit(edited))
	end)

	it("keeps unchanged root and row variants out of a variant, and replaces a changed one whole", function()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "tier", type = "string", options = { "plain", "grand" } },
		}
		local base = Doc.setContract(Doc.new("Market", library, "Group"), library, {
			inputs = {
				{
					id = "layout",
					kind = "value",
					type = "string",
					required = true,
					options = { "open", "walled" },
					preview = "open",
				},
				{ id = "stalls", kind = "readable", type = "list", fields = fields, preview = {} },
			},
			outputs = {},
		})
		local row, post
		base, row = group(base, "n1", "Stall")
		base = Doc.bind(base, library, "n1", { from = "stalls", key = "id" })
		base, post = block(base, row, "Post", "oak")
		local rowId: string = row
		local function grand(gap: number): Design.Document
			local copy = Doc.copy(base)
			findNode(copy.root, rowId).rowVariant = {
				item = "tier",
				cases = {
					{
						value = "grand",
						kind = "Group",
						props = { gap = { literal = gap } },
						children = {
							{
								id = "n4",
								kind = "Block",
								name = "Pillar",
								props = { color = { literal = "marble" } },
								children = {},
							},
							{
								id = "n5",
								kind = "Flash",
								name = "Glint",
								props = { target = { node = "n4" } },
								children = {},
							},
						},
					},
				},
			}
			copy.nextId = 6
			return Doc.validate(copy, library)
		end
		base = grand(2)
		local reread = Design.parse(emit(base), library)
		expect(Variants.diff(base, reread)):toEqual { schema = SCHEMA }

		local variant = Variants.diff(reread, Doc.change(base, library, post, "color", { literal = "ash" }))
		expect(count(variant.change)):toBe(1)
		expect(assert(variant.change)["/Stall/Post"].node):toBe(nil)

		local regrouped = grand(6)
		local replaced = Variants.diff(reread, regrouped)
		local stall = assert(replaced.change)["/Stall"]
		expect(assert(assert(stall.node).rowVariant).cases[1].children[2].props.target.node):toBe "/Stall?grand/Pillar"
		local pointed, pointing = Doc.insert(base, library, rowId, "Flash")
		local inward = Variants.diff(base, Doc.change(pointed, library, pointing, "target", { node = "n4" }))
		expect(inward.expect):toEqual {
			["/"] = "Group",
			["/Stall"] = "Group",
			["/Stall/Post"] = "Block",
			["/Stall?grand/Pillar"] = "Block",
		}
		expect(apply(base, inward).root.children[1].children[2].props.target.node):toBe "n4"
		local crowded = Doc.copy(base)
		table.insert(assert(findNode(crowded.root, rowId).rowVariant).cases[1].children, 1, {
			id = "n6",
			kind = "Block",
			name = "Pillar",
			props = { color = { literal = "jade" } },
			children = {},
		})
		crowded.nextId = 7
		crowded = Doc.validate(crowded, library)
		expect(function()
			apply(crowded, inward)
		end):toThrow "A variant expects Block at /Stall?grand/Pillar, but the base has Block*2"

		local rebuilt = apply(reread, Variants.parse(Variants.emit(replaced)))
		expect(Variants.diff(regrouped, rebuilt)):toEqual { schema = SCHEMA }
		local cases = assert(rebuilt.root.children[1].rowVariant).cases
		expect(cases[1].children[2].props.target.node):toBe(cases[1].children[1].id)
	end)

	it("lets a design link edit a variant and store only its difference", function()
		local base = hall()
		local baseSource = emit(base)
		local deltaSource = Variants.emit(Variants.diff(base, northern()))
		local listeners: { () -> () } = {}
		local delta: Design.LinkStore = {
			read = function(): string
				return deltaSource
			end,
			write = function(expected: string, generated: string): boolean
				if expected ~= deltaSource then
					return false
				end
				deltaSource = generated
				return true
			end,
			watch = function(changed: () -> ()): () -> ()
				table.insert(listeners, changed)
				return function() end
			end,
		}
		local store = Variants.store(function(): string
			return baseSource
		end, delta, library)
		local opened = Design.parse(store.read(), library)
		expect(Variants.diff(northern(), opened)):toEqual { schema = SCHEMA }

		local session = Design.session(library, opened)
		local link = Design.link(session, store)
		expect(link.status:peek()):toBe "synchronized"
		session.select(session.document:peek().root.children[2].children[1].id)
		expect(session.change("color", { literal = "moss" })):toBe(true)
		expect(assert(assert(Variants.parse(deltaSource).change)["/Roof/Thatch"].props).color):toEqual {
			literal = "moss",
		}
		expect(baseSource):toBe(emit(base))
		expect(store.read()):toBe(emit(session.document:peek()))
		expect(link.status:peek()):toBe "synchronized"
		expect(store.write("stale", store.read())):toBe(false)
		link.dispose()

		local before = store.read()
		baseSource = emit(Doc.change(base, library, "n3", "color", { literal = "chalk" }))
		expect(store.read() ~= before):toBe(true)
		expect(store.read()):toContain '"chalk"'
		expect(Variants.parse(deltaSource).expect ~= nil):toBe(true)
	end)

	describe("store writes", function()
		local function open(): (Design.LinkStore, { source: string, accepts: boolean, writes: { { string } } }, string)
			local base = hall()
			local baseSource = emit(base)
			local delta = { source = Variants.emit(Variants.diff(base, base)), accepts = true, writes = {} }
			local store = Variants.store(function(): string
				return baseSource
			end, {
				read = function(): string
					return delta.source
				end,
				write = function(expected: string, generated: string): boolean
					table.insert(delta.writes, { expected, generated })
					if delta.accepts then
						delta.source = generated
					end
					return delta.accepts
				end,
				watch = function(_changed: () -> ()): () -> ()
					return function() end
				end,
			}, library)
			return store, delta, emit(northern())
		end

		it("stores the difference between the base and the written design", function()
			local store, delta, generated = open()
			local unchanged = delta.source
			expect(store.write(store.read(), generated)):toBe(true)
			local difference = Variants.emit(Variants.diff(hall(), Design.parse(generated, library)))
			expect(delta.writes):toEqual { { unchanged, difference } }
			expect(store.read()):toBe(generated)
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
			expect(store.write(opened, generated)):toBe(false)
			expect(#delta.writes):toBe(1)
			expect(store.read()):toBe(opened)
			delta.accepts = true
			expect(store.write(opened, generated)):toBe(true)
			expect(store.read()):toBe(generated)
		end)
	end)
end)

describe("Design enum conditions", function()
	local fields: { Design.ItemField } = {
		{ id = "id", type = "string" },
		{ id = "tier", type = "string", options = { "plain", "fine", "grand" } },
	}

	local function conditional(): (Design.Document, string, string)
		local value = Doc.setContract(Doc.new("Stall", library, "Group"), library, {
			inputs = {
				{
					id = "style",
					kind = "value",
					type = "string",
					required = true,
					options = { "stone", "wood", "turf" },
					preview = "stone",
				},
				{ id = "stock", kind = "readable", type = "list", fields = fields, preview = {} },
				{ id = "plain", kind = "value", type = "string", preview = "x" },
			},
			outputs = {},
		})
		local awning, shelf, row, ribbon
		value, awning = block(value, "n1", "Awning", "red")
		value = Doc.showWhen(value, library, awning, "style", { "wood", "turf" })
		value, shelf = Doc.insert(value, library, "n1", "Group")
		value, row = Doc.insert(value, library, shelf, "Group")
		value = Doc.bind(value, library, shelf, { from = "stock", key = "id" })
		value, ribbon = block(value, row, "Ribbon", "gold")
		value = Doc.showWhen(value, library, ribbon, "tier", { "fine", "grand" })
		return value, awning, ribbon
	end

	it("shows a node for the listed options of a static enum input", function()
		local value = conditional()
		local function awnings(style: string?): number
			table.clear(builtNames)
			Core.withRootOwner(function()
				Design.render(value, library, { inputs = if style then { style = style } else nil })
			end)
			local shown = 0
			for _, name in builtNames do
				if name == "Awning" then
					shown += 1
				end
			end
			return shown
		end
		expect({ awnings(nil), awnings "wood", awnings "turf", awnings "stone" }):toEqual { 0, 1, 1, 0 }
	end)

	it("writes the condition as an enum comparison and reads it back", function()
		local value, awning, ribbon = conditional()
		local code = emit(value)
		expect(code):toContain 'return props.style == "wood" or props.style == "turf"'
		expect(code):toContain 'return use(current).tier == "fine" or use(current).tier == "grand"'
		local parsed = Design.parse(code, library)
		expect(emit(parsed)):toBe(code)
		expect(findNode(value.root, awning).whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[1].whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[2].children[1].children[1].whenIs):toEqual { "fine", "grand" }
		expect(findNode(Doc.showWhen(value, library, ribbon, nil).root, ribbon).whenIs):toBe(nil)
	end)

	it("refuses options outside the enum, every option, and a source that is not an enum", function()
		local value, awning = conditional()
		local cases: { { source: string, options: { string }?, err: string } } = {
			{ source = "style", options = { "wood", "brick" }, err = "Awning is shown for distinct options of style" },
			{
				source = "style",
				options = { "stone", "wood", "turf" },
				err = "Awning is shown for some enum options, not all or none",
			},
			{ source = "plain", options = { "x" }, err = "which is not a text enum input or item field" },
			{ source = "style", err = "which is not a true or false input" },
		}
		for _, case in cases do
			expect(function()
				Doc.showWhen(value, library, awning, case.source, case.options)
			end):toThrow(case.err)
		end
	end)

	it("carries an enum condition through a variant", function()
		local value, awning = conditional()
		local edited = Doc.showWhen(value, library, awning, "style", { "turf" })
		local variant = Variants.diff(value, edited)
		expect(assert(variant.change)["/Awning"].node):toEqual { whenIs = { "turf" } }
		expect(emit(apply(value, variant))):toBe(emit(edited))
		local shownAlways = Variants.diff(value, Doc.showWhen(value, library, awning, nil))
		expect(assert(shownAlways.change)["/Awning"].clear):toEqual { "when", "whenIs" }
	end)
end)

return nil
