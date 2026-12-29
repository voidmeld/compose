--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local Devices = require "./devices"
local Canvas = require "./canvas"
local UI = require "./ui"

export type Variant = { title: string, source: string }
export type Draft = { message: string, variants: { Variant }, pick: (number) -> string, discard: (() -> ())? }
export type Render = (string, Devices.Profile, Compose.Node) -> () -> ()
export type Segment = { id: string, name: string, kind: string }
export type Request = {
	designPath: string,
	nodePath: { Segment },
	props: { [string]: Design.Value },
	tokens: { string },
	frame: Devices.Profile,
	source: string,
	request: string,
	count: number,
}
export type Result = string | Draft
export type Options = { designPath: string, submit: (Request) -> Result, theme: ((Request) -> string)? }

local function snapshot(session: Design.Session, device: Devices.Profile, path: string, text: string): Request
	local document = Design.document.copy(session.document:peek())
	local selected = session.selected:peek()
	local route: { Segment } = {}
	local target: Design.Node? = nil
	local function visit(node: Design.Node): boolean
		route[#route + 1] = { id = node.id, name = node.name, kind = node.kind }
		if node.id == selected then
			target = node
			return true
		end
		for _, child in node.children do
			if visit(child) then
				return true
			end
		end
		table.remove(route)
		return false
	end
	assert(visit(document.root), "Select a Design node first")
	local props = assert(target).props
	local tokens: { string } = {}
	local function token(name: Design.Literal?)
		if type(name) == "string" and not table.find(tokens, name) then
			tokens[#tokens + 1] = name
		end
	end
	local function literal(value: Design.Literal?)
		if type(value) == "table" then
			token(value.token)
			for _, child in value do
				literal(child)
			end
		end
	end
	for _, value in props do
		token(value.token)
		literal(value.literal)
	end
	table.sort(tokens)
	local counted = string.gsub(string.gsub(string.lower(text), "%f[%a]two%f[%A]", "2"), "%f[%a]three%f[%A]", "3")
	return {
		designPath = path,
		nodePath = route,
		props = props,
		tokens = tokens,
		frame = device,
		source = Design.emit(document, session.library),
		request = text,
		count = tonumber(string.match(counted, "%f[%d]([23])%s+variants?%f[%A]")) or 1,
	}
end

export type Prompt = {
	submit: (text: string, requestedCount: number?, theme: boolean?) -> (),
	choose: (index: number) -> (),
	discard: () -> (),
	read: () -> { busy: boolean, drafts: boolean, status: string },
	dispose: () -> (),
}

local function compare(
	ui: UI.UI,
	parent: Compose.Node,
	device: Devices.Profile,
	draft: Draft,
	render: Render,
	close: () -> ()
)
	assert(#draft.variants == 2 or #draft.variants == 3, "Compare two or three Design drafts")
	local Chrome = require "./chrome"(ui)
	local set, udim2 = Chrome.set, ui.values.udim2
	local root = Chrome.frame("DesignDrafts", Chrome.color.canvas)
	Chrome.place(root, parent, udim2(1, 0, 1, -140))
	local status = set(Chrome.label("Drafts · Choose one to save", Chrome.color.secondary, Chrome.size.small), {
		Name = "DraftStatus",
		Size = udim2(1, -152, 0, 32),
		Parent = root,
	})
	local discard = Chrome.button("DiscardDrafts", "Discard drafts")
	Chrome.place(discard, root, udim2(0, 140, 0, 32), udim2(1, -140, 0, 0))
	local body = Chrome.frame "DraftComparison"
	Chrome.place(body, root, udim2(1, 0, 1, -40), udim2(0, 0, 0, 40))
	Chrome.list(body, ui.values.enum("FillDirection", "Horizontal"), 12)
	local releases: { () -> () } = {}
	local connections = Chrome.connections()
	local disposed, busy = false, false
	local function choose(index: number)
		assert(not disposed and not busy, "Drafts are unavailable")
		assert(draft.variants[index], "Unknown draft index")
		busy = true
		ui.set(status, "Text", "Saving selected variant...")
		ui.runtime.scheduler(ui.owner).after(0, function()
			if disposed then
				return
			end
			local chosen = pcall(draft.pick, index)
			if disposed then
				return
			end
			busy = false
			if chosen then
				close()
			else
				ui.set(status, "Text", "Variant request failed; check source sync")
			end
		end)
	end
	connections.on(discard, "Activated", function()
		if not busy then
			close()
		end
	end)
	local function dispose()
		if disposed then
			return
		end
		disposed = true
		local onDiscard = draft.discard
		if onDiscard then
			ui.runtime.scheduler(ui.owner).after(0, function()
				pcall(onDiscard)
			end)
		end
		connections.clear()
		for _, release in releases do
			release()
		end
		ui.destroy(root)
	end
	local ok, failure = pcall(function()
		local count = #draft.variants
		for index, variant in draft.variants do
			local card = set(Chrome.frame("Draft" .. index, Chrome.color.panel), {
				LayoutOrder = index,
				Size = udim2(1 / count, -12 * (count - 1) / count, 1, 0),
				Parent = body,
			})
			Chrome.place(
				Chrome.label(variant.title, Chrome.color.text, Chrome.size.text, Chrome.font.bold),
				card,
				udim2(1, 0, 0, 28)
			)
			local preview = Chrome.frame "DraftPreview"
			Chrome.place(preview, card, udim2(1, 0, 1, -76), udim2(0, 0, 0, 32))
			releases[#releases + 1] = render(variant.source, device, preview)
			local pick = set(Chrome.button("ChooseVariant", "Choose this variant", Chrome.color.white), {
				BackgroundTransparency = 0,
				BackgroundColor3 = Chrome.color.accent,
				Size = udim2(1, -16, 0, 32),
				Position = udim2(0, 8, 1, -36),
				Parent = card,
			})
			connections.on(pick, "Activated", function()
				if not busy then
					choose(index)
				end
			end)
		end
	end)
	if not ok then
		dispose()
		error(failure, 0)
	end
	return { dispose = dispose, choose = choose }
end

local function create(
	ui: UI.UI,
	session: Design.Session,
	canvas: Canvas.Canvas,
	parent: Compose.Node,
	options: Options,
	render: Render
): Prompt
	local Chrome = require "./chrome"(ui)
	local set = Chrome.set
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local panel = set(Chrome.frame("DesignPrompt", Chrome.color.panel), {
		AnchorPoint = vec2(0, 1),
		Size = udim2(1, 0, 0, 140),
		Position = udim2(0, 0, 1, 0),
		Parent = parent,
	})
	ui.set(canvas.root, "Size", udim2(1, 0, 1, -140))
	local caption = set(Chrome.label("", Chrome.color.secondary, Chrome.size.small), {
		Name = "PromptTarget",
		Size = udim2(1, -24, 0, 24),
		Position = udim2(0, 12, 0, 4),
		Parent = panel,
	})
	local field = set(Chrome.field "", {
		Name = "PromptRequest",
		PlaceholderText = "Describe a change to the selected node",
		MultiLine = true,
		TextWrapped = true,
		TextYAlignment = enum("TextYAlignment", "Top"),
		Size = udim2(1, -24, 0, 56),
		Position = udim2(0, 12, 0, 32),
		Parent = panel,
	})
	local send = set(Chrome.button("SendPrompt", "Apply prompt", Chrome.color.white), {
		BackgroundTransparency = 0,
		BackgroundColor3 = Chrome.color.accent,
		Size = udim2(0, 140, 0, 32),
		Position = udim2(1, -152, 0, 100),
		Parent = panel,
	})
	Chrome.corner(send, 6)
	local status = set(Chrome.label("", Chrome.color.secondary, Chrome.size.small), {
		Name = "PromptStatus",
		Size = udim2(1, if options.theme then -384 else -280, 0, 32),
		Position = udim2(0, 12, 0, 100),
		Parent = panel,
	})
	local disposed, busy, count, theming = false, false, 1, false
	local draft: { dispose: () -> (), choose: (number) -> () }? = nil
	local function clear()
		if draft then
			draft.dispose()
			draft = nil
		end
		ui.set(canvas.root, "Visible", true)
	end
	local variants = set(Chrome.button("PromptVariants", "1 variant"), {
		Position = udim2(1, if options.theme then -360 else -256, 0, 100),
		Size = udim2(0, 96, 0, 32),
		Parent = panel,
	})
	local connections = Chrome.connections()
	connections.on(variants, "Activated", function()
		if not busy then
			count = count % 3 + 1
			ui.set(variants, "Text", if count == 1 then "1 variant" else `{count} variants`)
		end
	end)
	if options.theme then
		local scope = Chrome.button("PromptScope", "Design")
		Chrome.place(scope, panel, udim2(0, 96, 0, 32), udim2(1, -256, 0, 100))
		connections.on(scope, "Activated", function()
			if not busy then
				theming = not theming
				ui.set(scope, "Text", if theming then "Theme" else "Design")
				ui.set(send, "Text", if theming then "Apply theme" else "Apply prompt")
				ui.set(variants, "Visible", not theming)
				ui.set(status, "Size", udim2(1, if theming then -280 else -384, 0, 32))
			end
		end)
	end
	local function submit(text: string, requestedCount: number?, theme: boolean?)
		assert(not disposed and not busy, "Prompt is busy or closed")
		assert(string.find(text, "%S") and #text <= 8000, "Enter a request of up to 8000 characters")
		assert(requestedCount == nil or table.find({ 1, 2, 3 }, requestedCount), "Choose one, two or three variants")
		local request = snapshot(session, canvas.current().device, options.designPath, text)
		local themeRequest = if theme == nil then theming else theme
		local sendRequest: (Request) -> Result = if themeRequest
			then assert(options.theme, "Theme prompt requires a provider")
			else options.submit
		busy = true
		clear()
		request.count = if themeRequest
			then 1
			elseif requestedCount then requestedCount
			elseif request.count > 1 then request.count
			else count
		ui.set(send, "Text", "Working...")
		ui.set(status, "Text", "Capturing the selected frame")
		ui.runtime.scheduler(ui.owner).after(0, function()
			if disposed then
				return
			end
			local submitted, message = pcall(sendRequest, request)
			if disposed then
				return
			end
			busy = false
			ui.set(send, "Text", if theming then "Apply theme" else "Apply prompt")
			if submitted and type(message) == "table" then
				local ok, result = pcall(compare, ui, parent, request.frame, message, render, clear)
				if ok then
					draft = result
					ui.set(canvas.root, "Visible", false)
				end
				ui.set(status, "Text", if ok then message.message else "Draft preview failed; source unchanged")
			else
				ui.set(status, "Text", if submitted then message else "Prompt failed; source preserved")
			end
		end)
	end
	connections.on(send, "Activated", function()
		if busy then
			return
		end
		local ok, failure = pcall(submit, ui.text(field, "Text"), nil, nil)
		if not ok then
			ui.set(status, "Text", tostring(failure))
		end
	end)
	local release = Chrome.watching(function()
		Compose.watch(function(use: Compose.Use)
			local node = Design.document.find(use(session.document).root, use(session.selected))
			local target = if node then `Selected: {node.name} · {node.kind}` else "Select a node on the canvas"
			ui.set(caption, "Text", target)
		end)
	end)
	return {
		submit = submit,
		choose = function(index: number)
			assert(draft, "No draft comparison is open").choose(index)
		end,
		discard = clear,
		read = function(): { busy: boolean, drafts: boolean, status: string }
			return { busy = busy, drafts = draft ~= nil, status = ui.text(status, "Text") }
		end,
		dispose = function()
			disposed = true
			clear()
			connections.clear()
			release()
			ui.destroy(panel)
		end,
	}
end

return { snapshot = snapshot, create = create }
