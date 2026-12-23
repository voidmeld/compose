--!strict

local Compose = require "../src/core"
local TestScene = require "../test-scene"

local function run(): string
	local test = TestScene.create()
	local runtime = Compose.createRuntime(test.adapter)
	local Host = runtime.constructors
	local clonedRig, caption, container: Compose.Node? = test.makeNode "Rig", Compose.cell "idle", nil

	local dispose = runtime.mount(function()
		local group = Host.Model { Name = "Entity", Host.Part { Name = "Anchor" } }
		container = group
		runtime.adopt(clonedRig)
		runtime.mount(function()
			return clonedRig
		end, group)
		runtime.mountFragment(function()
			return {
				Host.Label {
					Text = function(use: Compose.Use): string
						return "state: " .. use(caption)
					end,
				},
			}
		end, group)
		return group
	end, test.root)

	local group = assert(container)
	assert(Compose.custodyOf(group) == "owned", "the mount target was demoted to borrowed")
	assert(Compose.custodyOf(clonedRig) == "adopted", "the clone should be adopted")

	caption:set "running"
	runtime:settle()
	local placed = #test.childrenOf(group)
	assert(placed == 3, "the anchor, the rig and the label should all be under the group")

	local unmountBadge = runtime.mount(function()
		return Host.Label { Text = "badge" }
	end, group)
	assert(Compose.custodyOf(group) == "owned" and #test.childrenOf(group) == 4, "top-level mount failed")

	unmountBadge()
	assert(test.isAlive(group) and #test.childrenOf(group) == 3, "unmounting badge affected target or siblings")

	runtime.mount(function()
		return Host.Label { Text = "overlay" }
	end, group)
	assert(Compose.outstandingMounts() == 2, "the tree mount and the overlay should both be held")

	dispose()
	assert(not test.isAlive(group) and not test.isAlive(clonedRig), "owned/adopted nodes survived disposal")
	assert(test.isAlive(test.root) and #test.leaked() == 1 and Compose.outstandingMounts() == 0, "cleanup incomplete")

	return ("%d children under an owned target, 0 left after disposal"):format(placed)
end

return {
	name = "mount-target",
	what = "mounting into a node the tree already owns, without demoting it to borrowed",
	expected = "3 children under an owned target, 0 left after disposal",
	run = run,
}
