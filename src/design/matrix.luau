--!strict

local function sortedKeys<V>(map: { [string]: V }): { string }
	local keys: { string } = {}
	for key in map do
		table.insert(keys, key)
	end
	table.sort(keys)
	return keys
end

local function matrix<T>(axes: { [string]: { string } }, build: ({ [string]: string }) -> T): { T }
	local keys = sortedKeys(axes)
	local count = 1
	for _, key in keys do
		local choices = axes[key]
		count *= #choices
		assert(count > 0 and count <= 500, "A matrix has 1 to 500 samples")
		local seen: { [string]: boolean } = {}
		for _, choice in choices do
			assert(not seen[choice], "Duplicate matrix choice")
			seen[choice] = true
		end
	end
	local samples: { T } = {}
	for index = 0, count - 1 do
		local selection: { [string]: string } = {}
		local cursor = index
		for i = #keys, 1, -1 do
			local key = keys[i]
			local choices = axes[key]
			selection[key] = choices[cursor % #choices + 1]
			cursor = math.floor(cursor / #choices)
		end
		table.insert(samples, build(selection))
	end
	return samples
end

return { sortedKeys = sortedKeys, matrix = matrix }
