--!strict

local Compose = require "../../src/core"
local Support = require "../support"
local List = require "./keyed-list"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

type Item = { id: string, disabled: boolean, x: number?, y: number? }
type Options = {
	disabled: ((Item, number) -> boolean)?,
	wrap: boolean?,
	position: ((Item, number) -> (number, number))?,
}

local function item(id: string, disabled: boolean?, x: number?, y: number?): Item
	return { id = id, disabled = disabled == true, x = x, y = y }
end
local function open(initial: { Item }, options: Options)
	local reactor = Compose.reactor.create()
	local owner, items = Compose.createOwner(reactor), Compose.cell(initial)
	local scope = Compose.withOwner(owner, function()
		return Compose.createFocusScope {
			from = items,
			key = List.idOf,
			disabled = options.disabled,
			wrap = options.wrap,
			position = options.position,
		}
	end)
	Compose.reactor.settle(reactor)
	return scope, owner, items, reactor
end

describe("focus scope", function()
	it("navigates stable enabled keys and wraps only when requested", function()
		local scope, owner = open({ item "one", item("two", true), item "three" }, {
			disabled = function(value: Item)
				return value.disabled
			end,
			wrap = true,
		})
		expect({ scope.next(), scope.next(), scope.next() }):toEqual { "one", "three", "one" }
		expect({ scope.focus "two", scope.isFocused("one"):peek() }):toEqual { false, true }
		Compose.owner.dispose(owner)
	end)
	it("clears a removed key and makes disposed controls inert", function()
		local scope, owner, items, reactor = open({ item "one" }, {})
		scope.focus "one"
		items:set {}
		Compose.reactor.settle(reactor)
		expect(scope.current:peek()):toBeNil()
		Compose.owner.dispose(owner)
		expect(scope.next()):toBeNil()
	end)
	it("moves directionally by geometry without coupling to a host", function()
		local places = { item("center", false, 0, 0), item("right", false, 10, 0), item("down", false, 0, 10) }
		local scope, owner = open(places, {
			position = function(value: Item)
				return value.x or 0, value.y or 0
			end,
		})
		scope.focus "center"
		expect(scope.move "right"):toBe "right"
		scope.focus "center"
		expect(scope.move "down"):toBe "down"
		Compose.owner.dispose(owner)
	end)
	it("rejects non-finite geometry and unwinds its owner", function()
		local reactor = Compose.reactor.create()
		local owner = Compose.createOwner(reactor)
		expect(function()
			Compose.withOwner(owner, function()
				Compose.createFocusScope {
					from = Compose.cell { item "bad" },
					key = List.idOf,
					position = function()
						return math.huge, 0
					end,
				}
			end)
		end):toThrow "finite numbers"
		Compose.owner.dispose(owner)
	end)
end)

describe("focus neighbour", function()
	local function rect(x: number, y: number, width: number, height: number): Compose.FocusRect
		return { x = x, y = y, width = width, height = height }
	end
	local function check(
		from: Compose.FocusRect,
		direction: Compose.FocusDirection,
		expected: number?,
		...: Compose.FocusRect
	)
		expect(Compose.focusNeighbor(from, { ... }, direction)):toBe(expected)
	end
	local origin, bar = rect(0, 0, 100, 100), rect(100, 100, 100, 44)
	it("prefers an in-beam candidate by gap over a nearer out-of-beam one", function()
		check(rect(300, 600, 600, 44), "up", 2, rect(100, 520, 44, 44), rect(500, 200, 300, 44))
	end)
	it("ranks in-beam candidates by leading-edge gap before centre offset", function()
		local high, middle = rect(71, 272, 633, 44), rect(164, 402, 392, 44)
		check(rect(17, 700, 687, 44), "up", 3, high, middle, rect(17, 480, 44, 190))
	end)
	it("falls back to the half-plane and ignores candidates behind or overlapping", function()
		check(bar, "down", 1, rect(400, 400, 50, 50))
		check(bar, "down", nil, rect(100, 0, 100, 44))
		check(bar, "down", nil, rect(120, 110, 20, 20))
	end)
	it("counts a candidate as ahead when it starts past the centre and ends past the edge", function()
		local tab = rect(850.5, 59, 68.5, 44)
		check(tab, "right", 1, rect(886.5, 108, 71, 44))
		check(tab, "right", nil, rect(883, 108, 71, 44))
		check(rect(16, 809, 741, 44), "right", nil, rect(511.67, 605, 242.33, 44))
	end)
	it("out of the beam, a candidate within 45 degrees ranks by cross offset, even when much farther", function()
		check(rect(100, 500, 100, 44), "right", 2, rect(430, 250, 40, 44), rect(1030, 200, 40, 44))
		local from, far = rect(100, 400, 100, 44), rect(1030, 85, 40, 40)
		check(from, "right", 1, rect(520, 100, 40, 40), far)
		check(from, "right", 2, rect(460, 100, 40, 40), far)
	end)
	it("out of the beam, the nearer of two equally offset candidates wins", function()
		check(rect(161.5, 8, 101.5, 44), "right", 2, rect(623, 56, 296, 50), rect(629, 59, 68, 44))
	end)
	it("works on every axis", function()
		local right, left = rect(300, 120, 50, 50), rect(-100, 120, 50, 50)
		local down, up = rect(120, 300, 50, 50), rect(120, -100, 50, 50)
		for index, direction: Compose.FocusDirection in { "right", "left", "down", "up" } do
			check(rect(100, 100, 100, 100), direction, index, right, left, down, up)
		end
	end)
	it("breaks equal gaps by centre offset and exact ties by array order", function()
		check(origin, "right", 2, rect(120, 80, 20, 20), rect(120, 40, 20, 20))
		check(origin, "right", 1, rect(120, 40, 20, 20), rect(120, 40, 20, 20))
	end)
	it("excludes self, empty populations and the exact centre boundary", function()
		check(origin, "right", nil)
		check(origin, "right", nil, origin)
		check(origin, "right", nil, rect(50, 0, 100, 100))
		check(origin, "right", 1, rect(51, 0, 100, 100))
	end)
	it("rejects an unknown direction instead of selecting to the left", function()
		Support.invalidCall("focus-neighbor/unknown-direction", Compose.focusNeighbor, origin, {}, "diagonal")
	end)
end)

return nil
