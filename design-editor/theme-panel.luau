--!strict

local Compose = require "../src/core"
local UI = require "./ui"

export type Value = string | number
export type Field = {
	id: string,
	label: string,
	kind: "color" | "type" | "spacing",
	read: (Compose.Use) -> Value,
	minimum: number?,
	maximum: number?,
}
export type Store = { fields: { Field }, write: (string, Value) -> boolean }

local function isValid(field: Field, value: Value?): boolean
	return if field.kind == "color"
		then type(value) == "string" and string.match(value, "^#%x%x%x%x%x%x$") ~= nil
		else type(value) == "number"
			and value == value
			and value >= (field.minimum or 0)
			and value <= (field.maximum or 512)
end

local function create(ui: UI.UI, parent: Compose.Node, store: Store)
	local Theme = require "./theme"(ui)
	local set, udim2 = Theme.set, ui.values.udim2
	local root = set(Theme.scroller "DesignTheme", { Size = udim2(1, 0, 1, 0), Visible = false, Parent = parent })
	Theme.pad(root, 12, 12, 4, 12)
	Theme.list(root, ui.values.enum("FillDirection", "Vertical"), 8)
	local status = set(Theme.label("Shared tokens", Theme.color.secondary, Theme.size.small), {
		Name = "ThemeStatus",
		Size = udim2(1, 0, 0, 24),
		LayoutOrder = 0,
		Parent = root,
	})
	local connections: { UI.Connection } = {}
	local disposed = false
	local function write(id: string, value: Value)
		assert(not disposed, "Theme is closed")
		local selected: Field? = nil
		for _, field in store.fields do
			if field.id == id then
				selected = field
				break
			end
		end
		local field = assert(selected, "Unknown theme token: " .. id)
		assert(isValid(field, value), "Enter #RRGGBB or a value within the token's range")
		assert(store.write(id, value), "Token change failed; source preserved")
		ui.set(status, "Text", "Shared tokens saved")
	end
	local owner = Compose.createRootOwner(function()
		for index, field in store.fields do
			local row = set(Theme.frame(field.id), { Size = udim2(1, 0, 0, 60), LayoutOrder = index, Parent = root })
			Theme.place(Theme.label(field.label, Theme.color.secondary, Theme.size.small), row, udim2(1, 0, 0, 24))
			local input = set(Theme.field "", {
				Name = "TokenValue",
				Size = udim2(1, 0, 0, 32),
				Position = udim2(0, 0, 0, 26),
				Parent = row,
			})
			Compose.watch(function(use: Compose.Use)
				ui.set(input, "Text", tostring(field.read(use)))
			end)
			connections[#connections + 1] = ui.connect(input, "FocusLost", function()
				local text = ui.text(input, "Text")
				local value: Value? = if field.kind == "color" then string.upper(text) else tonumber(text)
				if not isValid(field, value) or value == nil then
					ui.set(status, "Text", "Enter #RRGGBB or a value within the token's range")
					return
				end
				local chosen = value
				ui.runtime.scheduler(ui.owner).after(0, function()
					if disposed then
						return
					end
					local ok, failure = pcall(write, field.id, chosen)
					if not disposed then
						ui.set(status, "Text", if ok then "Shared tokens saved" else tostring(failure))
					end
				end)
			end)
		end
	end, ui.runtime.reactor)
	local release = Compose.owner.own(ui.owner, owner.dispose)
	return {
		root = root,
		write = write,
		dispose = function()
			disposed = true
			release()
			for _, connection in connections do
				connection:Disconnect()
			end
			ui.destroy(root)
		end,
	}
end

return { create = create }
