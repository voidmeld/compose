--!strict

local Compose = require "../src/core"
local TestScene = require "../test-scene"

type Layer = { id: string }

local function idOf(item: Layer): string
	return item.id
end

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host, resourceCreates, focused = runtime.constructors, 0, ""

	local dispose, root = runtime.mount(function()
		local focus = Compose.createFocusScope { from = Compose.cell { { id = "hud" }, { id = "menu" } }, key = idOf }
		focused = focus.next() or ""

		local pool = Compose.createPool {
			create = function()
				resourceCreates += 1
				return {}
			end,
			reset = function() end,
			destroy = function() end,
			maxRetained = 1,
		}
		pool.acquire().release()
		pool.acquire().release()

		local function renderNode(item: Compose.ReadOnlyValue<Layer>)
			return Host.Node {
				Id = function(use)
					return use(item).id
				end,
			}
		end
		return Host.Root {
			Compose.LayerStack {
				from = Compose.cell<<{ Layer }>> { { id = "world" }, { id = "overlay" } },
				key = idOf,
				render = renderNode,
			},
			Compose.MountBudget {
				from = Compose.cell { { id = "near" }, { id = "far" } },
				key = idOf,
				mountsPerFrame = 2,
				render = renderNode,
			},
		}
	end, test.root)

	local summary = ("%d nodes | %s | %d resource"):format(#test.childrenOf(root), focused, resourceCreates)
	dispose()
	assert(test.liveNodes() == 1, "the composed scene leaked")
	return summary
end

return {
	name = "composition-primitives",
	what = "layers, bounded admission, logical focus and explicit resource reuse in one owned scene",
	expected = "4 nodes | hud | 1 resource",
	run = run,
}
