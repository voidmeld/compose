--!strict
--!nolint DeprecatedApi

local Compose = require "../../src/core"
local ComposeRoblox = require "../../src/roblox"
local Support = require "./support"

type Readable<T> = Compose.ReadOnlyValue<T>
type Use = Compose.Use

local assertThat, reserve = Support.assertThat, Support.reserve

local checks: { Support.Check } = {
	{
		id = "screen-frame-budget",
		name = "representative screens hold a frame budget on the engine",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local before = #container:GetChildren()
			local report = {}

			do
				local level = Compose.cell(100)
				local mana = Compose.cell(100)
				local cast = Compose.cell(0)
				table.insert(
					report,
					Support.measure(runtime, container, function()
						local bars = table.create(24)
						for index = 1, 24 do
							local source = if index % 3 == 0 then level elseif index % 3 == 1 then mana else cast
							bars[index] = runtime.constructors.Frame {
								LayoutOrder = index,
								Transparency = function(use: Compose.Use)
									return (use(source)) / 100
								end,
							}
						end
						return runtime.constructors.Frame(bars)
					end, function(tick)
						runtime:batch(function()
							level:set(60 + (tick % 40))
							mana:set(50 + (tick % 50))
							cast:set(tick % 100)
						end)
					end, "hud")
				)
			end

			do
				local COUNT = 200
				type LevelItem = { id: number, level: typeof(Compose.cell(0)) }
				local units: { LevelItem } = reserve<<LevelItem>>(COUNT)
				for index = 1, COUNT do
					units[index] = { id = index, level = Compose.cell(index % 100) }
				end
				local entities = Compose.cell(units)
				table.insert(
					report,
					Support.measure(runtime, container, function()
						return runtime.constructors.Frame {
							Compose.keyed {
								from = entities,
								key = function(unit: LevelItem)
									return unit.id
								end,
								render = function(value: Readable<LevelItem>, index: Readable<number>)
									local unit = value:peek()
									return runtime.constructors.Frame {
										LayoutOrder = index,
										Transparency = function(use: Compose.Use)
											return (use(unit.level)) / 100
										end,
									}
								end,
							},
						}
					end, function(tick)
						runtime:batch(function()
							for offset = 0, 9 do
								local at = ((tick * 7 + offset * 13) % COUNT) + 1
								units[at].level:set((tick + offset) % 100)
							end
						end)
					end, ("list(%d)"):format(COUNT))
				)
			end

			do
				local TOTAL, VISIBLE = 2000, 40
				local pool = reserve<<{ id: number, label: number }>>(TOTAL)
				for index = 1, TOTAL do
					pool[index] = { id = index, label = index }
				end
				local logical = Compose.cell(pool)
				local first = Compose.cell(1)
				table.insert(
					report,
					Support.measure(runtime, container, function()
						return runtime.constructors.Frame {
							Compose.OrderedCollection {
								from = logical,
								mode = "windowed",
								viewport = function(use: Compose.Use): Compose.OrderedCollectionViewport
									return { offset = use(first) - 1, size = VISIBLE }
								end,
								layout = { itemSize = 1 },
								key = function(item: { id: number, label: number })
									return item.id
								end,
								render = function(
									value: Readable<{ id: number, label: number }>,
									placement: Readable<{ index: number, row: number, column: number, offset: number, size: number, crossOffset: number, crossSize: number }>
								)
									return runtime.constructors.Frame {
										LayoutOrder = function(use: Use)
											return use(placement).index
										end,
										Name = function(use: Compose.Use): string
											return ("row-%d"):format(use(value).label)
										end,
									}
								end,
							},
						}
					end, function(tick)
						first:set(((tick * 3) % (TOTAL - VISIBLE)) + 1)
					end, ("window(%d of %d)"):format(VISIBLE, TOTAL))
				)
			end

			do
				local COUNT = 100
				local targets: { typeof(Compose.cell(0)) } = reserve<<typeof(Compose.cell(0))>>(COUNT)
				for index = 1, COUNT do
					targets[index] = Compose.cell(0)
				end
				table.insert(
					report,
					Support.measure(runtime, container, function()
						local panels = table.create(COUNT)
						for index = 1, COUNT do
							local moved = runtime.spring(function(use: Compose.Use): number
								return (use(targets[index]))
							end, { period = 0.3, damping = 1 })
							panels[index] = runtime.constructors.Frame {
								LayoutOrder = index,
								Transparency = function(use: Compose.Use)
									return math.clamp((use(moved)), 0, 1)
								end,
							}
						end
						return runtime.constructors.Frame(panels)
					end, function(tick)
						runtime:batch(function()
							for offset = 0, 9 do
								targets[((tick * 11 + offset * 7) % COUNT) + 1]:set(((tick + offset) % 50) / 50)
							end
						end)
					end, ("springs(%d)"):format(COUNT), "retarget")
				)
			end

			local after = #container:GetChildren()
			assertThat(after == before, ("%d child(ren) survived teardown, expected %d"):format(after, before))

			return table.concat(report, "; ")
		end,
	},

	{
		id = "entity-scene-3d",
		name = "a 3D entity scene composes, updates sparsely and tears down on the engine",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local COUNT = 200
			local before = #container:GetChildren()

			type Unit = {
				id: number,
				level: typeof(Compose.cell(0)),
				distance: typeof(Compose.cell(0)),
				visible: typeof(Compose.cell(false)),
				selected: typeof(Compose.cell(false)),
			}
			local units: { Unit } = reserve<<Unit>>(COUNT)
			for index = 1, COUNT do
				units[index] = {
					id = index,
					level = Compose.cell((index % 100) + 1),
					distance = Compose.cell((index * 7) % 400),
					visible = Compose.cell(index % 2 == 0),
					selected = Compose.cell(false),
				}
			end
			local entities = Compose.cell(units)

			local asset = Instance.new "Model"
			asset.Name = "AuthoredProp"
			for index = 1, 8 do
				local piece = Instance.new "Part"
				piece.Name = ("Piece%d"):format(index)
				piece.Anchored = true
				piece.Parent = asset
			end

			local started = os.clock()
			local dispose = runtime.mount(function()
				return runtime.constructors.Folder {
					Name = "World",
					runtime.adopt(asset),
					Compose.keyed {
						from = entities,
						key = function(unit: Unit)
							return unit.id
						end,
						render = function(value: Readable<Unit>)
							local unit = value:peek()
							return runtime.constructors.Model {
								Name = ("Item%d"):format(unit.id),
								runtime.constructors.MeshPart {
									Name = "Body",
									Anchored = true,
									Transparency = function(use: Use)
										return math.clamp((use(use(value).distance)) / 800, 0, 1)
									end,
								},
								runtime.constructors.Attachment {
									Name = "Anchor",
									Compose.show(function(use: Use)
										return (use(use(value).visible))
									end, function()
										return runtime.constructors.BillboardGui {
											Name = "Plate",
											AlwaysOnTop = true,
											runtime.constructors.TextLabel {
												Name = "Health",
												Text = function(use: Compose.Use)
													return tostring(use(use(value).level))
												end,
											},
										}
									end),
								},
								Compose.show(function(use: Use)
									return (use(use(value).selected))
								end, function()
									return runtime.constructors.Highlight {
										Name = "Selected",
										FillTransparency = 0.5,
									}
								end),
							}
						end,
					},
				}
			end, container)
			local cold = os.clock() - started

			local selectedAt = 0
			local frame = Support.medianFrame(function(tick)
				runtime:batch(function()
					for offset = 0, COUNT // 10 - 1 do
						local unit = units[((tick * 13 + offset * 7) % COUNT) + 1]
						unit.level:set(((tick + offset) % 100) + 1)
						unit.distance:set((tick * 3 + offset * 11) % 400)
					end
					local wanted = ((tick * 5) % COUNT) + 1
					if wanted ~= selectedAt then
						if selectedAt ~= 0 then
							units[selectedAt].selected:set(false)
						end
						selectedAt = wanted
						units[wanted].selected:set(true)
					end
				end)
			end)

			local sweepStarted = os.clock()
			runtime:batch(function()
				for index = 1, COUNT // 4 do
					local unit = units[index]
					unit.visible:set(not unit.visible:peek())
				end
			end)
			local sweep = os.clock() - sweepStarted

			local released = os.clock()
			dispose()
			local teardown = os.clock() - released

			local after = #container:GetChildren()
			assertThat(after == before, ("%d child(ren) survived teardown, expected %d"):format(after, before))
			assertThat(asset.Parent == nil, "the adopted asset survived teardown")

			return ("scene(%d) cold %.2f ms, frame %.1f us, sweep %.2f ms, teardown %.2f ms"):format(
				COUNT,
				cold * 1000,
				frame * 1e6,
				sweep * 1000,
				teardown * 1000
			)
		end,
	},

	{
		id = "sprite-scene-2d",
		name = "a culled 2D sprite scene mounts and unmounts continuously on the engine",
		run = function(container: Instance): string
			local runtime: Compose.Runtime = ComposeRoblox.createRuntime()
			local POPULATION = 2000
			local VISIBLE = 120

			type Entity = { id: number, depth: number }
			local entities: { Entity } = reserve<<Entity>>(POPULATION)
			for index = 1, POPULATION do
				entities[index] = { id = index, depth = index % 8 }
			end

			local function windowAt(tick: number): { Entity }
				local first = ((tick * 8) % (POPULATION - VISIBLE)) + 1
				local shown: { Entity } = reserve<<Entity>>(VISIBLE)
				for offset = 0, VISIBLE - 1 do
					shown[offset + 1] = entities[first + offset]
				end
				return shown
			end

			local visible = Compose.cell(windowAt(0))
			local positions: { typeof(Compose.cell(0)) } = reserve<<typeof(Compose.cell(0))>>(POPULATION)
			for index = 1, POPULATION do
				positions[index] = Compose.cell(0)
			end

			local started = os.clock()
			local dispose = runtime.mount(function()
				return runtime.constructors.Frame {
					Name = "Scene",
					BackgroundTransparency = 1,
					Compose.keyed {
						from = visible,
						key = function(entity: Entity)
							return entity.id
						end,
						render = function(value: Readable<Entity>, index: Readable<number>)
							local entity = value:peek()
							local offset = positions[entity.id]
							return runtime.constructors.ImageLabel {
								Name = ("Sprite%d"):format(entity.id),
								BackgroundTransparency = 1,
								LayoutOrder = function(use: Compose.Use)
									return (use(index))
								end,
								ImageTransparency = function(use: Compose.Use)
									return math.clamp((use(offset)) / 100, 0, 1)
								end,
							}
						end,
					},
				}
			end, container)
			local cold = os.clock() - started

			local frame = Support.medianFrame(function(tick)
				runtime:batch(function()
					local shown = windowAt(tick)
					for _, entity in shown do
						positions[entity.id]:set((tick * 3 + entity.id) % 100)
					end
					visible:set(shown)
				end)
			end)

			local before = #container:GetChildren()
			local released = os.clock()
			dispose()
			local teardown = os.clock() - released
			assertThat(#container:GetChildren() == before - 1, "the culled scene did not release its root on disposal")

			return ("sprites(%d of %d) cold %.2f ms, frame %.1f us, teardown %.2f ms"):format(
				VISIBLE,
				POPULATION,
				cold * 1000,
				frame * 1e6,
				teardown * 1000
			)
		end,
	},
}

return checks
