--!strict

local Fixture = require "./design-support"
local Toy = require "./toy-support"
local makeLink = require "./make-link"
local Design = require "../../src/design"
local Core = require "../../src/core"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Doc = Design.document
local built, kind = Fixture.built, Fixture.kind
local library, toyWith, sample = Toy.library, Toy.toyWith, Toy.sample
local rootOf, childIds = Toy.rootOf, Toy.childIds

local function withSession(draft: Fixture.Draft, body: (Design.Session) -> ())
	Core.withRootOwner(function()
		body(Design.session(draft.library, draft.doc))
	end)
end

local function sessionIt(name: string, start: () -> Fixture.Draft, body: (Design.Session) -> ())
	it(name, function()
		withSession(start(), body)
	end)
end

describe("Compose Design documents", function()
	sessionIt("edits through a session that tracks selection, problems and history", sample, function(session)
		session.select "n2"
		expect(session.insert "Label"):toBe(true)
		local inserted = session.selected:peek()
		local _, parent = Doc.find(rootOf(session), inserted)
		expect({ assert(parent).id, session.change("text", { input = "missing" }) }):toEqual { "n1", false }
		expect({ session.problem:peek() ~= nil, session.remove() }):toEqual { true, true }
		expect({ session.selected:peek(), session.canUndo:peek(), session.undo() }):toEqual { "n1", true, true }
		expect(Doc.find(rootOf(session), inserted) ~= nil):toBe(true)
		session.select "n3"
		session.selectRelative "child"
		expect(session.selected:peek()):toBe "n4"
		session.selectRelative "parent"
		session.selectRelative "next"
		expect(session.selected:peek()):toBe "n5"
	end)
	sessionIt("applies several property changes as one undo step", sample, function(session)
		session.select "n1"
		local initial = rootOf(session)
		expect(session.changeMany { gap = { literal = 12 }, Visible = { literal = false } }):toBe(true)
		local props = rootOf(session).props
		expect({ props.gap.literal, props.Visible.literal }):toEqual { 12, false }
		expect({ session.undo(), rootOf(session) == initial }):toEqual { true, true }
		expect({ session.changeMany { missing = { literal = 1 } }, rootOf(session) == initial }):toEqual { false, true }
	end)
end)

describe("Compose Design insert placement", function()
	it("inserts beside a leaf and after the selected control", function()
		local stack = table.clone(library.kinds.Stack)
		local toy = toyWith { Stack = stack }
		withSession(Fixture.draft("Leaves", toy, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			session.select "n1"
			expect(session.insert "Label"):toBe(true)
			local last = session.selected:peek()
			session.select(inner)
			stack.leaf = true
			expect(session.insert "Button"):toBe(true)
			stack.leaf = nil
			local children = rootOf(session).children
			expect({ #children, children[1].id, children[2].kind, children[3].id }):toEqual { 3, inner, "Button", last }
			expect(#children[1].children):toBe(0)
			session.select(children[2].id)
			expect(session.insert "Label"):toBe(true)
			children = rootOf(session).children
			expect({ #children, children[3].kind }):toEqual { 4, "Label" }
		end)
	end)
end)

describe("Compose Design clipboard and reorder", function()
	it("copies a subtree, pastes it after a control or into a container, and shifts nodes among siblings", function()
		withSession(Fixture.draft("Clip", library, "Stack"), function(session)
			expect(session.insert "Stack"):toBe(true)
			local inner = session.selected:peek()
			expect(session.insert "Label"):toBe(true)
			session.select(inner)
			expect(session.copy()):toBe(true)
			session.select "n1"
			expect(session.paste()):toBe(true)
			local children = rootOf(session).children
			local twin = children[2]
			expect({ #children, twin.kind, #twin.children, twin.id ~= inner }):toEqual { 2, "Stack", 1, true }
			expect(twin.children[1].id ~= children[1].children[1].id):toBe(true)
			expect(session.selected:peek()):toBe(twin.id)
			expect({ session.shift(-1), rootOf(session).children[1].id }):toEqual { true, twin.id }
			expect(session.shift(-1)):toBe(false)
			session.select(rootOf(session).children[1].children[1].id)
			expect({ session.copy(), session.paste(), #rootOf(session).children[1].children }):toEqual { true, true, 2 }
			session.select "n1"
			expect(session.copy()):toBe(false)
		end)
	end)
end)

describe("Compose Design source link", function()
	it("imports linked source and writes visual edits back", function()
		withSession(Fixture.draft("Empty", library, "Stack"), function(session)
			local code = Design.emit(sample().doc, library)
			local file = makeLink(code)
			local link = Design.link(session, file.store)
			expect({ link.status:peek(), session.document:peek().name }):toEqual { "synchronized", "Scores" }
			expect(file.state.source):toBe(code)
			session.select "n1"
			expect({ session.change("gap", { literal = 12 }), file.state.source ~= code }):toEqual { true, true }
			expect(Design.parse(file.state.source, library).root.props.gap.literal):toBe(12)
			link.dispose()
		end)
	end)
	sessionIt("follows source edits and refuses to overwrite a changed file", sample, function(session)
		local draft = sample()
		local file = makeLink(Design.emit(draft.doc, library))
		local link = Design.link(session, file.store)
		draft.rename("n1", "Board")
		file.announce(Design.emit(draft.doc, library))
		expect(rootOf(session).name):toBe "Board"
		local external = file.state.source .. "\n"
		file.state.source = external
		session.select "n1"
		session.change("gap", { literal = 3 })
		expect({ link.status:peek(), file.state.source }):toEqual { "conflict", external }
		expect({ session.problem:peek() ~= nil, link.import() }):toEqual { true, true }
		expect(link.status:peek()):toBe "synchronized"
		link.dispose()
	end)
	sessionIt("keeps custom source untouched", sample, function(session)
		local file = makeLink "return 1"
		local link = Design.link(session, file.store)
		session.select "n1"
		session.change("gap", { literal = 5 })
		expect({ link.status:peek(), file.state.source }):toEqual { "custom", "return 1" }
		link.dispose()
	end)
end)

describe("Compose Design selection sets", function()
	local function siblings(): Fixture.Draft
		local draft = Fixture.draft("Selection", library, "Stack")
		for _ = 1, 4 do
			draft.add("n1", "Label")
		end
		return draft
	end
	local function shows(session: Design.Session, doc: Design.Document): boolean
		return session.document:peek() == doc
	end
	local function undone(session: Design.Session, before: Design.Document, selection: { string })
		expect({ session.undo(), shows(session, before) }):toEqual { true, true }
		expect(session.selection:peek()):toEqual(selection)
	end
	sessionIt("toggles, ranges and clears an ordered selection without adding history", siblings, function(session)
		local function selected(...: string)
			expect(session.selection:peek()):toEqual { ... }
		end
		session.select "n2"
		session.select("n4", "toggle")
		selected("n2", "n4")
		session.select("n2", "toggle")
		selected "n4"
		session.select "n2"
		session.select("n5", "range")
		selected("n2", "n3", "n4", "n5")
		session.select("n3", "range")
		selected("n2", "n3")
		session.selectMany { "n5", "missing", "n2", "n2" }
		selected("n2", "n5")
		session.selectMany {}
		selected()
		expect({ session.selected:peek(), session.canUndo:peek() }):toEqual { "", false }
	end)
	it("changes every selected node atomically and restores the selection through undo and redo", function()
		withSession(siblings(), function(session)
			session.selectMany { "n2", "n4" }
			local before = session.document:peek()
			expect(session.change("text", { literal = "Together" })):toBe(true)
			local after = session.document:peek()
			local texts: { Design.Literal? } = {}
			for index = 1, 3 do
				texts[index] = after.root.children[index].props.text.literal
			end
			expect(texts):toEqual { "Together", "Label", "Together" }
			undone(session, before, { "n2", "n4" })
			expect(session.canUndo:peek()):toBe(false)
			expect({ session.redo(), shows(session, after) }):toEqual { true, true }
			session.selectMany { "n2", "n1" }
			expect(session.change("text", { literal = "Refused" })):toBe(false)
			expect(session.document:peek()):toBe(after)
		end)
	end)
	sessionIt("duplicates, copies, pastes and deletes forests in one step per command", siblings, function(session)
		local function count(): number
			return #rootOf(session).children
		end
		session.selectMany { "n2", "n4" }
		local before = session.document:peek()
		expect({ session.duplicate(), count() }):toEqual { true, 6 }
		expect(session.selection:peek()):toEqual { "n6", "n7" }
		undone(session, before, { "n2", "n4" })
		expect({ session.redo(), session.copy() }):toEqual { true, true }
		session.select "n1"
		local copied = session.document:peek()
		expect({ session.paste(), count(), #session.selection:peek() }):toEqual { true, 8, 2 }
		expect({ session.undo(), shows(session, copied), session.redo() }):toEqual { true, true, true }
		local pasted = session.document:peek()
		expect({ session.remove(), count() }):toEqual { true, 6 }
		expect({ session.undo(), shows(session, pasted) }):toEqual { true, true }
		expect({ #session.selection:peek(), session.redo(), count() }):toEqual { 2, true, 6 }
	end)
	sessionIt("moves and reorders selected siblings in document order with atomic refusals", siblings, function(session)
		local function ids(): string
			return table.concat(childIds(rootOf(session)), " ")
		end
		session.selectMany { "n4", "n3" }
		local before = session.document:peek()
		expect({ session.shift(-1), ids() }):toEqual { true, "n3 n4 n2 n5" }
		local moved = session.document:peek()
		expect({ session.undo(), shows(session, before), session.redo() }):toEqual { true, true, true }
		expect({ session.shift(-1), shows(session, moved) }):toEqual { false, true }
		expect({ session.move("n3", "n1", 3), ids() }):toEqual { true, "n2 n5 n3 n4" }
		expect({ session.undo(), shows(session, moved), session.redo() }):toEqual { true, true, true }
		expect({ session.move("n3", "n4"), rootOf(session).children[3].id }):toEqual { false, "n3" }
	end)
	sessionIt("wraps noncontiguous siblings at the first position and unwraps in order", siblings, function(session)
		session.selectMany { "n4", "n2" }
		local before = session.document:peek()
		expect(session.wrap()):toBe(true)
		local wrapped = session.document:peek()
		local container = wrapped.root.children[1]
		expect(container.kind):toBe "Stack"
		expect(childIds(container)):toEqual { "n2", "n4" }
		expect(wrapped.root.children[2].id):toBe "n3"
		expect(session.selection:peek()):toEqual { container.id }
		undone(session, before, { "n2", "n4" })
		expect({ session.redo(), session.unwrap() }):toEqual { true, true }
		expect(session.selection:peek()):toEqual { "n2", "n4" }
		expect(rootOf(session).children[2].id):toBe "n4"
		expect({ session.undo(), shows(session, wrapped), session.redo() }):toEqual { true, true, true }
		Fixture.roundTrip(session.document:peek(), library)
	end)
	it("normalizes overlapping selections and refuses invalid wrap and unwrap without history", function()
		local draft = siblings()
		local container = draft.add("n1", "Stack")
		local child = draft.add(container, "Label")
		withSession(draft, function(session)
			session.selectMany { container, child }
			expect({ session.copy(), session.remove(), session.undo() }):toEqual { true, true, true }
			expect(shows(session, draft.doc)):toBe(true)
			session.selectMany { "n2", child }
			expect({ session.wrap(), shows(session, draft.doc), session.canUndo:peek() }):toEqual { false, true, false }
			session.select "n2"
			expect(session.unwrap()):toBe(false)
			session.select "n1"
			expect({ session.wrap(), session.unwrap(), shows(session, draft.doc) }):toEqual { false, false, true }
		end)
	end)
	it("remaps references across a copied selection and keeps failed group edits out of history", function()
		local draft = siblings()
		local target = draft.add("n1", "Flash", { target = { node = "n2" } })
		withSession(draft, function(session)
			local function remapped()
				local selection = session.selection:peek()
				expect(Fixture.nodeAt(rootOf(session), selection[2]).props.target.node):toBe(selection[1])
			end
			session.selectMany { "n2", target }
			expect(session.duplicate()):toBe(true)
			remapped()
			expect({ session.undo(), shows(session, draft.doc), session.copy() }):toEqual { true, true, true }
			session.select "n1"
			expect(session.paste()):toBe(true)
			remapped()
			expect(session.undo()):toBe(true)
			session.selectMany { "n2", target }
			expect({ session.remove(), session.undo(), shows(session, draft.doc) }):toEqual { true, true, true }
			session.select "n2"
			expect({ session.remove(), shows(session, draft.doc), session.canUndo:peek() }):toEqual { false, true, false }
		end)
	end)
	it("keeps hidden and locked flags in the header across edits, history and source round trips", function()
		withSession(siblings(), function(session)
			local before = session.document:peek()
			expect(session.hide("n3", true)):toBe(true)
			local hidden = session.document:peek()
			expect({ session.lock("n3", true), session.undo() }):toEqual { true, true }
			expect({ shows(session, hidden), session.redo() }):toEqual { true, true }
			session.select "n3"
			expect(session.rename "HiddenLabel"):toBe(true)
			local _, parsed = Fixture.roundTrip(session.document:peek(), library)
			local node = parsed.root.children[2]
			expect({ node.hidden, node.locked }):toEqual { true, true }
			expect({ node.name, node.props.text.literal }):toEqual { "HiddenLabel", "Label" }
			Fixture.render(parsed, library)
			expect(#built):toBe(5)
			local function exclude(candidate: Design.Node): boolean
				return candidate.hidden == true
			end
			Fixture.render(parsed, library, { exclude = exclude })
			expect({ #built, session.undo(), session.undo(), session.undo() }):toEqual { 4, true, true, true }
			expect(session.document:peek()):toBe(before)
		end)
	end)
	it("attaches editor flags to their content fields when source orders templates differently", function()
		local pair = kind("Pair", { left = Toy.CONTENT, right = Toy.CONTENT }, "list")
		local extended = Design.extend(library, { kinds = { Pair = pair } })
		local draft = Fixture.draft("Slots", extended, "Pair")
		local right = draft.content("n1", "right", "Label")
		local left = draft.content("n1", "left", "Label")
		draft.rename(right, "Right")
		draft.rename(left, "Left")
		withSession(draft, function(session)
			expect({ session.hide(right, true), session.lock(left, true) }):toEqual { true, true }
			local _, parsed = Fixture.roundTrip(session.document:peek(), extended)
			for _, node in parsed.root.children do
				expect(node.hidden == true):toBe(node.name == "Right")
				expect(node.locked == true):toBe(node.name == "Left")
			end
		end)
	end)
end)

return nil
