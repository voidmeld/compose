--!strict

local Compose = require "../../src/core"
local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Fixture = require "./design-support"
local Support = require "./editor-support"
local Test = require "../harness"
local VerifyRoblox = require "@verify/src/roblox"

local Doc, expect = Design.document, Test.expect

type World = Support.World
type Editor = DesignEditor.Editor
export type Literals = { [string]: Design.Literal }
export type Props = Fixture.Values
type Build = (props: { [string]: Design.Resolved }, children: { unknown }, name: string) -> unknown
type SceneView = { read world: unknown, read camera: unknown, read viewport: unknown }
local BODY_SLOT: Design.Input = { id = "body", kind = "value", type = "slot", required = true }
local NAME_INPUT: Design.Input = { id = "name", kind = "value", type = "string", required = true }

local function current(editor: Editor)
	local frame = editor.canvas.current()
	return assert(frame.stage or frame.scene)
end

local function sceneOf(editor: Editor)
	return assert(editor.canvas.current().scene)
end

local function rootOf(editor: Editor): Design.Node
	return editor.session.document:peek().root
end

local function child(editor: Editor, id: string): Design.Node
	return assert((Doc.find(rootOf(editor), id)))
end

local function bench(define: typeof(Test.it), spaces: { string }, geometry: boolean?)
	return function(name: string, body: (World, string) -> ())
		define(name, function()
			for _, space in spaces do
				local w = Support.world(space, geometry)
				body(w, space)
				Support.finish(w)
			end
		end)
	end
end

return {
	FIRST_TWO = { DesignEditor.devices.all[1], DesignEditor.devices.all[2] },
	BODY_SLOT = BODY_SLOT,
	NAME_INPUT = NAME_INPUT,
	bench = function(define: typeof(Test.it))
		return {
			flat = bench(define, { "2d" }),
			fixed = bench(define, { "2d" }, true),
			solid = bench(define, { "3d" }),
			both = bench(define, { "2d", "3d" }),
		}
	end,
	extend = function(w: World, kinds: { [string]: Design.Kind }): Design.Library
		return Design.extend(w.library, { kinds = kinds })
	end,
	shortcut = function(w: World, editor: Editor, name: string)
		w.click(w.find(editor.root, "ComposeDesignShortcuts"), name, "Pressed")
	end,
	textOf = function(w: World, editor: Editor, name: string): unknown
		return w.find(editor.root, name).Text
	end,
	pickCenter = function(w: World, editor: Editor): string?
		local scene = sceneOf(editor)
		local x, y = w.center(scene.viewport)
		return scene.pick { X = x, Y = y }
	end,
	draft = function(library: Design.Library, base: string | Design.Document, root: string?): Fixture.Draft
		return Fixture.edit(if type(base) == "string" then Doc.new(base, library, root or "Stack") else base, library)
	end,
	authored = function(literals: Literals, props: Props?): Props
		local values = if props then table.clone(props) else {}
		for key, value in literals do
			values[key] = { literal = value }
		end
		return values
	end,
	rootOf = rootOf,
	child = child,
	literal = function(editor: Editor, key: string, id: string?): Design.Literal?
		return child(editor, id or "n1").props[key].literal
	end,
	stageOf = function(editor: Editor)
		return assert(editor.canvas.current().stage)
	end,
	sceneOf = sceneOf,
	built = function(editor: Editor, id: string): VerifyRoblox.Instance
		return Support.instance(current(editor).nodes[id])
	end,
	accept = function(editor: Editor, command: DesignEditor.Command): DesignEditor.Result
		local result = editor.execute(command)
		expect(result.ok):toBe(true)
		return result
	end,
	refuse = function(editor: Editor, command: DesignEditor.Command): DesignEditor.Result
		local result = editor.execute(command)
		expect(result.ok):toBe(false)
		return result
	end,
	roundTrip = function(document: Design.Document, library: Design.Library): string
		return (Fixture.roundTrip(document, library))
	end,
	changeAll = function(session: Design.Session, literals: Literals)
		for key, value in literals do
			session.change(key, { literal = value })
		end
	end,
	insertOn = function(session: Design.Session, parent: string, kind: string): string
		session.select(parent)
		expect(session.insert(kind)):toBe(true)
		return assert(session.selected:peek())
	end,
	kind = function(call: string, fields: { [string]: Design.Field }, build: Build): Design.Kind
		return { fields = fields, children = "none", call = call, build = build }
	end,
	rowsKind = function(w: World, size: unknown?): Design.Kind
		return {
			fields = {},
			children = "template",
			call = "UI.Rows",
			source = "from",
			key = "key",
			template = "render",
			build = function(props: { [string]: Design.Resolved }, _children: { unknown }, name: string): unknown
				local key, render = assert(props.from.key), assert(props.render.template)
				return w.runtime.create "Frame" {
					Name = name,
					Size = size,
					Compose.keyed {
						from = assert(props.from.rows),
						key = function(row: Design.Row): Design.Literal
							return assert(row[key])
						end,
						render = function(row: Compose.ReadOnlyValue<Design.Row>): Compose.Node
							return Support.node(render(row))
						end,
					},
				}
			end,
		}
	end,
	preview = function(
		name: string,
		choices: { string },
		select: (string) -> (),
		initial: string?
	): DesignEditor.Preview
		return { name = name, choices = choices, select = select, initial = initial }
	end,
	mountDesign = function(
		w: World,
		document: Design.Document,
		library: Design.Library,
		context: Design.RenderContext?
	): (() -> (), Compose.Node)
		return w.runtime.mount(function(): Compose.Node
			return Support.node(Design.render(document, library, context))
		end, w.screen)
	end,
	projectTip = function(w: World, scene: SceneView): (number, number)
		local position = w.read(w.read(w.find(scene.world, "TipX"), "CFrame"), "Position")
		local projected = w.environment.invoke(w.read(scene.camera, "CFrame"), "PointToObjectSpace", position)
		local at, size = w.rect(scene.viewport)
		local tanY = math.tan(math.rad(w.number(scene.camera, "FieldOfView")) / 2)
		local tanX = tanY * size.X / size.Y
		local z = -w.number(projected, "Z")
		return at.X + (w.number(projected, "X") / z / tanX + 1) * size.X / 2,
			at.Y + (1 - w.number(projected, "Y") / z / tanY) * size.Y / 2
	end,
	positionX = function(w: World, node: unknown): number
		return w.number(w.read(w.read(node, "CFrame"), "Position"), "X")
	end,
	offset = function(w: World, node: unknown, property: string, axis: string): number
		return w.number(w.read(w.read(node, property), axis), "Offset")
	end,
	setupMesh = function(w: World, onLoad: (() -> ())?, onApply: ((VerifyRoblox.Instance) -> ())?)
		local asked: { string } = {}
		local mesh = { applied = 0, asked = asked }
		w.env.fake("MeshPart.ApplyMesh", function(object: unknown)
			mesh.applied += 1
			if onApply then
				onApply(Support.instance(object))
			end
		end)
		w.environment.values.mesh = function(uri: string): unknown
			table.insert(asked, uri)
			if onLoad then
				onLoad()
			end
			return w.env.createInstance "MeshPart"
		end
		return mesh
	end,
	expectProps = function(node: VerifyRoblox.Instance, expected: { [string]: unknown })
		for key, value in expected do
			local actual = node[key]
			expect(if type(value) == "string" then tostring(actual) else actual):toEqual(value)
		end
	end,
	near = function(actual: { number }, expected: { number }, tolerance: number)
		expect(#actual):toBe(#expected)
		for index, value in expected do
			expect(actual[index]):toBeCloseTo(value, tolerance)
		end
	end,
}
