--!strict

local Compose = require "../src/core"
local Devices = require "./devices"
local UI = require "./ui"

export type Variant = { title: string, source: string }
export type Draft = { message: string, variants: { Variant }, pick: (number) -> string, discard: (() -> ())? }
export type Render = (string, Devices.Profile, Compose.Node) -> () -> ()

return function(ui: UI.UI, parent: Compose.Node, device: Devices.Profile, draft: Draft, render: Render, close: () -> ())
	assert(#draft.variants == 2 or #draft.variants == 3, "Compare two or three Design drafts")
	local Theme = require "./theme"(ui)
	local set, udim2 = Theme.set, ui.values.udim2
	local root = Theme.frame("DesignDrafts", Theme.color.canvas)
	Theme.place(root, parent, udim2(1, 0, 1, -140))
	local status = set(Theme.label("Drafts · Choose one to save", Theme.color.secondary, Theme.size.small), {
		Name = "DraftStatus",
		Size = udim2(1, -152, 0, 32),
		Parent = root,
	})
	local discard = Theme.button("DiscardDrafts", "Discard drafts")
	Theme.place(discard, root, udim2(0, 140, 0, 32), udim2(1, -140, 0, 0))
	local body = Theme.frame "DraftComparison"
	Theme.place(body, root, udim2(1, 0, 1, -40), udim2(0, 0, 0, 40))
	Theme.list(body, ui.values.enum("FillDirection", "Horizontal"), 12)
	local releases: { () -> () } = {}
	local connections: { UI.Connection } = {}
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
	connections[#connections + 1] = ui.connect(discard, "Activated", function()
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
		for _, connection in connections do
			connection:Disconnect()
		end
		for _, release in releases do
			release()
		end
		ui.destroy(root)
	end
	local ok, failure = pcall(function()
		local count = #draft.variants
		for index, variant in draft.variants do
			local card = set(Theme.frame("Draft" .. index, Theme.color.panel), {
				LayoutOrder = index,
				Size = udim2(1 / count, -12 * (count - 1) / count, 1, 0),
				Parent = body,
			})
			Theme.place(
				Theme.label(variant.title, Theme.color.text, Theme.size.text, Theme.font.bold),
				card,
				udim2(1, 0, 0, 28)
			)
			local preview = Theme.frame "DraftPreview"
			Theme.place(preview, card, udim2(1, 0, 1, -76), udim2(0, 0, 0, 32))
			releases[#releases + 1] = render(variant.source, device, preview)
			local pick = set(Theme.button("ChooseVariant", "Choose this variant", Theme.color.white), {
				BackgroundTransparency = 0,
				BackgroundColor3 = Theme.color.accent,
				Size = udim2(1, -16, 0, 32),
				Position = udim2(0, 8, 1, -36),
				Parent = card,
			})
			connections[#connections + 1] = ui.connect(pick, "Activated", function()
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
