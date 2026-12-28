--!strict

local Design = require "../src/design"

return function(session: Design.Session, id: string): boolean
	local rootNode = session.document:peek().root
	local node, parentNode = Design.document.find(rootNode, id)
	while node do
		if node.locked or node.hidden then
			return true
		end
		node = parentNode
		if node then
			local _, ancestor = Design.document.find(rootNode, node.id)
			parentNode = ancestor
		end
	end
	return false
end
