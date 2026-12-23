--!strict

local UI = require "./ui"
local Compose = require "../src/core"
local Design = require "../src/design"

export type LibraryPanel = { root: Compose.Node, filter: (text: string) -> (), dispose: () -> () }

return function(ui: UI.UI)
	local Theme = require "./theme"(ui)
	local set, color, size = Theme.set, Theme.color, Theme.size
	local udim2, enum = ui.values.udim2, ui.values.enum

	return function(session: Design.Session, parent: Compose.Node): LibraryPanel
		local library = session.library
		local connections: { UI.Connection } = {}
		local root = Theme.frame "DesignLibrary"
		Theme.place(root, parent, udim2(1, 0, 1, 0))
		local search = set(Theme.field "", {
			Name = "Search",
			Position = udim2(0, 8, 0, 4),
			Size = udim2(1, -16, 0, size.row),
			PlaceholderText = "Search",
			Parent = root,
		})
		local scroller = set(Theme.scroller "Kinds", {
			Position = udim2(0, 0, 0, size.row + 8),
			Size = udim2(1, 0, 1, -(size.row + 8)),
			Parent = root,
		})
		Theme.list(scroller, enum("FillDirection", "Vertical"), 1)
		Theme.pad(scroller, 8, 8, 4, 8)

		local groups: { [string]: { string } } = {}
		local order: { string } = {}
		for name, kind in library.kinds do
			local category = kind.category or "Library"
			local members = groups[category]
			if members == nil then
				members = {}
				groups[category] = members
				order[#order + 1] = category
			end
			members[#members + 1] = name
		end
		local preferred = library.categories or {}
		table.sort(order, function(left: string, right: string): boolean
			local a, b = table.find(preferred, left), table.find(preferred, right)
			if a and b then
				return a < b
			elseif a or b then
				return a ~= nil
			end
			return left < right
		end)

		type Entry = { name: string, button: Compose.Node, header: Compose.Node }
		local entries: { Entry } = {}
		local headers: { [string]: Compose.Node } = {}
		local layout = 0
		for _, category in order do
			local members = groups[category]
			table.sort(members)
			layout += 1
			local header = set(Theme.label(category, color.tertiary, size.small, Theme.font.bold), {
				Name = category,
				Size = udim2(1, 0, 0, size.row),
				LayoutOrder = layout,
				Parent = scroller,
			})
			headers[category] = header
			for _, name in members do
				layout += 1
				local button = set(Theme.button(name, ""), {
					Size = udim2(1, 0, 0, size.row),
					BackgroundColor3 = color.hover,
					LayoutOrder = layout,
					Parent = scroller,
				})
				Theme.corner(button, 4)
				set(Theme.label(Theme.glyph[name] or "◇", color.tertiary, size.small, Theme.font.bold), {
					Name = "Glyph",
					Size = udim2(0, 16, 1, 0),
					TextXAlignment = enum("TextXAlignment", "Center"),
					Parent = button,
				})
				set(Theme.label(name, color.secondary, size.text), {
					Name = "Title",
					Size = udim2(1, -22, 1, 0),
					Position = udim2(0, 22, 0, 0),
					Parent = button,
				})
				for _, connection in Theme.hover(button, color.panel, color.hover, 1) do
					connections[#connections + 1] = connection
				end
				connections[#connections + 1] = ui.connect(button, "Activated", function()
					session.insert(name)
				end)
				entries[#entries + 1] = { name = name, button = button, header = header }
			end
		end

		local function filter(text: string)
			local needle = string.lower(text)
			local shown: { [Compose.Node]: boolean } = {}
			for _, entry in entries do
				local visible = needle == "" or string.find(string.lower(entry.name), needle, 1, true) ~= nil
				ui.set(entry.button, "Visible", visible)
				if visible then
					shown[entry.header] = true
				end
			end
			for _, header in headers do
				ui.set(header, "Visible", shown[header] == true)
			end
		end

		connections[#connections + 1] = ui.changed(search, "Text", function()
			filter(ui.text(search, "Text"))
		end)

		return {
			root = root,
			filter = filter,
			dispose = function()
				for _, connection in connections do
					connection:Disconnect()
				end
				table.clear(connections)
				ui.destroy(root)
			end,
		}
	end
end
