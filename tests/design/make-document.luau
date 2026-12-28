--!strict

local Design = require "../../src/design"
local Doc = Design.document

return function(
	name: string,
	lib: Design.Library,
	root: string,
	inputs: { Design.Input }?,
	outputs: { Design.Output }?
): Design.Document
	local doc = Doc.new(name, lib, root)
	if inputs or outputs then
		doc = Doc.setContract(doc, lib, { inputs = inputs or {}, outputs = outputs or {} })
	end
	return doc
end
