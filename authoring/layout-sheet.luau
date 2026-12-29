--!strict
local Diagnostics = require "./diagnostics"
local Set = require "./set"
local desc = Diagnostics.describe
type Entry = Set.Entry
type EntrySet = Set.EntrySet
export type Point = { x: number, y: number }
export type Bounds = { x: number, y: number, width: number, height: number }
export type LayoutSheetSpec = {
	name: string,
	coordinateSpace: string,
	unit: string,
	bounds: Bounds,
	scale: number,
	set: EntrySet,
}
export type LayoutTransform = { scale: number, offsetX: number, offsetY: number, width: number, height: number }
export type LayoutSheet = { svg: string, transform: LayoutTransform }
type Annotation = { id: string, label: string, x: number, y: number }

local HORIZONTAL_MARGIN, HEADER_HEIGHT, BOTTOM_MARGIN = 24, 48, 24
local LEGEND_WIDTH, LEGEND_INSET, LEGEND_ROW_HEIGHT = 280, 16, 18
local ESCAPE_MAP = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
local STYLE =
	"<style>.sheet{fill:#f5f5f4}.bounds{fill:#fff;stroke:#a8a29e;stroke-width:1}.shape{fill:none;stroke:#292524;stroke-width:1.5}.route{fill:none;stroke:#57534e;stroke-width:2}.point{fill:#292524}.legend{fill:#fafaf9;stroke:#d6d3d1;stroke-width:1}.title{fill:#1c1917;font:600 16px sans-serif}.meta,.legend-label{fill:#57534e;font:12px sans-serif}.legend-title{fill:#1c1917;font:600 12px sans-serif}.mark{fill:#fff;stroke:#292524;stroke-width:1.5}.mark-text{fill:#1c1917;font:600 10px sans-serif;text-anchor:middle;dominant-baseline:central}</style>"

local function num(v: number): string
	return if v == 0 then "0" else ("%.17g"):format(v)
end

local function esc(v: string): string
	return (string.gsub(v, "[&<>\"']", ESCAPE_MAP))
end

local fail = Diagnostics.reporter "layout-sheet"

local function requireText(v: unknown, key: string): string
	if type(v) ~= "string" or v == "" then
		return fail(
			"invalid-spec",
			"layout sheet has no " .. key,
			{ key = key, actual = desc(v), expected = "a non-empty string" }
		)
	end
	return v
end

local function requireFinite(v: unknown, key: string, set: string?, id: string?): number
	if type(v) ~= "number" or not Diagnostics.isFinite(v) then
		return fail(
			"nonfinite-geometry",
			key .. " is not finite",
			{ set = set, entryId = id, key = key, actual = desc(v), expected = "a finite number" }
		)
	end
	return v
end

local function requirePositive(v: unknown, key: string, set: string?, id: string?): number
	local finite = requireFinite(v, key, set, id)
	if finite <= 0 then
		return fail(
			"nonpositive-extent",
			key .. " must be positive",
			{ set = set, entryId = id, key = key, actual = desc(v), expected = "a finite number greater than zero" }
		)
	end
	return finite
end

local function requirePoints(v: unknown, set: string, id: string): { Point }
	local array = "an array of at least two { x, y } points"
	local function refuse(code: string, summary: string, expected: string, actual: string?, index: number?): never
		return fail(code, `polyline {("%q"):format(id)} {summary}`, {
			set = set,
			entryId = id,
			key = "points",
			index = index,
			actual = actual,
			expected = expected,
		})
	end
	local source, count = Diagnostics.fields(v), 0
	if source == nil then
		return refuse("invalid-polyline", "has no points array", array, desc(v))
	end
	for key in source do
		if type(key) ~= "number" or key < 1 or key ~= math.floor(key) then
			return refuse("invalid-polyline", "points are not an array", array)
		end
		count += 1
	end
	if count ~= #source or count < 2 then
		return refuse("short-polyline", "needs at least two points", "at least two points", `{count} point(s)`)
	end
	local points: { Point } = {}
	for i = 1, count do
		local pt = source[i]
		local c = Diagnostics.fields(pt)
		if c == nil then
			local expected = "a table with finite x and y numbers"
			return refuse("invalid-polyline", `point {i} is not a point`, expected, desc(pt), i)
		end
		points[i] = {
			x = requireFinite(c.x, `points[{i}].x`, set, id),
			y = requireFinite(c.y, `points[{i}].y`, set, id),
		}
	end
	return points
end

local function layoutSheet(spec: LayoutSheetSpec): LayoutSheet
	if type(spec) ~= "table" then
		return fail(
			"invalid-spec",
			"Author.bake.layoutSheet was not given a specification table",
			{ actual = desc(spec), expected = "a layout sheet specification" }
		)
	end
	local name, coordinateSpace, unit =
		requireText(spec.name, "name"),
		requireText(spec.coordinateSpace, "coordinateSpace"),
		requireText(spec.unit, "unit")
	if type(spec.bounds) ~= "table" then
		return fail(
			"invalid-bounds",
			"layout sheet has no bounds",
			{ actual = desc(spec.bounds), expected = "finite x and y with positive width and height" }
		)
	end
	if type(spec.set) ~= "table" or type(spec.set.entries) ~= "table" or type(spec.set.idOf) ~= "function" then
		return fail(
			"invalid-set",
			"layout sheet has no semantic entry set",
			{ actual = desc(spec.set), expected = "an EntrySet returned by Author.set" }
		)
	end
	local set, bounds = spec.set, spec.bounds
	local bx, by = requireFinite(bounds.x, "bounds.x"), requireFinite(bounds.y, "bounds.y")
	local bw, bh, scale =
		requirePositive(bounds.width, "bounds.width"),
		requirePositive(bounds.height, "bounds.height"),
		requirePositive(spec.scale, "scale")
	local gw = bw * scale + HORIZONTAL_MARGIN * 2
	local width = requireFinite(gw + LEGEND_WIDTH, "transform.width")
	local height = requireFinite(bh * scale + HEADER_HEIGHT + BOTTOM_MARGIN, "transform.height")
	local offsetX = requireFinite(HORIZONTAL_MARGIN - bx * scale, "transform.offsetX")
	local offsetY = requireFinite(HEADER_HEIGHT - by * scale, "transform.offsetY")
	local ids, entries = Diagnostics.indexById(set.entries, function(entry: Entry): string
		return set:idOf(entry)
	end, function(id: string): never
		return fail("duplicate-id", ("id %q appears more than once in set %q"):format(id, set.name), {
			set = set.name,
			entryId = id,
			contract = "each SVG element has one semantic id",
			fix = "run Author.validate with unique = true and fix the authored data",
		})
	end)
	local wStr, hStr, mStr, nameEsc = num(width), num(height), num(HORIZONTAL_MARGIN), esc(name)
	local annotations: { Annotation }, lines: { string } =
		{}, {
			'<?xml version="1.0" encoding="UTF-8"?>',
			('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" role="img" aria-label="%s">'):format(wStr, hStr, wStr, hStr, nameEsc),
			STYLE,
			('<rect class="sheet" x="0" y="0" width="%s" height="%s"/>'):format(wStr, hStr),
			('<text class="title" x="%s" y="19">%s</text>'):format(mStr, nameEsc),
			('<text class="meta" x="%s" y="38">%s · %s</text>'):format(mStr, esc(coordinateSpace), esc(unit)),
			('<rect class="bounds" x="%s" y="%s" width="%s" height="%s"/>'):format(num(bx * scale + offsetX), num(by * scale + offsetY), num(bw * scale), num(bh * scale)),
			('<rect class="legend" x="%s" y="0" width="%s" height="%s"/>'):format(num(gw), num(LEGEND_WIDTH), hStr),
			('<text class="legend-title" x="%s" y="29">Annotations</text>'):format(num(gw + LEGEND_INSET)),
		}
	local function put(line: string)
		table.insert(lines, line)
	end
	for _, id in ids do
		local entry, setName = entries[id], set.name
		if entry.coordinateSpace ~= nil and entry.coordinateSpace ~= coordinateSpace then
			fail("mixed-coordinate-space", ("entry %q uses another coordinate space"):format(id), {
				set = setName,
				entryId = id,
				key = "coordinateSpace",
				actual = desc(entry.coordinateSpace),
				expected = coordinateSpace,
				contract = "one layout sheet contains one declared coordinate space",
			})
		end
		local label = entry.label
		if label ~= nil and type(label) ~= "string" then
			return fail(
				"invalid-label",
				("entry %q has a non-string label"):format(id),
				{ set = setName, entryId = id, key = "label", actual = desc(label), expected = "a string when present" }
			)
		end
		local function fin(v: number, axis: string): number
			return requireFinite(v, "transform." .. axis, setName, id)
		end
		local function f(v: unknown, key: string): number
			return requireFinite(v, key, setName, id)
		end
		local function p(v: unknown, key: string): number
			return requirePositive(v, key, setName, id)
		end
		local kind = entry.kind
		put(('<g id="%s" data-kind="%s">'):format(esc(id), esc(tostring(kind))))
		local lx, ly = 0, 0
		if kind == "rect" or kind == "point" then
			lx = fin(f(entry.x, "x") * scale + offsetX, "x")
			ly = fin(f(entry.y, "y") * scale + offsetY, "y")
		end
		if kind == "rect" then
			local sx, sy = lx, ly
			local sw = fin(p(entry.width, "width") * scale, "width")
			local sh = fin(p(entry.height, "height") * scale, "height")
			local rot = if entry.rotationDegrees == nil then 0 else f(entry.rotationDegrees, "rotationDegrees")
			local rotAttr = ""
			if rot ~= 0 then
				local cx, cy = fin(sx + sw / 2, "centerX"), fin(sy + sh / 2, "centerY")
				rotAttr = ` transform="rotate({num(rot)} {num(cx)} {num(cy)})"`
			end
			local position = `x="{num(sx)}" y="{num(sy)}" width="{num(sw)}" height="{num(sh)}"`
			put(`<rect class="shape" {position}{rotAttr}/>`)
			if label ~= nil then
				lx = fin(sx + sw / 2, "labelX")
				ly = fin(sy + sh / 2, "labelY")
			end
		elseif kind == "point" then
			put(`<circle class="point" cx="{num(lx)}" cy="{num(ly)}" r="4"/>`)
		elseif kind == "polyline" then
			local rendered: { string } = {}
			for i, pt in ipairs(requirePoints(entry.points, setName, id)) do
				local sx, sy = fin(pt.x * scale + offsetX, "x"), fin(pt.y * scale + offsetY, "y")
				if i == 1 then
					lx = sx
					ly = sy
				end
				rendered[i] = num(sx) .. "," .. num(sy)
			end
			put(('<polyline class="route" points="%s"/>'):format(table.concat(rendered, " ")))
		else
			return fail("unknown-kind", ("entry %q has unknown geometry kind"):format(id), {
				set = setName,
				entryId = id,
				key = "kind",
				actual = desc(kind),
				expected = '"rect", "point", or "polyline"',
			})
		end
		if type(label) == "string" then
			table.insert(annotations, { id = id, label = label, x = lx, y = ly })
		end
		put "</g>"
	end
	put '<g class="annotations">'
	local legendX = num(gw + LEGEND_INSET)
	for i, a in ipairs(annotations) do
		local ax, ay = num(a.x), num(a.y)
		put(`<g class="annotation" data-for="{esc(a.id)}">`)
		put(`<circle class="mark" cx="{ax}" cy="{ay}" r="8"/>`)
		put(`<text class="mark-text" x="{ax}" y="{ay}">{i}</text>\n</g>`)
		local legendY = num(HEADER_HEIGHT + i * LEGEND_ROW_HEIGHT)
		put(`<text class="legend-label" x="{legendX}" y="{legendY}">{i}. {esc(a.label)}</text>`)
	end
	put "</g>\n</svg>\n"
	return {
		svg = table.concat(lines, "\n"),
		transform = { scale = scale, offsetX = offsetX, offsetY = offsetY, width = width, height = height },
	}
end

return { layoutSheet = layoutSheet }
