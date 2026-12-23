--!strict
local Compose = require "../src/core"
local TestScene = require "../test-scene"
type Message = { id: number, body: string }
type Entity = { id: number, x: number, y: number, z: number }

local function log(): (number, number)
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host, ROW = runtime.constructors, 20
	local messages: { Message } = {}
	for i = 1, 10000 do
		messages[i] = { id = i, body = "message " .. i }
	end
	local history = Compose.cell(messages)
	local viewport = Compose.cell<<Compose.OrderedCollectionViewport>> { offset = 10000 * ROW - 120, size = 120 }
	local status = Compose.cell<<Compose.OrderedCollectionStatus>> {
		mode = "all",
		direction = "vertical",
		total = 0,
		retained = 0,
		first = 0,
		last = 0,
		firstRow = 0,
		lastRow = 0,
		rowCount = 0,
		extent = 0,
		following = false,
		measured = 0,
	}
	local layout: Compose.OrderedCollectionLayout = { itemSize = ROW }
	local dispose, root = runtime.mount(function()
		return Host.Frame {
			Compose.OrderedCollection {
				from = history,
				key = function(m: Message): number
					return m.id
				end,
				mode = "windowed",
				viewport = viewport,
				layout = layout,
				follow = "end",
				status = status,
				render = function(message, placement)
					return Host.Line {
						Text = function(use)
							return use(message).body
						end,
						Offset = function(use)
							return use(placement).offset
						end,
					}
				end,
			},
		}
	end, test.root)
	local mounted = #test.childrenOf(root)
	assert(status:peek().total == 10000 and mounted == 6 and status:peek().following, "windowed log state mismatch")

	local grown = table.clone(messages)
	table.insert(grown, { id = 10001, body = "message 10001" })
	test.resetCounts()
	history:set(grown)
	runtime:settle()
	local desired = status:peek().desiredOffset
	assert(status:peek().following and desired == 10001 * ROW - 120, "follow did not target new end")
	local built = test.counts().createNode
	assert(built == 1 and type(desired) == "number", "append did not mount 1 message")
	viewport:set { offset = desired, size = 120 }
	runtime:settle()
	assert(status:peek().desiredOffset == nil and test.counts().createNode == built, "scroll ack mismatch")
	dispose()
	assert(test.liveNodes() == 1, "log leaked")
	return mounted, built
end

local function field(): (number, number)
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors
	local records: { Entity } = {}
	for i = 1, 4000 do
		records[i] = { id = i, x = (i - 1) * 10, y = 0, z = 0 }
	end
	local entities = Compose.cell(records)
	local camera = Compose.cell<<Compose.SpatialCollectionPoint>> { x = 0, y = 0, z = 0 }
	local pinned = Compose.cell<<{ [number]: boolean }>> {}
	local status = Compose.cell<<Compose.SpatialCollectionStatus>> {
		total = 0,
		retained = 0,
		queried = 0,
		pending = 0,
		perTier = {},
		cells = 0,
	}
	local dispose, mountedField = runtime.mount(function()
		return Host.Frame {
			Compose.SpatialCollection {
				from = entities,
				key = function(e: Entity): number
					return e.id
				end,
				position = function(e: Entity): (number, number, number)
					return e.x, e.y, e.z
				end,
				origin = camera,
				cellSize = 64,
				hysteresis = 24,
				tiers = {
					{ name = "full", radius = 80 },
					{ name = "simplified", radius = 180 },
					{ name = "marker", radius = 300 },
				},
				pinned = pinned,
				status = status,
				render = function(entity, rep)
					return Host.Unit {
						Id = function(use)
							return use(entity).id
						end,
						Tier = function(use)
							return use(rep).name
						end,
					}
				end,
			},
		}
	end, test.root)
	local published = status:peek()
	assert(published.total == 4000 and published.queried < 200, "broad phase mismatch")
	local retained = published.retained

	pinned:set { [400] = true }
	runtime:settle()
	local pinnedTier: string? = nil
	for _, child in test.childrenOf(mountedField) do
		if test.propertyOf(child, "Id") == 400 then
			pinnedTier = tostring(test.propertyOf(child, "Tier"))
		end
	end
	assert(pinnedTier == "marker", "pinned objective not marker")

	test.resetCounts()
	for _ = 1, 20 do
		camera:set { x = 1, y = 0, z = 0 }
		runtime:settle()
		camera:set { x = 0, y = 0, z = 0 }
		runtime:settle()
	end
	assert(test.counts().createNode + test.counts().destroyNode == 0, "jitter caused churn")
	dispose()
	assert(test.liveNodes() == 1, "field leaked")
	return retained, published.queried
end

return {
	name = "collections",
	what = "a windowed log and a relevance-retained field, both doing work proportional to what is visible",
	expected = "log 6/10000 built 1 | field 31 of 4000, queried 39",
	run = function(): string
		local mounted, built = log()
		local retained, queried = field()
		return ("log %d/10000 built %d | field %d of 4000, queried %d"):format(mounted, built, retained, queried)
	end,
}
