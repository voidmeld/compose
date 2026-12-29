--!strict

local Support = require "../support"
local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Design = require "../../src/design"
local Editor = require "../../design-editor"
local Emulator = require "../../test-scene/roblox"
local Test = require "../harness"
local VerifyRoblox = require "@verify/src/roblox"
local Lute = require "@verify/src/lute"

local Doc, expect = Design.document, Test.expect
local snapshot = Lute.fixture.load()
local values = VerifyRoblox.reflectionSnapshot.library(snapshot)

export type MountOptions = {
	library: Design.Library?,
	document: Design.Document?,
	unsized: boolean?,
	scene: Editor.SceneTarget?,
	identity: { commit: string, path: string }?,
	link: Design.LinkStore?,
	onExport: ((string) -> ())?,
	onClose: (() -> ())?,
	devices: { Editor.Device }?,
	previews: { Editor.Preview }?,
	backdrop: (() -> unknown)?,
	frame: ((Editor.Device, Compose.ReadOnlyValue<number>) -> Editor.FrameContext)?,
	prompt: Editor.PromptOptions?,
	theme: Editor.ThemeStore?,
	bindings: { [string]: Design.Resolved }?,
	outputs: { [string]: (args: { Design.Literal }) -> () }?,
	renderPreview: Editor.RenderPreview?,
	slotSamples: { [string]: Editor.SlotSample }?,
	capture: ((name: string, frame: Editor.Frame) -> { string })?,
	tokens: { string }?,
	token: ((name: string) -> Design.Literal)?,
}
type TextParameters = {
	Text: string,
	Size: number,
	Width: number,
	Font: { Family: string, Weight: unknown, Style: unknown },
	RichText: boolean?,
}

local function instance(node: unknown): VerifyRoblox.Instance
	return VerifyRoblox.assertInstance(node)
end

local MODIFIERS: { [string]: { string } } = {
	Shift = { "LeftShift", "RightShift" },
	Ctrl = { "LeftControl", "RightControl" },
	Meta = { "LeftMeta", "RightMeta", "LeftSuper", "RightSuper" },
	Alt = { "LeftAlt", "RightAlt" },
}

local function setLiterals(
	document: Design.Document,
	library: Design.Library,
	id: string,
	literals: { [string]: Design.Literal }
): Design.Document
	for key, value in literals do
		document = Doc.change(document, library, id, key, { literal = value })
	end
	return document
end

local function world(space: string?, geometry: boolean?)
	Compose.__resetForTests()
	ComposeRoblox.__resetForTests()
	local roots: { VerifyRoblox.Instance } = {}
	local styled: ((VerifyRoblox.Instance, string) -> unknown)? = nil
	local bridge = Lute.fixture.bridge(snapshot, {
		handlerErrors = "raise",
		ui = if geometry
			then false
			else {
				measureBounds = function(parameters: TextParameters): unknown
					local width = (utf8.len(parameters.Text) or 0) * parameters.Size * 0.6
					return values.Vector2.new(width, parameters.Size * 1.2)
				end,
			},
		layout = {
			read = function(object: VerifyRoblox.Instance, property: string): unknown
				if property == "TextTruncate" then
					return values.Enum.TextTruncate.None
				end
				if geometry then
					if
						property == "AutomaticSize"
						and (object:IsA "TextLabel" or object:IsA "TextButton" or object:IsA "TextBox")
					then
						return values.Enum.AutomaticSize.None
					end
					return object[property]
				end
				return assert(styled)(object, property)
			end,
			roots = function(): { VerifyRoblox.Instance }
				return roots
			end,
			viewport = function()
				return { X = 1400, Y = 900 }
			end,
		},
	})
	styled = if bridge.ui then bridge.ui.styled else nil
	local env = bridge.environment
	local emulator = Emulator.create(env, bridge.engine)
	local runtime: Compose.Runtime = Compose.createRuntime(emulator.adapter)
	local place = bridge.placeEngine()
	local input = place.service "UserInputService"
	local down: { [unknown]: boolean } = {}
	env.fake("UserInputService.IsKeyDown", function(_object: VerifyRoblox.Instance, key: unknown): boolean
		return down[key] == true
	end)
	local function modifierDown(modifier: unknown): boolean
		local keys: { string } = MODIFIERS[string.match(tostring(modifier), "%.(%w+)$") or ""] or {}
		for _, key in keys do
			if down[values.Enum.KeyCode[key]] == true then
				return true
			end
		end
		return false
	end
	env.fake("InputObject.IsModifierKeyDown", function(_object: VerifyRoblox.Instance, modifier: unknown): boolean
		return modifierDown(modifier)
	end)
	local environment: Editor.Environment = ComposeRoblox.designEnvironment {
		service = place.service,
		values = {
			vector2 = values.Vector2.new,
			vector3 = values.Vector3.new,
			udim = values.UDim.new,
			udim2 = values.UDim2.new,
			color = values.Color3.new,
			font = function(family: string, weight: string): unknown
				return values.Font.new(family, values.Enum.FontWeight[weight])
			end,
			enum = function(name: string, item: string): unknown
				return values.Enum[name][item]
			end,
			cframe = function(components: { number }): unknown
				return values.CFrame.new(table.unpack(components))
			end,
			raycastParams = function(include: boolean, nodes: { unknown }): unknown
				local params = values.RaycastParams.new()
				params.FilterType = values.Enum.RaycastFilterType[if include then "Include" else "Exclude"]
				params.FilterDescendantsInstances = nodes
				return params
			end,
		},
	}
	local sequences: Editor.Sequences = {
		numberRange = values.NumberRange.new,
		numberSequence = function(points: { { number } }): unknown
			local keypoints = {}
			for _, point in points do
				table.insert(keypoints, values.NumberSequenceKeypoint.new(point[1], point[2]))
			end
			return values.NumberSequence.new(keypoints)
		end,
		colorSequence = function(points: { { number } }): unknown
			local keypoints = {}
			for _, point in points do
				table.insert(
					keypoints,
					values.ColorSequenceKeypoint.new(point[1], values.Color3.new(point[2], point[3], point[4]))
				)
			end
			return values.ColorSequence.new(keypoints)
		end,
	}
	local screen = env.createInstance "ScreenGui"
	table.insert(roots, screen)
	screen.Parent = env.root
	local library = if space == "3d"
		then Editor.roblox3DLibrary(runtime, environment, sequences)
		else Editor.robloxLibrary(runtime, environment)
	local document = Doc.new("Headless", library, if space == "3d" then "Model" else "Stack")
	local first, second
	if space == "3d" then
		document, first = Doc.insert(document, library, "n1", "Part")
		document = setLiterals(document, library, first, { size = { 6, 6, 6 }, position = { 0, 3, 0 } })
		second = first
	else
		document = setLiterals(document, library, "n1", { fillWidth = false, width = 400, height = 240 })
		document, first = Doc.insert(document, library, "n1", "Text")
		document, second = Doc.insert(document, library, "n1", "Button")
		for _, id in { first, second } do
			document = setLiterals(document, library, id, { width = 120, height = 36 })
		end
	end
	local baseline = { objects = env.liveObjects(), connections = env.liveConnections() }
	local active: Editor.Editor? = nil
	local function mount(options: MountOptions?): (Editor.Editor, Design.Session)
		local chosen: MountOptions = options or {}
		local editor = Editor.create(chosen.library or library, chosen.document or document, screen, {
			runtime = runtime,
			environment = environment,
			stageSize = if chosen.unsized then nil else { X = 480, Y = 320 },
			scene = chosen.scene,
			identity = chosen.identity,
			link = chosen.link,
			onExport = chosen.onExport,
			onClose = chosen.onClose,
			devices = chosen.devices,
			previews = chosen.previews,
			backdrop = chosen.backdrop,
			frame = chosen.frame,
			prompt = chosen.prompt,
			theme = chosen.theme,
			bindings = chosen.bindings,
			outputs = chosen.outputs,
			renderPreview = chosen.renderPreview,
			slotSamples = chosen.slotSamples,
			capture = chosen.capture,
			tokens = chosen.tokens,
			token = chosen.token,
		})
		active = editor
		return editor, editor.session
	end
	local function settle()
		runtime:settle()
		assert(bridge.layout).step()
		env.step(1 / 60)
		runtime:settle()
		assert(bridge.layout).step()
	end
	local function read(node: unknown, key: string): unknown
		return assert(runtime.host.observation).readProperty(Support.node(node), key)
	end
	local function number(node: unknown, key: string): number
		local value = read(node, key)
		assert(type(value) == "number")
		return value
	end
	local function point(node: unknown, property: string): Editor.Point
		local value = read(node, property)
		return { X = number(value, "X"), Y = number(value, "Y") }
	end
	local function find(node: unknown, name: string): VerifyRoblox.Instance
		local found = instance(node):FindFirstChild(name, true)
		assert(found, name)
		return found
	end
	local function fire(node: unknown, event: string, ...: unknown)
		env.fire(instance(node), event, ...)
	end
	local function pointer(kind: string, x: number, y: number, z: number?)
		return {
			UserInputType = values.Enum.UserInputType[kind],
			Position = values.Vector3.new(x, y, z or 0),
			IsModifierKeyDown = function(_self: unknown, modifier: unknown): boolean
				return modifierDown(modifier)
			end,
		}
	end
	local function click(container: unknown, name: string, event: string?)
		fire(find(container, name), event or "Activated")
	end
	local function rect(node: unknown): (Editor.Point, Editor.Point)
		return point(node, "AbsolutePosition"), point(node, "AbsoluteSize")
	end
	local function box(container: unknown, name: string): VerifyRoblox.Instance
		return assert(find(container, name):FindFirstChildWhichIsA("TextBox", true))
	end
	local function begin(target: unknown, x: number, y: number, button: string?)
		fire(target, "InputBegan", pointer(button or "MouseButton1", x, y))
	end
	local function move(x: number, y: number)
		fire(input, "InputChanged", pointer("MouseMovement", x, y))
	end
	local function release(x: number, y: number, button: string?)
		fire(input, "InputEnded", pointer(button or "MouseButton1", x, y))
	end
	return {
		runtime = runtime,
		emulator = emulator,
		env = env,
		screen = screen,
		input = input,
		service = place.service,
		devices = function()
			VerifyRoblox.createPlaceRuntime(place, { root = place.game, scripts = {}, sources = {} }, {
				aliases = {},
				cache = VerifyRoblox.createPlaceCache(Lute.fixture.host),
				host = Lute.fixture.host,
				methodDoubles = { "GuiService", "StudioDeviceSimulatorService" },
				client = { name = "Editor", userId = 1, viewport = { x = 1400, y = 900 } },
			})
		end,
		down = down,
		values = values,
		environment = environment,
		document = document,
		library = library,
		first = first,
		second = second,
		mount = mount,
		open = function(options: MountOptions?): (Editor.Editor, Design.Session)
			local editor, session = mount(options)
			settle()
			return editor, session
		end,
		dispose = function()
			if active then
				active.dispose()
			end
		end,
		settle = settle,
		apply = function(editor: Editor.Editor, command: Editor.Command): Editor.Result
			local result = editor.execute(command)
			expect(result.ok):toBe(true)
			settle()
			return result
		end,
		set = function<T>(cell: Compose.Value<T>, value: T)
			cell:set(value)
			settle()
		end,
		undo = function(session: Design.Session)
			expect(session.undo()):toBe(true)
			settle()
		end,
		change = function(session: Design.Session, literals: { [string]: Design.Literal })
			for key, value in literals do
				session.change(key, { literal = value })
			end
			settle()
		end,
		select = function(session: Design.Session, id: string)
			session.select(id)
			settle()
		end,
		showAll = function(editor: Editor.Editor, all: boolean)
			editor.canvas.showAll(all)
			settle()
		end,
		zoomTo = function(stage: { read zoomTo: (scale: number, around: Editor.Point?) -> () }, zoom: number)
			stage.zoomTo(zoom)
			settle()
		end,
		read = read,
		number = number,
		point = point,
		find = find,
		fire = fire,
		click = click,
		tap = function(container: unknown, name: string)
			click(container, name)
			settle()
		end,
		rect = rect,
		center = function(node: unknown): (number, number)
			local at, size = rect(node)
			return at.X + size.X / 2, at.Y + size.Y / 2
		end,
		box = box,
		edit = function(container: unknown, name: string, text: string, ...: boolean)
			local target = box(container, name)
			target.Text = text
			fire(target, "FocusLost", ...)
			settle()
		end,
		hold = function(key: string, body: () -> ())
			down[values.Enum.KeyCode[key]] = true
			body()
			down[values.Enum.KeyCode[key]] = nil
		end,
		begin = begin,
		move = move,
		release = release,
		drop = function(x: number, y: number)
			release(x, y)
			settle()
		end,
		drag = function(target: unknown, x: number, y: number, toX: number?, toY: number?, button: string?)
			begin(target, x, y, button)
			if toX and toY then
				move(toX, toY)
			end
			release(toX or x, toY or y, button)
		end,
		baseline = baseline,
		rebase = function()
			baseline.objects, baseline.connections = env.liveObjects(), env.liveConnections()
		end,
		close = function()
			runtime:dispose()
			bridge.close()
			env.root:Destroy()
			place.game:Destroy()
		end,
	}
end

export type World = typeof(world())

local function expectClean(w: World)
	expect(w.env.liveObjects()):toBe(w.baseline.objects)
	expect(w.env.liveConnections()):toBe(w.baseline.connections)
end

return {
	world = world,
	instance = instance,
	node = Support.node,
	setLiterals = setLiterals,
	expectClean = expectClean,
	finish = function(w: World)
		w.dispose()
		expectClean(w)
		w.settle()
		expectClean(w)
		w.close()
	end,
}
