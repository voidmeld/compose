--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local Canvas = require "./canvas"
local Chrome = require "./chrome"
local Devices = require "./devices"
local Prompt = require "./prompt"
local ThemePanel = require "./theme-panel"
local Types = require "./editor-types"
local UI = require "./ui"

export type Host = {
	settings: Types.Options,
	view: Canvas.Canvas,
	devices: { Devices.Profile },
	previews: { Types.Preview },
	previewValues: { [string]: string },
	choosePreview: (name: string, choice: string) -> (),
	openDesign: () -> (),
	closeDesign: () -> (),
	nested: () -> Types.Editor?,
	prompt: Prompt.Prompt?,
	theme: { root: Compose.Node, write: (id: string, value: ThemePanel.Value) -> () }?,
	libraryPanel: { root: Compose.Node },
	parent: Compose.Node,
	textControl: Compose.Node?,
	textSize: number,
	link: Design.Link?,
}

return function(ui: UI.UI, session: Design.Session, host: Host)
	local set, enum = require "./chrome"(ui).set, ui.values.enum
	local options, view, library = host.settings, host.view, session.library
	local prompt, theme = host.prompt, host.theme
	local ordinary: { [string]: () -> ...unknown } = {
		Read = function() end,
		Fit = view.fit,
		Undo = session.undo,
		Redo = session.redo,
		Duplicate = session.duplicate,
		Delete = session.remove,
		Copy = session.copy,
		Paste = session.paste,
		Wrap = session.wrap,
		Unwrap = session.unwrap,
		OpenDesign = host.openDesign,
		CloseDesign = host.closeDesign,
	}
	local function resizeText(chosen: number)
		assert(chosen == 15 or chosen == 17 or chosen == 19, "TextSize requires 15, 17 or 19")
		local changed = assert(options.runtime.host.render.setAttribute, "Design text size requires host attributes")
		local ok, failure = changed(host.parent, "ComposeDesignTextSize", chosen)
		assert(ok, failure)
		host.textSize = chosen
		ui.setTextSize(chosen)
		ui.set(assert(host.textControl), "Text", `Text {chosen}`)
	end
	local closed: Types.Result? = nil
	local function execute(request: Types.Command): Types.Result
		if closed then
			local result = table.clone(closed)
			result.action = request.action
			result.ok = request.action == "Read" or request.action == "Close"
			result.problem = if result.ok then nil else "Editor is closed; open the Design again"
			result.next = if result.ok then nil else "Open the Design again"
			return result
		end
		local source: string? = nil
		local files: { string } = {}
		if request.action ~= "Read" then
			session.problem:set(nil)
		end
		local ok, failure = pcall(function()
			local run = ordinary[request.action]
			local cur = view.current()
			if request.action == "Close" then
				assert(options.onClose, "Close requires a host close handler")
			elseif request.action == "Capture" then
				assert(string.match(request.name, "%S"), "Capture requires a nonempty name")
				files =
					table.clone(assert(options.capture, "Capture requires a host capture callback")(request.name, cur))
			elseif run then
				run()
			elseif request.action == "Camera" then
				assert(cur.scene, "Open a 3D Design before Camera").setCamera(request.preset)
			elseif request.action == "Orbit" then
				assert(cur.scene, "Open a 3D Design before Orbit").orbit(request.yaw, request.pitch)
			elseif request.action == "Zoom" then
				assert(request.scale > 0 and request.scale < math.huge, "Zoom requires a finite positive scale")
				view.zoomTo(request.scale, request.around)
			elseif request.action == "Select" then
				for _, id in request.ids do
					assert(Design.document.find(session.document:peek().root, id), "Unknown Design node: " .. id)
				end
				session.selectMany(request.ids)
			elseif request.action == "Change" then
				session.change(request.field, request.value)
			elseif request.action == "ChangeMany" then
				session.changeMany(request.changes)
			elseif request.action == "Rename" then
				session.rename(request.name)
			elseif request.action == "Tag" then
				session.tag(request.tags)
			elseif request.action == "Content" then
				session.content(request.field, request.kind)
			elseif request.action == "Bind" then
				session.bind(request.binding)
			elseif request.action == "Move" then
				session.move(request.id, request.destination, request.before)
			elseif request.action == "Shift" then
				session.shift(request.step)
			elseif request.action == "Hide" then
				session.hide(request.id, request.hidden)
			elseif request.action == "Lock" then
				session.lock(request.id, request.locked)
			elseif request.action == "Contract" then
				session.setContract(request.contract)
			elseif request.action == "Replace" then
				session.replace(request.document)
			elseif request.action == "SelectRelative" then
				session.selectRelative(request.direction)
			elseif request.action == "ActualSize" then
				view.actualSize(request.enabled)
			elseif request.action == "Pan" then
				assert(cur.stage or cur.scene).pan { X = request.x, Y = request.y }
			elseif request.action == "Play" then
				assert(cur.stage or cur.scene).play(request.sequence)
			elseif request.action == "Guides" then
				assert(cur.scene, "Guides requires a 3D Design").guides(request.enabled)
			elseif request.action == "Export" then
				source = Design.emit(session.document:peek(), library)
				if options.onExport then
					options.onExport(source)
				end
			elseif request.action == "Insert" then
				session.insert(request.kind)
			elseif request.action == "Device" then
				view.select(request.id)
			elseif request.action == "AllDevices" then
				view.showAll(request.enabled)
			elseif request.action == "Preview" then
				host.choosePreview(request.name, request.choice)
			elseif request.action == "Prompt" and prompt then
				prompt.submit(request.text, request.count, request.theme)
			elseif request.action == "ChooseDraft" and prompt then
				prompt.choose(request.index)
			elseif request.action == "DiscardDrafts" and prompt then
				prompt.discard()
			elseif request.action == "Theme" then
				ui.set(assert(theme, "Theme requires a theme store").root, "Visible", request.opened)
				ui.set(host.libraryPanel.root, "Visible", not request.opened)
			elseif request.action == "ThemeValue" then
				assert(theme, "ThemeValue requires a theme store").write(request.id, request.value)
			elseif request.action == "TextSize" then
				resizeText(request.size)
			elseif request.action == "Import" then
				assert(host.link, "Import requires a source link").import()
			else
				error "Unknown editor action; use Read"
			end
		end)
		local problemMsg = if ok then session.problem:peek() else tostring(failure)
		ok = ok and (request.action == "Read" or problemMsg == nil)
		if not ok then
			session.problem:set(problemMsg)
		end
		local availableDevices: { string } = {}
		for index, device in host.devices do
			availableDevices[index] = device.id
		end
		local choices: { [string]: { string } } = {}
		for _, preview in host.previews do
			choices[preview.name] = table.clone(preview.choices)
		end
		local cur = view.current()
		local identity = options.identity
		local docName = session.document:peek().name
		local result: Types.Result = {
			ok = ok,
			action = request.action,
			design = docName,
			target = if identity then identity.path else docName,
			closed = false,
			commit = if identity then identity.commit else nil,
			path = if identity then identity.path else nil,
			files = files,
			selection = table.clone(session.selection:peek()),
			device = view.device:peek().id,
			previews = table.clone(host.previewValues),
			previewChoices = choices,
			devices = availableDevices,
			allDevices = view.all:peek(),
			actualSize = cur.actualSize:peek(),
			zoom = view.zoom:peek(),
			textSize = host.textSize,
			source = source,
			prompt = if prompt then prompt.read() else nil,
			camera = if cur.scene then cur.scene.readCamera() else nil,
			problem = problemMsg,
			next = if ok then nil else 'execute({ action = "Read" })',
		}
		if ok and request.action == "Close" then
			result.closed = true
			closed = result
			local released, closeFailure = pcall(assert(options.onClose))
			if not released then
				result.ok = false
				result.problem = tostring(closeFailure)
				result.next = "Check the host close handler"
			end
		end
		return result
	end
	return {
		execute = execute,
		bindShortcuts = function(context: Compose.Node, connections: Chrome.Connections)
			set(context, { Name = "ComposeDesignShortcuts", Sink = true })
			local function keyCode(name: string): unknown
				return enum("KeyCode", name)
			end
			local function bind(name: string, run: () -> ...unknown, keys: { { unknown } })
				local inputAction = set(ui.new "InputAction", { Name = name, Parent = context })
				for _, combo in keys do
					set(ui.new "InputBinding", {
						KeyCode = combo[1],
						PrimaryModifier = combo[2],
						SecondaryModifier = combo[3],
						Parent = inputAction,
					})
				end
				connections.on(inputAction, "Pressed", function()
					local focused = ui.optionalNode(ui.call(ui.service "UserInputService", "GetFocusedTextBox"))
					if not host.nested() and not focused then
						run()
					end
				end)
			end
			local function command(key: string, shifted: boolean?): { { unknown } }
				local chords: { { unknown } } = {}
				for _, modifier in { "LeftControl", "RightControl", "LeftMeta", "RightMeta", "LeftSuper", "RightSuper" } do
					local k, m = keyCode(key), keyCode(modifier)
					if shifted then
						chords[#chords + 1] = { k, m, keyCode "RightShift" }
						chords[#chords + 1] = { k, m, keyCode "LeftShift" }
					else
						chords[#chords + 1] = { k, m }
					end
				end
				return chords
			end
			bind("Delete", session.remove, { { keyCode "Delete" }, { keyCode "Backspace" } })
			bind("Duplicate", session.duplicate, command "D")
			bind("Undo", session.undo, command "Z")
			bind("Copy", session.copy, command "C")
			bind("Paste", session.paste, command "V")
			bind("Wrap", function()
				if not ui.keyDown { "LeftShift", "RightShift" } then
					session.wrap()
				end
			end, command "G")
			bind("Unwrap", session.unwrap, command("G", true))
			bind("MoveUp", function()
				session.shift(-1)
			end, { { keyCode "Up", keyCode "LeftAlt" } })
			bind("MoveDown", function()
				session.shift(1)
			end, { { keyCode "Down", keyCode "LeftAlt" } })
			local redoKeys = command("Z", true)
			redoKeys[#redoKeys + 1] = { keyCode "Y", keyCode "LeftControl" }
			bind("Redo", session.redo, redoKeys)
			bind("Fit", view.fit, { { keyCode "One", keyCode "LeftShift" } })
			bind("Actual", function()
				execute { action = "ActualSize", enabled = true }
			end, { { keyCode "Zero", keyCode "LeftShift" } })
			bind("ZoomIn", function()
				view.zoomTo(view.zoom:peek() * 1.25)
			end, command "Equals")
			bind("ZoomOut", function()
				view.zoomTo(view.zoom:peek() / 1.25)
			end, command "Minus")
			bind("Parent", function()
				session.selectMany {}
			end, { { keyCode "Escape" } })
			bind("Child", function()
				session.selectRelative "child"
			end, { { keyCode "Return" } })
			bind("Next", function()
				session.selectRelative "next"
			end, { { keyCode "Tab" } })
			bind("Previous", function()
				session.selectRelative "previous"
			end, { { keyCode "Tab", keyCode "LeftShift" } })
		end,
	}
end
