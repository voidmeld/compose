--!strict

local UI = require "./ui"

local Compose = require "../src/core"
local Design = require "../src/design"
local Camera = require "./stage3d-camera"
local Canvas = require "./canvas"
local Commands = require "./editor-commands"
local Devices = require "./devices"
local Inspector = require "./inspector"
local Layers = require "./layers"
local LibraryPanel = require "./library-panel"
local Prompt = require "./prompt"
local Shell = require "./editor-shell"
local ThemePanel = require "./theme-panel"
local Types = require "./editor-types"

local FIXED_CONTROLS = {
	"OpenDesign",
	"Device",
	"AllDevices",
	"ActualSize",
	"Camera",
	"Undo",
	"Redo",
	"Duplicate",
	"Delete",
	"TextSize",
	"Close",
}

local CAMERA_NAMES: { [string]: string } = {
	fit = "Fit",
	["eye-height"] = "Player eye height",
	["approach-20"] = "Approach at 20 studs",
	["close-up"] = "Close-up",
	["top-down"] = "Top-down",
	orbit = "Orbit",
	custom = "Custom",
}

return function(
	ui: UI.UI,
	open: Types.Open,
	library: Design.Library,
	initial: Design.Document,
	parent: Compose.Node,
	options: Types.Options
): Types.Editor
	local Chrome = require "./chrome"(ui)
	local set, color = Chrome.set, Chrome.color
	local udim2, enum = ui.values.udim2, ui.values.enum

	local function divider(order: number): Compose.Node
		return set(Chrome.frame("Divider", color.raised), { Size = udim2(0, 1, 0, 20), LayoutOrder = order })
	end

	local SYNC: { [Design.LinkStatus]: { text: string, color: unknown } } = {
		synchronized = { text = "● Source synced", color = ui.rgb(80, 200, 120) },
		conflict = { text = "▲ Source changed · Import", color = color.danger },
		custom = { text = "○ Custom source · Import", color = color.tertiary },
	}
	for name in options.slotSamples or {} do
		local input = Design.document.input(initial, name)
		assert(input and input.type == "slot", "Unknown slot sample: " .. name .. "; declare a slot input")
	end
	local previews: { Types.Preview } = options.previews or {}
	local named: { [string]: Types.Preview } = {}
	local controls: { [string]: boolean } = {
		Theme = options.theme ~= nil,
		Export = options.onExport ~= nil,
		Capture = options.capture ~= nil,
	}
	for _, name in FIXED_CONTROLS do
		controls[name] = true
	end
	for _, preview in previews do
		assert(preview.name ~= "" and not named[preview.name], "Preview names must be nonempty and unique")
		assert(not controls[preview.name], "Preview name conflicts with an editor control: " .. preview.name)
		named[preview.name] = preview
		assert(#preview.choices > 0, "Preview requires choices")
		local choices: { [string]: boolean } = {}
		for _, choice in preview.choices do
			assert(choice ~= "" and not choices[choice], "Preview choices must be nonempty and unique")
			choices[choice] = true
		end
		assert(choices[preview.initial or preview.choices[1]], "Unknown initial Preview choice")
	end
	local previewValues: { [string]: string } = {}
	local previewButtons: { [string]: Compose.Node } = {}
	for _, preview in previews do
		local choice = preview.initial or preview.choices[1]
		preview.select(choice)
		previewValues[preview.name] = choice
	end
	local remembered = ui.call(parent, "GetAttribute", "ComposeDesignTextSize")
	local textSize = if type(remembered) == "number" and remembered == remembered
		then math.clamp(remembered, 15, 19)
		else 15
	ui.setTextSize(textSize)
	local session = Design.session(library, initial)
	local transparent3D = options.scene ~= nil and library.space == "3d"
	local shell = Shell(ui, parent, transparent3D)
	local root, leftTools, rightTools = shell.root, shell.leftTools, shell.rightTools
	local devices = if library.space == "3d"
		then { Devices.custom("Scene", options.stageSize or { X = 1280, Y = 720 }) }
		else options.devices or if options.stageSize
			then { Devices.custom("Canvas", options.stageSize) }
			else Devices.all
	local view = Canvas(ui, session, shell.center, devices, options)
	local context = ui.new "InputContext"
	local nested: Types.Editor? = nil
	local nestedFrame: Compose.Node? = nil
	local nestedConnections = Chrome.connections()
	local function closeDesign()
		ui.set(context, "Enabled", true)
		if nested then
			nested.dispose()
			nested = nil
		end
		nestedConnections.clear()
		if nestedFrame then
			ui.destroy(nestedFrame)
			nestedFrame = nil
		end
	end
	local function openDesign()
		local node = Design.document.find(session.document:peek().root, session.selected:peek())
		local imported = assert(assert(library.kinds[assert(node).kind]).design, "Select an imported Design")
		local save = assert(imported.save, "This imported Design is read-only")
		local document = Design.parse(imported.source:peek(), imported.library)
		closeDesign()
		local frame = set(Chrome.frame("NestedDesign", color.canvas), {
			Size = udim2(1, 0, 1, 0),
			Active = true,
			ZIndex = 40,
			Parent = root,
		})
		nestedFrame = frame
		local button = Chrome.button("BackToAssembly", "Back to " .. session.document:peek().name)
		Chrome.place(button, frame, udim2(1, 0, 0, 32))
		nestedConnections.on(button, "Activated", closeDesign)
		local body = Chrome.frame("NestedEditor", color.canvas)
		Chrome.place(body, frame, udim2(1, 0, 1, -32), udim2(0, 0, 0, 32))
		local store: Design.LinkStore = {
			read = function(): string
				return imported.source:peek()
			end,
			write = save,
			watch = function(changed: () -> ()): () -> ()
				local last = imported.source:peek()
				return Compose.createRootOwner(function()
					Compose.watch(function(use: Compose.Use)
						local code = use(imported.source)
						if code ~= last then
							last = code
							changed()
						end
					end)
				end, ui.runtime.reactor).dispose
			end,
		}
		local nestedOptions: Types.Options = {
			runtime = ui.runtime,
			link = store,
			token = options.token,
			resolveToken = options.resolveToken,
			tokens = options.tokens,
			stageSize = options.stageSize or { X = 1280, Y = 720 },
		}
		local ok, result = pcall(open, imported.library, document, body, nestedOptions)
		if not ok then
			closeDesign()
			error(result, 0)
		end
		nested = result
		ui.set(context, "Enabled", false)
	end
	local function currentNested(): Types.Editor?
		return nested
	end
	local layers = Layers(ui, session, shell.layers)
	local prompt: Prompt.Prompt? = nil
	if options.prompt then
		local function renderDraft(source: string, device: Devices.Profile, host: Compose.Node): () -> ()
			return Compose.withOwner(ui.owner, function(): () -> ()
				local draft = Design.session(library, Design.parse(source, library))
				draft.selectMany {}
				return Canvas(ui, draft, host, { device }, options, true).dispose
			end)
		end
		prompt = Prompt.create(ui, session, view, shell.center, options.prompt, renderDraft)
	end
	local libraryPanel = LibraryPanel(ui, session, shell.library)
	local theme = if options.theme then ThemePanel.create(ui, shell.library, options.theme) else nil
	local function choosePreview(name: string, choice: string)
		local preview = assert(named[name], "Unknown Preview; Read lists available previews")
		assert(table.find(preview.choices, choice), "Unknown choice for " .. name .. "; Read returns current previews")
		preview.select(choice)
		previewValues[name] = choice
		ui.set(previewButtons[name], "Text", choice)
	end
	local host: Commands.Host = {
		settings = options,
		view = view,
		devices = devices,
		previews = previews,
		previewValues = previewValues,
		choosePreview = choosePreview,
		openDesign = openDesign,
		closeDesign = closeDesign,
		nested = currentNested,
		prompt = prompt,
		theme = theme,
		libraryPanel = libraryPanel,
		parent = parent,
		textSize = textSize,
	}
	local commands = Commands(ui, session, host)
	local execute = commands.execute
	local inspector = Inspector(ui, session, shell.inspector, {
		tokens = options.tokens,
		play = function(sequence: string)
			execute { action = "Play", sequence = sequence }
		end,
		measure = function(id: string, key: string): number?
			local flat = view.current().stage
			local instance: Compose.Node? = if flat then flat.nodes[id] else nil
			if instance == nil then
				return nil
			end
			local extent, scale = ui.xy(instance, "AbsoluteSize"), view.zoom:peek()
			return if key == "width" then extent.X / scale elseif key == "height" then extent.Y / scale else nil
		end,
	})
	local connections = Chrome.connections()
	local function action(
		name: string,
		text: string,
		order: number,
		container: Compose.Node,
		primary: boolean,
		run: () -> ...unknown
	): Compose.Node
		local rest = if primary then color.accent else color.panel
		local over = if primary then ui.rgb(56, 172, 255) else color.hover
		local button = set(Chrome.button(name, text, if primary then color.white else color.text), {
			AutomaticSize = enum("AutomaticSize", "X"),
			Size = udim2(0, 0, 0, 30),
			BackgroundTransparency = if primary then 0 else 1,
			FontFace = if primary then Chrome.font.bold else Chrome.font.medium,
		})
		Chrome.corner(button, 6)
		Chrome.pad(button, if primary then 14 else 10)
		set(button, { LayoutOrder = order, BackgroundColor3 = rest, Parent = container })
		connections.press(button, rest, over, if primary then 0 else 1, run)
		return button
	end
	local previewOrder = 9
	local function nextOrder(): number
		previewOrder += 1
		return previewOrder
	end
	local editDesign = action("OpenDesign", "Edit Design", 9, leftTools, false, function()
		execute { action = "OpenDesign" }
	end)
	local switches: { [string]: Compose.Node } = {}
	local scene = view.current().scene
	if scene then
		switches.camera = action("Camera", "Camera", nextOrder(), leftTools, false, function()
			execute {
				action = "Camera",
				preset = Chrome.cycle(Camera.presets, Camera.asPreset(scene.preset:peek()), 1),
			}
		end)
	end
	if #devices > 1 then
		ui.set(divider(nextOrder()), "Parent", leftTools)
		switches.device = action("Device", view.current().device.name, nextOrder(), leftTools, false, function()
			execute { action = "Device", id = Chrome.cycle(devices, view.device:peek(), 1).id }
		end)
		switches.grid = action("AllDevices", "All devices", nextOrder(), leftTools, false, function()
			execute { action = "AllDevices", enabled = not view.all:peek() }
		end)
	end
	if library.space ~= "3d" then
		switches.actual = action("ActualSize", "Actual size", nextOrder(), leftTools, false, function()
			execute { action = "ActualSize", enabled = not view.current().actualSize:peek() }
		end)
	end
	for _, preview in previews do
		local name = preview.name
		local button = action(name, previewValues[name], nextOrder(), leftTools, false, function()
			local choice = Chrome.cycle(preview.choices, previewValues[name], 1)
			execute { action = "Preview", name = name, choice = choice }
		end)
		previewButtons[name] = button
	end
	local undo = action("Undo", "Undo", 1, rightTools, false, session.undo)
	local redo = action("Redo", "Redo", 2, rightTools, false, session.redo)
	if options.capture then
		action("Capture", "Capture", 10, rightTools, false, function()
			execute { action = "Capture", name = session.document:peek().name }
		end)
	end
	action("Close", "Close", 11, rightTools, false, function()
		execute { action = "Close" }
	end)
	ui.set(divider(3), "Parent", rightTools)
	action("Duplicate", "Duplicate", 4, rightTools, false, session.duplicate)
	action("Delete", "Delete", 5, rightTools, false, session.remove)
	if theme then
		action("Theme", "Theme", 9, rightTools, false, function()
			execute { action = "Theme", opened = ui.get(theme.root, "Visible") ~= true }
		end)
	end
	host.textControl = action("TextSize", `Text {textSize}`, 8, rightTools, false, function()
		execute { action = "TextSize", size = if host.textSize < 17 then 17 elseif host.textSize < 19 then 19 else 15 }
	end)
	if options.onExport then
		set(Chrome.frame "Spacer", { Size = udim2(0, 6, 0, 1), LayoutOrder = 6, Parent = rightTools })
		action("Export", "Export", 7, rightTools, true, function()
			execute { action = "Export" }
		end)
	end
	commands.bindShortcuts(context, connections)
	ui.set(context, "Parent", root)
	connections.on(shell.zoom, "Activated", view.fit)
	local unlink: (() -> ())? = nil
	if options.link then
		local active = Design.link(session, options.link)
		host.link, unlink = active, Compose.owner.own(ui.owner, active.dispose)
		connections.on(shell.sync, "Activated", function()
			if active.status:peek() ~= "synchronized" then
				execute { action = "Import" }
			end
		end)
	end
	local function follow(button: Compose.Node?, read: (Compose.Use) -> string)
		if button then
			Compose.watch(function(use: Compose.Use)
				ui.set(button, "Text", read(use))
			end)
		end
	end
	local release = Chrome.watching(function()
		Compose.watch(function(use: Compose.Use)
			local node = Design.document.find(use(session.document).root, use(session.selected))
			local kind = if node then library.kinds[node.kind] else nil
			ui.set(editDesign, "Visible", kind ~= nil and kind.design ~= nil and kind.design.save ~= nil)
		end)
		follow(switches.grid, function(use: Compose.Use): string
			return if use(view.all) then "Single device" else "All devices"
		end)
		follow(switches.actual, function(use: Compose.Use): string
			use(view.device)
			return if use(view.current().actualSize) then "Fit size" else "Actual size"
		end)
		follow(switches.camera, function(use: Compose.Use): string
			local chosen = use(assert(scene).preset)
			return "Camera · " .. (CAMERA_NAMES[chosen] or chosen)
		end)
		follow(switches.device, function(use: Compose.Use): string
			return use(view.device).name
		end)
		local active = host.link
		if active then
			Compose.watch(function(use: Compose.Use)
				local look = SYNC[use(active.status)]
				set(shell.sync, { Text = look.text, TextColor3 = look.color })
			end)
		end
		Compose.watch(function(use: Compose.Use)
			local message = use(session.problem)
			set(
				shell.problem,
				{ Text = message or "Ready", TextColor3 = if message then color.danger else color.tertiary }
			)
		end)
		follow(shell.zoom, function(use: Compose.Use): string
			return `{math.round(use(view.zoom) * 100)}%`
		end)
		follow(shell.heading, function(use: Compose.Use): string
			return `{use(session.document).name}  <font color="#78787E">· {library.name}</font>`
		end)
		Compose.watch(function(use: Compose.Use)
			ui.set(undo, "TextColor3", if use(session.canUndo) then color.text else color.tertiary)
			ui.set(redo, "TextColor3", if use(session.canRedo) then color.text else color.tertiary)
		end)
	end)
	return {
		root = root,
		session = session,
		canvas = view,
		execute = execute,
		nested = currentNested,
		dispose = function()
			closeDesign()
			release()
			if unlink then
				unlink()
			end
			connections.clear()
			if prompt then
				prompt.dispose()
			end
			view.dispose()
			layers.dispose()
			libraryPanel.dispose()
			if theme then
				theme.dispose()
			end
			inspector.dispose()
			ui.destroy(root)
		end,
	}
end
