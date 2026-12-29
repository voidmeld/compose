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
	local d = Doc.new(name, lib, root)
	return if inputs or outputs then Doc.setContract(d, lib, { inputs = inputs or {}, outputs = outputs or {} }) else d
end
