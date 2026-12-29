--!strict
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local Placement, expectThrows = Author.placement, Support.invalidCall
local function point(x: number, y: number, z: number): Author.PlacementPosition
	return { x = x, y = y, z = z }
end
local origin, nan = point(0, 0, 0), math.huge - math.huge
local function expectEqual(a: unknown, b: unknown)
	expect(a):toEqual(b)
end
local function badRule(msg: string, spec: Author.PlacementResolveSpec)
	expectThrows(msg, Placement.resolve, spec)
end
local function badCheck(msg: string, pts: { [string]: Author.PlacementPosition }, c: Author.PlacementConstraint)
	expectThrows(msg, Placement.check, pts, { c })
end
local function separation(
	ids: { string },
	min: number,
	sp: Author.PlacementSpace?,
	tol: number?
): Author.PlacementConstraint
	return { kind = "separation", ids = ids, minimum = min, space = sp, tolerance = tol }
end
local function clearance(sub: string, from: { string }, min: number?, st: boolean?): Author.PlacementConstraint
	return { kind = "clearance", subject = sub, from = from, minimum = min, strict = st }
end
local function within(sub: string, anc: string, r: number?, sp: Author.PlacementSpace?): Author.PlacementConstraint
	return { kind = "within", subject = sub, anchor = anc, radius = r, space = sp }
end
local function pathCheck(
	sub: string,
	path: { Author.PlacementPosition },
	hw: number?,
	sp: Author.PlacementSpace?
): Author.PlacementConstraint
	return { kind = "path", subject = sub, path = path, halfWidth = hw, space = sp }
end
local function offset(id: string, from: string, dx: number, dz: number, dy: number?): Author.PlacementRule
	return { id = id, kind = "offset", from = from, dx = dx, dy = dy, dz = dz }
end
local function absolute(id: string, x: number, z: number): Author.PlacementRule
	return { id = id, kind = "absolute", x = x, z = z }
end

describe("Author.placement measurements", function()
	it("measures plan distance and optionally height", function()
		local p = point(3, 12, 4)
		expectEqual({
			Placement.distance(origin, p),
			Placement.distance(origin, p, "xyz"),
			Placement.distance(point(1, 0, 1), point(1, 0, 4), "xyz"),
		}, { 5, 13, 3 })
	end)
	it("measures the distance to the nearest segment of a path", function()
		local path = { origin, point(10, 0, 0), point(10, 0, 10) }
		local d = Placement.distanceToPath
		expectEqual({ d(point(5, 9, 3), path), d(point(13, 0, 5), path), d(point(-4, 0, 3), path) }, { 3, 3, 5 })
		expectThrows("two points", d, origin, { origin })
	end)
	it("splits a point into along and lateral components of a segment", function()
		local a, l, n = Placement.alongLateral(point(4, 0, 3), origin, point(10, 0, 0))
		local _, o = Placement.alongLateral(point(4, 0, -3), origin, point(10, 0, 0))
		expectEqual({ a, l, n, o }, { 4, 3, 10, -3 })
		expectThrows("distinct", Placement.alongLateral, point(1, 0, 1), point(2, 0, 2), point(2, 0, 2))
	end)
	it("finds the nearest item and keeps the first of equal distances", function()
		local items = {
			{ id = "far", at = point(9, 0, 0) },
			{ id = "first", at = point(0, 0, 4) },
			{ id = "second", at = point(4, 0, 0) },
		}
		local function at(i: { id: string, at: Author.PlacementPosition }): Author.PlacementPosition
			return i.at
		end
		local item, found = Placement.nearest(origin, items, at)
		local none, inf = Placement.nearest(origin, {}, at)
		expectEqual({ if item then item.id else nil, found, none == nil, inf }, { "first", 4, true, math.huge })
	end)
	it("spaces a ring evenly from the first offset", function()
		local r = Placement.ring(4, 2)
		expectEqual({ #r, r[1].x, r[1].z, math.abs(r[2].x) < 1e-9, r[2].z }, { 4, 2, 0, true, 2 })
		expectThrows("count", Placement.ring, 0, 2)
		expectThrows("radius", Placement.ring, 3, math.huge)
	end)
end)

describe("Author.placement.check", function()
	local pts: { [string]: Author.PlacementPosition } =
		{ hub = origin, near = point(6, 8, 0), mid = point(30, 0, 0), far = point(90, 0, 0) }
	local function checkOne(c: Author.PlacementConstraint)
		return Placement.check(pts, { c })
	end
	it("reports every pair closer than a separation, in id order", function()
		local v = checkOne(separation({ "hub", "near", "mid" }, 40))
		expectEqual(
			{ #v, v[1].subject, v[1].other, v[1].actual, v[1].required, v[2].other, v[3].subject },
			{ 3, "hub", "near", 6, 40, "mid", "near" }
		)
	end)
	it("measures height only when asked and honors tolerance", function()
		local ids = { "hub", "near" }
		expectEqual({
			#checkOne(separation(ids, 10)),
			#checkOne(separation(ids, 10, "xyz")),
			#checkOne(separation(ids, 6.001)),
			#checkOne(separation(ids, 6.001, nil, 0.01)),
		}, { 1, 0, 1, 0 })
	end)
	it("names the nearest offender of a clearance and its edge", function()
		local v = checkOne(clearance("hub", { "far", "mid", "near" }, 40))
		expectEqual({
			#v,
			v[1].other,
			v[1].actual,
			#checkOne(clearance("hub", { "mid" }, 30)),
			#checkOne(clearance("hub", { "mid" }, 30, true)),
		}, { 1, "near", 6, 0, 1 })
	end)
	it("keeps a point within a radius of its anchor", function()
		local v = checkOne(within("mid", "hub", 25))
		expectEqual(
			{ #checkOne(within("near", "hub", 6)), v[1].actual, v[1].required, v[1].other },
			{ 0, 30, 25, "hub" }
		)
	end)
	it("keeps a point on a path corridor", function()
		local path = { point(0, 0, -5), point(100, 0, -5) }
		local v = checkOne(pathCheck("hub", path, 4))
		expectEqual({ #checkOne(pathCheck("hub", path, 5)), v[1].actual, v[1].other == nil }, { 0, 5, true })
	end)
	it("tags each violation with its constraint index", function()
		local v = Placement.check(pts, { within("near", "hub", 6), within("mid", "hub", 1), within("far", "hub", 1) })
		expectEqual({ #v, v[1].index, v[2].index }, { 2, 2, 3 })
	end)
	it("refuses undeclared points, missing numbers and unknown kinds", function()
		badCheck("not declared", pts, within("ghost", "hub", 1))
		badCheck("minimum", pts, clearance("hub", { "mid" }))
		badCheck("radius", pts, within("hub", "mid", math.huge))
		badCheck("unknown kind", pts, { kind = "bogus" })
	end)
	it("is deterministic across repeated runs", function()
		local cs = { separation({ "hub", "near", "mid", "far" }, 50) }
		expectEqual(Placement.check(pts, cs), Placement.check(pts, cs))
	end)
end)

describe("Author.placement numeric and space refusals", function()
	local ab = { a = origin, b = origin }
	it("refuses non-finite coordinates in a constraint's points", function()
		badCheck("placement/non-finite-number", { a = point(nan, 0, 0), b = origin }, within("a", "b", 5))
		badCheck("placement/non-finite-number", { a = origin, b = point(0, math.huge, 0) }, clearance("a", { "b" }, 5))
		badCheck("placement/non-finite-number", { a = origin }, pathCheck("a", { origin, point(1, 0, -math.huge) }, 1))
	end)
	it("refuses a non-finite or negative tolerance and threshold", function()
		for _, t in { nan, math.huge } do
			badCheck("placement/non-finite-number", ab, separation({ "a", "b" }, 100, nil, t))
		end
		for _, c in
			{
				separation({ "a", "b" }, 1, nil, -1),
				within("a", "b", -1),
				clearance("a", { "b" }, -1),
				pathCheck("a", { origin, point(1, 0, 0) }, -1),
			}
		do
			badCheck("placement/negative-number", ab, c)
		end
	end)
	it("refuses non-finite arguments to every measurement", function()
		local bad, nf = point(nan, 0, 0), "placement/non-finite-number"
		local function id(item: Author.PlacementPosition): Author.PlacementPosition
			return item
		end
		expectThrows(nf, Placement.distance, bad, origin)
		expectThrows(nf, Placement.distanceToPath, bad, { origin, point(1, 0, 0) })
		expectThrows(nf, Placement.alongLateral, origin, origin, point(math.huge, 0, 0))
		expectThrows(nf, Placement.nearest, origin, { bad }, id)
		expectThrows("placement/bad-ring", Placement.ring, nan, 1)
		expectThrows(nf, Placement.ring, 3, nan)
		expectThrows("placement/negative-number", Placement.ring, 3, -1)
	end)
	it("refuses a path constraint that asks for three-dimensional distance", function()
		local path, hi, msg = { origin, point(10, 0, 0) }, point(5, 100, 0), "placement/unsupported-space"
		badCheck(msg, { a = hi }, pathCheck("a", path, 1, "xyz"))
		expectThrows(msg, Placement.distanceToPath, hi, path, "xyz")
		expectThrows(msg, Placement.alongLateral, hi, origin, path[2], "xyz")
	end)
	it("refuses an unknown space everywhere it is accepted", function()
		local msg = "placement/unknown-space"
		expectThrows(msg, Placement.distance, origin, origin, "xy")
		expectThrows(
			msg,
			Placement.check,
			ab,
			{ { kind = "within", subject = "a", anchor = "b", radius = 1, space = "plane" } }
		)
		expectThrows(
			msg,
			Placement.check,
			{ a = origin },
			{ { kind = "path", subject = "a", path = { origin, point(1, 0, 0) }, halfWidth = 1, space = "plane" } }
		)
		expect(#Placement.check(ab, { within("a", "b", 1, "xz") })):toBe(0)
	end)
end)

describe("Author.placement.spread and pathPoint", function()
	it("starts a spread on its anchor and walks outward deterministically", function()
		local dx, dz = Placement.spread(1, 3.5)
		local x2, z2 = Placement.spread(2, 3.5)
		local x5, z5 = Placement.spread(5, 2)
		local a5, az5 = Placement.spread(5, 2)
		local r2, r5 =
			math.abs(math.sqrt(x2 * x2 + z2 * z2) - 3.5) < 1e-9, math.abs(math.sqrt(x5 * x5 + z5 * z5) - 4) < 1e-9
		expectEqual({ dx, dz, r2, r5, a5, az5 }, { 0, 0, true, true, x5, z5 })
	end)
	it("refuses a bad ordinal or step", function()
		expectThrows("placement/bad-ordinal", Placement.spread, 0, 3.5)
		expectThrows("placement/bad-ordinal", Placement.spread, 1.5, 3.5)
		expectThrows("placement/negative-number", Placement.spread, 2, -1)
	end)
	it("places a point along and beside a straight path, extending past its ends", function()
		local path = { point(10, 0, 10), point(10, 0, 30) }
		expectEqual({
			Placement.pathPoint(path, 5, 2, 7),
			Placement.pathPoint(path, 25, 0, 0).z,
			Placement.pathPoint(path, -5, 0, 0).z,
		}, { point(8, 7, 15), 35, 5 })
	end)
	it("follows the segment that holds the distance along a bent path", function()
		local path = { origin, point(10, 0, 0), point(10, 0, 10) }
		local bent = Placement.pathPoint(path, 14, 0, 0)
		expectEqual({ Placement.pathPoint(path, 4, 0, 0).x, bent.x, bent.z }, { 4, 10, 4 })
	end)
	it("refuses a short path and a doubled vertex", function()
		expectThrows("placement/short-path", Placement.pathPoint, { origin }, 1, 0, 0)
		expectThrows("placement/degenerate-segment", Placement.pathPoint, { origin, point(0, 5, 0) }, 1, 0, 0)
	end)
end)

describe("Author.placement.resolve", function()
	local anchors = { hub = point(100, 4, 200), gate = point(140, 6, 200) }
	local routes = { main = { origin, point(0, 0, 100) } }
	local function entries(): { Author.PlacementRule }
		return {
			offset("camp", "hub", 5, -3),
			offset("well", "camp", 1, 1, 2),
			absolute("fixed", 7, 9),
			{ id = "road", kind = "route", route = "main", along = 40, lateral = 3 },
			{ id = "crowd", kind = "spread", from = "gate", ordinal = 3 },
		}
	end
	local function resolve(rules: { Author.PlacementRule })
		return Placement.resolve { anchors = anchors, routes = routes, spreadDistance = 3.5, entries = rules }
	end
	it("resolves absolute, offset, route and spread rules against anchors", function()
		local placed, dx, dz = resolve(entries()), Placement.spread(3, 3.5)
		local want = {
			camp = point(105, 4, 197),
			well = point(106, 6, 198),
			fixed = point(7, 0, 9),
			road = point(-3, 0, 40),
			crowd = point(140 + dx, 6, 200 + dz),
		}
		expectEqual(placed, want)
	end)
	it("gives the same positions for any rule order and any repeat", function()
		local fwd, rev = resolve(entries()), entries()
		for i = 1, #rev // 2 do
			rev[i], rev[#rev - i + 1] = rev[#rev - i + 1], rev[i]
		end
		expectEqual({ resolve(rev), resolve(entries()) }, { fwd, fwd })
	end)
	it("does not touch its inputs", function()
		local input = entries()
		resolve(input)
		expectEqual({ input, anchors.hub }, { entries(), point(100, 4, 200) })
	end)
	it("refuses an unknown anchor, route and rule kind", function()
		badRule("placement/unknown-anchor", { anchors = anchors, entries = { offset("a", "nowhere", 0, 0) } })
		badRule(
			"placement/unknown-route",
			{ entries = { { id = "a", kind = "route", route = "none", along = 1, lateral = 0 } } }
		)
		badRule("placement/unknown-rule", { entries = { { id = "a", kind = "bogus" } } })
	end)
	it("refuses a cycle and names it", function()
		badRule(
			"a -> b -> c -> a",
			{ entries = { offset("a", "b", 1, 0), offset("b", "c", 1, 0), offset("c", "a", 1, 0) } }
		)
		badRule("placement/cyclic-reference", { entries = { offset("a", "a", 1, 0) } })
	end)
	it("refuses duplicate ids, shadowed anchors and non-finite numbers", function()
		badRule("placement/duplicate-id", { entries = { absolute("a", 0, 0), absolute("a", 1, 1) } })
		badRule("placement/duplicate-id", { anchors = anchors, entries = { absolute("hub", 0, 0) } })
		badRule("placement/non-finite-number", { entries = { absolute("a", math.huge, 0) } })
		badRule(
			"placement/non-finite-number",
			{ anchors = { hub = point(0, 0, nan) }, entries = { offset("a", "hub", 0, 0) } }
		)
		badRule("placement/bad-ordinal", {
			anchors = anchors,
			entries = { { id = "a", kind = "spread", from = "hub", ordinal = 0 } },
			spreadDistance = 3,
		})
		badRule(
			"placement/non-finite-number",
			{ anchors = anchors, entries = { { id = "a", kind = "spread", from = "hub", ordinal = 1 } } }
		)
	end)
end)

describe("Author.placement authoring errors", function()
	local pts = { a = origin, b = point(1, 0, 0) }
	it("refuses constraints that cannot constrain anything", function()
		local function bad(c: unknown, field: string)
			local ok, message = pcall(Support.invoke, Placement.check, pts, { c })
			expect(ok):toBe(false)
			for _, needle in { "placement/bad-constraint", "constraint 1", field } do
				expect(tostring(message)):toContain(needle)
			end
		end
		bad({ kind = "separation", minimum = 1 }, "ids")
		bad({ kind = "separation", ids = { "a" }, minimum = 1 }, "ids")
		bad({ kind = "clearance", subject = "a", minimum = 1 }, "from")
		bad({ kind = "clearance", subject = "a", from = {}, minimum = 1 }, "from")
		bad({ kind = "clearance", minimum = 1, from = { "a" } }, "subject")
		bad({ kind = "within", subject = "a", radius = 1 }, "anchor")
		bad({ kind = "within", anchor = "a", radius = 1 }, "subject")
		bad({ kind = "path", subject = "a", halfWidth = 1 }, "path")
		bad({ kind = "path", subject = "a", halfWidth = 1, path = "road" }, "path")
	end)
	it("refuses non-table points and constraints", function()
		expectThrows("placement/bad-constraint", Placement.check, pts, "none")
		expectThrows("placement/bad-constraint", Placement.check, nil, {})
		expectThrows("placement/bad-constraint", Placement.check, pts, { "x" })
	end)
	it("refuses a degenerate segment however short the walk", function()
		local path = { origin, point(10, 0, 0), point(10, 5, 0) }
		expectThrows("placement/degenerate-segment", Placement.pathPoint, path, 1, 0, 0)
		expectThrows("placement/degenerate-segment", Placement.pathPoint, path, 50, 0, 0)
	end)
	it("refuses a malformed resolve spec and names spreadDistance", function()
		expectThrows("placement/bad-rule", Placement.resolve, nil)
		expectThrows("placement/bad-rule", Placement.resolve, { entries = "x" })
		badRule(
			"spreadDistance",
			{ anchors = { hub = origin }, entries = { { id = "a", kind = "spread", from = "hub", ordinal = 1 } } }
		)
	end)
	it("returns entries only and defaults rule heights to zero", function()
		expectEqual(
			Placement.resolve { anchors = { hub = point(1, 9, 1) }, entries = { absolute("a", 2, 2) } },
			{ a = point(2, 0, 2) }
		)
	end)
end)

return nil
