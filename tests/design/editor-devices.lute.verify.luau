--!strict

local Design = require "../../src/design"
local DesignEditor = require "../../design-editor"
local Compose = require "../../src/core"
local Support = require "./editor-support"
local Fixtures = require "./editor-fixtures"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local bench = Fixtures.bench(it)
local flat, fixed, solid = bench.flat, bench.fixed, bench.solid
local Doc = Design.document
local devices = DesignEditor.devices
local textOf = Fixtures.textOf
local accept, refuse, near = Fixtures.accept, Fixtures.refuse, Fixtures.near

type World = Support.World
type Resolved = Design.Resolved

local function unscaledSize(w: World, frame: DesignEditor.Frame, id: string): { number }
	local stage = assert(frame.stage)
	local size, zoom = w.point(stage.nodes[id], "AbsoluteSize"), stage.zoom:peek()
	return { size.X / zoom, size.Y / zoom }
end

local function liveWidth(read: (DesignEditor.Device, Compose.Use) -> number)
	return function(device: DesignEditor.Device): DesignEditor.FrameContext
		return {
			resolveToken = function(): Resolved
				return {
					readable = Compose.formula(function(use: Compose.Use): Design.Literal
						return read(device, use)
					end),
				}
			end,
		}
	end
end

describe("host-neutral design editor", function()
	fixed("exposes the active UI stage and mounted root through public create across device selections", function(w)
		local editor = w.mount { devices = Fixtures.FIRST_TWO }
		local function active()
			local stage = assert(editor.stage)
			expect(stage):toBe(editor.canvas.current().stage)
			expect(w.read(stage.nodes[w.document.root.id], "Parent")):toBe(stage.surface)
			return stage
		end
		local first = active()
		expect(editor.scene):toBeNil()
		editor.canvas.select(Fixtures.FIRST_TWO[2].id)
		expect(active() == first):toBe(false)
		editor.canvas.showAll(true)
		w.begin(first.overlay, 0, 0)
		expect(editor.stage):toBe(first)
		expect(editor.scene):toBeNil()
		expect(editor.execute({ action = "Read" }).device):toBe(Fixtures.FIRST_TWO[1].id)
	end)

	solid("exposes the 3D scene and mounted root through public create without a scene target", function(w)
		local editor, session = w.mount { unsized = true }
		local scene = assert(editor.scene)
		expect(scene):toBe(editor.canvas.current().scene)
		expect(editor.stage):toBeNil()
		expect(w.read(scene.nodes[w.document.root.id], "Parent")):toBe(scene.world)
		expect(w.read(scene.world, "Parent")):toBe(scene.viewport)
		expect(w.read(scene.viewport, "CurrentCamera")):toBe(scene.camera)
		w.settle()
		expect(session.problem:peek()):toBeNil()
		accept(editor, { action = "Camera", preset = "fit" })
		expect(Fixtures.pickCenter(w, editor)):toBe(w.first)
	end)

	fixed("keeps actual size per device through switches, grid layout and command-driven fits", function(w)
		local editor = w.open { devices = { devices.all[1], devices.all[5] } }
		local first = editor.canvas.current()
		w.apply(editor, { action = "ActualSize", enabled = true })
		expect({ first.scale:peek(), textOf(w, editor, "ActualSize") }):toEqual { 1, "Fit size" }
		w.apply(editor, { action = "Device", id = "monitor" })
		expect(editor.execute({ action = "Read" }).actualSize):toBe(false)
		w.apply(editor, { action = "Device", id = "phone-portrait" })
		expect({ first.scale:peek(), editor.execute({ action = "Read" }).actualSize }):toEqual { 1, true }
		w.apply(editor, { action = "AllDevices", enabled = true })
		expect({ first.scale:peek(), textOf(w, editor, "AllDevices") }):toEqual { 1, "Single device" }
		expect(w.apply(editor, { action = "Fit" }).actualSize):toBe(false)
		expect(first.scale:peek() < 1):toBe(true)
		refuse(editor, { action = "Zoom", scale = math.nan })
		expect(first.scale:peek() == first.scale:peek()):toBe(true)
	end)

	fixed("edits a shared theme value and updates every open device frame", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local spacing = Compose.cell(24)
		local editor, session = w.mount {
			devices = devices.all,
			frame = liveWidth(function(device, use)
				return device.size.X - use(spacing) * 2
			end),
			theme = {
				fields = {
					{
						id = "spacing.gutter",
						label = "Gutter",
						kind = "spacing",
						maximum = 128,
						read = function(use: Compose.Use): number
							return use(spacing)
						end,
					},
				},
				write = function(id: string, value: DesignEditor.ThemeValue): boolean
					expect(id):toBe "spacing.gutter"
					assert(type(value) == "number")
					spacing:set(value)
					return true
				end,
			},
		}
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		w.showAll(editor, true)
		w.click(editor.root, "Theme")
		local panel = w.find(editor.root, "DesignTheme")
		expect(panel.Visible):toBe(true)
		local input = w.find(w.find(panel, "spacing.gutter"), "TokenValue")
		local function enter(text: string)
			input.Text = text
			w.fire(input, "FocusLost", false)
			w.settle()
			expect(spacing:peek()):toBe(48)
		end
		enter "48"
		for _, frame in editor.canvas.frames() do
			expect(unscaledSize(w, frame, "n1")[1]):toBeCloseTo(frame.device.size.X - 96, 0.01)
		end
		enter "999"
		accept(editor, { action = "ThemeValue", id = "spacing.gutter", value = 64 })
		expect(spacing:peek()):toBe(64)
		refuse(editor, { action = "ThemeValue", id = "spacing.gutter", value = 200 })
		refuse(editor, { action = "ThemeValue", id = "missing", value = 1 })
		expect(spacing:peek()):toBe(64)
	end)

	flat("matches captured device facts through Verify's simulated Studio device service", function(w)
		w.devices()
		local workspace, invoke, Enum = w.service "Workspace", w.environment.invoke, w.values.Enum
		local camera = workspace:FindFirstChildOfClass "Camera" or w.env.createInstance "Camera"
		camera.Parent = workspace
		local profiles = table.clone(devices.all)
		table.insert(profiles, devices.get "generic_handheld_720")
		local simulator, gui = w.service "StudioDeviceSimulatorService", w.service "GuiService"
		w.rebase()
		local preferred: { [string]: string } = { touch = "Touch", mouse = "KeyboardAndMouse" }
		for _, device in profiles do
			if device.verifyId == nil then
				continue
			end
			invoke(simulator, "SetDeviceAsync", device.verifyId)
			if device.orientation then
				invoke(simulator, "SetOrientationAsync", Enum.ScreenOrientation[device.orientation])
			end
			expect(w.point(camera, "ViewportSize")):toEqual(device.size)
			local first, last = invoke(gui, "GetGuiInset")
			expect(device.guiInset):toEqual {
				left = w.number(first, "X"),
				top = w.number(first, "Y"),
				right = w.number(last, "X"),
				bottom = w.number(last, "Y"),
			}
			for _, mode in { "None", "CoreUISafeInsets", "DeviceSafeInsets" } do
				local actual = invoke(gui, "GetInsetArea", Enum.ScreenInsets[mode])
				local low, high = w.point(actual, "Min"), w.point(actual, "Max")
				expect(devices.area(device, mode)):toEqual {
					x = low.X + device.guiInset.left,
					y = low.Y + device.guiInset.top,
					width = high.X - low.X,
					height = high.Y - low.Y,
				}
			end
			local expected = preferred[device.inputMode] or "Gamepad"
			expect(tostring(w.read(w.input, "PreferredInput"))):toBe("Enum.PreferredInput." .. expected)
		end
	end)

	fixed("keeps live token resolution and selection shared while laying out every device independently", function(w)
		w.library.kinds.Stack.fields.width.tokens = true
		local factor = Compose.cell(1)
		local function safeWidth(device: DesignEditor.Device): number
			return device.size.X - device.safeArea.left - device.safeArea.right
		end
		local editor, session = w.mount {
			devices = devices.all,
			frame = liveWidth(function(device, use)
				return safeWidth(device) * use(factor)
			end),
		}
		session.select "n1"
		expect(session.change("width", { token = "frame.width" })):toBe(true)
		expect(session.insert "Frame"):toBe(true)
		local detail = assert(session.selected:peek())
		expect(session.change("width", { literal = 3 })):toBe(true)
		expect(session.change("height", { literal = 16 })):toBe(true)
		session.select "n1"
		w.showAll(editor, true)
		expect(#editor.canvas.frames()):toBe(#devices.all)
		for _, multiplier in { 1, 0.5 } do
			w.set(factor, multiplier)
			for _, frame in editor.canvas.frames() do
				near(unscaledSize(w, frame, detail), { 3, 16 }, 0.01)
				local width = math.floor(safeWidth(frame.device) * multiplier)
				expect(unscaledSize(w, frame, "n1")[1]):toBeCloseTo(width, 0.01)
				expect(w.read(w.find(assert(frame.stage).overlay, "DesignSelected"), "Visible")):toBe(true)
			end
		end
		editor.canvas.select "tv"
		w.showAll(editor, false)
		for _, frame in editor.canvas.frames() do
			expect(w.read(frame.root, "Visible")):toBe(frame.device.id == "tv")
		end
		expect(textOf(w, editor, "Device")):toBe(devices.get("tv").name)
		w.tap(editor.root, "Device")
		expect(editor.canvas.current().device.id):toBe "vr"
	end)

	for _, class in { "ScreenGui", "BillboardGui" } do
		fixed("projects " .. class .. " layout into every named device frame", function(w)
			local surface = Fixtures.kind("UI.Surface", {}, function(_props, children, name)
				local props: Compose.Props = { Name = name, Enabled = true }
				if class == "BillboardGui" then
					props.Size = w.values.UDim2.new(0, 300, 0, 120)
				else
					props.ScreenInsets = w.values.Enum.ScreenInsets.CoreUISafeInsets
				end
				for index, item in children do
					props[index] = Support.node(item)
				end
				return w.runtime.constructors[class](props)
			end)
			surface.children = "list"
			local library = Fixtures.extend(w, { Surface = surface })
			local document = Doc.new("Surface", library, "Surface")
			local editor = w.mount { library = library, document = document, devices = devices.all }
			w.showAll(editor, true)
			for _, frame in editor.canvas.frames() do
				local area = devices.area(frame.device, "CoreUISafeInsets")
				local expected = if class == "ScreenGui" then { area.width, area.height } else { 300, 120 }
				near(unscaledSize(w, frame, "n1"), expected, 0.01)
			end
		end)
	end

	solid("keeps one full-size 3D scene when all devices is requested", function(w)
		local editor = w.mount { devices = devices.all }
		w.showAll(editor, true)
		editor.canvas.fit()
		expect(#editor.canvas.frames()):toBe(1)
		local viewport = Fixtures.sceneOf(editor).viewport
		expect(w.point(viewport, "AbsoluteSize")):toEqual(w.point(editor.canvas.root, "AbsoluteSize"))
		expect(Fixtures.pickCenter(w, editor)):toBe(w.first)
	end)

	solid("renders into a borrowed world and restores its camera without destroying foreign content", function(w)
		w.devices()
		local world = w.service "Workspace"
		local camera = Support.instance(assert(world.CurrentCamera))
		local before = { camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType }
		local foreign = w.env.createInstance "Folder"
		foreign.Parent = world
		w.rebase()
		local editor = w.open {
			scene = { world = world, camera = camera },
			identity = { commit = "fixture", path = "Scene.luau" },
		}
		local scene = Fixtures.sceneOf(editor)
		expect(w.read(scene.world, "Parent")):toBe(world)
		local changed = accept(editor, { action = "Camera", preset = "approach-20" })
		expect({ changed.commit, assert(changed.camera).preset }):toEqual { "fixture", "approach-20" }
		expect(textOf(w, editor, "Camera")):toBe "Camera · Approach at 20 studs"
		local eye = assert(editor.execute({ action = "Camera", preset = "eye-height" }).camera)
		local frame, extent = w.environment.invoke(scene.nodes.n1, "GetBoundingBox")
		local floor = w.number(w.read(frame, "Position"), "Y") - w.number(extent, "Y") / 2
		expect(eye.focus.Y):toBeCloseTo(floor + 5.5, 0.001)
		expect(eye.pitch):toBe(0)
		local close = assert(editor.execute({ action = "Camera", preset = "close-up" }).camera)
		local top = assert(editor.execute({ action = "Camera", preset = "top-down" }).camera)
		expect(top.pitch):toBeCloseTo(-90, 0.001)
		expect(close.distance < top.distance):toBe(true)
		local orbit = editor.execute { action = "Orbit", yaw = 60, pitch = -20 }
		expect(assert(orbit.camera).yaw):toBeCloseTo(60, 0.001)
		refuse(editor, { action = "Orbit", yaw = math.nan, pitch = 0 })
		editor.execute { action = "Fit" }
		expect(Fixtures.pickCenter(w, editor)):toBe(w.first)
		editor.dispose()
		expect({ camera.CFrame, camera.Focus, camera.FieldOfView, camera.CameraType }):toEqual(before)
		expect(foreign.Parent):toBe(world)
		expect(Support.instance(scene.world).Parent):toBe(nil)
	end)

	flat("switches devices and previews from the toolbar and folds advanced fields", function(w)
		local chosen: { string } = {}
		local editor = w.open {
			devices = { devices.custom("Phone", { X = 390, Y = 844 }), devices.custom("Tablet", { X = 820, Y = 1180 }) },
			previews = {
				Fixtures.preview("Theme", { "Light", "Dark" }, function(choice)
					table.insert(chosen, choice)
				end),
			},
		}
		local device = w.find(editor.root, "Device")
		expect(device.Text):toBe "Phone"
		w.tap(editor.root, "Device")
		local artboard = w.find(editor.canvas.current().root, "ArtboardSize")
		expect({ device.Text, artboard.Text }):toEqual { "Tablet", "820 × 1180" }
		w.tap(editor.root, "Theme")
		expect(chosen):toEqual { "Light", "Dark" }
	end)
end)

return nil
