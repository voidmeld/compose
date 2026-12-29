--!strict

local UI = require "./ui"
local Compose = require "../src/core"
local Design = require "../src/design"
local Controls = require "./inspector-controls"
local Tree = require "../src/design/tree"
local equalList = require "../src/design/equal-list"

export type Options = {
	tokens: { string }?,
	measure: ((id: string, key: string) -> number?)?,
	play: ((sequence: string) -> ())?,
}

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

local function follows(value: Design.Value): boolean
	return value.input ~= nil or value.state ~= nil or value.item ~= nil
end

local function effective(library: Design.Library, node: Design.Node, key: string): Design.Value?
	local fallback = Controls.fallbackOf(library, node, key)
	return node.props[key] or (if fallback ~= nil then { literal = fallback } else nil)
end
local function merge(
	library: Design.Library,
	first: Design.Node,
	ids: { string },
	value: Design.Document,
	fields: { [string]: Design.Field },
	mixed: { [string]: boolean }
): Design.Node
	local props: { [string]: Design.Value } = table.clone(first.props)
	for key, entryField in table.clone(fields) do
		local common = effective(library, first, key)
		for _, other in ids do
			local target = assert(Design.document.find(value.root, other), "Choose a node")
			local kind = library.kinds[target.kind]
			local entry = Controls.definitionOf(library, target, key)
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
			if not Tree.equalValue(common, effective(library, target, key)) then
				mixed[key] = true
			end
		end
		props[key] = if mixed[key] or common == nil then nil else common
	end
	local merged = table.clone(first)
	merged.props = props
	return merged
end

return function(ui: UI.UI, session: Design.Session, parent: Compose.Node, options: Options)
	local Chrome = require "./chrome"(ui)
	local set, color, size = Chrome.set, Chrome.color, Chrome.size
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
	local FULL, MIDDLE = udim2(1, 0, 1, 0), vec2(0, 0.5)
	local LEFT, TRUNCATED = enum("TextXAlignment", "Left"), enum("TextTruncate", "AtEnd")
	local tokens = options.tokens or {}
	local scroller = set(Chrome.scroller "DesignInspector", { Size = udim2(1, 0, 1, 0), Parent = parent })
	Chrome.list(scroller, enum("FillDirection", "Vertical"), 0)
	local controls = Controls.create(ui, session, scroller, { tokens = tokens, measure = options.measure })
	local block, field, pressable, row = controls.block, controls.field, controls.pressable, controls.row
	local function binding(control: Controls.Control, property: Design.Value)
		local named = if property.node then Design.document.find(control.document.root, property.node) else nil
		local pill = pressable("Binding", color.accentSoft, 0, {
			Size = FULL,
			Text = `{glyphOf(property)}  {if named then "◎ " .. named.name else describe(property)}`,
			TextColor3 = color.accent,
			FontFace = Chrome.font.bold,
			TextXAlignment = LEFT,
			TextTruncate = TRUNCATED,
			Parent = control.slot,
		}, function()
			session.change(control.key, nil)
		end)
		Chrome.pad(pill, 8)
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
			FontFace = Chrome.font.bold,
			TextColor3 = if lit then color.accent else color.tertiary,
			Parent = line,
		}, activate)
	end
	local function property(value: Design.Document, node: Design.Node, key: string, entry: Design.Field, mixed: boolean)
		local assigned = node.props[key]
		local literal = if assigned then assigned.literal else nil
		local slot, line, caption =
			row(key, (entry.label or Controls.humanize(key)) .. if mixed then " (Mixed)" else "")
		local control: Controls.Control = {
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
			controls.build(control)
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
		Chrome.pad(frame, size.gutter, size.gutter, 10, 10)
		local icon = set(Chrome.frame("Badge", color.accentSoft), {
			Size = udim2(0, 28, 0, 28),
			AnchorPoint = MIDDLE,
			Position = udim2(0, 0, 0.5, 0),
			Parent = frame,
		})
		Chrome.corner(icon, 6)
		set(Chrome.label(Chrome.glyph[node.kind] or "◇", color.accent, 14, Chrome.font.bold), {
			Size = FULL,
			TextXAlignment = enum("TextXAlignment", "Center"),
			Parent = icon,
		})
		field(title, false, {
			Name = "NodeName",
			BackgroundTransparency = 1,
			TextSize = size.title,
			FontFace = Chrome.font.bold,
			Size = udim2(1, -36, 0, 26),
			Position = udim2(0, 36, 0, 0),
			Parent = frame,
		}, function(text: string)
			session.rename(text)
		end)
		Chrome.place(
			Chrome.label(node.kind, color.tertiary, size.small),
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
		controls.section "Data"
		local lists: { string } = {}
		for _, input in value.contract.inputs do
			if input.type == "list" then
				lists[#lists + 1] = input.id
			end
		end
		local slot = row("List", "Source")
		if #lists > 0 then
			controls.segmented(lists, if bind then bind.from else nil, slot, function(chosen: string)
				session.bind { from = chosen, key = if bind then bind.key else "id" }
			end)
		else
			controls.note(slot, "No list inputs")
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
		Chrome.place(
			Chrome.label("Sequences", color.secondary, size.small, Chrome.font.bold),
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
		controls.reset()
		local node = Design.document.find(value.root, id)
		if node == nil then
			return
		end
		local kind = session.library.kinds[node.kind]
		local fields: { [string]: Design.Field } = if kind then table.clone(kind.fields) else {}
		local mixed: { [string]: boolean } = {}
		if #ids > 1 then
			node = merge(session.library, node, ids, value, fields, mixed)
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
			controls.section(title)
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
				FontFace = Chrome.font.bold,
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
		if value.sequences and options.play then
			sequences(value.sequences, options.play)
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
			controls.dispose()
			ui.destroy(scroller)
		end,
	}
end
