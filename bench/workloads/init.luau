--!strict

local Helpers = require "@self/../helpers"

local all: { Helpers.Workload } = {}
for _, group in
	{
		require "@self/mount",
		require "@self/update",
		require "@self/structure",
		require "@self/scenes",
		require "@self/world",
		require "@self/projections",
	}
do
	table.move(group, 1, #group, #all + 1, all)
end

return all
