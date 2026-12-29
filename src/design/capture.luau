--!strict
local Types = require "./types"

local function relative(path: string): boolean
	if type(path) ~= "string" or #path > 256 or string.find(path, "[:\\%c]") or not string.find(path, "%S") then
		return false
	end
	for _, part in string.split(path, "/") do
		if part == "" or part == ".." or part == "." then
			return false
		end
	end
	return true
end

local function validate(
	doc: Types.Document,
	identifier: string,
	sequenceOf: (Types.Document, string) -> Types.Sequence?
)
	if doc.targets == nil then
		return
	end
	local seen: { [string]: boolean } = {}
	local index = 0
	for i, t in doc.targets do
		index += 1
		assert(i == index, "Targets must be an ordered list")
		assert(type(t.id) == "string" and string.match(t.id, identifier), "Target ids are lower camel case")
		assert(not seen[t.id], `Duplicate target id {t.id}`)
		seen[t.id] = true
		assert(t.kind == "clip" or t.kind == "still", "Unknown target kind")
		assert(relative(t.path), "Invalid relative target path")
		assert(t.view == nil or type(t.view) == "string", "Invalid target view")
		assert(t.note == nil or type(t.note) == "string", "Invalid target note")
		assert(t.audio == nil or type(t.audio) == "boolean", "Invalid target audio")
		assert(not t.audio or t.kind == "clip", "Only clips support audio")
		assert(t.sequence == nil or sequenceOf(doc, t.sequence) ~= nil, `Unknown target sequence {t.sequence}`)
	end
end

local function plan(doc: Types.Document, defaultViews: { string }?, space: ("2d" | "3d")?): { Types.CaptureItem }
	local result: { Types.CaptureItem } = {}
	for i, t in doc.targets or {} do
		result[i] = {
			document = doc.name,
			space = space or "2d",
			id = t.id,
			kind = t.kind,
			view = t.view,
			sequence = t.sequence,
			audio = t.audio,
			targetPath = t.path,
			note = t.note,
		}
	end
	if #result == 0 and defaultViews then
		for i, view in defaultViews do
			result[i] = { document = doc.name, space = space or "2d", id = view, kind = "still", view = view }
		end
	end
	return result
end

return { validate = validate, plan = plan }
