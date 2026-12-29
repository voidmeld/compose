--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Compose = require "../../src/core"
local Fixtures = require "./editor-fixtures"
local makeLink = require "./make-link"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local flat = bench.flat
local Doc = Design.document
local devices = DesignEditor.devices
local rootOf, child, literal, textOf = Fixtures.rootOf, Fixtures.child, Fixtures.literal, Fixtures.textOf
local accept, refuse = Fixtures.accept, Fixtures.refuse

type Resolved = Design.Resolved
type Fields = { [string]: Design.Field }

describe("host-neutral design editor", function()
	flat("reports rejected edits and exposes layer, inspector, navigation and export commands", function(w)
		local exported = ""
		local editor, session = w.mount {
			onExport = function(source: string)
				exported = source
			end,
		}
		accept(editor, { action = "Select", ids = { w.first } })
		local rejected = refuse(editor, { action = "Change", field = "missing", value = { literal = 3 } })
		expect({ rejected.problem ~= nil, rejected.next }):toEqual { true, 'execute({ action = "Read" })' }
		accept(editor, { action = "Rename", name = "SampleTitle" })
		accept(editor, { action = "ChangeMany", changes = { width = { literal = 200 }, height = { literal = 40 } } })
		accept(editor, { action = "Hide", id = w.first, hidden = true })
		accept(editor, { action = "Lock", id = w.first, locked = true })
		local node = child(editor, w.first)
		expect({ node.name, node.hidden, node.locked }):toEqual { "SampleTitle", true, true }
		accept(editor, { action = "Shift", step = 1 })
		expect(rootOf(editor).children[2].id):toBe(w.first)
		accept(editor, { action = "Move", id = w.first, destination = "n1", before = 1 })
		expect(editor.execute({ action = "SelectRelative", direction = "next" }).selection):toEqual { w.second }
		local sized = editor.execute { action = "TextSize", size = 17 }
		expect({ sized.textSize, textOf(w, editor, "TextSize") }):toEqual { 17, "Text 17" }
		refuse(editor, { action = "TextSize", size = 100 })
		refuse(editor, { action = "Pan", x = math.huge, y = 0 })
		local result = accept(editor, { action = "Export" })
		expect(result.source):toBe(exported)
		expect(exported):toBe(Design.emit(session.document:peek(), w.library))
		expect(result.files):toEqual {}
		refuse(editor, { action = "Play", sequence = "missing" })
		refuse(editor, { action = "Select", ids = { "missing" } })
		accept(editor, { action = "Replace", document = w.document })
		accept(editor, { action = "Contract", contract = w.document.contract })
	end)

	flat("renders three isolated drafts and commits only the chosen source through its pick callback", function(w)
		local original = Design.emit(w.document, w.library)
		local link = makeLink(original, false)
		local picks = 0
		local variants: { { title: string, source: string } } = {}
		for index = 1, 3 do
			local value = Doc.change(w.document, w.library, "n1", "width", { literal = 300 + index * 60 })
			table.insert(variants, { title = "Variant " .. index, source = Design.emit(value, w.library) })
		end
		local editor = w.mount {
			link = link.store,
			prompt = {
				designPath = "designs/Sample.luau",
				submit = function(request: DesignEditor.PromptRequest): DesignEditor.PromptResult
					expect(request.count):toBe(3)
					return {
						message = "Choose a draft",
						variants = variants,
						pick = function(index: number): string
							picks += 1
							link.announce(variants[index].source)
							return "Source updated"
						end,
					}
				end,
			},
		}
		local function draftsOpen(): boolean
			return assert(editor.execute({ action = "Read" }).prompt).drafts
		end
		local text = "Make variants with different spacing"
		local submitted = w.apply(editor, { action = "Prompt", text = text, count = 3 })
		expect(assert(submitted.prompt).busy):toBe(true)
		local comparison = w.find(editor.root, "DesignDrafts")
		for index = 1, 3 do
			local rendered = w.find(w.find(comparison, "Draft" .. index), w.document.root.name)
			expect(Fixtures.offset(w, rendered, "Size", "X")):toBe(300 + index * 60)
		end
		expect({ link.state.source, link.state.writes, literal(editor, "width") }):toEqual { original, 0, 400 }
		refuse(editor, { action = "ChooseDraft", index = 4 })
		w.apply(editor, { action = "ChooseDraft", index = 2 })
		expect({ picks, literal(editor, "width"), link.state.writes }):toEqual { 1, 420, 0 }
		expect(link.state.source):toBe(variants[2].source)
		refuse(editor, { action = "Prompt", text = "More spacing", count = 4 })
		w.apply(editor, { action = "Prompt", text = "More spacing", count = 3 })
		expect(draftsOpen()):toBe(true)
		w.apply(editor, { action = "DiscardDrafts" })
		expect({ draftsOpen(), picks }):toEqual { false, 1 }
	end)

	flat("snapshots the selected node and frame before a deferred prompt submission", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local requests: { DesignEditor.PromptRequest } = {}
		local themes: { DesignEditor.PromptRequest } = {}
		local function record(list: { DesignEditor.PromptRequest }, status: string)
			return function(request: DesignEditor.PromptRequest): string
				table.insert(list, request)
				return status
			end
		end
		local editor, session = w.mount {
			devices = devices.all,
			frame = function(): DesignEditor.FrameContext
				return {
					token = function(): Design.Literal
						return 400
					end,
				}
			end,
			prompt = {
				designPath = "designs/Sample.luau",
				submit = record(requests, "Source updated"),
				theme = record(themes, "Theme saved"),
			},
		}
		local function send(text: string)
			w.find(editor.root, "PromptRequest").Text = text
			w.click(editor.root, "SendPrompt")
		end
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		editor.canvas.select "tv"
		send "Give this node more breathing room"
		session.change("width", { literal = 240 })
		editor.canvas.select "phone-portrait"
		w.settle()
		expect(#requests):toBe(1)
		local request = requests[1]
		expect({ request.designPath, request.frame.id }):toEqual { "designs/Sample.luau", "tv" }
		expect({ request.nodePath[#request.nodePath].id, request.props.width.token }):toEqual { "n1", "frame.width" }
		expect(request.tokens):toEqual { "frame.width" }
		expect(Design.parse(request.source, w.library).root.props.width.token):toBe "frame.width"
		expect(textOf(w, editor, "PromptStatus")):toBe "Source updated"
		w.click(editor.root, "PromptScope")
		send "Warm the shared accent colour"
		w.settle()
		expect({ #requests, #themes, themes[1].frame.id }):toEqual { 1, 1, "phone-portrait" }
		expect(textOf(w, editor, "PromptStatus")):toBe "Theme saved"
	end)

	flat("keeps prompt failures generic and rejects an empty request without invoking the adapter", function(w)
		local calls = 0
		local editor = w.mount {
			prompt = {
				designPath = "designs/Sample.luau",
				submit = function(): string
					calls += 1
					error "private adapter diagnostic"
				end,
			},
		}
		w.tap(editor.root, "SendPrompt")
		expect(calls):toBe(0)
		w.find(editor.root, "PromptRequest").Text = "Make it taller"
		w.tap(editor.root, "SendPrompt")
		expect({ calls, textOf(w, editor, "PromptStatus") }):toEqual { 1, "Prompt failed; source preserved" }
	end)

	flat("opens a kit with its native live tokens, token choices and preview slots", function(w)
		local tint = Compose.cell(w.values.Color3.new(0.2, 0.4, 0.6))
		local fields: Fields = { tint = { type = "value", tokens = true }, content = { type = "content" } }
		local surfaceKind = Fixtures.kind("UI.Surface", fields, function(props, _children, name)
			local color, content = props.tint, props.content
			local slot = if content then content.slot else nil
			return w.runtime.create "Frame" {
				Name = name,
				BackgroundColor3 = if color then color.value else nil,
				if slot then slot() else nil,
			}
		end)
		local library = Fixtures.extend(w, { Surface = surfaceKind })
		local design = Fixtures.draft(library, "Preview", "Surface")
		design.contract { { id = "content", kind = "value", type = "slot" } }
		design.set("n1", { tint = { token = "surface" }, content = { input = "content" } })
		design.rename("n1", "TokenSurface")
		local kit = DesignEditor.kit("Cards", function(): DesignEditor.Workspace
			return {
				runtime = w.runtime,
				environment = w.environment,
				library = library,
				root = "Surface",
				tokens = { "surface" },
				resolveToken = function(name: string): Resolved
					expect(name):toBe "surface"
					return { value = tint }
				end,
				slots = {
					content = function(): unknown
						return w.runtime.constructors.TextLabel "PreviewSlot" { Text = "Slot" }
					end,
				},
			}
		end)
		local link = makeLink(Design.emit(design.doc, library))
		local editor = kit.edit(w.screen, "Preview", link.store)
		w.settle()
		local surface = w.find(w.screen, "TokenSurface")
		expect(w.find(surface, "PreviewSlot")):toBeOk()
		expect(w.read(surface, "BackgroundColor3")):toBe(tint:peek())
		w.set(tint, w.values.Color3.new(0.6, 0.4, 0.2))
		expect(w.read(surface, "BackgroundColor3")):toBe(tint:peek())
		editor.dispose()
		expect(link.state.stops):toBe(1)
	end)

	flat("opens a kit workspace on an empty linked module, seeds it and releases it", function(w)
		local released = 0
		local link = makeLink ""
		local kit = DesignEditor.kit("Test", function(): DesignEditor.Workspace
			return {
				runtime = w.runtime,
				environment = w.environment,
				library = w.library,
				root = w.document.root.kind,
				devices = { devices.custom("Phone", { X = 390, Y = 844 }) },
				dispose = function()
					released += 1
				end,
			}
		end)
		local editor = kit.edit(w.screen, "Seeded", link.store)
		w.settle()
		expect(link.state.source):toContain "local _design"
		expect(link.state.source):toContain '"Seeded"'
		expect(w.find(w.screen, "ArtboardSize").Text):toBe "390 × 844"
		editor.dispose()
		expect(released):toBe(1)
	end)

	flat("runs toolbar and keyboard actions and exports the current source", function(w)
		local exported = ""
		local editor, session = w.mount {
			onExport = function(source: string)
				exported = source
			end,
		}
		session.select(w.first)
		w.tap(editor.root, "Duplicate")
		expect(#rootOf(editor).children):toBe(3)
		Fixtures.shortcut(w, editor, "Undo")
		w.settle()
		expect(#rootOf(editor).children):toBe(2)
		w.click(editor.root, "Export")
		expect(exported):toBe(Design.emit(session.document:peek(), w.library))
	end)

	flat("keeps the source-link status bar synchronized and imports external changes", function(w)
		local source = Design.emit(w.document, w.library)
		local link = makeLink(source)
		local editor, session = w.open { link = link.store }
		local sync = w.find(editor.root, "Sync")
		expect(w.read(sync, "Text")):toBe "● Source synced"
		w.change(session, { width = 360 })
		expect(Design.parse(link.state.source, w.library).root.props.width.literal):toBe(360)
		link.announce "return 1"
		w.settle()
		expect(w.read(sync, "Text")):toBe "○ Custom source · Import"
		link.state.source = source
		w.fire(sync, "Activated")
		w.settle()
		expect(w.read(sync, "Text")):toBe "● Source synced"
		editor.dispose()
		editor.dispose()
		expect(link.state.stops):toBe(1)
	end)
end)

return nil
