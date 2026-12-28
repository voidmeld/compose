--!strict

local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Placement = Author.placement

local function rejectRule(message: string, spec: Author.PlacementResolveSpec)
	expect(function()
		Placement.resolve(spec)
	end):toThrow(message)
end

local function rejectConstraint(
	message: string,
	points: { [string]: Author.PlacementPosition },
	constraint: Author.PlacementConstraint
)
	expect(function()
		Placement.check(points, { constraint })
	end):toThrow(message)
end

local function point(x: number, y: number, z: number): Author.PlacementPosition
	return { x = x, y = y, z = z }
end

describe("Author.placement measurements", function()
	it("measures plan distance and optionally height", function()
		expect(Placement.distance(point(0, 0, 0), point(3, 12, 4))):toBe(5)
		expect(Placement.distance(point(0, 0, 0), point(3, 12, 4), "xyz")):toBe(13)
		expect(Placement.distance(point(1, 0, 1), point(1, 0, 4), "xyz")):toBe(3)
	end)

	it("measures the distance to the nearest segment of a path", function()
		local path = { point(0, 0, 0), point(10, 0, 0), point(10, 0, 10) }
		expect(Placement.distanceToPath(point(5, 9, 3), path)):toBe(3)
		expect(Placement.distanceToPath(point(13, 0, 5), path)):toBe(3)
		expect(Placement.distanceToPath(point(-4, 0, 3), path)):toBe(5)
		expect(function()
			Placement.distanceToPath(point(0, 0, 0), { point(0, 0, 0) })
		end):toThrow "two points"
	end)

	it("splits a point into along and lateral components of a segment", function()
		local along, lateral, length = Placement.alongLateral(point(4, 0, 3), point(0, 0, 0), point(10, 0, 0))
		expect(along):toBe(4)
		expect(lateral):toBe(3)
		expect(length):toBe(10)
		local _, other = Placement.alongLateral(point(4, 0, -3), point(0, 0, 0), point(10, 0, 0))
		expect(other):toBe(-3)
		expect(function()
			Placement.alongLateral(point(1, 0, 1), point(2, 0, 2), point(2, 0, 2))
		end):toThrow "distinct"
	end)

	it("finds the nearest item and keeps the first of equal distances", function()
		local items = {
			{ id = "far", at = point(9, 0, 0) },
			{ id = "first", at = point(0, 0, 4) },
			{ id = "second", at = point(4, 0, 0) },
		}
		local function at(item: { id: string, at: Author.PlacementPosition }): Author.PlacementPosition
			return item.at
		end
		local item, found = Placement.nearest(point(0, 0, 0), items, at)
		expect(if item ~= nil then item.id else nil):toBe "first"
		expect(found):toBe(4)
		local none, infinite = Placement.nearest(point(0, 0, 0), {}, at)
		expect(none):toBe(nil)
		expect(infinite):toBe(math.huge)
	end)

	it("spaces a ring evenly from the first offset", function()
		local offsets = Placement.ring(4, 2)
		expect(#offsets):toBe(4)
		expect(offsets[1].x):toBe(2)
		expect(offsets[1].z):toBe(0)
		expect(math.abs(offsets[2].x) < 1e-9):toBe(true)
		expect(offsets[2].z):toBe(2)
		expect(function()
			Placement.ring(0, 2)
		end):toThrow "count"
		expect(function()
			Placement.ring(3, math.huge)
		end):toThrow "radius"
	end)
end)

describe("Author.placement.check", function()
	local points: { [string]: Author.PlacementPosition } = {
		hub = point(0, 0, 0),
		near = point(6, 8, 0),
		mid = point(30, 0, 0),
		far = point(90, 0, 0),
	}

	it("reports every pair closer than a separation, in id order", function()
		local violations = Placement.check(points, {
			{ kind = "separation", ids = { "hub", "near", "mid" }, minimum = 40 },
		})
		expect(#violations):toBe(3)
		expect(violations[1].subject):toBe "hub"
		expect(violations[1].other):toBe "near"
		expect(violations[1].actual):toBe(6)
		expect(violations[1].required):toBe(40)
		expect(violations[2].other):toBe "mid"
		expect(violations[3].subject):toBe "near"
	end)

	it("measures height only when asked and honors tolerance", function()
		local ids = { "hub", "near" }
		expect(#Placement.check(points, { { kind = "separation", ids = ids, minimum = 10 } })):toBe(1)
		expect(#Placement.check(points, { { kind = "separation", ids = ids, minimum = 10, space = "xyz" } })):toBe(0)
		expect(#Placement.check(points, { { kind = "separation", ids = ids, minimum = 6.001 } })):toBe(1)
		expect(#Placement.check(points, { { kind = "separation", ids = ids, minimum = 6.001, tolerance = 0.01 } })):toBe(
			0
		)
	end)

	it("names the nearest offender of a clearance and its edge", function()
		local violations = Placement.check(points, {
			{ kind = "clearance", subject = "hub", from = { "far", "mid", "near" }, minimum = 40 },
		})
		expect(#violations):toBe(1)
		expect(violations[1].other):toBe "near"
		expect(violations[1].actual):toBe(6)
		expect(#Placement.check(points, { { kind = "clearance", subject = "hub", from = { "mid" }, minimum = 30 } })):toBe(
			0
		)
		local strict = Placement.check(
			points,
			{ { kind = "clearance", subject = "hub", from = { "mid" }, minimum = 30, strict = true } }
		)
		expect(#strict):toBe(1)
	end)

	it("keeps a point within a radius of its anchor", function()
		expect(#Placement.check(points, { { kind = "within", subject = "near", anchor = "hub", radius = 6 } })):toBe(0)
		local violations =
			Placement.check(points, { { kind = "within", subject = "mid", anchor = "hub", radius = 25 } })
		expect(violations[1].actual):toBe(30)
		expect(violations[1].required):toBe(25)
		expect(violations[1].other):toBe "hub"
	end)

	it("keeps a point on a path corridor", function()
		local path = { point(0, 0, -5), point(100, 0, -5) }
		expect(#Placement.check(points, { { kind = "path", subject = "hub", path = path, halfWidth = 5 } })):toBe(0)
		local violations = Placement.check(points, { { kind = "path", subject = "hub", path = path, halfWidth = 4 } })
		expect(violations[1].actual):toBe(5)
		expect(violations[1].other):toBe(nil)
	end)

	it("tags each violation with its constraint index", function()
		local violations = Placement.check(points, {
			{ kind = "within", subject = "near", anchor = "hub", radius = 6 },
			{ kind = "within", subject = "mid", anchor = "hub", radius = 1 },
			{ kind = "within", subject = "far", anchor = "hub", radius = 1 },
		})
		expect(#violations):toBe(2)
		expect(violations[1].index):toBe(2)
		expect(violations[2].index):toBe(3)
	end)

	it("refuses undeclared points, missing numbers and unknown kinds", function()
		rejectConstraint("not declared", points, { kind = "within", subject = "ghost", anchor = "hub", radius = 1 })
		rejectConstraint("minimum", points, { kind = "clearance", subject = "hub", from = { "mid" } })
		rejectConstraint("radius", points, { kind = "within", subject = "hub", anchor = "mid", radius = math.huge })
		rejectConstraint("unknown kind", points, { kind = "bogus" })
	end)

	it("is deterministic across repeated runs", function()
		local constraints: { Author.PlacementConstraint } = {
			{ kind = "separation", ids = { "hub", "near", "mid", "far" }, minimum = 50 },
		}
		expect(Placement.check(points, constraints)):toEqual(Placement.check(points, constraints))
	end)
end)

describe("Author.placement numeric and space refusals", function()
	local origin = point(0, 0, 0)
	local nan = math.huge - math.huge

	it("refuses non-finite coordinates in a constraint's points", function()
		rejectConstraint(
			"placement/non-finite-number",
			{ a = point(nan, 0, 0), b = origin },
			{ kind = "within", subject = "a", anchor = "b", radius = 5 }
		)
		rejectConstraint(
			"placement/non-finite-number",
			{ a = origin, b = point(0, math.huge, 0) },
			{ kind = "clearance", subject = "a", from = { "b" }, minimum = 5 }
		)
		rejectConstraint(
			"placement/non-finite-number",
			{ a = origin },
			{ kind = "path", subject = "a", path = { origin, point(1, 0, -math.huge) }, halfWidth = 1 }
		)
	end)

	it("refuses a non-finite or negative tolerance and threshold", function()
		local points = { a = origin, b = origin }
		for _, tolerance in { nan, math.huge } do
			rejectConstraint(
				"placement/non-finite-number",
				points,
				{ kind = "separation", ids = { "a", "b" }, minimum = 100, tolerance = tolerance }
			)
		end
		rejectConstraint(
			"placement/negative-number",
			points,
			{ kind = "separation", ids = { "a", "b" }, minimum = 1, tolerance = -1 }
		)
		rejectConstraint(
			"placement/negative-number",
			points,
			{ kind = "within", subject = "a", anchor = "b", radius = -1 }
		)
		rejectConstraint(
			"placement/negative-number",
			points,
			{ kind = "clearance", subject = "a", from = { "b" }, minimum = -1 }
		)
		rejectConstraint(
			"placement/negative-number",
			points,
			{ kind = "path", subject = "a", path = { origin, point(1, 0, 0) }, halfWidth = -1 }
		)
	end)

	it("refuses non-finite arguments to every measurement", function()
		local bad = point(nan, 0, 0)
		expect(function()
			Placement.distance(bad, origin)
		end):toThrow "placement/non-finite-number"
		expect(function()
			Placement.distanceToPath(bad, { origin, point(1, 0, 0) })
		end):toThrow "placement/non-finite-number"
		expect(function()
			Placement.alongLateral(origin, origin, point(math.huge, 0, 0))
		end):toThrow "placement/non-finite-number"
		expect(function()
			Placement.nearest(origin, { bad }, function(item)
				return item
			end)
		end):toThrow "placement/non-finite-number"
		expect(function()
			Placement.ring(nan, 1)
		end):toThrow "placement/bad-ring"
		expect(function()
			Placement.ring(3, nan)
		end):toThrow "placement/non-finite-number"
		expect(function()
			Placement.ring(3, -1)
		end):toThrow "placement/negative-number"
	end)

	it("refuses a path constraint that asks for three-dimensional distance", function()
		local path = { origin, point(10, 0, 0) }
		rejectConstraint(
			"placement/unsupported-space",
			{ a = point(5, 100, 0) },
			{ kind = "path", subject = "a", path = path, halfWidth = 1, space = "xyz" }
		)
		Support.invalidCall("placement/unsupported-space", Placement.distanceToPath, point(5, 100, 0), path, "xyz")
		Support.invalidCall(
			"placement/unsupported-space",
			Placement.alongLateral,
			point(5, 100, 0),
			origin,
			path[2],
			"xyz"
		)
	end)

	it("refuses an unknown space everywhere it is accepted", function()
		Support.invalidCall("placement/unknown-space", Placement.distance, origin, origin, "xy")
		Support.invalidCall("placement/unknown-space", Placement.check, { a = origin, b = origin }, {
			{
				kind = "within",
				subject = "a",
				anchor = "b",
				radius = 1,
				space = "plane",
			},
		})
		Support.invalidCall("placement/unknown-space", Placement.check, { a = origin }, {
			{
				kind = "path",
				subject = "a",
				path = { origin, point(1, 0, 0) },
				halfWidth = 1,
				space = "plane",
			},
		})
		expect(
			#Placement.check(
				{ a = origin, b = origin },
				{ { kind = "within", subject = "a", anchor = "b", radius = 1, space = "xz" } }
			)
		):toBe(0)
	end)
end)

describe("Author.placement.spread and pathPoint", function()
	it("starts a spread on its anchor and walks outward deterministically", function()
		local dx, dz = Placement.spread(1, 3.5)
		expect(dx):toBe(0)
		expect(dz):toBe(0)
		local x2, z2 = Placement.spread(2, 3.5)
		expect(math.abs(math.sqrt(x2 * x2 + z2 * z2) - 3.5) < 1e-9):toBe(true)
		local x5, z5 = Placement.spread(5, 2)
		expect(math.abs(math.sqrt(x5 * x5 + z5 * z5) - 4) < 1e-9):toBe(true)
		local again, againZ = Placement.spread(5, 2)
		expect(again):toBe(x5)
		expect(againZ):toBe(z5)
	end)

	it("refuses a bad ordinal or step", function()
		expect(function()
			Placement.spread(0, 3.5)
		end):toThrow "placement/bad-ordinal"
		expect(function()
			Placement.spread(1.5, 3.5)
		end):toThrow "placement/bad-ordinal"
		expect(function()
			Placement.spread(2, -1)
		end):toThrow "placement/negative-number"
	end)

	it("places a point along and beside a straight path, extending past its ends", function()
		local path = { point(10, 0, 10), point(10, 0, 30) }
		local placed = Placement.pathPoint(path, 5, 2, 7)
		expect(placed):toEqual(point(8, 7, 15))
		expect(Placement.pathPoint(path, 25, 0, 0).z):toBe(35)
		expect(Placement.pathPoint(path, -5, 0, 0).z):toBe(5)
	end)

	it("follows the segment that holds the distance along a bent path", function()
		local path = { point(0, 0, 0), point(10, 0, 0), point(10, 0, 10) }
		expect(Placement.pathPoint(path, 4, 0, 0).x):toBe(4)
		local bent = Placement.pathPoint(path, 14, 0, 0)
		expect(bent.x):toBe(10)
		expect(bent.z):toBe(4)
	end)

	it("refuses a short path and a doubled vertex", function()
		expect(function()
			Placement.pathPoint({ point(0, 0, 0) }, 1, 0, 0)
		end):toThrow "placement/short-path"
		expect(function()
			Placement.pathPoint({ point(0, 0, 0), point(0, 5, 0) }, 1, 0, 0)
		end):toThrow "placement/degenerate-segment"
	end)
end)

describe("Author.placement.resolve", function()
	local anchors = {
		hub = point(100, 4, 200),
		gate = point(140, 6, 200),
	}
	local routes = { main = { point(0, 0, 0), point(0, 0, 100) } }

	local function entries(): { Author.PlacementRule }
		return {
			{ id = "camp", kind = "offset", from = "hub", dx = 5, dz = -3 },
			{ id = "well", kind = "offset", from = "camp", dx = 1, dy = 2, dz = 1 },
			{ id = "fixed", kind = "absolute", x = 7, z = 9 },
			{ id = "road", kind = "route", route = "main", along = 40, lateral = 3 },
			{ id = "crowd", kind = "spread", from = "gate", ordinal = 3 },
		}
	end

	local function resolve(rules: { Author.PlacementRule })
		return Placement.resolve { anchors = anchors, routes = routes, spreadDistance = 3.5, entries = rules }
	end

	it("resolves absolute, offset, route and spread rules against anchors", function()
		local placed = resolve(entries())
		expect(placed.camp):toEqual(point(105, 4, 197))
		expect(placed.well):toEqual(point(106, 6, 198))
		expect(placed.fixed):toEqual(point(7, 0, 9))
		expect(placed.road):toEqual(point(-3, 0, 40))
		local dx, dz = Placement.spread(3, 3.5)
		expect(placed.crowd):toEqual { x = 140 + dx, y = 6, z = 200 + dz }
	end)

	it("gives the same positions for any rule order and any repeat", function()
		local forward = resolve(entries())
		local reversed = entries()
		local count = #reversed
		for index = 1, count // 2 do
			reversed[index], reversed[count - index + 1] = reversed[count - index + 1], reversed[index]
		end
		local backward = resolve(reversed)
		expect(backward):toEqual(forward)
		expect(resolve(entries())):toEqual(forward)
	end)

	it("does not touch its inputs", function()
		local input = entries()
		resolve(input)
		expect(input):toEqual(entries())
		expect(anchors.hub):toEqual(point(100, 4, 200))
	end)

	it("refuses an unknown anchor, route and rule kind", function()
		rejectRule("placement/unknown-anchor", {
			anchors = anchors,
			entries = { { id = "a", kind = "offset", from = "nowhere", dx = 0, dz = 0 } },
		})
		rejectRule(
			"placement/unknown-route",
			{ entries = { { id = "a", kind = "route", route = "none", along = 1, lateral = 0 } } }
		)
		rejectRule("placement/unknown-rule", { entries = { { id = "a", kind = "bogus" } } })
	end)

	it("refuses a cycle and names it", function()
		rejectRule("a -> b -> c -> a", {
			entries = {
				{ id = "a", kind = "offset", from = "b", dx = 1, dz = 0 },
				{ id = "b", kind = "offset", from = "c", dx = 1, dz = 0 },
				{ id = "c", kind = "offset", from = "a", dx = 1, dz = 0 },
			},
		})
		rejectRule(
			"placement/cyclic-reference",
			{ entries = { { id = "a", kind = "offset", from = "a", dx = 1, dz = 0 } } }
		)
	end)

	it("refuses duplicate ids, shadowed anchors and non-finite numbers", function()
		rejectRule("placement/duplicate-id", {
			entries = {
				{ id = "a", kind = "absolute", x = 0, z = 0 },
				{ id = "a", kind = "absolute", x = 1, z = 1 },
			},
		})
		rejectRule(
			"placement/duplicate-id",
			{ anchors = anchors, entries = { { id = "hub", kind = "absolute", x = 0, z = 0 } } }
		)
		rejectRule(
			"placement/non-finite-number",
			{ entries = { { id = "a", kind = "absolute", x = math.huge, z = 0 } } }
		)
		rejectRule("placement/non-finite-number", {
			anchors = { hub = point(0, 0, math.huge - math.huge) },
			entries = { { id = "a", kind = "offset", from = "hub", dx = 0, dz = 0 } },
		})
		rejectRule("placement/bad-ordinal", {
			anchors = anchors,
			entries = { { id = "a", kind = "spread", from = "hub", ordinal = 0 } },
			spreadDistance = 3,
		})
		rejectRule("placement/non-finite-number", {
			anchors = anchors,
			entries = { { id = "a", kind = "spread", from = "hub", ordinal = 1 } },
		})
	end)
end)

describe("Author.placement authoring errors", function()
	local origin = point(0, 0, 0)
	local points = { a = origin, b = point(1, 0, 0) }

	it("refuses constraints that cannot constrain anything", function()
		local function refused(constraint: unknown, field: string)
			local ok, message = pcall(Support.invoke, Placement.check, points, { constraint })
			expect(ok):toBe(false)
			expect(tostring(message)):toContain "placement/bad-constraint"
			expect(tostring(message)):toContain "constraint 1"
			expect(tostring(message)):toContain(field)
		end
		refused({ kind = "separation", minimum = 1 }, "ids")
		refused({ kind = "separation", ids = { "a" }, minimum = 1 }, "ids")
		refused({ kind = "clearance", subject = "a", minimum = 1 }, "from")
		refused({ kind = "clearance", subject = "a", from = {}, minimum = 1 }, "from")
		refused({ kind = "clearance", minimum = 1, from = { "a" } }, "subject")
		refused({ kind = "within", subject = "a", radius = 1 }, "anchor")
		refused({ kind = "within", anchor = "a", radius = 1 }, "subject")
		refused({ kind = "path", subject = "a", halfWidth = 1 }, "path")
		refused({ kind = "path", subject = "a", halfWidth = 1, path = "road" }, "path")
	end)

	it("refuses non-table points and constraints", function()
		Support.invalidCall("placement/bad-constraint", Placement.check, points, "none")
		Support.invalidCall("placement/bad-constraint", Placement.check, nil, {})
		Support.invalidCall("placement/bad-constraint", Placement.check, points, { "x" })
	end)

	it("refuses a degenerate segment however short the walk", function()
		local path = { origin, point(10, 0, 0), point(10, 5, 0) }
		expect(function()
			Placement.pathPoint(path, 1, 0, 0)
		end):toThrow "placement/degenerate-segment"
		expect(function()
			Placement.pathPoint(path, 50, 0, 0)
		end):toThrow "placement/degenerate-segment"
	end)

	it("refuses a malformed resolve spec and names spreadDistance", function()
		Support.invalidCall("placement/bad-rule", Placement.resolve, nil)
		Support.invalidCall("placement/bad-rule", Placement.resolve, { entries = "x" })
		rejectRule("spreadDistance", {
			anchors = { hub = origin },
			entries = { { id = "a", kind = "spread", from = "hub", ordinal = 1 } },
		})
	end)

	it("returns entries only and defaults rule heights to zero", function()
		local placed = Placement.resolve {
			anchors = { hub = point(1, 9, 1) },
			entries = { { id = "a", kind = "absolute", x = 2, z = 2 } },
		}
		expect(placed):toEqual { a = point(2, 0, 2) }
	end)
end)

return nil
