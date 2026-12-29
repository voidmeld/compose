--!strict
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local expectThrows, sheet = Support.invalidCall, Author.bake.layoutSheet
local function world(entries: { Author.Entry }): Author.EntrySet
	return Author.set { name = "world-layout", idKey = "id", entries = entries }
end
local function bake(entries: { Author.Entry }, name: string?): Author.LayoutSheet
	local b = { x = -10, y = -5, width = 30, height = 20 }
	return sheet {
		name = name or "Neutral world",
		coordinateSpace = "world-xz",
		unit = "m",
		bounds = b,
		scale = 2,
		set = world(entries),
	}
end
local function point(id: string, x: number, y: number, label: string?): Author.Entry
	return { id = id, kind = "point", x = x, y = y, label = label }
end
local function rect(id: string, x: number, y: number, w: number, h: number, label: string?, rot: number?): Author.Entry
	return { id = id, kind = "rect", x = x, y = y, width = w, height = h, label = label, rotationDegrees = rot }
end
local function has(text: string, needles: { string })
	for _, needle in needles do
		expect(text):toContain(needle)
	end
end

describe("Author.bake.layoutSheet", function()
	it("returns the explicit input-to-sheet transform", function()
		local r = bake { point("anchor", -10, -5) }
		expect(r.transform):toEqual { scale = 2, offsetX = 44, offsetY = 58, width = 388, height = 112 }
		expect(r.svg):toContain '<circle class="point" cx="24" cy="48" r="4"/>'
	end)
	it("sorts geometry by semantic id independently of authored order", function()
		local a, b = point("zeta", 2, 3, "Last"), rect("alpha", 0, 0, 4, 2)
		expect(bake({ a, b }).svg):toBe(bake({ b, a }).svg)
	end)
	it("maps a rotated footprint around its transformed center", function()
		local svg = bake({ rect("tower", 0, 5, 4, 2, nil, 30) }).svg
		expect(svg):toContain '<rect class="shape" x="44" y="68" width="8" height="4" transform="rotate(30 48 70)"/>'
	end)
	it("escapes names, labels, and semantic ids without changing the transform", function()
		local plain = bake({ point("a", 0, 0, "A") }, "A")
		local esc = bake({ point("a&<\"'", 0, 0, '<Gate & "camp">') }, '<Map & "plan">')
		expect(esc.transform):toEqual(plain.transform)
		has(esc.svg, {
			"&lt;Map &amp; &quot;plan&quot;&gt;",
			'id="a&amp;&lt;&quot;&apos;"',
			"&lt;Gate &amp; &quot;camp&quot;&gt;",
		})
	end)
	it("keeps nested boundaries visible and renders annotations after all geometry", function()
		local svg = bake({ rect("child", 2, 2, 4, 4, "Child"), rect("z-parent", 0, 0, 20, 12, "Parent") }).svg
		local c = Support.numberValue((string.find(svg, '<g id="child"', 1, true)))
		local p = Support.numberValue((string.find(svg, '<g id="z-parent"', 1, true)))
		local a = Support.numberValue((string.find(svg, '<g class="annotations">', 1, true)))
		expect({ c < p, p < a }):toEqual { true, true }
		has(svg, { ".shape{fill:none;", 'data-for="child"', ">1. Child</text>", ">2. Parent</text>" })
	end)
	it("separates title and metadata without changing geometry placement", function()
		local svg = bake({ point("anchor", -10, -5) }, "A long narrow-sheet title").svg
		local want = {
			'<text class="title" x="24" y="19">A long narrow-sheet title</text>',
			'<text class="meta" x="24" y="38">world-xz · m</text>',
			'<circle class="point" cx="24" cy="48" r="4"/>',
		}
		has(svg, want)
	end)
	it("renders a UI rectangle, point, and polyline in one declared space", function()
		local pts = { { x = 20, y = 20 }, { x = 50, y = 40 }, { x = 80, y = 60 } }
		local es: { Author.Entry } = {
			{ key = "frame", kind = "rect", x = 10, y = 10, width = 80, height = 60, label = "Frame" },
			{ key = "focus", kind = "point", x = 50, y = 40 },
			{ key = "flow", kind = "polyline", points = pts },
		}
		local set = Author.set { name = "panel", idKey = "key", entries = es }
		local r = sheet {
			name = "Panel plan",
			coordinateSpace = "ui-pixels",
			unit = "pixel",
			bounds = { x = 0, y = 0, width = 100, height = 80 },
			scale = 1,
			set = set,
		}
		has(r.svg, { 'points="44,68 74,88 104,108"', 'data-kind="rect"', 'data-kind="point"' })
	end)
	it("refuses duplicate ids and mixed coordinate spaces", function()
		expectThrows("duplicate-id", bake, { point("same", 0, 0), point("same", 1, 1) })
		expectThrows(
			"mixed-coordinate-space",
			bake,
			{ { id = "mixed", kind = "point", coordinateSpace = "ui-pixels", x = 0, y = 0 } }
		)
	end)
	it("refuses non-finite geometry and invalid positive extents", function()
		expectThrows("nonfinite-geometry", bake, { point("bad-point", math.huge, 0) })
		expectThrows("nonpositive-extent", bake, { rect("bad-rect", 0, 0, 0, 2) })
		local function raw(name: string, w: number, scale: number)
			return {
				name = name,
				coordinateSpace = "ui-pixels",
				unit = "pixel",
				bounds = { x = 0, y = 0, width = w, height = 80 },
				scale = scale,
				set = world {},
			}
		end
		expectThrows("nonpositive-extent", sheet, raw("Bad bounds", -1, 1))
		expectThrows("scale", sheet, raw("Bad scale", 100, 0))
	end)
	it("refuses a polyline shorter than two points and an unknown kind", function()
		expectThrows("short-polyline", bake, { { id = "short", kind = "polyline", points = { { x = 0, y = 0 } } } })
		expectThrows("unknown-kind", bake, { { id = "ellipse", kind = "ellipse", x = 0, y = 0 } })
	end)
end)

return nil
