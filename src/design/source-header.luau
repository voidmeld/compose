--!strict
local Types = require "./types"
type Literal = Types.Literal
type Record = { [string | number]: Literal }
local Header = {}
function Header.sequences(sequences: { Types.Sequence }): Literal
	local entries: Record = {}
	for index, sequence in sequences do
		local steps: Record = {}
		for at, step in sequence.steps do
			steps[at] = {
				delay = step.delay,
				duration = step.duration,
				easing = step.easing,
				state = step.state,
				output = step.output,
				to = step.to,
			}
		end
		entries[index] = { id = sequence.id, steps = steps, autoplay = if sequence.autoplay then true else nil }
	end
	return entries
end

function Header.targets(targets: { Types.Target }): Literal
	local entries: Record = {}
	for i, t in targets do
		entries[i] = {
			id = t.id,
			kind = t.kind,
			path = t.path,
			view = t.view,
			sequence = t.sequence,
			audio = t.audio,
			note = t.note,
		}
	end
	return entries
end

function Header.readTargets(data: Literal?): { Types.Target }?
	if data == nil then
		return nil
	end
	assert(type(data) == "table", "Targets must be a list")
	local result: { Types.Target } = {}
	for i, t in data do
		assert(type(i) == "number" and i == #result + 1 and type(t) == "table", "Targets must be an ordered list")
		local id, kind, path = t.id, t.kind, t.path
		local view, sequence, audio, note = t.view, t.sequence, t.audio, t.note
		assert(type(id) == "string" and type(path) == "string", "Targets need an id and path")
		assert(kind == "still" or kind == "clip", "Unknown target kind")
		assert(view == nil or type(view) == "string", "Invalid target view")
		assert(sequence == nil or type(sequence) == "string", "Invalid target sequence")
		assert(audio == nil or type(audio) == "boolean", "Invalid target audio")
		assert(note == nil or type(note) == "string", "Invalid target note")
		result[i] = { id = id, kind = kind, path = path, view = view, sequence = sequence, audio = audio, note = note }
	end
	return result
end
return Header
