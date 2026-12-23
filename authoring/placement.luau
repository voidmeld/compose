--!strict
local Diagnostics = require "./diagnostics"
local desc = Diagnostics.describe
export type Position = { x: number, y: number, z: number }
export type Space = "xz" | "xyz"
export type Constraint = {
	kind: string,
	subject: string?,
	ids: { string }?,
	from: { string }?,
	anchor: string?,
	path: { Position }?,
	minimum: number?,
	radius: number?,
	halfWidth: number?,
	space: Space?,
	tolerance: number?,
	strict: boolean?,
}
export type Violation =
	{ index: number, kind: string, subject: string, other: string?, actual: number, required: number }
export type Rule = {
	id: string,
	kind: string,
	x: number?,
	y: number?,
	z: number?,
	from: string?,
	dx: number?,
	dy: number?,
	dz: number?,
	route: string?,
	along: number?,
	lateral: number?,
	ordinal: number?,
}
export type ResolveSpec = {
	anchors: { [string]: Position }?,
	routes: { [string]: { Position } }?,
	spreadDistance: number?,
	entries: { Rule },
}

local function fail(code: string, summary: string, fields: Diagnostics.Fields): never
	return Diagnostics.raise("placement/" .. code, summary, fields)
end

local function number(name: string, value: unknown, nonNegative: boolean?): number
	if type(value) ~= "number" or not Diagnostics.isFinite(value) then
		return fail(
			"non-finite-number",
			name .. " must be a finite number",
			{ key = name, actual = desc(value), expected = "a finite number" }
		)
	end
	if nonNegative == true and value < 0 then
		return fail(
			"negative-number",
			name .. " must not be negative",
			{ key = name, actual = desc(value), expected = "zero or more" }
		)
	end
	return value
end

local function position(name: string, value: Position): Position
	if type(value) ~= "table" then
		return fail(
			"non-finite-number",
			name .. " must be a position",
			{ key = name, actual = desc(value), expected = "a table with finite x, y and z" }
		)
	end
	number(name .. ".x", value.x)
	number(name .. ".y", value.y)
	number(name .. ".z", value.z)
	return value
end

local function spaceOf(space: string?, planOnly: boolean, what: string): boolean
	if space == nil or space == "xz" then
		return false
	end
	if space == "xyz" then
		if planOnly then
			fail("unsupported-space", what .. " measures the plan only", { actual = '"xyz"', expected = 'nil or "xz"' })
		end
		return true
	end
	return fail(
		"unknown-space",
		what .. " names an unknown space",
		{ actual = desc(space), expected = if planOnly then 'nil or "xz"' else 'nil, "xz" or "xyz"' }
	)
end

local function measure(a: Position, b: Position, xyz: boolean): number
	local dx, dy, dz = a.x - b.x, if xyz then a.y - b.y else 0, a.z - b.z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function validatePath(path: { Position }): number
	if type(path) ~= "table" or #path < 2 then
		fail("short-path", "a path needs at least two points", {
			actual = if type(path) == "table" then tostring(#path) else desc(path),
			expected = "two or more positions",
		})
	end
	for i, vertex in path do
		position(("path[%d]"):format(i), vertex)
	end
	return #path
end

local function distance(a: Position, b: Position, space: Space?): number
	return measure(position("a", a), position("b", b), spaceOf(space, false, "distance"))
end

local function distanceToPath(point: Position, path: { Position }, space: "xz"?): number
	spaceOf(space, true, "distanceToPath")
	position("point", point)
	local count, best = validatePath(path), math.huge
	for i = 1, count - 1 do
		local a, b = path[i], path[i + 1]
		local abx, abz = b.x - a.x, b.z - a.z
		local len2 = abx * abx + abz * abz
		local t = if len2 > 0 then math.clamp(((point.x - a.x) * abx + (point.z - a.z) * abz) / len2, 0, 1) else 0
		local cx, cz = a.x + abx * t - point.x, a.z + abz * t - point.z
		best = math.min(best, math.sqrt(cx * cx + cz * cz))
	end
	return best
end

local function alongLateral(point: Position, from: Position, to: Position, space: "xz"?): (number, number, number)
	spaceOf(space, true, "alongLateral")
	position("point", point)
	position("from", from)
	position("to", to)
	local dx, dz = to.x - from.x, to.z - from.z
	local length = math.sqrt(dx * dx + dz * dz)
	if length <= 0 then
		fail(
			"degenerate-segment",
			"a segment needs two distinct ends",
			{ actual = "both ends share one plan position" }
		)
	end
	local ux, uz, px, pz = dx / length, dz / length, point.x - from.x, point.z - from.z
	return px * ux + pz * uz, px * -uz + pz * ux, length
end

local function nearest<T>(point: Position, items: { T }, positionOf: (T) -> Position): (T?, number)
	position("point", point)
	local best: T?, bestDistance = nil, math.huge
	for i, item in items do
		local d = measure(point, position(("items[%d]"):format(i), positionOf(item)), false)
		if d < bestDistance then
			best, bestDistance = item, d
		end
	end
	return best, bestDistance
end

local function isPositiveInt(v: unknown): boolean
	return type(v) == "number" and v % 1 == 0 and v >= 1 and v ~= math.huge
end

local function ring(count: number, radius: number): { { x: number, z: number } }
	if not isPositiveInt(count) then
		fail("bad-ring", "a ring needs a whole positive count", { actual = desc(count) })
	end
	number("radius", radius, true)
	local offsets: { { x: number, z: number } } = {}
	for i = 1, count do
		local angle = (i - 1) * 2 * math.pi / count
		offsets[i] = { x = math.cos(angle) * radius, z = math.sin(angle) * radius }
	end
	return offsets
end

local function spread(ordinal: unknown, step: number): (number, number)
	if type(ordinal) ~= "number" or not isPositiveInt(ordinal) then
		return Diagnostics.raise(
			"placement/bad-ordinal",
			"a spread ordinal must be a whole number of one or more",
			{ actual = desc(ordinal) }
		)
	end
	number("step", step, true)
	local radius = if ordinal == 1 then 0 else step * math.sqrt(ordinal - 1)
	local angle = ordinal * 2.399963229728653
	return math.cos(angle) * radius, math.sin(angle) * radius
end

local function pathPoint(path: { Position }, along: number, lateral: number, y: number): Position
	number("along", along)
	number("lateral", lateral)
	number("y", y)
	local count = validatePath(path)
	for i = 1, count - 1 do
		local a, b = path[i], path[i + 1]
		if a.x == b.x and a.z == b.z then
			fail(
				"degenerate-segment",
				"a path segment needs two distinct ends",
				{ index = i, actual = "both ends share one plan position" }
			)
		end
	end
	local start, ux, uz, travelled = path[1], 0, 0, 0
	for i = 1, count - 1 do
		local a, b = path[i], path[i + 1]
		local dx, dz = b.x - a.x, b.z - a.z
		local length = math.sqrt(dx * dx + dz * dz)
		start, ux, uz = a, dx / length, dz / length
		if i == count - 1 or along <= travelled + length then
			break
		end
		travelled += length
	end
	local t = along - travelled
	return { x = start.x + ux * t - uz * lateral, y = y, z = start.z + uz * t + ux * lateral }
end

local function refuseField(index: number, field: string, expected: string, value: unknown): never
	return fail(
		"bad-constraint",
		("constraint %d needs %s"):format(index, field),
		{ key = field, index = index, actual = desc(value), expected = expected }
	)
end

local function idOf(index: number, field: string, value: unknown): string
	if type(value) ~= "string" or value == "" then
		return refuseField(index, field, "a non-empty point id", value)
	end
	return value
end

local function idsOf(index: number, field: string, value: unknown, least: number): { string }
	if type(value) ~= "table" or #value < least then
		return refuseField(index, field, ("a list of %d or more point ids"):format(least), value)
	end
	local ids: { string } = {}
	for _, id in value do
		table.insert(ids, idOf(index, field, id))
	end
	return ids
end

local function check(points: { [string]: Position }, constraints: { Constraint }): { Violation }
	if type(points) ~= "table" then
		fail("bad-constraint", "check needs a points table keyed by id", { actual = desc(points) })
	end
	if type(constraints) ~= "table" then
		fail("bad-constraint", "check needs a list of constraints", { actual = desc(constraints) })
	end
	local violations: { Violation } = {}
	for i, c in constraints do
		if type(c) ~= "table" then
			refuseField(i, "a constraint table", "a table with a kind", c)
		end
		local kind = c.kind
		local space = spaceOf(c.space, kind == "path", ("constraint %d"):format(i))
		local function finite(field: string, value: number?): number
			return number(("constraint %d %s"):format(i, field), value, true)
		end
		local function tol(): number
			return if c.tolerance ~= nil then finite("tolerance", c.tolerance) else 0
		end
		local function lookup(id: string?): Position
			local found = if id ~= nil then points[id] else nil
			if found == nil then
				return fail("unknown-point", ("constraint %d names a point that is not declared"):format(i), {
					index = i,
					actual = desc(id),
					expected = ("an id declared in points for a %s constraint"):format(tostring(kind)),
				})
			end
			return position(("constraint %d point %s"):format(i, tostring(id)), found)
		end
		local function subject(): (string, Position)
			local id = idOf(i, "subject", c.subject)
			return id, lookup(id)
		end
		local function add(subj: string, other: string?, actual: number, required: number)
			table.insert(
				violations,
				{ index = i, kind = kind, subject = subj, other = other, actual = actual, required = required }
			)
		end
		if kind == "separation" then
			local ids, minimum, tolerance, resolved: { Position } =
				idsOf(i, "ids", c.ids, 2), finite("minimum", c.minimum), tol(), {}
			for k, id in ids do
				resolved[k] = lookup(id)
			end
			for a = 1, #ids do
				for b = a + 1, #ids do
					local actual = measure(resolved[a], resolved[b], space)
					if actual + tolerance < minimum then
						add(ids[a], ids[b], actual, minimum)
					end
				end
			end
		elseif kind == "clearance" then
			local subjId, subj = subject()
			local minimum, tolerance = finite("minimum", c.minimum), tol()
			local nearId: string?, nearDist = nil, math.huge
			for _, id in idsOf(i, "from", c.from, 1) do
				local actual = measure(subj, lookup(id), space)
				if actual < nearDist then
					nearId, nearDist = id, actual
				end
			end
			if nearId ~= nil and (if c.strict == true then nearDist <= minimum else nearDist + tolerance < minimum) then
				add(subjId, nearId, nearDist, minimum)
			end
		elseif kind == "within" then
			local subjId, subj = subject()
			local anchorId = idOf(i, "anchor", c.anchor)
			local actual, radius = measure(subj, lookup(anchorId), space), finite("radius", c.radius)
			if actual > radius then
				add(subjId, anchorId, actual, radius)
			end
		elseif kind == "path" then
			local subjId, subj = subject()
			local halfWidth = finite("halfWidth", c.halfWidth)
			if type(c.path) ~= "table" then
				return refuseField(i, "path", "a path of two or more positions", c.path)
			end
			local actual = distanceToPath(subj, c.path, nil)
			if actual > halfWidth then
				add(subjId, nil, actual, halfWidth)
			end
		else
			fail("unknown-constraint", ("constraint %d has an unknown kind"):format(i), {
				index = i,
				actual = desc(kind),
				expected = "separation, clearance, within or path",
			})
		end
	end
	return violations
end

local function resolve(spec: ResolveSpec): { [string]: Position }
	if type(spec) ~= "table" or type(spec.entries) ~= "table" then
		fail("bad-rule", "resolve needs a spec table with an entries list", {
			actual = desc(if type(spec) == "table" then spec.entries else spec),
			expected = "{ entries = { rules } }",
		})
	end
	local anchors, routes, rules: { [string]: Rule } = spec.anchors or {}, spec.routes or {}, {}
	for _, rule in spec.entries do
		if type(rule.id) ~= "string" or rule.id == "" then
			fail("bad-rule", "a rule has no id", { actual = desc(rule.id), expected = "a non-empty string" })
		end
		if rules[rule.id] ~= nil or anchors[rule.id] ~= nil then
			fail("duplicate-id", "a rule id is declared twice or shadows an anchor", { entryId = rule.id })
		end
		rules[rule.id] = rule
	end
	local resolved: { [string]: Position }, visiting: { [string]: boolean }, chain: { string } = {}, {}, {}
	local function field(rule: Rule, name: string, value: unknown, optional: boolean?): number
		return if value == nil and optional == true then 0 else number(("rule %s %s"):format(rule.id, name), value)
	end
	local function solve(id: string): Position
		local done = resolved[id]
		if done ~= nil then
			return done
		end
		local rule = rules[id]
		if rule == nil then
			local anchor = anchors[id]
			if anchor == nil then
				return fail(
					"unknown-anchor",
					"a rule names an anchor that is not declared",
					{ entryId = chain[#chain], actual = desc(id), expected = "an id in anchors or entries" }
				)
			end
			resolved[id] = position("anchor " .. id, anchor)
			return resolved[id]
		end
		if visiting[id] then
			table.insert(chain, id)
			return fail(
				"cyclic-reference",
				"relative placements refer to each other in a cycle",
				{ entryId = id, detail = table.concat(chain, " -> ") }
			)
		end
		visiting[id] = true
		table.insert(chain, id)
		local function base(): Position
			if type(rule.from) ~= "string" then
				return fail(
					"unknown-anchor",
					("rule %s names no anchor"):format(id),
					{ entryId = id, actual = desc(rule.from), expected = "an anchor or rule id in from" }
				)
			end
			return solve(rule.from)
		end
		local kind, result: Position = rule.kind, { x = 0, y = 0, z = 0 }
		if kind == "absolute" then
			result = { x = field(rule, "x", rule.x), y = field(rule, "y", rule.y, true), z = field(rule, "z", rule.z) }
		elseif kind == "offset" then
			local from = base()
			result = {
				x = from.x + field(rule, "dx", rule.dx),
				y = from.y + field(rule, "dy", rule.dy, true),
				z = from.z + field(rule, "dz", rule.dz),
			}
		elseif kind == "route" then
			local path = routes[rule.route]
			if path == nil then
				return fail(
					"unknown-route",
					"a rule names a route that is not declared",
					{ entryId = id, actual = desc(rule.route), expected = "an id in routes" }
				)
			end
			result = pathPoint(
				path,
				field(rule, "along", rule.along),
				field(rule, "lateral", rule.lateral),
				field(rule, "y", rule.y, true)
			)
		elseif kind == "spread" then
			local from = base()
			local dx, dz = spread(rule.ordinal, number("spreadDistance", spec.spreadDistance, true))
			result = { x = from.x + dx, y = from.y, z = from.z + dz }
		else
			return fail(
				"unknown-rule",
				"a rule has an unknown kind",
				{ entryId = id, actual = desc(kind), expected = "absolute, offset, route or spread" }
			)
		end
		table.remove(chain)
		visiting[id] = nil
		resolved[id] = result
		return result
	end
	local placed: { [string]: Position } = {}
	for _, rule in spec.entries do
		placed[rule.id] = solve(rule.id)
	end
	return placed
end

return {
	distance = distance,
	distanceToPath = distanceToPath,
	alongLateral = alongLateral,
	nearest = nearest,
	ring = ring,
	check = check,
	spread = spread,
	pathPoint = pathPoint,
	resolve = resolve,
}
