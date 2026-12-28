--!strict

export type Options<T> = {
	near: number,
	far: number,
	maximum: number?,
	distance: (T) -> number,
	read: (T) -> number,
	write: (T, number) -> (),
}

local function create<T>(options: Options<T>)
	local near, far, maximum = options.near, options.far, options.maximum or 1
	assert(near >= 0 and far > near and far < math.huge and maximum >= 0 and maximum <= 1, "Invalid fade range")
	local originals: { [T]: number } = {}
	local disposed = false
	local function restore(target: T)
		local original = originals[target]
		if original ~= nil then
			options.write(target, original)
			originals[target] = nil
		end
	end
	local function update(targets: { T })
		assert(not disposed, "Fade disposed")
		local seen: { [T]: boolean } = {}
		for _, target in targets do
			local distance = options.distance(target)
			assert(distance >= 0, "Invalid camera distance")
			if distance < far then
				seen[target] = true
				local original = originals[target] or options.read(target)
				local amount = maximum * math.min(1, (far - distance) / (far - near))
				if amount > original or originals[target] ~= nil then
					originals[target] = original
					options.write(target, math.max(original, amount))
				end
			end
		end
		for target in originals do
			if not seen[target] then
				restore(target)
			end
		end
	end
	return {
		update = update,
		dispose = function()
			disposed = true
			local failures: { string } = {}
			for target in originals do
				local ok, reason = pcall(restore, target)
				if not ok then
					table.insert(failures, tostring(reason))
				end
			end
			if #failures > 0 then
				error(table.concat(failures, "\n"), 0)
			end
		end,
	}
end
return { create = create }
