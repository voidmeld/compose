--!strict
local Compose = require "../src/core"
local TestScene = require "../test-scene"
type Member = { id: number, name: string, pose: number, fade: number, tint: number }
type Store = { members: { Member }, daylight: boolean, listeners: { (Store) -> () } }

local function memberId(m: Member): number
	return m.id
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors
	test.declareEvent("Button", "Activated")
	local overlay = test.makeNode "Overlay"
	local store: Store = {
		members = {
			{ id = 1, name = "ada", pose = 10, fade = 0, tint = 200 },
			{ id = 2, name = "grace", pose = 20, fade = 0, tint = 40 },
		},
		daylight = true,
		listeners = {},
	}
	local function Marker(member: Compose.ReadOnlyValue<Member>, index: Compose.ReadOnlyValue<number>)
		return Host.Part {
			LayoutOrder = index,
			[Compose.group { "Pose", "Fade", "Tint" }] = function(use)
				local it = use(member)
				return it.pose, it.fade, it.tint
			end,
		}
	end
	local function Summary(members: Compose.ReadOnlyValue<{ Member }>)
		local expanded = Compose.cell(false)
		return Host.Frame "Summary" {
			Host.Button "Toggle" {
				Text = function(use: Compose.Use)
					return if use(expanded) then "Hide" else ("%d present"):format(#use(members))
				end,
				[Compose.event "Activated"] = function()
					expanded:set(not expanded:peek())
				end,
			},
			Compose.show(expanded, function()
				return Host.Frame "Rows" {
					Compose.keyed {
						from = members,
						key = memberId,
						render = function(member, index)
							return Host.Label {
								LayoutOrder = index,
								Text = function(use)
									return use(member).name
								end,
							}
						end,
					},
				}
			end),
		}
	end
	local function World()
		local members, daylight = Compose.cell(store.members), Compose.cell(store.daylight)
		local function onChange(s: Store)
			runtime:batch(function()
				members:set(s.members)
				daylight:set(s.daylight)
			end)
		end
		table.insert(store.listeners, onChange)
		Compose.cleanup(function()
			local at = table.find(store.listeners, onChange)
			if at ~= nil then
				table.remove(store.listeners, at)
			end
		end)
		return Host.Model "World" {
			Host.Part "Ground" { Anchored = true },
			Host.Part "SunLamp" {
				Anchored = true,
				Host.Attachment "Emitter" {
					Host.PointLight "Sun" {
						Brightness = function(use)
							return if use(daylight) then 3 else 0.4
						end,
					},
				},
			},
			Host.Folder "Members" { Compose.keyed { from = members, render = Marker, key = memberId } },
			Compose.portal(overlay, function()
				return { Host.ScreenGui "SummaryGui" { Summary(members) } }
			end),
		}
	end

	local dispose, world = runtime.mount(World, test.root)
	local function child(parent: Compose.Node, name: string): Compose.Node
		for _, c in test.childrenOf(parent) do
			if Compose.labelOf(c) == name or test.propertyOf(c, "Name") == name then
				return c
			end
		end
		error(("no child %q"):format(name))
	end
	local sun = child(child(child(world, "SunLamp"), "Emitter"), "Sun")
	local summary = child(child(overlay, "SummaryGui"), "Summary")
	local labelled = Compose.labelOf(sun)
	store.members = {
		{ id = 2, name = "grace", pose = 21, fade = 0.5, tint = 40 },
		{ id = 3, name = "alan", pose = 30, fade = 0, tint = 90 },
		{ id = 1, name = "ada", pose = 11, fade = 0, tint = 200 },
	}
	store.daylight = false
	for _, listener in table.clone(store.listeners) do
		listener(store)
	end
	runtime:settle()
	local brightness, markers = test.propertyOf(sun, "Brightness"), #test.childrenOf(child(world, "Members"))
	test.dispatch(child(summary, "Toggle"), "Activated")
	runtime:settle()
	local rows = #test.childrenOf(child(summary, "Rows"))
	dispose()
	assert(
		test.isAlive(overlay) and #test.childrenOf(overlay) == 0 and test.liveNodes() == 2 and #store.listeners == 0,
		"cleanup mismatch"
	)
	return ("%s | brightness=%s | markers=%d | rows=%d | listeners=%d"):format(
		tostring(labelled),
		tostring(brightness),
		markers,
		rows,
		#store.listeners
	)
end

return {
	name = "store-scene",
	what = "a whole scene: a root that owns external state, local component state, a keyed collection, and one mount",
	expected = "Sun | brightness=0.4 | markers=3 | rows=3 | listeners=0",
	run = run,
}
