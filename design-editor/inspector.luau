--!strict

local UI = require "./ui"
local Compose = require "../src/core"
local Design = require "../src/design"
local Datatype = Design.datatype

local function equalLiteral(left: Design.Literal?, right: Design.Literal?): boolean
	if left == right then
		return true
	end
	if type(left) ~= "table" or type(right) ~= "table" then
		return false
	end
	for key, value in left do
		if not equalLiteral(value, right[key]) then
			return false
		end
	end
	for key in right do
		if left[key] == nil then
			return false
		end
	end
	return true
end

local function equalList<T>(left: { T }?, right: { T }?, compare: ((T, T) -> boolean)?): boolean
	if left == nil or right == nil then
		return left == right
	end
	if #left ~= #right then
		return false
	end
	for index, item in left do
		if if compare then not compare(item, right[index]) else item ~= right[index] then
			return false
		end
	end
	return true
end

local function equalValue(left: Design.Value?, right: Design.Value?): boolean
	if left == nil or right == nil then
		return left == right
	end
	return equalLiteral(left.literal, right.literal)
		and left.input == right.input
		and left.item == right.item
		and left.output == right.output
		and left.node == right.node
		and left.nodeFrom == right.nodeFrom
		and left.token == right.token
		and left.state == right.state
		and left.motion == right.motion
		and left.play == right.play
		and equalList(left.fields, right.fields)
		and equalList(left.nodes, right.nodes)
		and equalList(left.args, right.args, equalLiteral)
end

export type Inspector = { root: Compose.Node, dispose: () -> () }
export type Options = {
	tokens: { string }?,
	measure: ((id: string, key: string) -> number?)?,
	play: ((sequence: string) -> ())?,
}

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set, color, size = Theme.set, Theme.color, Theme.size
	local udim2, vec2, enum = ui.values.udim2, ui.values.vector2, ui.values.enum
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
			local sequences = value.sequences
			if sequences then
				for _, sequence in sequences do
					list[#list + 1] = { play = sequence.id }
				end
			end
			return list
		end
		if field.type == "node" then
			local function visit(node: Design.Node)
				list[#list + 1] = { node = node.id }
				for _, child in node.children do
					visit(child)
				end
			end
			visit(value.root)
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

	return function(session: Design.Session, parent: Compose.Node, options: Options?): Inspector
		local settings: Options = options or {}
		local tokens = settings.tokens or {}
		local scroller = set(Theme.scroller "DesignInspector", { Size = udim2(1, 0, 1, 0), Parent = parent })
		Theme.list(scroller, enum("FillDirection", "Vertical"), 0)
		local built: { Compose.Node } = {}
		local connections: { UI.Connection } = {}
		local function track(list: { UI.Connection })
			for _, connection in list do
				connections[#connections + 1] = connection
			end
		end
		local function clear()
			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)
			for _, instance in built do
				ui.destroy(instance)
			end
			table.clear(built)
		end
		type Scrub = { key: string, box: Compose.Node, from: number, start: number, value: number }
		local scrub: Scrub? = nil
		local UserInputService = ui.service "UserInputService"
		local scrubMoved = ui.connect(UserInputService, "InputChanged", function(input: Compose.Node)
			local active = scrub
			if active and ui.get(input, "UserInputType") == enum("UserInputType", "MouseMovement") then
				local step = if ui.call(UserInputService, "IsKeyDown", enum("KeyCode", "LeftShift")) == true
					then 10
					else 1
				active.value =
					math.max(0, active.start + math.round((ui.xy(input, "Position").X - active.from) / 2) * step)
				ui.set(active.box, "Text", tostring(active.value))
			end
		end)
		local scrubEnded = ui.connect(UserInputService, "InputEnded", function(input: Compose.Node)
			local active = scrub
			if active and ui.get(input, "UserInputType") == enum("UserInputType", "MouseButton1") then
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
		local function field(text: string, commit: (string) -> (), mono: boolean?): Compose.Node
			local created = Theme.field(text, mono)
			local ring = Theme.stroke(created, color.accent, 1, 1)
			track {
				ui.connect(created, "Focused", function()
					ui.set(ring, "Transparency", 0)
				end),
				ui.connect(created, "FocusLost", function()
					ui.set(ring, "Transparency", 1)
					if ui.text(created, "Text") ~= text then
						commit(ui.text(created, "Text"))
					end
				end),
			}
			return created
		end
		local function pressable(
			name: string,
			rest: unknown,
			over: unknown,
			activate: () -> (),
			transparency: number?
		): Compose.Node
			local created = set(Theme.button(name, "", nil, size.small), { BackgroundTransparency = transparency or 0 })
			Theme.corner(created, 4)
			track(Theme.hover(created, rest, over, transparency))
			connections[#connections + 1] = ui.connect(created, "Activated", activate)
			return created
		end
		local function toggle(on: boolean, assigned: boolean, activate: () -> ()): Compose.Node
			local switch = set(
				pressable(
					"Toggle",
					if on then color.accent else color.raised,
					if on then color.accent else color.hover,
					activate,
					if assigned then 0 else 0.55
				),
				{ Size = udim2(0, 36, 0, 22) }
			)
			Theme.corner(switch, 11)
			local knob = set(Theme.frame("Knob", color.white), {
				Size = udim2(0, 18, 0, 18),
				AnchorPoint = vec2(0, 0.5),
				Position = udim2(0, if on then 16 else 2, 0.5, 0),
				BackgroundTransparency = if assigned then 0 else 0.35,
				Parent = switch,
			})
			Theme.corner(knob, 9)
			return switch
		end
		local function segmented(list: { string }, current: string?, pick: (string) -> ()): Compose.Node
			local frame = Theme.frame("Segmented", color.field)
			Theme.corner(frame, 4)
			Theme.pad(frame, 2, 2, 2, 2)
			ui.set(
				Theme.list(frame, enum("FillDirection", "Horizontal"), 2),
				"HorizontalFlex",
				enum("UIFlexAlignment", "Fill")
			)
			for index, option in list do
				local active = option == current
				local segment = set(
					pressable(option, if active then color.raised else color.field, color.hover, function()
						pick(option)
					end),
					{
						LayoutOrder = index,
						Size = udim2(0, 0, 1, 0),
						Text = humanize(option),
						FontFace = if active then Theme.font.bold else Theme.font.medium,
						TextColor3 = if active then color.text else color.secondary,
						Parent = frame,
					}
				)
				Theme.pad(segment, 4, 4, 0, 0)
				Theme.corner(segment, 3)
			end
			return frame
		end
		local function editorSlot(rowFrame: Compose.Node): Compose.Node
			return set(Theme.frame "Editor", {
				Size = udim2(1, -LABEL - 30, 1, -4),
				AnchorPoint = vec2(0, 0.5),
				Position = udim2(0, LABEL, 0.5, 0),
				Parent = rowFrame,
			})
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
			local fields: { [string]: Design.Field } = if kind then kind.fields else {}
			local mixed: { [string]: boolean } = {}
			if #ids > 1 then
				node = table.clone(node)
				local props: { [string]: Design.Value } = table.clone(node.props)
				node.props = props
				fields = table.clone(fields)
				local function effective(current: Design.Node, key: string): Design.Value?
					local definition = session.library.kinds[current.kind]
					if definition == nil then
						return current.props[key]
					end
					local fallback = if definition.defaults then definition.defaults[key] else nil
					if fallback == nil then
						fallback = definition.fields[key].default
					end
					return current.props[key] or (if fallback ~= nil then { literal = fallback } else nil)
				end
				for key, entryField in table.clone(fields) do
					local common = effective(node, key)
					for _, other in ids do
						local target = assert(Design.document.find(value.root, other), "Choose a node")
						local definition = session.library.kinds[target.kind]
						local entry = if definition then definition.fields[key] else nil
						if
							entry == nil
							or entry.type ~= entryField.type
							or entry.datatype ~= entryField.datatype
							or not equalList(entry.options, entryField.options)
							or (definition ~= nil and not Design.document.applies(target, definition, key))
						then
							fields[key] = nil
							break
						end
						if not equalValue(common, effective(target, key)) then
							mixed[key] = true
						end
					end
					props[key] = if mixed[key] or common == nil then nil else common
				end
			end
			local header = block("Header", 72)
			Theme.pad(header, size.gutter, size.gutter, 10, 10)
			local badge = set(Theme.frame("Badge", color.accentSoft), {
				Size = udim2(0, 28, 0, 28),
				AnchorPoint = vec2(0, 0.5),
				Position = udim2(0, 0, 0.5, 0),
				Parent = header,
			})
			Theme.corner(badge, 6)
			set(Theme.label(Theme.glyph[node.kind] or "◇", color.accent, 14, Theme.font.bold), {
				Size = udim2(1, 0, 1, 0),
				TextXAlignment = enum("TextXAlignment", "Center"),
				Parent = badge,
			})
			set(
				field(if #ids > 1 then `{#ids} selected` else node.name, function(text: string)
					session.rename(text)
				end),
				{
					Name = "NodeName",
					BackgroundTransparency = 1,
					TextSize = size.title,
					FontFace = Theme.font.bold,
					Size = udim2(1, -36, 0, 26),
					Position = udim2(0, 36, 0, 0),
					Parent = header,
				}
			)
			Theme.place(
				Theme.label(node.kind, color.tertiary, size.small),
				header,
				udim2(1, -44, 0, 24),
				udim2(0, 44, 0, 26)
			)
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
			local function row(key: string, title: string): (Compose.Node, Compose.Node)
				local frame = block(key, 40)
				Theme.pad(frame, size.gutter)
				local caption = set(Theme.label(title, color.secondary, size.small), {
					Name = "Label",
					Size = udim2(0, LABEL - 6, 1, 0),
					TextWrapped = true,
					TextTruncate = enum("TextTruncate", "AtEnd"),
					Parent = frame,
				})
				return frame, caption
			end
			if session.library.tags ~= nil then
				local tagRow = row("Tags", "Style tags")
				set(
					field(table.concat(node.tags or {}, ", "), function(text: string)
						local tags: { string } = {}
						for tag in string.gmatch(text, "[^,%s]+") do
							tags[#tags + 1] = tag
						end
						session.tag(if #tags > 0 then tags else nil)
					end, true),
					{ PlaceholderText = "None", Size = udim2(1, 0, 1, 0), Parent = editorSlot(tagRow) }
				)
			end
			if #ids == 1 and kind and kind.children == "template" then
				section "Data"
				local lists: { string } = {}
				for _, input in value.contract.inputs do
					if input.type == "list" then
						lists[#lists + 1] = input.id
					end
				end
				local bind = node.bind
				local slot = editorSlot(row("List", "Source"))
				local control = if #lists > 0
					then segmented(lists, if bind then bind.from else nil, function(chosen: string)
						session.bind { from = chosen, key = if bind then bind.key else "id" }
					end)
					else Theme.label("No list inputs", color.tertiary, size.small)
				Theme.place(control, slot, udim2(1, 0, 1, 0))
				if bind then
					local keyBox = field(bind.key, function(text: string)
						session.bind { from = bind.from, key = text }
					end, true)
					Theme.place(keyBox, editorSlot(row("Key", "Key")), udim2(1, 0, 1, 0))
				end
			end
			local grouped: { [string]: { string } } = {}
			local extra: { string } = {}
			local advancedKeys: { string } = {}
			for key, entry in fields do
				if #ids == 1 and kind and not Design.document.applies(node, kind, key) then
					continue
				end
				if entry.advanced and node.props[key] == nil then
					advancedKeys[#advancedKeys + 1] = key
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
			table.sort(extra)
			local sequence = table.clone(GROUPS)
			for _, group in extra do
				sequence[#sequence + 1] = group
			end
			local function renderGroups(sequenceList: { string }, groupedKeys: { [string]: { string } })
				for _, group in sequenceList do
					local keys = groupedKeys[group]
					if keys == nil then
						continue
					end
					table.sort(keys, function(left: string, right: string): boolean
						local a, b = fields[left].order or math.huge, fields[right].order or math.huge
						return if a == b then left < right else a < b
					end)
					section(group)
					for _, key in keys do
						local entry = fields[key]
						local property = node.props[key]
						local line, caption =
							row(key, (entry.label or humanize(key)) .. if mixed[key] then " (Mixed)" else "")
						local slot = editorSlot(line)
						local literal = if property then property.literal else nil
						local contentKind = session.library.contentKind
						if property and literal == nil then
							local named = if property.node then Design.document.find(value.root, property.node) else nil
							local pill = set(
								pressable("Binding", color.accentSoft, color.hover, function()
									session.change(key, nil)
								end),
								{
									Size = udim2(1, 0, 1, 0),
									Text = glyphOf(property) .. "  " .. if named
										then "◎ " .. named.name
										else describe(property),
									TextColor3 = color.accent,
									FontFace = Theme.font.bold,
									TextXAlignment = enum("TextXAlignment", "Left"),
									TextTruncate = enum("TextTruncate", "AtEnd"),
									Parent = slot,
								}
							)
							Theme.pad(pill, 8)
						elseif entry.type == "boolean" then
							local fallback = entry.default
							local defaults = if kind then kind.defaults else nil
							if fallback == nil and defaults then
								fallback = defaults[key]
							end
							local on = if literal ~= nil then literal == true else fallback == true
							set(
								toggle(on, literal ~= nil, function()
									session.change(key, { literal = not on })
								end),
								{ AnchorPoint = vec2(0, 0.5), Position = udim2(0, 0, 0.5, 0), Parent = slot }
							)
						elseif entry.type == "choice" and #(entry.options or {}) > 3 then
							local list = entry.options or {}
							local current = if type(literal) == "string" then literal else nil
							local picker = set(
								pressable("Picker", color.field, color.hover, function()
									local at = if current then table.find(list, current) or 0 else 0
									session.change(key, { literal = list[at % #list + 1] })
								end),
								{
									Size = udim2(1, 0, 1, 0),
									Text = (if current then humanize(current) else "Auto") .. "  ▾",
									TextColor3 = if current then color.text else color.tertiary,
									TextXAlignment = enum("TextXAlignment", "Left"),
									Parent = slot,
								}
							)
							Theme.pad(picker, 8)
						elseif entry.type == "choice" then
							local picker = segmented(
								entry.options or {},
								if type(literal) == "string" then literal else nil,
								function(chosen: string)
									session.change(key, { literal = chosen })
								end
							)
							Theme.place(picker, slot, udim2(1, 0, 1, 0))
						elseif entry.type == "number" then
							local box = set(
								field(
									if type(literal) == "number" then tostring(literal) else "",
									function(text: string)
										local num = tonumber(text)
										if num then
											session.change(key, { literal = num })
										elseif text == "" then
											session.change(key, nil)
										end
									end,
									true
								),
								{ PlaceholderText = "Auto", Size = udim2(1, 0, 1, 0), Parent = slot }
							)
							ui.set(caption, "Active", true)
							track {
								ui.connect(caption, "InputBegan", function(input: Compose.Node)
									if ui.get(input, "UserInputType") == enum("UserInputType", "MouseButton1") then
										local measured = if settings.measure then settings.measure(id, key) else nil
										local start = if type(literal) == "number"
											then literal
											else tonumber(ui.text(box, "Text")) or math.round(measured or 0)
										scrub = {
											key = key,
											box = box,
											from = ui.xy(input, "Position").X,
											start = start,
											value = start,
										}
									end
								end),
								ui.connect(caption, "MouseEnter", function()
									ui.set(caption, "TextColor3", color.text)
								end),
								ui.connect(caption, "MouseLeave", function()
									ui.set(caption, "TextColor3", color.secondary)
								end),
							}
						elseif entry.type == "color" then
							local text = if type(literal) == "string" then literal else ""
							local box = set(
								field(text, function(changed: string)
									session.change(key, if changed == "" then nil else { literal = changed })
								end, true),
								{ PlaceholderText = "None", Size = udim2(1, 0, 1, 0), Parent = slot }
							)
							Theme.pad(box, 30, 8)
							local swatch = set(Theme.frame("Swatch", hex(text) or color.field), {
								Size = udim2(0, 14, 0, 14),
								AnchorPoint = vec2(0, 0.5),
								Position = udim2(0, -22, 0.5, 0),
								Parent = box,
							})
							Theme.corner(swatch, 3)
							Theme.stroke(swatch, color.white, 1, if hex(text) then 0.85 else 0.6)
						elseif entry.type == "vector3" then
							local components: { number } = { 0, 0, 0 }
							if type(literal) == "table" then
								for index = 1, 3 do
									local component = literal[index]
									components[index] = if type(component) == "number" then component else 0
								end
							end
							ui.set(
								Theme.list(slot, enum("FillDirection", "Horizontal"), 4),
								"HorizontalFlex",
								enum("UIFlexAlignment", "Fill")
							)
							for index, axis in { "X", "Y", "Z" } do
								local cell = set(
									field(tostring(components[index]), function(text: string)
										local num = tonumber(text)
										if num then
											session.change(key, function(target: Design.Node): Design.Value
												local current = if target.props[key]
													then target.props[key].literal
													else nil
												local nextValue: { [string | number]: Design.Literal } = {}
												for position = 1, 3 do
													local component = if type(current) == "table"
														then current[position]
														else nil
													nextValue[position] = if position == index
														then num
														else component or components[position]
												end
												return { literal = nextValue }
											end)
										end
									end, true),
									{ Name = axis, LayoutOrder = index, Size = udim2(0, 0, 1, 0), Parent = slot }
								)
								Theme.pad(cell, 16, 4)
								Theme.place(
									Theme.label(axis, color.tertiary, size.small, Theme.font.bold),
									cell,
									udim2(0, 10, 1, 0),
									udim2(0, -12, 0, 0)
								)
							end
						elseif entry.type == "string" then
							Theme.place(
								field(if type(literal) == "string" then literal else "", function(text: string)
									session.change(key, if text == "" then nil else { literal = text })
								end),
								slot,
								udim2(1, 0, 1, 0)
							)
						elseif
							entry.type == "datatype"
							and entry.datatype ~= nil
							and Datatype.arity[entry.datatype] ~= nil
						then
							local arity = Datatype.arity[entry.datatype]
							local defaults = if kind then kind.defaults else nil
							local fallback = if defaults then defaults[key] else entry.default
							local current = if type(literal) == "table"
								then literal
								elseif type(fallback) == "table" then fallback
								else {}
							local components: { [string | number]: Design.Literal } = {}
							for index = 1, arity do
								components[index] = current[index] or 0
							end
							ui.set(line, "Size", udim2(1, 0, 0, arity * 32))
							Theme.list(slot, enum("FillDirection", "Vertical"), 4)
							for index = 1, arity do
								local component = components[index]
								local name = Datatype.token(component)
								local cell = set(Theme.frame(`Component{index}`), {
									LayoutOrder = index,
									Size = udim2(1, 0, 0, 28),
									Parent = slot,
								})
								Theme.place(
									Theme.label(tostring(index), color.tertiary, size.small),
									cell,
									udim2(0, 14, 1, 0)
								)
								local function change(nextVal: Design.Literal)
									local changed = table.clone(components)
									changed[index] = nextVal
									session.change(key, { literal = changed })
								end
								set(
									field(name or tostring(component), function(text: string)
										local num = tonumber(text)
										if num then
											change(num)
										elseif text == "" then
											change(0)
										end
									end, true),
									{
										Size = udim2(1, if entry.tokens and #tokens > 0 then -38 else -18, 1, 0),
										Position = udim2(0, 18, 0, 0),
										TextColor3 = if name then color.accent else color.text,
										Parent = cell,
									}
								)
								if entry.tokens and #tokens > 0 then
									set(
										pressable("Bind", color.panel, color.hover, function()
											local at = if name then table.find(tokens, name) or 0 else 0
											local reference: { [string | number]: Design.Literal } =
												{ token = tokens[at % #tokens + 1] }
											change(reference)
										end, 1),
										{
											Size = udim2(0, 20, 1, 0),
											Position = udim2(1, -20, 0, 0),
											Text = "◆",
											TextColor3 = if name then color.accent else color.tertiary,
											Parent = cell,
										}
									)
								end
							end
						elseif entry.type == "value" or entry.type == "datatype" then
							Theme.place(
								field(if literal ~= nil then Design.literal(literal) else "", function(text: string)
									if text == "" then
										session.change(key, nil)
										return
									end
									local parsed, result = pcall(Design.parseLiteral, text)
									if parsed then
										session.change(key, { literal = result })
									else
										session.problem:set(`{entry.label or humanize(key)}: {result}`)
									end
								end, true),
								slot,
								udim2(1, 0, 1, 0)
							)
						elseif
							entry.type == "content"
							and type(literal) == "table"
							and type(literal["$template"]) == "string"
						then
							local childId: string = literal["$template"]
							local found = Design.document.find(value.root, childId)
							set(
								pressable("OpenContent", color.accentSoft, color.hover, function()
									session.select(childId)
								end),
								{
									Size = udim2(1, 0, 1, 0),
									Text = "◇ " .. (if found then found.name else childId),
									TextColor3 = color.accent,
									Parent = slot,
								}
							)
						elseif entry.type == "content" and contentKind ~= nil then
							set(
								pressable("AddContent", color.panel, color.hover, function()
									session.content(key, contentKind)
								end),
								{
									Size = udim2(1, 0, 1, 0),
									Text = "+ " .. contentKind,
									TextColor3 = color.accent,
									Parent = slot,
								}
							)
						else
							Theme.place(Theme.label("Not bound", color.tertiary, size.small), slot, udim2(1, 0, 1, 0))
						end
						local available = choices(value, entry, tokens)
						if mixed[key] then
							for _, control in ui.descendants(slot) do
								if ui.isA(control, "TextBox") then
									set(control, { Text = "", PlaceholderText = "Mixed" })
								end
							end
						end
						if #available > 0 then
							local bound = property ~= nil and literal == nil
							set(
								pressable("Bind", color.panel, color.hover, function()
									local at = 0
									for index, option in available do
										if same(property, option) then
											at = index
										end
									end
									local chosen = table.clone(available[at % #available + 1])
									local follows = chosen.input ~= nil or chosen.state ~= nil or chosen.item ~= nil
									chosen.motion = if property and follows then property.motion else nil
									session.change(key, chosen)
								end, 1),
								{
									Size = udim2(0, 24, 0, 24),
									AnchorPoint = vec2(1, 0.5),
									Position = udim2(1, 0, 0.5, 0),
									Text = if entry.type == "event" then "⚡" elseif entry.tokens then "◆" else "⛓",
									FontFace = Theme.font.bold,
									TextColor3 = if bound then color.accent else color.tertiary,
									Parent = line,
								}
							)
						end
						local motion = session.library.motion
						if
							motion ~= nil
							and property ~= nil
							and (property.input ~= nil or property.state ~= nil or property.item ~= nil)
						then
							local current, roles = property, motion.roles
							set(
								pressable("Motion", color.panel, color.hover, function()
									local at = if current.motion then table.find(roles, current.motion) or 0 else 0
									local moved = table.clone(current)
									moved.motion = roles[at + 1]
									session.change(key, moved)
								end, 1),
								{
									Size = udim2(0, 24, 0, 24),
									AnchorPoint = vec2(1, 0.5),
									Position = udim2(1, -28, 0.5, 0),
									Text = "〜",
									FontFace = Theme.font.bold,
									TextColor3 = if current.motion then color.accent else color.tertiary,
									Parent = line,
								}
							)
						end
					end
				end
			end
			renderGroups(sequence, grouped)
			if #advancedKeys > 0 then
				local toggleFrame = block("AdvancedToggle", 36)
				set(
					pressable("Advanced", color.raised, color.hover, function()
						showAdvanced:set(not showAdvanced:peek())
					end),
					{
						Text = if advancedOpen
							then `Advanced  ▾  {#advancedKeys}`
							else `Advanced  ▸  {#advancedKeys}`,
						TextColor3 = color.secondary,
						FontFace = Theme.font.bold,
						Size = udim2(1, -2 * size.gutter, 0, 28),
						Position = udim2(0, size.gutter, 0, 4),
						TextXAlignment = enum("TextXAlignment", "Left"),
						Parent = toggleFrame,
					}
				)
				if advancedOpen then
					renderGroups({ "Advanced" }, { Advanced = advancedKeys })
				end
			end
			local sequences, play = value.sequences, settings.play
			if sequences and play then
				local heading = block("Sequences", 28)
				set(Theme.label("Sequences", color.secondary, size.small, Theme.font.bold), {
					Size = udim2(1, -2 * size.gutter, 1, 0),
					Position = udim2(0, size.gutter, 0, 0),
					Parent = heading,
				})
				for _, entry in sequences do
					local strip = block("Sequence", 32)
					local sequenceId = entry.id
					local steps = #entry.steps
					set(
						pressable("Play", color.raised, color.hover, function()
							play(sequenceId)
						end),
						{
							Text = `▶  {sequenceId}   {steps} {if steps == 1 then "step" else "steps"}{if entry.autoplay
								then "  ·  on show"
								else ""}`,
							TextColor3 = color.text,
							TextXAlignment = enum("TextXAlignment", "Left"),
							Size = udim2(1, -2 * size.gutter, 0, 28),
							Position = udim2(0, size.gutter, 0, 2),
							Parent = strip,
						}
					)
				end
			end
			block("End", 16)
		end
		local root = Compose.createRootOwner(function()
			Compose.watch(function(use: Compose.Use)
				render(use(session.document), use(session.selected), use(session.selection), use(showAdvanced))
			end)
		end, ui.runtime.reactor)
		local release = Compose.owner.own(ui.owner, root.dispose)
		return {
			root = scroller,
			dispose = function()
				release()
				scrubMoved:Disconnect()
				scrubEnded:Disconnect()
				clear()
				ui.destroy(scroller)
			end,
		}
	end
end
