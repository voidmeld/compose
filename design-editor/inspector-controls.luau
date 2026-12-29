--!strict

local Compose = require "../src/core"
local Design = require "../src/design"
local UI = require "./ui"
local Datatype = Design.datatype

type Style = { [string]: unknown }
type Scrub = { key: string, box: Compose.Node, from: number, start: number, value: number }
export type Control = {
	document: Design.Document,
	node: Design.Node,
	key: string,
	entry: Design.Field,
	literal: Design.Literal?,
	line: Compose.Node,
	caption: Compose.Node,
	slot: Compose.Node,
}
export type Options = { tokens: { string }, measure: ((id: string, key: string) -> number?)? }

local LABEL = 128

local function humanize(key: string): string
	local trimmed = string.gsub(key, "Color3$", "Color")
	local spaced = string.gsub(string.gsub(trimmed, "(%u)(%u%l)", "%1 %2"), "(%l)(%u)", "%1 %2")
	return string.upper(string.sub(spaced, 1, 1)) .. string.lower(string.sub(spaced, 2))
end

local function definitionOf(library: Design.Library, node: Design.Node, key: string): Design.Field?
	local kind = library.kinds[node.kind]
	return if kind then kind.fields[key] else nil
end
local function fallbackOf(library: Design.Library, node: Design.Node, key: string): Design.Literal?
	local kind = library.kinds[node.kind]
	local fallback = if kind and kind.defaults then kind.defaults[key] else nil
	local definition = definitionOf(library, node, key)
	return if fallback == nil and definition then definition.default else fallback
end
local function numbers(literal: Design.Literal?): { number }
	local found: { number } = {}
	for index = 1, 3 do
		local component = if type(literal) == "table" then literal[index] else nil
		found[index] = if type(component) == "number" then component else 0
	end
	return found
end

local function create(ui: UI.UI, session: Design.Session, scroller: Compose.Node, options: Options)
	local Chrome = require "./chrome"(ui)
	local set, color, size = Chrome.set, Chrome.color, Chrome.size
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local FULL, MIDDLE = udim2(1, 0, 1, 0), vec2(0, 0.5)
	local LEFT, TRUNCATED = enum("TextXAlignment", "Left"), enum("TextTruncate", "AtEnd")
	local tokens, measure = options.tokens, options.measure
	local built: { Compose.Node } = {}
	local connections, pointer = Chrome.connections(), Chrome.connections()
	local function clear()
		connections.clear()
		for _, instance in built do
			ui.destroy(instance)
		end
		table.clear(built)
	end
	local scrub: Scrub? = nil
	local UserInputService = ui.service "UserInputService"
	pointer.on(UserInputService, "InputChanged", function(input: Compose.Node)
		local active = scrub
		if active and ui.get(input, "UserInputType") == Chrome.mouseMove then
			local step = if ui.keyDown { "LeftShift" } then 10 else 1
			active.value = math.max(0, active.start + math.round((ui.xy(input, "Position").X - active.from) / 2) * step)
			ui.set(active.box, "Text", tostring(active.value))
		end
	end)
	pointer.on(UserInputService, "InputEnded", function(input: Compose.Node)
		local active = scrub
		if active and ui.get(input, "UserInputType") == Chrome.mouse1 then
			scrub = nil
			if active.value ~= active.start then
				session.change(active.key, { literal = active.value })
			end
		end
	end)
	local order = 0
	local function block(name: string, height: number): Compose.Node
		order += 1
		local frame = set(Chrome.frame(name), { Size = udim2(1, 0, 0, height), LayoutOrder = order, Parent = scroller })
		built[#built + 1] = frame
		return frame
	end
	local function field(text: string, mono: boolean, props: Style, commit: (string) -> ()): Compose.Node
		local created = Chrome.field(text, mono)
		local ring = Chrome.stroke(created, color.accent, 1, 1)
		connections.on(created, "Focused", function()
			ui.set(ring, "Transparency", 0)
		end)
		connections.on(created, "FocusLost", function()
			ui.set(ring, "Transparency", 1)
			if ui.text(created, "Text") ~= text then
				commit(ui.text(created, "Text"))
			end
		end)
		return set(created, props)
	end
	local function pressable(
		name: string,
		rest: unknown,
		transparency: number,
		props: Style,
		activate: () -> ()
	): Compose.Node
		local created = set(Chrome.button(name, "", nil, size.small), { BackgroundTransparency = transparency })
		Chrome.corner(created, 4)
		connections.press(created, rest, if rest == color.accent then rest else color.hover, transparency, activate)
		return set(created, props)
	end
	local function toggle(on: boolean, assigned: boolean, slot: Compose.Node, activate: () -> ())
		local switch = pressable("Toggle", if on then color.accent else color.raised, if assigned then 0 else 0.55, {
			Size = udim2(0, 36, 0, 22),
			AnchorPoint = MIDDLE,
			Position = udim2(0, 0, 0.5, 0),
			Parent = slot,
		}, activate)
		Chrome.corner(switch, 11)
		local knob = set(Chrome.frame("Knob", color.white), {
			Size = udim2(0, 18, 0, 18),
			AnchorPoint = MIDDLE,
			Position = udim2(0, if on then 16 else 2, 0.5, 0),
			BackgroundTransparency = if assigned then 0 else 0.35,
			Parent = switch,
		})
		Chrome.corner(knob, 9)
	end
	local function spread(frame: Compose.Node, gap: number)
		ui.set(
			Chrome.list(frame, enum("FillDirection", "Horizontal"), gap),
			"HorizontalFlex",
			enum("UIFlexAlignment", "Fill")
		)
	end
	local function segmented(list: { string }, current: string?, slot: Compose.Node, pick: (string) -> ())
		local frame = Chrome.frame("Segmented", color.field)
		Chrome.corner(frame, 4)
		Chrome.pad(frame, 2, 2, 2, 2)
		spread(frame, 2)
		for index, option in list do
			local active = option == current
			local segment = pressable(option, if active then color.raised else color.field, 0, {
				LayoutOrder = index,
				Size = udim2(0, 0, 1, 0),
				Text = humanize(option),
				FontFace = if active then Chrome.font.bold else Chrome.font.medium,
				TextColor3 = if active then color.text else color.secondary,
				Parent = frame,
			}, function()
				pick(option)
			end)
			Chrome.pad(segment, 4, 4, 0, 0)
			Chrome.corner(segment, 3)
		end
		Chrome.place(frame, slot, FULL)
	end
	local function section(title: string)
		local frame = block(title, 40)
		Chrome.place(Chrome.frame("Rule", color.divider), frame, udim2(1, 0, 0, 1))
		Chrome.place(
			Chrome.label(title, color.text, size.small, Chrome.font.bold),
			frame,
			udim2(1, -2 * size.gutter, 0, 24),
			udim2(0, size.gutter, 0, 12)
		)
	end
	local function row(key: string, title: string): (Compose.Node, Compose.Node, Compose.Node)
		local frame = block(key, 40)
		Chrome.pad(frame, size.gutter)
		local caption = set(Chrome.label(title, color.secondary, size.small), {
			Name = "Label",
			Size = udim2(0, LABEL - 6, 1, 0),
			TextWrapped = true,
			TextTruncate = TRUNCATED,
			Parent = frame,
		})
		local slot = set(Chrome.frame "Editor", {
			Size = udim2(1, -LABEL - 30, 1, -4),
			AnchorPoint = MIDDLE,
			Position = udim2(0, LABEL, 0.5, 0),
			Parent = frame,
		})
		return slot, frame, caption
	end
	local function note(slot: Compose.Node, text: string)
		Chrome.place(Chrome.label(text, color.tertiary, size.small), slot, FULL)
	end
	local function hex(text: string): unknown?
		return if string.match(text, "^#%x%x%x%x%x%x$") then ui.hex(text) else nil
	end

	local controls: { [string]: (Control) -> () } = {}
	function controls.boolean(control: Control)
		local default = control.entry.default
		local fallback = if default ~= nil then default else fallbackOf(session.library, control.node, control.key)
		local on = if control.literal ~= nil then control.literal == true else fallback == true
		toggle(on, control.literal ~= nil, control.slot, function()
			session.change(control.key, { literal = not on })
		end)
	end
	function controls.choice(control: Control)
		local list = control.entry.options or {}
		local current = if type(control.literal) == "string" then control.literal else nil
		local function pick(chosen: string)
			session.change(control.key, { literal = chosen })
		end
		if #list <= 3 then
			segmented(list, current, control.slot, pick)
			return
		end
		local picker = pressable("Picker", color.field, 0, {
			Size = FULL,
			Text = (if current then humanize(current) else "Auto") .. "  ▾",
			TextColor3 = if current then color.text else color.tertiary,
			TextXAlignment = LEFT,
			Parent = control.slot,
		}, function()
			pick(Chrome.cycle(list, current, 0))
		end)
		Chrome.pad(picker, 8)
	end
	function controls.number(control: Control)
		local key, caption, literal = control.key, control.caption, control.literal
		local style = { PlaceholderText = "Auto", Size = FULL, Parent = control.slot }
		local text = if type(literal) == "number" then tostring(literal) else ""
		local box = field(text, true, style, function(changed: string)
			local num = tonumber(changed)
			if num then
				session.change(key, { literal = num })
			elseif changed == "" then
				session.change(key, nil)
			end
		end)
		ui.set(caption, "Active", true)
		connections.on(caption, "InputBegan", function(input: Compose.Node)
			if ui.get(input, "UserInputType") == Chrome.mouse1 then
				local measured = if measure then measure(control.node.id, key) else nil
				local start = if type(literal) == "number"
					then literal
					else tonumber(ui.text(box, "Text")) or math.round(measured or 0)
				scrub = { key = key, box = box, from = ui.xy(input, "Position").X, start = start, value = start }
			end
		end)
		connections.on(caption, "MouseEnter", function()
			ui.set(caption, "TextColor3", color.text)
		end)
		connections.on(caption, "MouseLeave", function()
			ui.set(caption, "TextColor3", color.secondary)
		end)
	end
	local function textual(control: Control, style: Style): (Compose.Node, string)
		local text = if type(control.literal) == "string" then control.literal else ""
		local box = field(text, control.entry.type == "color", style, function(changed: string)
			session.change(control.key, if changed == "" then nil else { literal = changed })
		end)
		return box, text
	end
	function controls.color(control: Control)
		local box, text = textual(control, { PlaceholderText = "None", Size = FULL, Parent = control.slot })
		Chrome.pad(box, 30, 8)
		local swatch = set(Chrome.frame("Swatch", hex(text) or color.field), {
			Size = udim2(0, 14, 0, 14),
			AnchorPoint = MIDDLE,
			Position = udim2(0, -22, 0.5, 0),
			Parent = box,
		})
		Chrome.corner(swatch, 3)
		Chrome.stroke(swatch, color.white, 1, if hex(text) then 0.85 else 0.6)
	end
	function controls.vector3(control: Control)
		local components = numbers(control.literal)
		spread(control.slot, 4)
		for index, axis in { "X", "Y", "Z" } do
			local style = { Name = axis, LayoutOrder = index, Size = udim2(0, 0, 1, 0), Parent = control.slot }
			local cell = field(tostring(components[index]), true, style, function(text: string)
				local num = tonumber(text)
				if num then
					session.change(control.key, function(target: Design.Node): Design.Value
						local property = target.props[control.key]
						local current = if property then property.literal else nil
						local changed: { [string | number]: Design.Literal } = {}
						for position, component in components do
							changed[position] = (if type(current) == "table" then current[position] else nil)
								or component
						end
						changed[index] = num
						return { literal = changed }
					end)
				end
			end)
			Chrome.pad(cell, 16, 4)
			Chrome.place(
				Chrome.label(axis, color.tertiary, size.small, Chrome.font.bold),
				cell,
				udim2(0, 10, 1, 0),
				udim2(0, -12, 0, 0)
			)
		end
	end
	function controls.string(control: Control)
		textual(control, { Size = FULL, Parent = control.slot })
	end
	function controls.value(control: Control)
		local text = if control.literal ~= nil then Design.literal(control.literal) else ""
		field(text, true, { Size = FULL, Parent = control.slot }, function(changed: string)
			if changed == "" then
				session.change(control.key, nil)
				return
			end
			local parsed, result = pcall(Design.parseLiteral, changed)
			if parsed then
				session.change(control.key, { literal = result })
			else
				session.problem:set(`{control.entry.label or humanize(control.key)}: {result}`)
			end
		end)
	end
	function controls.datatype(control: Control)
		local entry, literal, slot = control.entry, control.literal, control.slot
		local arity = if entry.datatype then Datatype.arity[entry.datatype] else nil
		if arity == nil then
			controls.value(control)
			return
		end
		local kind = session.library.kinds[control.node.kind]
		local fallback = if kind and kind.defaults then kind.defaults[control.key] else entry.default
		local current = if type(literal) == "table" then literal elseif type(fallback) == "table" then fallback else {}
		local components: { [string | number]: Design.Literal } = {}
		for index = 1, arity do
			components[index] = current[index] or 0
		end
		local bindable = entry.tokens and #tokens > 0
		ui.set(control.line, "Size", udim2(1, 0, 0, arity * 32))
		Chrome.list(slot, enum("FillDirection", "Vertical"), 4)
		for index = 1, arity do
			local component = components[index]
			local name = Datatype.token(component)
			local cell = set(Chrome.frame(`Component{index}`), {
				LayoutOrder = index,
				Size = udim2(1, 0, 0, 28),
				Parent = slot,
			})
			Chrome.place(Chrome.label(tostring(index), color.tertiary, size.small), cell, udim2(0, 14, 1, 0))
			local function change(replacement: Design.Literal)
				local changed = table.clone(components)
				changed[index] = replacement
				session.change(control.key, { literal = changed })
			end
			field(name or tostring(component), true, {
				Size = udim2(1, if bindable then -38 else -18, 1, 0),
				Position = udim2(0, 18, 0, 0),
				TextColor3 = if name then color.accent else color.text,
				Parent = cell,
			}, function(text: string)
				local num = if text == "" then 0 else tonumber(text)
				if num then
					change(num)
				end
			end)
			if bindable then
				pressable("Bind", color.panel, 1, {
					Size = udim2(0, 20, 1, 0),
					Position = udim2(1, -20, 0, 0),
					Text = "◆",
					TextColor3 = if name then color.accent else color.tertiary,
					Parent = cell,
				}, function()
					local reference: { [string | number]: Design.Literal } = { token = Chrome.cycle(tokens, name, 0) }
					change(reference)
				end)
			end
		end
	end
	local function unbound(control: Control)
		note(control.slot, "Not bound")
	end
	function controls.content(control: Control)
		local literal, contentKind = control.literal, session.library.contentKind
		local childId = if type(literal) == "table" then literal["$template"] else nil
		local function open(name: string, rest: unknown, text: string, activate: () -> ())
			local style = { Size = FULL, Text = text, TextColor3 = color.accent, Parent = control.slot }
			pressable(name, rest, 0, style, activate)
		end
		if type(childId) == "string" then
			local found = Design.document.find(control.document.root, childId)
			open("OpenContent", color.accentSoft, "◇ " .. (if found then found.name else childId), function()
				session.select(childId)
			end)
		elseif contentKind ~= nil then
			open("AddContent", color.panel, "+ " .. contentKind, function()
				session.content(control.key, contentKind)
			end)
		else
			unbound(control)
		end
	end

	return {
		block = block,
		field = field,
		pressable = pressable,
		segmented = segmented,
		section = section,
		row = row,
		note = note,
		build = function(control: Control)
			local build = controls[control.entry.type] or unbound
			build(control)
		end,
		reset = function()
			clear()
			order = 0
		end,
		dispose = function()
			pointer.clear()
			clear()
		end,
	}
end

return { create = create, humanize = humanize, definitionOf = definitionOf, fallbackOf = fallbackOf }
