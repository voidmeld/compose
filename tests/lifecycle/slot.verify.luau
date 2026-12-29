--!strict
local Compose = require "../../src/core"
local Support = require "../support"
local Test = require "../harness"
local describe, it, expect = Test.describe, Test.it, Test.expect
local function noop() end
local function record(attached: Compose.Owner, log: { string }, tag: string)
	Compose.owner.own(attached, function()
		table.insert(log, tag)
	end)
end
local function recording(log: { string }, tag: string)
	return function(attached: Compose.Owner)
		record(attached, log, tag)
	end
end
local function case(name: string, body: (Compose.Slot, Compose.Owner, { string }) -> ())
	it(name, function()
		local owner = Compose.createOwner()
		body(Compose.createSlot(owner), owner, {})
		Compose.owner.dispose(owner)
	end)
end
describe("replacement slot", function()
	case("attaches under a fresh owner and keeps it until replaced", function(slot, owner, log)
		for _, name in { "first", "second" } do
			local key = {}
			expect(slot.bind(key, function(attached)
				record(attached, log, name .. " released")
				table.insert(log, name .. " attached")
			end)):toBe(true)
			expect(slot.current()):toBe(key)
		end
		expect(log):toEqual { "first attached", "second attached", "first released" }
		Compose.owner.dispose(owner)
		expect({ log[#log], slot.current() }):toEqual { "second released", nil }
	end)
	case("treats a rebind of the current key as a no-op", function(slot)
		local key, attaches = {}, 0
		local function attach()
			attaches += 1
		end
		expect({ slot.bind(key, attach), slot.bind(key, attach), attaches }):toEqual { true, false, 1 }
	end)
	case("keeps the current attachment and releases the staged one when attach throws", function(slot, owner, released)
		slot.bind("old", recording(released, "old"))
		local ok, message = pcall(slot.bind, "new", function(attached: Compose.Owner): ()
			record(attached, released, "staged")
			error("attach failed", 0)
		end)
		expect({ ok, message, slot.current(), released }):toEqual { false, "attach failed", "old", { "staged" } }
		Compose.owner.dispose(owner)
		expect(released):toEqual { "staged", "old" }
	end)
	case("activates the staged owner while attaching", function(slot)
		local seen: Compose.Owner?, given: Compose.Owner? = nil, nil
		slot.bind("key", function(attached)
			given, seen = attached, Compose.currentOwner()
		end)
		expect(seen == given):toBe(true)
	end)
	case(
		"releases only the current key, from outside or from the attachment's own callback",
		function(slot, _, released)
			local callback: (() -> ())? = nil
			slot.bind("a", function(attached, release)
				callback = release
				record(attached, released, "a")
			end)
			expect(slot.release "other"):toBe(false)
			expect((Support.required(callback))()):toBeNil()
			expect({ slot.current(), #released, slot.release "a" }):toEqual { nil, 1, false }
			slot.bind("b", noop);
			(Support.required(callback))()
			expect(slot.current()):toBe "b"
		end
	)
	case("ignores a release raised while attaching, before the key is current", function(slot)
		slot.bind("a", function(_, release)
			release()
		end)
		expect(slot.current()):toBe "a"
	end)
	case("lets the last bind win when attach binds another key", function(slot, owner, released)
		slot.bind("outer", function(attached)
			record(attached, released, "outer")
			slot.bind("inner", recording(released, "inner"))
		end)
		expect({ slot.current(), released }):toEqual { "outer", { "inner" } }
		Compose.owner.dispose(owner)
		expect(released):toEqual { "inner", "outer" }
	end)
	case("refuses binds after the owner is disposed without running attach", function(slot, owner)
		Compose.owner.dispose(owner)
		local attached = false
		expect(slot.bind("a", function()
			attached = true
		end)):toBe(false)
		expect(attached):toBe(false)
	end)
	case("releases the staged attachment when the slot is disposed during attach", function(slot, _, released)
		expect(slot.bind("a", function(attached)
			record(attached, released, "a")
			slot.dispose()
		end)):toBe(false)
		expect({ #released, slot.current() }):toEqual { 1, nil }
	end)
	case("disposes the current attachment with dispose and leaves the parent alive", function(slot, owner, released)
		slot.bind("a", recording(released, "a"))
		slot.dispose()
		slot.dispose()
		expect({ #released, Compose.owner.isDisposed(owner) }):toEqual { 1, false }
		Compose.owner.dispose(owner)
		expect(#released):toBe(1)
	end)
	case("reports every failure when the replaced attachment fails to release", function(slot)
		slot.bind("a", function(attached)
			Compose.owner.own(attached, function()
				error("release failed", 0)
			end)
		end)
		local ok, message = pcall(slot.bind, "b", noop)
		expect({ ok, message, slot.current() }):toEqual { false, "release failed", "b" }
	end)
	it("uses the active owner and refuses to exist without one", function()
		local owner, released: { string } = Compose.createOwner(), {}
		local slot = Compose.withOwner(owner, function()
			return Compose.createSlot()
		end)
		slot.bind("a", recording(released, "a"))
		Compose.owner.dispose(owner)
		expect(#released):toBe(1)
		expect(function()
			Compose.createSlot()
		end):toThrow "slot/no-active-owner"
		Support.invalidCall("slot/invalid-owner", Compose.createSlot, {})
	end)
	case("refuses a nil key and a missing attach function", function(slot)
		expect(function()
			slot.bind(nil, noop)
		end):toThrow "slot/invalid-key"
		Support.invalidCall("slot/invalid-attach", slot.bind, "a", nil)
	end)
end)
return nil
