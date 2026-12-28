--!strict

export type Options<T, B> = {
	capacity: number,
	maxDistance: number,
	distance: (T) -> number,
	occluded: ((T) -> boolean)?,
	create: () -> B,
	show: (B, T) -> (),
	hide: (B) -> (),
	destroy: (B) -> (),
}

local function create<T, B>(options: Options<T, B>)
	local limit, range = options.capacity, options.maxDistance
	assert(limit >= 1 and limit % 1 == 0 and range >= 0 and range < math.huge, "Invalid billboard limits")
	local active: { [T]: B } = {}
	local idle: { B } = {}
	local disposed = false
	local occluded: (T) -> boolean = options.occluded or function(_: T): boolean
		return false
	end
	local function acquire(): B
		if #idle == 0 then
			return options.create()
		end
		local slot = idle[#idle]
		table.remove(idle)
		return slot
	end
	local function update(targets: { T })
		assert(not disposed, "Pool disposed")
		local selected: { [T]: boolean } = {}
		local ordered: { T } = {}
		for _, target in targets do
			if #ordered == limit then
				break
			end
			if selected[target] then
				continue
			end
			local distance = options.distance(target)
			assert(distance >= 0, "Invalid billboard distance")
			if distance <= range and not occluded(target) then
				selected[target] = true
				table.insert(ordered, target)
			end
		end
		for target, billboard in active do
			if not selected[target] then
				options.hide(billboard)
				active[target] = nil
				table.insert(idle, billboard)
			end
		end
		for _, target in ordered do
			if active[target] == nil then
				active[target] = acquire()
			end
			options.show(active[target], target)
		end
	end
	local function dispose()
		if disposed then
			return
		end
		disposed = true
		for _, billboard in active do
			table.insert(idle, billboard)
		end
		table.clear(active)
		local failures: { string } = {}
		for _, billboard in idle do
			local ok, reason = pcall(options.destroy, billboard)
			if not ok then
				table.insert(failures, tostring(reason))
			end
		end
		table.clear(idle)
		if #failures > 0 then
			error(table.concat(failures, "\n"), 0)
		end
	end
	return { update = update, dispose = dispose }
end
return { create = create }
