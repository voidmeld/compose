--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local Devices = require "./devices"
local UI = require "./ui"
local Stage = require "./stage"
local Stage3D = require "./stage3d"
local StageRender = require "./stage-render"

export type SlotSample = (Design.Library, Devices.Profile) -> unknown
export type Context = StageRender.Context & {
	library: Design.Library?,
	slotSamples: { [string]: SlotSample }?,
	backdrop: (() -> unknown)?,
	dispose: (() -> ())?,
}
export type Frame = {
	device: Devices.Profile,
	root: Compose.Node,
	stage: Stage.Stage?,
	scene: Stage3D.Scene?,
	scale: Compose.Value<number>,
	actualSize: Compose.Value<boolean>,
}
export type Canvas = {
	root: Compose.Node,
	zoom: Compose.Value<number>,
	all: Compose.Value<boolean>,
	device: Compose.ReadOnlyValue<Devices.Profile>,
	current: () -> Frame,
	frames: () -> { Frame },
	select: (id: string) -> (),
	showAll: (enabled: boolean) -> (),
	fit: () -> (),
	zoomTo: (scale: number, around: UI.Point?) -> (),
	actualSize: (enabled: boolean) -> (),
	dispose: () -> (),
}
export type Options = StageRender.Context & {
	scene: Stage3D.Target?,
	device: string?,
	frame: ((Devices.Profile, Compose.ReadOnlyValue<number>) -> Context)?,
	slotSamples: { [string]: SlotSample }?,
	backdrop: (() -> unknown)?,
}

local function project(
	ui: UI.UI,
	library: Design.Library,
	device: Devices.Profile,
	seen: { [Design.Library]: Design.Library }
): Design.Library
	if seen[library] then
		return seen[library]
	end
	local projected = table.clone(library)
	seen[library] = projected
	projected.kinds = {}
	for name, kind in library.kinds do
		local copy = table.clone(kind)
		if kind.design then
			local imported = table.clone(kind.design)
			imported.library = project(ui, imported.library, device, seen)
			copy.design = imported
		end
		copy.build = function(props: { [string]: Design.Resolved }, children: { unknown }, name: string): unknown
			local source = kind.build(props, children, name)
			if not ui.isA(source, "LayerCollector") then
				return source
			end
			local runtime = ui.runtime
			local enabled = runtime.observe(ui.node(source), "Enabled")
			local out: Compose.Props = {
				Name = name,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = function(use: Compose.Use): boolean
					return use(enabled) == true
				end,
			}
			if ui.isA(source, "ScreenGui") then
				local mode = runtime.observe(ui.node(source), "ScreenInsets")
				local function area(use: Compose.Use): Devices.Rect
					local name = string.match(tostring(use(mode)), "([^%.]+)$") or "CoreUISafeInsets"
					return Devices.area(device, name)
				end
				out.Position = function(use: Compose.Use): unknown
					local rect = area(use)
					return ui.values.udim2(0, rect.x, 0, rect.y)
				end
				out.Size = function(use: Compose.Use): unknown
					local rect = area(use)
					return ui.values.udim2(0, rect.width, 0, rect.height)
				end
			elseif ui.isA(source, "BillboardGui") then
				local size = runtime.observe(ui.node(source), "Size")
				local offset = runtime.observe(ui.node(source), "StudsOffsetWorldSpace")
				local function pixels(use: Compose.Use): number
					return device.size.Y
						/ (
							2
							* math.tan(math.rad(device.fieldOfView) / 2)
							* math.max(0.01, 12 - ui.vector(use(offset)).Z)
						)
				end
				out.AnchorPoint = ui.values.vector2(0.5, 0.5)
				out.Position = function(use: Compose.Use): unknown
					local world = ui.vector(use(offset))
					local factor = pixels(use)
					return ui.values.udim2(0.5, world.X * factor, 0.5, -world.Y * factor)
				end
				out.Size = function(use: Compose.Use): unknown
					local value, factor = use(size), pixels(use)
					local x, y = ui.get(value, "X"), ui.get(value, "Y")
					return ui.values.udim2(
						0,
						ui.number(x, "Offset") + ui.number(x, "Scale") * factor,
						0,
						ui.number(y, "Offset") + ui.number(y, "Scale") * factor
					)
				end
			else
				error("Unsupported Design layer collector: " .. ui.text(source, "ClassName"))
			end
			for index, child in children do
				out[index] = ui.node(child)
			end
			return runtime.create "Frame"(out)
		end
		projected.kinds[name] = copy
	end
	return projected
end

return function(
	ui: UI.UI,
	session: Design.Session,
	parent: Compose.Node,
	devices: { Devices.Profile },
	options: Options,
	readOnly: boolean?
): Canvas
	local Chrome = require "./chrome"(ui)
	local set = Chrome.set
	local udim2, enum = ui.values.udim2, ui.values.enum
	local root = set(Chrome.scroller "DesignDevices", {
		BackgroundTransparency = if options.scene then 1 else 0,
		BackgroundColor3 = Chrome.color.canvas,
		Size = udim2(1, 0, 1, 0),
		Parent = parent,
	})
	local grid = set(ui.new "UIGridLayout", {
		CellPadding = udim2(0, 16, 0, 16),
		SortOrder = enum("SortOrder", "LayoutOrder"),
	})
	local entries: { [number]: Frame } = {}
	local releases: { () -> () } = {}
	local connections = Chrome.connections()
	local active = Compose.cell(1)
	local activeDevice = Compose.formula(function(use: Compose.Use): Devices.Profile
		return assert(devices[use(active)])
	end)
	local revision = Compose.cell(0)
	local all = Compose.cell(false)
	local zoom = Compose.cell(1)
	local cancelFit = function(): boolean
		return false
	end
	local function current(): Frame
		return assert(entries[active:peek()], "Design canvas has no frame")
	end
	local function surfaceOf(entry: Frame): Stage.Stage | Stage3D.Scene
		return assert(entry.stage or entry.scene)
	end
	local function resize(stage: Stage.Stage, actual: boolean)
		if actual then
			stage.zoomTo(1)
		else
			stage.fit()
		end
	end
	local function deviceIndex(id: string): number?
		for index, device in devices do
			if device.id == id or device.name == id then
				return index
			end
		end
		return nil
	end
	local function fit()
		for _, entry in entries do
			if all:peek() or entry == current() then
				entry.actualSize:set(false)
				surfaceOf(entry).fit()
			end
		end
	end
	local function layout()
		local size = ui.xy(root, "AbsoluteSize")
		local columns = math.clamp(math.floor(size.X / 280), 1, 4)
		local width = math.max(240, (size.X - (columns - 1) * 16 - 8) / columns)
		local rows = math.ceil(#devices / columns)
		local height = if columns == 1
			then width * 0.8 + 56
			else math.max(160, math.min(width * 0.8 + 56, (size.Y - (rows - 1) * 16) / rows))
		set(grid, {
			FillDirectionMaxCells = columns,
			CellSize = udim2(0, width, 0, height),
			Parent = if all:peek() then root else nil,
		})
		ui.set(root, "AutomaticCanvasSize", enum("AutomaticSize", if all:peek() then "Y" else "None"))
		for index, entry in entries do
			set(entry.root, {
				Visible = all:peek() or index == active:peek(),
				Size = udim2(1, 0, 1, 0),
				Position = udim2(0, 0, 0, 0),
			})
		end
		cancelFit()
		cancelFit = ui.runtime.scheduler(ui.owner).after(0, function()
			for _, entry in entries do
				if entry.scene then
					entry.scene.reframe()
				elseif all:peek() or entry == current() then
					resize(assert(entry.stage), entry.actualSize:peek())
				end
			end
		end)
	end
	local function ensure(index: number): Frame
		local existing = entries[index]
		if existing then
			return existing
		end
		local device = assert(devices[index], "Missing Design device")
		local header = if device.id == "Canvas" or device.id == "Scene" then 0 else 56
		local scale = Compose.cell(1)
		local context: Context = if options.frame then options.frame(device, scale) else {}
		if context.dispose then
			releases[#releases + 1] = Compose.owner.own(ui.owner, context.dispose)
		end
		local frame = set(Chrome.frame(device.id, Chrome.color.canvas), {
			BackgroundTransparency = if options.scene then 1 else nil,
			LayoutOrder = index,
			ClipsDescendants = true,
			Parent = root,
		})
		set(Chrome.label(device.name, Chrome.color.text, Chrome.size.text, Chrome.font.bold), {
			Name = "DeviceName",
			Visible = header > 0,
			Size = udim2(1, -24, 0, 24),
			Position = udim2(0, 12, 0, 4),
			Parent = frame,
		})
		local facts = `{device.size.X} × {device.size.Y} · {device.inputMode} · Text {device.textScale}`
		set(Chrome.label(facts, Chrome.color.secondary, Chrome.size.small), {
			Name = "DeviceFacts",
			Visible = header > 0,
			Size = udim2(1, -24, 0, 24),
			Position = udim2(0, 12, 0, 28),
			Parent = frame,
		})
		local body = Chrome.frame "DeviceCanvas"
		Chrome.place(body, frame, udim2(1, 0, 1, -header), udim2(0, 0, 0, header))
		local library = project(ui, context.library or session.library, device, {})
		local slots = table.clone(context.slots or options.slots or {})
		for slotName, sample in context.slotSamples or options.slotSamples or {} do
			if slots[slotName] == nil then
				slots[slotName] = function(): unknown
					return sample(library, device)
				end
			end
		end
		local entry: Frame = { device = device, root = frame, scale = scale, actualSize = Compose.cell(false) }
		local shared: StageRender.Options = {
			renderPreview = context.renderPreview or options.renderPreview,
			readOnly = readOnly,
			library = library,
			bindings = context.bindings or options.bindings,
			outputs = context.outputs or options.outputs,
			token = context.token or options.token,
			resolveToken = context.resolveToken or options.resolveToken,
			slots = slots,
		}
		if library.space == "3d" then
			entry.scene = Stage3D(ui, session, body, shared, options.scene)
		else
			entry.stage = Stage(ui, session, body, shared, {
				size = { X = device.size.X, Y = device.size.Y },
				backdrop = context.backdrop or options.backdrop,
				compact = #devices > 1,
			})
		end
		entries[index] = entry
		revision:update(function(value: number): number
			return value + 1
		end)
		local input = if entry.stage then entry.stage.overlay else assert(entry.scene).viewport
		connections.on(input, "InputBegan", function()
			active:set(index)
		end)
		return entry
	end
	local first = 1
	for index, device in devices do
		if device.id == options.device or device.name == options.device then
			first = index
		end
	end
	ensure(first)
	active:set(first)
	local release = Chrome.watching(function()
		Compose.watch(function(use: Compose.Use)
			use(revision)
			local selected = use(active)
			for index, entry in entries do
				local value = use(surfaceOf(entry).zoom)
				if value ~= 1 then
					entry.actualSize:set(false)
				end
				if entry.stage then
					entry.scale:set(value)
				end
				if index == selected then
					zoom:set(value)
				end
			end
		end)
	end)
	connections.changed(root, "AbsoluteSize", layout)
	layout()
	return {
		root = root,
		zoom = zoom,
		all = all,
		device = activeDevice,
		current = current,
		frames = function(): { Frame }
			local result: { Frame } = {}
			for index in devices do
				if entries[index] then
					result[#result + 1] = entries[index]
				end
			end
			return result
		end,
		select = function(id: string)
			local index = assert(deviceIndex(id), "Unknown Design frame: " .. id)
			ensure(index)
			active:set(index)
			layout()
		end,
		showAll = function(enabled: boolean)
			all:set(enabled and session.library.space ~= "3d")
			if all:peek() then
				for index in devices do
					ensure(index)
				end
			end
			layout()
		end,
		fit = fit,
		zoomTo = function(value: number, around: UI.Point?)
			surfaceOf(current()).zoomTo(value, around)
			current().actualSize:set(false)
		end,
		actualSize = function(enabled: boolean)
			local entry = current()
			resize(assert(entry.stage, "ActualSize requires a UI Design"), enabled)
			entry.actualSize:set(enabled)
		end,
		dispose = function()
			cancelFit()
			release()
			connections.clear()
			for _, entry in entries do
				surfaceOf(entry).dispose()
			end
			for _, dispose in releases do
				dispose()
			end
			ui.destroy(root)
			ui.destroy(grid)
		end,
	}
end
