--!strict

local equalList = require "../src/design/equal-list"
local UI = require "./ui"
local Compose = require "../src/core"
local Design = require "../src/design"
local Tree = require "../src/design/tree"
local Datatype = Design.datatype

export type Inspector = { root: Compose.Node, dispose: () -> () }
type Style = { [string]: unknown }
type Control = {
	document: Design.Document,
	node: Design.Node,
	key: string,
	entry: Design.Field,
	literal: Design.Literal?,
	line: Compose.Node,
	caption: Compose.Node,
	slot: Compose.Node,
}
export type Options = {
	tokens: { string }?,
	measure: ((id: string, key: string) -> number?)?,
	play: ((sequence: string) -> ())?,
}

return function(ui: UI.UI)
	local Chrome = require "./chrome"(ui)
	local Theme = Chrome.theme
	local set, color, size = Theme.set, Theme.color, Theme.size
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local FULL, MIDDLE = udim2(1, 0, 1, 0), vec2(0, 0.5)
	local LEFT, TRUNCATED = enum("TextXAlignment", "Left"), enum("TextTruncate", "AtEnd")
	local LABEL = 128
	local GROUPS = { "Layout", "Auto layout", "Fill", "Text", "Image", "Interaction" }

	local function describe(value: Design.Value?): string
		if value == nil then
			return ""
		end
		local moving = if value.motion then "  〜 " .. value.motion else ""
		if value.node then
			return "◎ " .. value.node
		elseif value.play then
			return "▶ " .. value.play
		elseif value.state then
			return "state." .. value.state .. moving
		elseif value.input then
			return value.input .. moving
		elseif value.item then
			return "item." .. value.item .. moving
		elseif value.output then
			return "→ " .. value.output
		elseif value.token then
			return value.token
		end
		return ""
	end

	local function glyphOf(value: Design.Value): string
		return if value.token then "◆" elseif value.play then "▶" elseif value.output then "⚡" else "⛓"
	end

	local function choices(value: Design.Document, field: Design.Field, tokens: { string }): { Design.Value }
		local list: { Design.Value } = {}
		if field.type == "event" then
			for _, output in value.contract.outputs do
				list[#list + 1] = { output = output.id }
			end
			local sequences: { Design.Sequence } = value.sequences or {}
			for _, sequence in sequences do
				list[#list + 1] = { play = sequence.id }
			end
			return list
		end
		if field.type == "node" then
			for _, entry in Design.document.nodes(value.root) do
				list[#list + 1] = { node = entry.node.id }
			end
			for _, input in value.contract.inputs do
				if input.type == "node" then
					list[#list + 1] = { input = input.id }
				end
			end
			return list
		end
		for _, input in value.contract.inputs do
			if (input.type == "slot") == (field.type == "content") and input.type ~= "node" then
				list[#list + 1] = { input = input.id }
			end
		end
		local state = value.state
		if state and field.type ~= "content" then
			for _, entry in state do
				list[#list + 1] = { state = entry.id }
			end
		end
		if field.tokens then
			for _, name in tokens do
				list[#list + 1] = { token = name }
			end
		end
		return list
	end

	local function same(left: Design.Value?, right: Design.Value): boolean
		return left ~= nil
			and left.input == right.input
			and left.output == right.output
			and left.token == right.token
			and left.item == right.item
			and left.node == right.node
			and left.state == right.state
			and left.play == right.play
	end

	local function humanize(key: string): string
		local trimmed = string.gsub(key, "Color3$", "Color")
		local spaced = string.gsub(string.gsub(trimmed, "(%u)(%u%l)", "%1 %2"), "(%l)(%u)", "%1 %2")
		return string.upper(string.sub(spaced, 1, 1)) .. string.lower(string.sub(spaced, 2))
	end

	local function hex(text: string): unknown?
		return if string.match(text, "^#%x%x%x%x%x%x$") then ui.hex(text) else nil
	end

	local function follows(value: Design.Value): boolean
		return value.input ~= nil or value.state ~= nil or value.item ~= nil
	end

	local function numbers(literal: Design.Literal?): { number }
		local found: { number } = {}
		for index = 1, 3 do
			local component = if type(literal) == "table" then literal[index] else nil
			found[index] = if type(component) == "number" then component else 0
		end
		return found
	end

	return function(session: Design.Session, parent: Compose.Node, options: Options?): Inspector
		local settings: Options = options or {}
		local tokens = settings.tokens or {}
		local scroller = set(Theme.scroller "DesignInspector", { Size = udim2(1, 0, 1, 0), Parent = parent })
		Theme.list(scroller, enum("FillDirection", "Vertical"), 0)
		local built: { Compose.Node } = {}
		local connections, pointer = Chrome.connections(), Chrome.connections()
		local function clear()
			connections.clear()
			for _, instance in built do
				ui.destroy(instance)
			end
			table.clear(built)
		end
		type Scrub = { key: string, box: Compose.Node, from: number, start: number, value: number }
		local scrub: Scrub? = nil
		local UserInputService = ui.service "UserInputService"
		pointer.on(UserInputService, "InputChanged", function(input: Compose.Node)
			local active = scrub
			if active and ui.get(input, "UserInputType") == Chrome.mouseMove then
				local step = if ui.keyDown { "LeftShift" } then 10 else 1
				active.value =
					math.max(0, active.start + math.round((ui.xy(input, "Position").X - active.from) / 2) * step)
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
			local frame =
				set(Theme.frame(name), { Size = udim2(1, 0, 0, height), LayoutOrder = order, Parent = scroller })
			built[#built + 1] = frame
			return frame
		end
		local function field(text: string, mono: boolean, props: Style, commit: (string) -> ()): Compose.Node
			local created = Theme.field(text, mono)
			local ring = Theme.stroke(created, color.accent, 1, 1)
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
			local created = set(Theme.button(name, "", nil, size.small), { BackgroundTransparency = transparency })
			Theme.corner(created, 4)
			connections.hover(created, rest, if rest == color.accent then rest else color.hover, transparency)
			connections.on(created, "Activated", activate)
			return set(created, props)
		end
		local function toggle(on: boolean, assigned: boolean, slot: Compose.Node, activate: () -> ())
			local switch =
				pressable("Toggle", if on then color.accent else color.raised, if assigned then 0 else 0.55, {
					Size = udim2(0, 36, 0, 22),
					AnchorPoint = MIDDLE,
					Position = udim2(0, 0, 0.5, 0),
					Parent = slot,
				}, activate)
			Theme.corner(switch, 11)
			local knob = set(Theme.frame("Knob", color.white), {
				Size = udim2(0, 18, 0, 18),
				AnchorPoint = MIDDLE,
				Position = udim2(0, if on then 16 else 2, 0.5, 0),
				BackgroundTransparency = if assigned then 0 else 0.35,
				Parent = switch,
			})
			Theme.corner(knob, 9)
		end
		local function spread(frame: Compose.Node, gap: number)
			ui.set(
				Theme.list(frame, enum("FillDirection", "Horizontal"), gap),
				"HorizontalFlex",
				enum("UIFlexAlignment", "Fill")
			)
		end
		local function segmented(list: { string }, current: string?, slot: Compose.Node, pick: (string) -> ())
			local frame = Theme.frame("Segmented", color.field)
			Theme.corner(frame, 4)
			Theme.pad(frame, 2, 2, 2, 2)
			spread(frame, 2)
			for index, option in list do
				local active = option == current
				local segment = pressable(option, if active then color.raised else color.field, 0, {
					LayoutOrder = index,
					Size = udim2(0, 0, 1, 0),
					Text = humanize(option),
					FontFace = if active then Theme.font.bold else Theme.font.medium,
					TextColor3 = if active then color.text else color.secondary,
					Parent = frame,
				}, function()
					pick(option)
				end)
				Theme.pad(segment, 4, 4, 0, 0)
				Theme.corner(segment, 3)
			end
			Theme.place(frame, slot, FULL)
		end
		local function section(title: string)
			local frame = block(title, 40)
			Theme.place(Theme.frame("Rule", color.divider), frame, udim2(1, 0, 0, 1))
			Theme.place(
				Theme.label(title, color.text, size.small, Theme.font.bold),
				frame,
				udim2(1, -2 * size.gutter, 0, 24),
				udim2(0, size.gutter, 0, 12)
			)
		end
		local function row(key: string, title: string): (Compose.Node, Compose.Node, Compose.Node)
			local frame = block(key, 40)
			Theme.pad(frame, size.gutter)
			local caption = set(Theme.label(title, color.secondary, size.small), {
				Name = "Label",
				Size = udim2(0, LABEL - 6, 1, 0),
				TextWrapped = true,
				TextTruncate = TRUNCATED,
				Parent = frame,
			})
			local slot = set(Theme.frame "Editor", {
				Size = udim2(1, -LABEL - 30, 1, -4),
				AnchorPoint = MIDDLE,
				Position = udim2(0, LABEL, 0.5, 0),
				Parent = frame,
			})
			return slot, frame, caption
		end
		local function definitionOf(node: Design.Node, key: string): Design.Field?
			local kind = session.library.kinds[node.kind]
			return if kind then kind.fields[key] else nil
		end
		local function fallbackOf(node: Design.Node, key: string): Design.Literal?
			local kind = session.library.kinds[node.kind]
			local fallback = if kind and kind.defaults then kind.defaults[key] else nil
			local definition = definitionOf(node, key)
			return if fallback == nil and definition then definition.default else fallback
		end
		local function effective(node: Design.Node, key: string): Design.Value?
			local fallback = fallbackOf(node, key)
			return node.props[key] or (if fallback ~= nil then { literal = fallback } else nil)
		end
		local function merge(
			first: Design.Node,
			ids: { string },
			value: Design.Document,
			fields: { [string]: Design.Field },
			mixed: { [string]: boolean }
		): Design.Node
			local props: { [string]: Design.Value } = table.clone(first.props)
			for key, entryField in table.clone(fields) do
				local common = effective(first, key)
				for _, other in ids do
					local target = assert(Design.document.find(value.root, other), "Choose a node")
					local kind = session.library.kinds[target.kind]
					local entry = definitionOf(target, key)
					if
						entry == nil
						or entry.type ~= entryField.type
						or entry.datatype ~= entryField.datatype
						or not equalList(entry.options, entryField.options)
						or not Design.document.applies(target, kind, key)
					then
						fields[key] = nil
						break
					end
					if not Tree.equalValue(common, effective(target, key)) then
						mixed[key] = true
					end
				end
				props[key] = if mixed[key] or common == nil then nil else common
			end
			local merged = table.clone(first)
			merged.props = props
			return merged
		end

		local controls: { [string]: (Control) -> () } = {}
		function controls.boolean(control: Control)
			local default = control.entry.default
			local fallback = if default ~= nil then default else fallbackOf(control.node, control.key)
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
				local at = if current then table.find(list, current) or 0 else 0
				pick(list[at % #list + 1])
			end)
			Theme.pad(picker, 8)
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
					local measured = if settings.measure then settings.measure(control.node.id, key) else nil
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
		function controls.color(control: Control)
			local text = if type(control.literal) == "string" then control.literal else ""
			local style = { PlaceholderText = "None", Size = FULL, Parent = control.slot }
			local box = field(text, true, style, function(changed: string)
				session.change(control.key, if changed == "" then nil else { literal = changed })
			end)
			Theme.pad(box, 30, 8)
			local swatch = set(Theme.frame("Swatch", hex(text) or color.field), {
				Size = udim2(0, 14, 0, 14),
				AnchorPoint = MIDDLE,
				Position = udim2(0, -22, 0.5, 0),
				Parent = box,
			})
			Theme.corner(swatch, 3)
			Theme.stroke(swatch, color.white, 1, if hex(text) then 0.85 else 0.6)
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
				Theme.pad(cell, 16, 4)
				Theme.place(
					Theme.label(axis, color.tertiary, size.small, Theme.font.bold),
					cell,
					udim2(0, 10, 1, 0),
					udim2(0, -12, 0, 0)
				)
			end
		end
		function controls.string(control: Control)
			local text = if type(control.literal) == "string" then control.literal else ""
			field(text, false, { Size = FULL, Parent = control.slot }, function(changed: string)
				session.change(control.key, if changed == "" then nil else { literal = changed })
			end)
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
			local current = if type(literal) == "table"
				then literal
				elseif type(fallback) == "table" then fallback
				else {}
			local components: { [string | number]: Design.Literal } = {}
			for index = 1, arity do
				components[index] = current[index] or 0
			end
			local bindable = entry.tokens and #tokens > 0
			ui.set(control.line, "Size", udim2(1, 0, 0, arity * 32))
			Theme.list(slot, enum("FillDirection", "Vertical"), 4)
			for index = 1, arity do
				local component = components[index]
				local name = Datatype.token(component)
				local cell = set(Theme.frame(`Component{index}`), {
					LayoutOrder = index,
					Size = udim2(1, 0, 0, 28),
					Parent = slot,
				})
				Theme.place(Theme.label(tostring(index), color.tertiary, size.small), cell, udim2(0, 14, 1, 0))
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
						local at = if name then table.find(tokens, name) or 0 else 0
						local reference: { [string | number]: Design.Literal } = { token = tokens[at % #tokens + 1] }
						change(reference)
					end)
				end
			end
		end
		local function unbound(control: Control)
			Theme.place(Theme.label("Not bound", color.tertiary, size.small), control.slot, FULL)
		end
		function controls.content(control: Control)
			local literal, contentKind = control.literal, session.library.contentKind
			local childId = if type(literal) == "table" then literal["$template"] else nil
			if type(childId) == "string" then
				local found = Design.document.find(control.document.root, childId)
				pressable("OpenContent", color.accentSoft, 0, {
					Size = FULL,
					Text = "◇ " .. (if found then found.name else childId),
					TextColor3 = color.accent,
					Parent = control.slot,
				}, function()
					session.select(childId)
				end)
			elseif contentKind ~= nil then
				pressable("AddContent", color.panel, 0, {
					Size = FULL,
					Text = "+ " .. contentKind,
					TextColor3 = color.accent,
					Parent = control.slot,
				}, function()
					session.content(control.key, contentKind)
				end)
			else
				unbound(control)
			end
		end

		local function binding(control: Control, property: Design.Value)
			local named = if property.node then Design.document.find(control.document.root, property.node) else nil
			local pill = pressable("Binding", color.accentSoft, 0, {
				Size = FULL,
				Text = `{glyphOf(property)}  {if named then "◎ " .. named.name else describe(property)}`,
				TextColor3 = color.accent,
				FontFace = Theme.font.bold,
				TextXAlignment = LEFT,
				TextTruncate = TRUNCATED,
				Parent = control.slot,
			}, function()
				session.change(control.key, nil)
			end)
			Theme.pad(pill, 8)
		end
		local function badge(
			name: string,
			line: Compose.Node,
			offset: number,
			text: string,
			lit: boolean,
			activate: () -> ()
		)
			pressable(name, color.panel, 1, {
				Size = udim2(0, 24, 0, 24),
				AnchorPoint = vec2(1, 0.5),
				Position = udim2(1, offset, 0.5, 0),
				Text = text,
				FontFace = Theme.font.bold,
				TextColor3 = if lit then color.accent else color.tertiary,
				Parent = line,
			}, activate)
		end
		local function property(
			value: Design.Document,
			node: Design.Node,
			key: string,
			entry: Design.Field,
			mixed: boolean
		)
			local assigned = node.props[key]
			local literal = if assigned then assigned.literal else nil
			local slot, line, caption = row(key, (entry.label or humanize(key)) .. if mixed then " (Mixed)" else "")
			local control: Control = {
				document = value,
				node = node,
				key = key,
				entry = entry,
				literal = literal,
				line = line,
				caption = caption,
				slot = slot,
			}
			if assigned and literal == nil then
				binding(control, assigned)
			else
				local build = controls[entry.type] or unbound
				build(control)
			end
			if mixed then
				for _, box in ui.descendants(slot) do
					if ui.isA(box, "TextBox") then
						set(box, { Text = "", PlaceholderText = "Mixed" })
					end
				end
			end
			local available = choices(value, entry, tokens)
			if #available > 0 then
				local glyph = if entry.type == "event" then "⚡" elseif entry.tokens then "◆" else "⛓"
				badge("Bind", line, 0, glyph, assigned ~= nil and literal == nil, function()
					local at = 0
					for index, option in available do
						if same(assigned, option) then
							at = index
						end
					end
					local chosen = table.clone(available[at % #available + 1])
					chosen.motion = if assigned and follows(chosen) then assigned.motion else nil
					session.change(key, chosen)
				end)
			end
			local motion = session.library.motion
			if motion ~= nil and assigned ~= nil and follows(assigned) then
				badge("Motion", line, -28, "〜", assigned.motion ~= nil, function()
					local at = if assigned.motion then table.find(motion.roles, assigned.motion) or 0 else 0
					local moved = table.clone(assigned)
					moved.motion = motion.roles[at + 1]
					session.change(key, moved)
				end)
			end
		end
		local function header(node: Design.Node, title: string)
			local frame = block("Header", 72)
			Theme.pad(frame, size.gutter, size.gutter, 10, 10)
			local icon = set(Theme.frame("Badge", color.accentSoft), {
				Size = udim2(0, 28, 0, 28),
				AnchorPoint = MIDDLE,
				Position = udim2(0, 0, 0.5, 0),
				Parent = frame,
			})
			Theme.corner(icon, 6)
			set(Theme.label(Theme.glyph[node.kind] or "◇", color.accent, 14, Theme.font.bold), {
				Size = FULL,
				TextXAlignment = enum("TextXAlignment", "Center"),
				Parent = icon,
			})
			field(title, false, {
				Name = "NodeName",
				BackgroundTransparency = 1,
				TextSize = size.title,
				FontFace = Theme.font.bold,
				Size = udim2(1, -36, 0, 26),
				Position = udim2(0, 36, 0, 0),
				Parent = frame,
			}, function(text: string)
				session.rename(text)
			end)
			Theme.place(
				Theme.label(node.kind, color.tertiary, size.small),
				frame,
				udim2(1, -44, 0, 24),
				udim2(0, 44, 0, 26)
			)
		end
		local function tagRow(tags: { string })
			local style = { PlaceholderText = "None", Size = FULL, Parent = row("Tags", "Style tags") }
			field(table.concat(tags, ", "), true, style, function(text: string)
				local changed: { string } = {}
				for tag in string.gmatch(text, "[^,%s]+") do
					changed[#changed + 1] = tag
				end
				session.tag(if #changed > 0 then changed else nil)
			end)
		end
		local function data(value: Design.Document, bind: Design.Bind?)
			section "Data"
			local lists: { string } = {}
			for _, input in value.contract.inputs do
				if input.type == "list" then
					lists[#lists + 1] = input.id
				end
			end
			local slot = row("List", "Source")
			if #lists > 0 then
				segmented(lists, if bind then bind.from else nil, slot, function(chosen: string)
					session.bind { from = chosen, key = if bind then bind.key else "id" }
				end)
			else
				Theme.place(Theme.label("No list inputs", color.tertiary, size.small), slot, FULL)
			end
			if bind then
				local style = { Size = FULL, Parent = row("Key", "Key") }
				field(bind.key, true, style, function(text: string)
					session.bind { from = bind.from, key = text }
				end)
			end
		end
		local function sequences(list: { Design.Sequence }, play: (string) -> ())
			local heading = block("Sequences", 28)
			Theme.place(
				Theme.label("Sequences", color.secondary, size.small, Theme.font.bold),
				heading,
				udim2(1, -2 * size.gutter, 1, 0),
				udim2(0, size.gutter, 0, 0)
			)
			for _, entry in list do
				local steps = `{#entry.steps} {if #entry.steps == 1 then "step" else "steps"}`
				pressable("Play", color.raised, 0, {
					Text = `▶  {entry.id}   {steps}{if entry.autoplay then "  ·  on show" else ""}`,
					TextColor3 = color.text,
					TextXAlignment = LEFT,
					Size = udim2(1, -2 * size.gutter, 0, 28),
					Position = udim2(0, size.gutter, 0, 2),
					Parent = block("Sequence", 32),
				}, function()
					play(entry.id)
				end)
			end
		end

		local showAdvanced = Compose.cell(false)
		local function render(value: Design.Document, id: string, ids: { string }, advancedOpen: boolean)
			clear()
			order = 0
			local node = Design.document.find(value.root, id)
			if node == nil then
				return
			end
			local kind = session.library.kinds[node.kind]
			local fields: { [string]: Design.Field } = if kind then table.clone(kind.fields) else {}
			local mixed: { [string]: boolean } = {}
			if #ids > 1 then
				node = merge(node, ids, value, fields, mixed)
			end
			header(node, if #ids > 1 then `{#ids} selected` else node.name)
			if session.library.tags ~= nil then
				tagRow(node.tags or {})
			end
			if #ids == 1 and kind and kind.children == "template" then
				data(value, node.bind)
			end
			local grouped: { [string]: { string } } = {}
			local extra: { string } = {}
			local advanced: { string } = {}
			for key, entry in fields do
				if #ids == 1 and kind and not Design.document.applies(node, kind, key) then
					continue
				end
				if entry.advanced and node.props[key] == nil then
					advanced[#advanced + 1] = key
					continue
				end
				local group = entry.group or "Properties"
				if grouped[group] == nil then
					grouped[group] = {}
					if not table.find(GROUPS, group) then
						extra[#extra + 1] = group
					end
				end
				table.insert(grouped[group], key)
			end
			local function renderGroup(title: string, keys: { string }?)
				if keys == nil then
					return
				end
				table.sort(keys, function(left: string, right: string): boolean
					local a, b = fields[left].order or math.huge, fields[right].order or math.huge
					return if a == b then left < right else a < b
				end)
				section(title)
				for _, key in keys do
					property(value, node, key, fields[key], mixed[key] == true)
				end
			end
			table.sort(extra)
			for _, list in { GROUPS, extra } do
				for _, group in list do
					renderGroup(group, grouped[group])
				end
			end
			if #advanced > 0 then
				pressable("Advanced", color.raised, 0, {
					Text = `Advanced  {if advancedOpen then "▾" else "▸"}  {#advanced}`,
					TextColor3 = color.secondary,
					FontFace = Theme.font.bold,
					Size = udim2(1, -2 * size.gutter, 0, 28),
					Position = udim2(0, size.gutter, 0, 4),
					TextXAlignment = LEFT,
					Parent = block("AdvancedToggle", 36),
				}, function()
					showAdvanced:set(not showAdvanced:peek())
				end)
				if advancedOpen then
					renderGroup("Advanced", advanced)
				end
			end
			if value.sequences and settings.play then
				sequences(value.sequences, settings.play)
			end
			block("End", 16)
		end
		local release = Chrome.watching(function()
			Compose.watch(function(use: Compose.Use)
				render(use(session.document), use(session.selected), use(session.selection), use(showAdvanced))
			end)
		end)
		return {
			root = scroller,
			dispose = function()
				release()
				pointer.clear()
				clear()
				ui.destroy(scroller)
			end,
		}
	end
end
