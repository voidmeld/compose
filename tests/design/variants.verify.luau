--!strict

local Core = require "../../src/core"
local Design = require "../../src/design"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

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
			fields = {
				color = { type = "string" },
				height = { type = "number" },
				material = { type = "string" },
			},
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

local function block(value: Design.Document, parent: string, name: string, color: string): (Design.Document, string)
	local id
	value, id = Design.document.insert(value, library, parent, "Block")
	value = Design.document.rename(value, library, id, name)
	value = Design.document.change(value, library, id, "color", { literal = color })
	value = Design.document.change(value, library, id, "height", { literal = 4 })
	return value, id
end

local function hall(): (Design.Document, { [string]: string })
	local ids: { [string]: string } = {}
	local value = Design.document.new("Hall", library, "Group")
	value = Design.document.setContract(value, library, {
		inputs = {
			{ id = "banner", kind = "value", type = "string", required = true, preview = "blue" },
			{ id = "trim", kind = "value", type = "string", required = true, preview = "oak" },
		},
		outputs = {},
	})
	value, ids.walls = Design.document.insert(value, library, "n1", "Group")
	value = Design.document.rename(value, library, ids.walls, "Walls")
	value, ids.north = block(value, ids.walls, "North", "grey")
	value, ids.south = block(value, ids.walls, "South", "grey")
	value, ids.roof = Design.document.insert(value, library, "n1", "Group")
	value = Design.document.rename(value, library, ids.roof, "Roof")
	value, ids.thatch = block(value, ids.roof, "Thatch", "straw")
	value, ids.ridge = block(value, ids.roof, "Ridge", "oak")
	value = Design.document.change(value, library, ids.ridge, "material", { literal = "Wood" })
	value = Design.document.change(value, library, ids.ridge, "color", { input = "trim" })
	return value, ids
end

local function northern(): Design.Document
	local value, ids = hall()
	value = Design.document.setContract(value, library, {
		inputs = {
			{ id = "banner", kind = "value", type = "string", required = true, preview = "red" },
			{ id = "trim", kind = "value", type = "string", required = true, preview = "oak" },
		},
		outputs = {},
	})
	value = Design.document.rename(value, library, ids.thatch, "Turf")
	value = Design.document.change(value, library, ids.thatch, "color", { literal = "green" })
	value = Design.document.change(value, library, ids.thatch, "height", { literal = 6 })
	value = Design.document.change(value, library, ids.ridge, "material", nil)
	value = Design.document.remove(value, library, ids.south)
	local standard, pole, flash
	value, standard = Design.document.insert(value, library, "n1", "Group")
	value = Design.document.rename(value, library, standard, "Standard")
	value, pole = block(value, standard, "Pole", "oak")
	value = Design.document.change(value, library, pole, "color", { input = "banner" })
	value, flash = Design.document.insert(value, library, standard, "Flash")
	value = Design.document.change(value, library, flash, "target", { node = pole })
	value, flash = Design.document.insert(value, library, standard, "Flash")
	value = Design.document.rename(value, library, flash, "Glint")
	value = Design.document.change(value, library, flash, "target", { node = ids.north })
	local renamed = Design.document.copy(value)
	renamed.name = "HallNorthern"
	return Design.document.validate(renamed, library)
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
		local before = Design.emit(base, library)
		local variant: Design.Variant = {
			schema = "compose-design-variant/1",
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
		local resolved = Design.variants.apply(base, variant, library)
		expect(Design.emit(base, library)):toBe(before)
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
		local variant = Design.variants.diff(base, edited)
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
		local rebuilt = Design.variants.apply(base, variant, library)
		expect(Design.emit(rebuilt, library)):toBe(Design.emit(edited, library))
	end)

	it("matches nodes by name path, so renumbered ids and a grown base keep a variant valid", function()
		local base, edited = hall(), northern()
		local parsedBase = Design.parse(Design.emit(base, library), library)
		local parsedEdited = Design.parse(Design.emit(edited, library), library)
		local variant = Design.variants.diff(parsedBase, parsedEdited)
		expect(Design.emit(Design.variants.apply(parsedBase, variant, library), library)):toBe(
			Design.emit(edited, library)
		)
		local grown = block(base, "n1", "Porch", "grey")
		local resolved = Design.variants.apply(grown, variant, library)
		local names: { string } = {}
		for _, child in resolved.root.children do
			table.insert(names, child.name)
		end
		expect(names):toEqual { "Walls", "Roof", "Standard", "Porch" }
		local standard = resolved.root.children[3]
		expect(standard.children[2].props.target.node):toBe(standard.children[1].id)
		expect(standard.children[3].props.target.node):toBe(resolved.root.children[1].children[1].id)
	end)

	it("keeps an insertion beside its sibling when the base grows or reorders around it", function()
		local base = Design.document.new("Row", library, "Group")
		local a, b
		base, a = block(base, "n1", "A", "oak")
		base, b = block(base, "n1", "B", "oak")
		local edited = block(base, "n1", "Tail", "ash")
		edited = Design.document.move(edited, library, "n4", "n1", 2)
		local variant = Design.variants.diff(base, edited)
		expect(assert(variant.insert)[1].after):toBe "A"
		local function names(document: Design.Document): string
			local found: { string } = {}
			for _, child in document.root.children do
				table.insert(found, child.name)
			end
			return table.concat(found, " ")
		end
		expect(names(Design.variants.apply(base, variant, library))):toBe "A Tail B"
		local fronted = block(base, "n1", "Front", "oak")
		fronted = Design.document.move(fronted, library, "n4", "n1", 1)
		expect(names(Design.variants.apply(fronted, variant, library))):toBe "Front A Tail B"
		local swapped = Design.document.move(base, library, b, "n1", 1)
		expect(names(Design.variants.apply(swapped, variant, library))):toBe "B A Tail"
		local gone = Design.document.remove(base, library, a)
		expect(function()
			Design.variants.apply(gone, variant, library)
		end):toThrow "A variant expects a node at /A, which the base no longer has"
		local leading: Design.Variant = {
			schema = "compose-design-variant/1",
			insert = { { into = "/", after = "Missing", node = assert(variant.insert)[1].node } },
		}
		expect(function()
			Design.variants.apply(base, leading, library)
		end):toThrow "A variant inserts Tail after Missing, which / no longer holds"
	end)

	it("refuses a base whose touched node became ambiguous or changed kind", function()
		local base = Design.document.new("Posts", library, "Group")
		local post
		base, post = block(base, "n1", "Post", "oak")
		local edited = Design.document.change(base, library, post, "color", { literal = "ash" })
		local variant = Design.variants.diff(base, edited)
		expect(variant.expect):toEqual { ["/"] = "Group", ["/Post"] = "Block" }
		local doubled = block(base, "n1", "Post", "elm")
		doubled = Design.document.move(doubled, library, "n3", "n1", 1)
		expect(function()
			Design.variants.apply(doubled, variant, library)
		end):toThrow "A variant expects Block at /Post, but the base has Block*2; record the variant from the current base"
		local regrouped = Design.document.remove(base, library, post)
		local group
		regrouped, group = Design.document.insert(regrouped, library, "n1", "Group")
		regrouped = Design.document.rename(regrouped, library, group, "Post")
		expect(function()
			Design.variants.apply(regrouped, variant, library)
		end):toThrow "A variant expects Block at /Post, but the base has Group"
		local recoloured = Design.document.change(base, library, post, "height", { literal = 9 })
		expect(Design.variants.apply(recoloured, variant, library).root.children[1].props.color.literal):toBe "ash"
	end)

	it("refuses a base that gained a same-named ancestor or a same-named reference target", function()
		local base = Design.document.new("Keep", library, "Group")
		local walls, a, c, roof
		base, walls = Design.document.insert(base, library, "n1", "Group")
		base = Design.document.rename(base, library, walls, "Walls")
		base, a = block(base, walls, "A", "grey")
		base, c = block(base, walls, "C", "grey")
		base, roof = Design.document.insert(base, library, "n1", "Group")
		base = Design.document.rename(base, library, roof, "Roof")
		local edited = Design.document.change(base, library, a, "color", { literal = "white" })
		local flash
		edited, flash = Design.document.insert(edited, library, roof, "Flash")
		edited = Design.document.change(edited, library, flash, "target", { node = c })
		local variant = Design.variants.diff(base, edited)
		expect(variant.expect):toEqual {
			["/"] = "Group",
			["/Roof"] = "Group",
			["/Walls"] = "Group",
			["/Walls/A"] = "Block",
			["/Walls/C"] = "Block",
		}
		local resolved = Design.variants.apply(base, variant, library)
		expect(resolved.root.children[2].children[1].props.target.node):toBe(c)

		local outer
		local shadowed = Design.document.copy(base)
		shadowed, outer = Design.document.insert(shadowed, library, "n1", "Group")
		shadowed = Design.document.rename(shadowed, library, outer, "Walls")
		shadowed = Design.document.move(shadowed, library, outer, "n1", 1)
		shadowed = block(shadowed, outer, "A", "red")
		shadowed = block(shadowed, outer, "C", "red")
		expect(function()
			Design.variants.apply(shadowed, variant, library)
		end):toThrow "A variant expects Group at /Walls, but the base has Group*2"

		local retargeted, decoy = block(base, walls, "C", "red")
		retargeted = Design.document.move(retargeted, library, decoy, walls, 1)
		expect(function()
			Design.variants.apply(retargeted, variant, library)
		end):toThrow "A variant expects Block at /Walls/C, but the base has Block*2"
	end)

	it("refuses an insertion that carries an index", function()
		local variant: Design.Variant = {
			schema = "compose-design-variant/1",
			insert = { { into = "/", node = { id = "", kind = "Block", name = "B", props = {}, children = {} } } },
		}
		Support.invoke(rawset, assert(variant.insert)[1], "at", 1)
		expect(function()
			Design.variants.apply(hall(), variant, library)
		end):toThrow "A variant inserts B at an index"
	end)

	it("refuses misspelled fields instead of dropping them", function()
		local function parsing(body: string): () -> ()
			return function()
				Design.variants.parse('return { schema = "compose-design-variant/1", ' .. body .. " }")
			end
		end
		expect(parsing 'change = { ["/A"] = { node = { hiden = true } } }'):toThrow "A design variant node change has no field hiden"
		expect(parsing 'change = { ["/A"] = { clear = { "wen" } } }'):toThrow "A design variant cannot clear node field wen"
		expect(parsing 'change = { ["/A"] = { prop = {} } }'):toThrow "A design variant change has no field prop"
		expect(parsing 'insert = { { into = "/", node = { kind = "Block", name = "B", colour = "red" } } }'):toThrow "An inserted node has no field colour"
		expect(parsing 'insert = { { into = "/", at = 2, node = { kind = "Block", name = "B" } } }'):toThrow "A design variant insertion has no field at"
		expect(parsing "contract = { inputs = 3, outputs = {} }"):toThrow "A design variant contract field inputs is not a table"
		expect(parsing "contract = { inputs = { 3 }, outputs = {} }"):toThrow "A design variant contract input list holds records"
		expect(parsing "contract = { inputs = {} }"):toThrow "A design variant contract has inputs and outputs"
	end)

	it("produces an empty variant for an unchanged design", function()
		local base = hall()
		expect(Design.variants.diff(base, Design.parse(Design.emit(base, library), library))):toEqual {
			schema = "compose-design-variant/1",
		}
	end)

	it("writes a variant as a plain module and reads it back without running it", function()
		local base, edited = hall(), northern()
		local variant = Design.variants.diff(base, edited)
		local code = Design.variants.emit(variant)
		expect(string.sub(code, 1, 19)):toBe "--!strict\n\nreturn {"
		local parsed = Design.variants.parse(code)
		expect(Design.variants.emit(parsed)):toBe(code)
		expect(Design.emit(Design.variants.apply(base, parsed, library), library)):toBe(Design.emit(edited, library))
		expect(#code < #Design.emit(edited, library)):toBe(true)
		expect(function()
			Design.variants.parse '--!strict\n\nreturn { schema = "compose-design-variant/1", rename = {} }\n'
		end):toThrow "A design variant has no field rename"
		expect(function()
			Design.variants.parse "--!strict\n\nreturn { schema = 2 }\n"
		end):toThrow "Unsupported design variant format"
	end)

	it("reads a hand-written insertion without node ids", function()
		local variant = Design.variants.parse [[
return {
	schema = "compose-design-variant/1",
	insert = {
		{ into = "/Roof", node = { kind = "Block", name = "Vane", props = { color = { literal = "tin" } }, children = {} } },
	},
}
]]
		local resolved = Design.variants.apply(hall(), variant, library)
		local roof = resolved.root.children[2]
		expect(roof.children[3].name):toBe "Vane"
		expect(resolved.nextId > assert(tonumber(string.sub(roof.children[3].id, 2)))):toBe(true)
	end)

	it("names the path when a variant no longer fits its base", function()
		local base = hall()
		local function refused(variant: Design.Variant): () -> ()
			return function()
				Design.variants.apply(base, variant, library)
			end
		end
		expect(refused {
			schema = "compose-design-variant/1",
			change = { ["/Roof/Tiles"] = { props = { color = { literal = "red" } } } },
		}):toThrow "A variant changes unknown node /Roof/Tiles"
		expect(refused { schema = "compose-design-variant/1", remove = { "/Cellar" } }):toThrow "A variant removes unknown node /Cellar"
		expect(refused { schema = "compose-design-variant/1", remove = { "/" } }):toThrow "A variant cannot remove the root"
		expect(refused {
			schema = "compose-design-variant/1",
			change = { ["/Roof/Thatch"] = { props = { shine = { literal = 1 } } } },
		}):toThrow "Block has no property shine"
		expect(refused {
			schema = "compose-design-variant/1",
			change = { ["/Roof/Thatch"] = { props = { color = { input = "missing" } } } },
		}):toThrow()
	end)

	it("addresses same-named siblings by occurrence and escapes path characters", function()
		local base = Design.document.new("Posts", library, "Group")
		local first, second, odd
		base, first = block(base, "n1", "Post", "oak")
		base, second = block(base, "n1", "Post", "oak")
		base, odd = block(base, "n1", "a/b#c", "oak")
		local edited = Design.document.change(base, library, second, "color", { literal = "ash" })
		edited = Design.document.change(edited, library, odd, "color", { literal = "elm" })
		local variant = Design.variants.diff(base, edited)
		expect(assert(variant.change)["/Post#2"].props):toEqual { color = { literal = "ash" } }
		expect(assert(variant.change)["/a~1b~2c"].props):toEqual { color = { literal = "elm" } }
		expect(assert(variant.change)["/Post"]):toBe(nil)
		expect(first ~= second):toBe(true)
		expect(Design.emit(Design.variants.apply(base, variant, library), library)):toBe(Design.emit(edited, library))
	end)

	it("keeps unchanged root and row variants out of a variant, and replaces a changed one whole", function()
		local fields: { Design.ItemField } = {
			{ id = "id", type = "string" },
			{ id = "tier", type = "string", options = { "plain", "grand" } },
		}
		local base = Design.document.new("Market", library, "Group")
		base = Design.document.setContract(base, library, {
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
		base, row = Design.document.insert(base, library, "n1", "Group")
		base = Design.document.rename(base, library, row, "Stall")
		base = Design.document.bind(base, library, "n1", { from = "stalls", key = "id" })
		base, post = block(base, row, "Post", "oak")
		local rowId: string = row
		local function grand(gap: number): Design.Document
			local copy = Design.document.copy(base)
			local stall = Design.document.find(copy.root, rowId)
			assert(stall).rowVariant = {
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
			return Design.document.validate(copy, library)
		end
		base = grand(2)
		local reread = Design.parse(Design.emit(base, library), library)
		expect(Design.variants.diff(base, reread)):toEqual { schema = "compose-design-variant/1" }

		local edited = Design.document.change(base, library, post, "color", { literal = "ash" })
		local variant = Design.variants.diff(reread, edited)
		expect(count(variant.change)):toBe(1)
		expect(assert(variant.change)["/Stall/Post"].node):toBe(nil)

		local regrouped = grand(6)
		local replaced = Design.variants.diff(reread, regrouped)
		local stall = assert(replaced.change)["/Stall"]
		expect(assert(assert(stall.node).rowVariant).cases[1].children[2].props.target.node):toBe "/Stall?grand/Pillar"
		local pointed, pointing = Design.document.insert(base, library, rowId, "Flash")
		pointed = Design.document.change(pointed, library, pointing, "target", { node = "n4" })
		local inward = Design.variants.diff(base, pointed)
		expect(inward.expect):toEqual {
			["/"] = "Group",
			["/Stall"] = "Group",
			["/Stall/Post"] = "Block",
			["/Stall?grand/Pillar"] = "Block",
		}
		local aimed = Design.variants.apply(base, inward, library)
		expect(aimed.root.children[1].children[2].props.target.node):toBe "n4"
		local crowded = Design.document.copy(base)
		local crowdedStall = Design.document.find(crowded.root, rowId)
		table.insert(assert(assert(crowdedStall).rowVariant).cases[1].children, 1, {
			id = "n6",
			kind = "Block",
			name = "Pillar",
			props = { color = { literal = "jade" } },
			children = {},
		})
		crowded.nextId = 7
		crowded = Design.document.validate(crowded, library)
		expect(function()
			Design.variants.apply(crowded, inward, library)
		end):toThrow "A variant expects Block at /Stall?grand/Pillar, but the base has Block*2"

		local rebuilt = Design.variants.apply(reread, Design.variants.parse(Design.variants.emit(replaced)), library)
		expect(Design.variants.diff(regrouped, rebuilt)):toEqual { schema = "compose-design-variant/1" }
		local cases = assert(rebuilt.root.children[1].rowVariant).cases
		expect(cases[1].children[2].props.target.node):toBe(cases[1].children[1].id)
	end)

	it("lets a design link edit a variant and store only its difference", function()
		local base = hall()
		local baseSource = Design.emit(base, library)
		local deltaSource = Design.variants.emit(Design.variants.diff(base, northern()))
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
		local store = Design.variants.store(function(): string
			return baseSource
		end, delta, library)
		local opened = Design.parse(store.read(), library)
		expect(Design.variants.diff(northern(), opened)):toEqual { schema = "compose-design-variant/1" }

		local session = Design.session(library, opened)
		local link = Design.link(session, store)
		expect(link.status:peek()):toBe "synchronized"
		local turf = session.document:peek().root.children[2].children[1]
		session.select(turf.id)
		expect(session.change("color", { literal = "moss" })):toBe(true)
		local saved = Design.variants.parse(deltaSource)
		expect(assert(assert(saved.change)["/Roof/Thatch"].props).color):toEqual { literal = "moss" }
		expect(baseSource):toBe(Design.emit(base, library))
		expect(store.read()):toBe(Design.emit(session.document:peek(), library))
		expect(link.status:peek()):toBe "synchronized"

		expect(store.write("stale", store.read())):toBe(false)
		link.dispose()

		local before = store.read()
		baseSource = Design.emit(Design.document.change(base, library, "n3", "color", { literal = "chalk" }), library)
		expect(store.read() ~= before):toBe(true)
		expect(store.read()):toContain '"chalk"'
		expect(Design.variants.parse(deltaSource).expect ~= nil):toBe(true)
	end)

	describe("store writes", function()
		local function open(): (Design.LinkStore, { source: string, accepts: boolean, writes: { { string } } }, string)
			local base = hall()
			local baseSource = Design.emit(base, library)
			local delta = {
				source = Design.variants.emit(Design.variants.diff(base, base)),
				accepts = true,
				writes = {},
			}
			local store = Design.variants.store(function(): string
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
			return store, delta, Design.emit(northern(), library)
		end

		it("stores the difference between the base and the written design", function()
			local store, delta, generated = open()
			local unchanged = delta.source
			expect(store.write(store.read(), generated)):toBe(true)
			local difference = Design.variants.emit(Design.variants.diff(hall(), Design.parse(generated, library)))
			expect(delta.writes):toEqual { { unchanged, difference } }
			expect(store.read()):toBe(generated)
		end)

		it("refuses a write that did not start from the current design", function()
			local store, delta, generated = open()
			local opened = store.read()
			expect(store.write("stale", generated)):toBe(false)
			delta.source = Design.variants.emit(Design.variants.diff(hall(), northern()))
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
		local value = Design.document.new("Stall", library, "Group")
		value = Design.document.setContract(value, library, {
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
		value = Design.document.showWhen(value, library, awning, "style", { "wood", "turf" })
		value, shelf = Design.document.insert(value, library, "n1", "Group")
		value, row = Design.document.insert(value, library, shelf, "Group")
		value = Design.document.bind(value, library, shelf, { from = "stock", key = "id" })
		value, ribbon = block(value, row, "Ribbon", "gold")
		value = Design.document.showWhen(value, library, ribbon, "tier", { "fine", "grand" })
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
		local code = Design.emit(value, library)
		expect(code):toContain 'return props.style == "wood" or props.style == "turf"'
		expect(code):toContain 'return use(current).tier == "fine" or use(current).tier == "grand"'
		local parsed = Design.parse(code, library)
		expect(Design.emit(parsed, library)):toBe(code)
		local shown = Design.document.find(value.root, awning)
		expect(assert(shown).whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[1].whenIs):toEqual { "wood", "turf" }
		expect(parsed.root.children[2].children[1].children[1].whenIs):toEqual { "fine", "grand" }
		local cleared = Design.document.showWhen(value, library, ribbon, nil)
		local always = Design.document.find(cleared.root, ribbon)
		expect(assert(always).whenIs):toBe(nil)
	end)

	it("refuses options outside the enum, every option, and a source that is not an enum", function()
		local value, awning = conditional()
		expect(function()
			Design.document.showWhen(value, library, awning, "style", { "wood", "brick" })
		end):toThrow "Awning is shown for distinct options of style"
		expect(function()
			Design.document.showWhen(value, library, awning, "style", { "stone", "wood", "turf" })
		end):toThrow "Awning is shown for some enum options, not all or none"
		expect(function()
			Design.document.showWhen(value, library, awning, "plain", { "x" })
		end):toThrow "which is not a text enum input or item field"
		expect(function()
			Design.document.showWhen(value, library, awning, "style")
		end):toThrow "which is not a true or false input"
	end)

	it("carries an enum condition through a variant", function()
		local value, awning = conditional()
		local edited = Design.document.showWhen(value, library, awning, "style", { "turf" })
		local variant = Design.variants.diff(value, edited)
		expect(assert(variant.change)["/Awning"].node):toEqual { whenIs = { "turf" } }
		expect(Design.emit(Design.variants.apply(value, variant, library), library)):toBe(Design.emit(edited, library))
		local shownAlways = Design.variants.diff(value, Design.document.showWhen(value, library, awning, nil))
		expect(assert(shownAlways.change)["/Awning"].clear):toEqual { "when", "whenIs" }
	end)
end)

return nil
