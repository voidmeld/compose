--!strict

local Support = require "../support"
local Fixture = require "./design-support"
local Toy = require "./toy-support"
local Design = require "../../src/design"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local built, kind, peek = Fixture.built, Fixture.kind, Fixture.peek
local library, toyWith, sample = Toy.library, Toy.toyWith, Toy.sample

describe("Compose Design views as code", function()
	local function viewLibrary(kinds: { [string]: Design.Kind }?): Design.Library
		local toy = toyWith(kinds or {})
		toy.show, toy.keyed = "Toy.show", "Toy.keyed"
		return toy
	end
	local function view(): Fixture.Draft
		local draft = Fixture.draft("ChooseGame", viewLibrary(), "Stack", {
			Toy.required("name", "string"),
			Fixture.listInput("games", Toy.rowFields, nil, { Toy.ada, Toy.bo }),
			{ id = "offered", kind = "readable", type = "boolean", preview = false },
		}, { { id = "onPick", args = { "string" } } })
		draft.state { { id = "expanded", type = "boolean", initial = true } }
		draft.nameInput("n1", "name")
		local games = draft.add("n1", "Stack")
		local row = draft.add(games, "Label")
		draft.bind(games, "games", "id")
		draft.set(row, { text = { item = "name" } })
		draft.show(draft.add("n1", "Label"), "offered")
		draft.add("n1", "Stack", { Visible = { state = "expanded" } })
		return draft
	end
	it("emits a props-only view with typed contract, state and conditional rows", function()
		local draft = view()
		local parsed, code = draft.emits({
			"local function ChooseGame(props: Types.ChooseGameProps): Instance",
			"local UI = Toy.controls()",
			"UI.Stack(props.name) ",
			"local state = { expanded = Toy.cell(true) }",
			"from = props.games,\n",
			"Toy.show(props.offered, function()\n",
			"Visible = state.expanded",
		}, {
			name = "ChooseGame",
			controls = "local UI = Toy.controls()",
			propsType = "Types.ChooseGameProps",
			prelude = { 'local Types = require("Types")' },
		})
		expect(string.find(code, "export type Props", 1, true)):toBe(nil)
		expect({ parsed.root.name, parsed.root.nameInput }):toEqual { draft.doc.root.name, "name" }
		local shown = "Toy.show(function() return props.offered == true end,"
		local callback = string.gsub(code, "Toy.show%(props.offered,", shown)
		expect(Design.parse(callback, draft.library)):toEqual(parsed)
		expect(assert(parsed.root.children[1].bind).from):toBe "games"
		expect({ parsed.root.children[2].when, parsed.state and parsed.state[1].id }):toEqual { "offered", "expanded" }
	end)
	it("types required inputs, list rows and output arguments in the emitted props", function()
		view().emits {
			"\tname: string,",
			"export type GamesItem = { id: string, name: string }\n",
			"games: Toy.Readable<{ GamesItem }>?",
			"onPick: ((string) -> ())?",
		}
	end)
	it("renders bound rows, conditional nodes, state and input names", function()
		local root = view().render { inputs = { name = "Picker", offered = false } }
		expect({ root.name, #root.children, #root.children[1].children }):toEqual { "Picker", 2, 2 }
		expect(peek(root.children[2].props.Visible)):toBe(true)
	end)
	it("writes Roblox datatype literals as constructors and reads them back", function()
		local toy = viewLibrary {
			Box = kind("Box", {
				Size = { type = "datatype", datatype = "UDim2" },
				AutomaticSize = { type = "datatype", datatype = "Enum.AutomaticSize" },
				TextColor3 = { type = "color", datatype = "Color3" },
			}),
		}
		local draft = Fixture.draft("Sized", toy, "Stack")
		local box = draft.add("n1", "Box", {
			Size = { literal = { 1, 0, 0, 48 } },
			AutomaticSize = { literal = "Y" },
			TextColor3 = { literal = "#986325" },
		})
		draft.emits {
			"Size = UDim2.new(1, 0, 0, 48)",
			"AutomaticSize = Enum.AutomaticSize.Y",
			'TextColor3 = Color3.fromHex "986325"',
		}
		draft.refuse(nil, box, "Size", { literal = { 1, 0 } })
	end)
	it("names row functions, mixes rows with static children and keeps the header used", function()
		local draft = view()
		draft.bind("n2", "games", "id", "n3")
		draft.add("n2", "Label", { text = { literal = "Archived" } })
		local parsed = draft.emits({
			"local _design = ",
			"export type GamesItem = { id: string, name: string }\n",
			"local function LabelRow(current: Toy.Readable<GamesItem>)",
			"key = function(row: GamesItem): string\n",
			"render = LabelRow,",
			'UI.Label "Label" {',
		}, { name = "ChooseGame", rowFunctions = true })
		expect(#parsed.root.children[1].children):toBe(2)
		expect(#draft.render({ inputs = { name = "Picker" } }).children[1].children):toBe(3)
	end)
	it("preserves dynamic row names through inline and named source round trips", function()
		for _, templated in { false, true } do
			local draft = if templated then sample() else view()
			local row = if templated then "n4" else "n3"
			draft.rename(row, "Letter Row!")
			draft.nameFrom(row, "id")
			for _, rowFunctions in { false, true } do
				local _, parsed = draft.source { rowFunctions = rowFunctions }
				local node = parsed.root.children[if templated then 2 else 1].children[1]
				expect({ node.name, node.nameField }):toEqual { "Letter Row!", "id" }
			end
		end
	end)
	it("keeps fallback names for optional inputs", function()
		local draft = view()
		local contract = Doc.copy(draft.doc).contract
		contract.inputs[1].required = nil
		draft.contract(contract.inputs, contract.outputs)
		draft.emits { 'UI.Stack(props.name or "Stack") ' }
	end)
	it("binds outputs inside literal records and accepts declared extra literal kinds", function()
		local toy = viewLibrary {
			Menu = kind("Menu", {
				items = { type = "value", also = { "table" } },
				gap = { type = "choice", options = { "s", "m" }, also = { "number" } },
			}),
		}
		local draft = Fixture.draft("Report", toy, "Stack", {}, { { id = "onReport", args = {} } })
		local items: Design.Literal = { { label = "Report", onSelect = { ["$output"] = "onReport" } } }
		local menu = draft.add("n1", "Menu", { items = { literal = items }, gap = { literal = 12 } })
		draft.emits { "onSelect = function(...)\n", "gap = 12" }
		draft.render { outputs = { onReport = function() end } }
		expect(type(built[1].props.items.value)):toBe "table"
		draft.refuse(nil, menu, "items", { literal = { { ["$output"] = "onMissing" } } })
		draft.refuse(nil, menu, "gap", { literal = true })
	end)
	it("types table literals, creates controls per call and calls cells without parentheses", function()
		local options: Design.Field = { type = "value", also = { "table" }, luauType = "{ Toy.Option<string> }" }
		local draft = Fixture.draft("Settings", viewLibrary { Picker = kind("Picker", { options = options }) }, "Stack")
		local choices: Design.Literal = { { value = "Medium", label = "Standard" } }
		local picker = draft.add("n1", "Picker", { options = { literal = choices } }, "Difficulty")
		draft.state { { id = "detent", type = "string", initial = "hug" } }
		draft.set("n1", { gap = { literal = 4 } })
		draft.set(picker, { options = { literal = choices } })
		local emitted: Design.EmitOptions =
			{ name = "Settings", controls = "local UI = Toy.controls()", localControls = true }
		draft.emits({
			"local function Settings(props: Props): Instance\n\tlocal UI = Toy.controls()\n",
			'local difficultyOptions: { Toy.Option<string> } = { { label = "Standard", value = "Medium" } }',
			"options = difficultyOptions,",
		}, emitted)
		draft.add("n1", "Label", { text = { state = "detent" } })
		expect(Design.emit(draft.doc, draft.library, emitted)):toContain 'local state = { detent = Toy.cell "hug" }'
	end)
	it("keeps static children beside a template row", function()
		local draft = sample()
		draft.bind("n3", "rows", "id", "n4")
		draft.add("n3", "Label", { text = { literal = "No rows yet" } })
		local parsed = draft.emits { 'text = "No rows yet"' }
		expect(#parsed.root.children[2].children):toBe(2)
		draft.render { token = Toy.fixedToken }
		expect(#Fixture.find("List").children):toBe(1)
	end)
	it("follows a node chosen by name through state", function()
		local draft = Fixture.draft("Lucky", viewLibrary(), "Stack")
		draft.state { { id = "source", type = "string", initial = "Stage" } }
		local stage = draft.add("n1", "Label", nil, "Stage")
		local rewards = draft.add("n1", "Label", nil, "Rewards")
		local flash = draft.add("n1", "Flash", { target = { nodeFrom = "source", nodes = { stage, rewards } } })
		draft.emits {
			"local named: { [string]: Toy.Readable<Instance?> } = { Rewards = refs.n3, Stage = refs.n2 }",
			"local chosen = named[use(state.source)]",
		}
		local root = draft.render()
		expect(root.children[1].name):toBe "Stage"
		expect(assert(root.children[3].props.target.node):peek()):toBe(root.children[1])
		draft.refuse(nil, flash, "target", { nodeFrom = "missing", nodes = { stage } })
	end)
	it("refuses conditions, names and state the contract cannot back", function()
		local draft = view()
		Support.invalidCall("which is not a true or false input", draft.show, "n4", "name")
		Support.invalidCall("which is not a text value", draft.nameInput, "n1", "games")
		draft.refuse(nil, "n2", "gap", { state = "missing" })
		Support.invalidCall("cannot repeat children", Doc.showWhen, draft.doc, library, "n4", "offered")
	end)
end)

return nil
