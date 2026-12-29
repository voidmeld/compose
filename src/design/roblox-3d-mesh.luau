--!strict

local Compose = require "../core"
local Design = require "./types"
local Fields = require "./roblox-3d-fields"
local UI = require "./ui"
local Values = require "./roblox-3d-values"
local apply = require "./apply-property"

type Props = { [string]: Design.Resolved }
type Build = (props: Props, children: { unknown }, name: string) -> unknown

return function(
	ui: UI.UI,
	values: Values.Values,
	capacity: number,
	followers: { [Compose.Node]: true }
): { MeshPart: Build, SurfaceAppearance: Build }
	local text, setMany, bind = values.text, values.setMany, values.bind
	local sources: { [string]: unknown } = {}
	local slots: { string } = {}
	local cursor = 1
	local function destroy(source: unknown)
		pcall(function()
			ui.call(source, "Destroy")
		end)
	end
	if capacity > 0 then
		Compose.cleanup(function()
			capacity = 0
			for _, source in sources do
				destroy(source)
			end
			table.clear(sources)
			table.clear(slots)
		end)
	end
	local function retain(uri: string, source: unknown)
		if capacity == 0 or sources[uri] ~= nil then
			destroy(source)
			return
		end
		local older = slots[cursor]
		if older then
			destroy(sources[older])
			sources[older] = nil
		end
		slots[cursor], sources[uri] = uri, source
		cursor = cursor % capacity + 1
	end
	return {
		MeshPart = function(props: Props, children: { unknown }): unknown
			local part = values.holding("MeshPart", children)
			local load = ui.values.mesh
			local texture, generation = "", 0
			local status = Compose.cell(if props.meshId then "loading" else "fallback")
			ui.runtime.decorate(part, { Attributes = { MeshStatus = status } })
			local block: Compose.Node? = nil
			if props.fallback then
				local fallback = ui.new "Part"
				setMany(fallback, {
					Name = "Fallback",
					Anchored = false,
					Massless = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
				})
				setMany(ui.new "WeldConstraint", { Part0 = part, Part1 = fallback, Parent = fallback })
				followers[fallback] = true
				block = fallback
			end
			apply(props.meshId, function(value: Design.Literal?)
				local uri = text(value) or ""
				generation += 1
				if load == nil or uri == "" then
					local written = pcall(ui.set, part, "MeshId", uri)
					status:set(if written and uri ~= "" then "ready" else "fallback")
					return
				end
				status:set "loading"
				local current, loader: (string) -> unknown = generation, load
				local function install(source: unknown): boolean
					local applied = pcall(function()
						ui.call(part, "ApplyMesh", source)
					end)
					pcall(ui.set, part, "TextureID", texture)
					status:set(if applied then "ready" else "fallback")
					return applied
				end
				if sources[uri] ~= nil then
					install(sources[uri])
					return
				end
				ui.runtime.scheduler().after(0, function()
					if current ~= generation then
						return
					end
					if sources[uri] ~= nil then
						install(sources[uri])
						return
					end
					local loaded, source = pcall(loader, uri)
					if not loaded or source == nil then
						if current == generation then
							status:set "fallback"
						end
						return
					end
					if current == generation and install(source) then
						retain(uri, source)
					else
						destroy(source)
					end
				end)
			end)
			apply(props.textureId, function(value: Design.Literal?)
				texture = text(value) or ""
				pcall(ui.set, part, "TextureID", texture)
			end)
			bind(part, props, Fields.fidelity)
			local surfaceProps = props
			if load and props.meshId then
				local transparency = props.transparency
				surfaceProps = table.clone(props)
				surfaceProps.transparency = {
					readable = Compose.formula(function(use: Compose.Use): Design.Literal?
						if use(status) == "loading" then
							return 1
						end
						local live = if transparency then transparency.readable else nil
						return if live then use(live) elseif transparency then transparency.literal else 0
					end),
				}
			end
			values.body(part, surfaceProps)
			if block then
				local fallback = block
				bind(fallback, props, Fields.finish)
				local wanted = Compose.cell(false)
				apply(props.fallback, function(value: Design.Literal?)
					wanted:set(value == true)
				end)
				Compose.watch(function(use: Compose.Use)
					local shown = use(wanted) and use(status) ~= "ready"
					if shown then
						ui.set(fallback, "CFrame", ui.get(part, "CFrame"))
					end
					ui.set(fallback, "Parent", if shown then part else nil)
				end)
			end
			return part
		end,
		SurfaceAppearance = function(props: Props, _children: { unknown }, label: string): unknown
			local appearance = ui.new "SurfaceAppearance"
			local load = ui.values.surfaceAppearance
			local owner, timers = assert(Compose.currentOwner()), ui.runtime.scheduler()
			local maps: { [string]: string } = {}
			local current, held: Compose.Owner?, generation = appearance, nil, 0
			bind(appearance, props, Fields.appearanceStyle)
			for key, map in Fields.mapSpec.bindings do
				local property = map.property
				apply(props[key], function(value: Design.Literal?)
					local uri = text(value) or ""
					maps[property] = if uri ~= "" then uri else nil
					if load == nil then
						pcall(ui.set, appearance, property, uri)
						return
					end
					generation += 1
					local requested, loader: ({ [string]: string }) -> unknown = generation, load
					timers.replace("maps", 0, function()
						local parent, previous, request = ui.get(current, "Parent"), held, table.clone(maps)
						if next(request) == nil then
							ui.set(current, "Parent", nil)
							ui.set(appearance, "Parent", parent)
							current, held = appearance, nil
						else
							local loaded, made = pcall(loader, request)
							if not loaded or made == nil then
								return
							end
							if requested ~= generation then
								destroy(made)
								return
							end
							parent, previous = ui.get(current, "Parent"), held
							local scope = Compose.owner.createChild(owner)
							Compose.withOwner(scope, function()
								local adopted = ui.runtime.adopt(ui.node(made))
								ui.set(adopted, "Name", label)
								bind(adopted, props, Fields.appearanceStyle)
								ui.set(current, "Parent", nil)
								ui.set(adopted, "Parent", parent)
								current = adopted
							end)
							held = scope
						end
						if previous then
							Compose.owner.dispose(previous)
						end
					end)
				end)
			end
			return appearance
		end,
	}
end
