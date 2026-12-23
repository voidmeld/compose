--!strict

local Set = require "./set"

export type Coverage = {
	missingIds: { string },
	missingRoles: { string },
	unknownKeys: { string },
}

local function coverage(set: Set.EntrySet, keys: { string }): Coverage
	local keyed: { [string]: true } = {}
	for _, key in keys do
		keyed[key] = true
	end
	local missingIds: { string } = {}
	local missingRoleSet: { [string]: true } = {}
	local authored: { [string]: true } = {}
	for _, entry in set.entries do
		local id = set:idOf(entry)
		authored[id] = true
		if not keyed[id] then
			table.insert(missingIds, id)
			local role = set:roleOf(entry)
			if role ~= nil then
				missingRoleSet[role] = true
			end
		end
	end
	local unknownKeys: { string } = {}
	for key in keyed do
		if not authored[key] then
			table.insert(unknownKeys, key)
		end
	end
	local missingRoles: { string } = {}
	for role in missingRoleSet do
		table.insert(missingRoles, role)
	end
	table.sort(missingIds)
	table.sort(missingRoles)
	table.sort(unknownKeys)
	return { missingIds = missingIds, missingRoles = missingRoles, unknownKeys = unknownKeys }
end

return { coverage = coverage }
