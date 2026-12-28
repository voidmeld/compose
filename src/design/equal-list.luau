--!strict

return function<T>(left: { T }?, right: { T }?, compare: ((T, T) -> boolean)?): boolean
	if left == nil or right == nil then
		return left == right
	end
	if #left ~= #right then
		return false
	end
	for index, item in left do
		if if compare then not compare(item, right[index]) else item ~= right[index] then
			return false
		end
	end
	return true
end
