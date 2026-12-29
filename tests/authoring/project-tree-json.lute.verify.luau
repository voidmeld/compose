--!strict
local Json = require "@std/json"
local JsonValue = require "../support/json-value"
local Author = require "../../authoring"
local Support = require "../support"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function rojoMap(value: { [string]: Author.RojoValue }): { [string]: Author.RojoValue }
	return value
end

describe("Author.projectTree property values in the emitted project JSON", function()
	it("round-trips a scalar, a numeric array, and a nested single-key typed value byte-for-byte", function()
		local props = rojoMap {
			Anchored = true,
			Duration = 3.5,
			BrickColor = { BrickColor = "Really red" },
			Color = { Color3 = { 1, 0, 0 } },
			CFrame = { CFrame = { 0, 5, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 } },
		}
		local doc = Author.projectTree({
			mounts = { { at = { "Workspace" }, name = "Spawn", className = "SpawnLocation", properties = props } },
			targets = { { name = "alpha", document = "build/alpha.project.json" } },
		}).documents.alpha
		local actual = Support.record(Support.record(Support.record(doc.tree.Workspace).Spawn)["$properties"])
		local cases: { { key: string, json: string, obj: boolean } } = {
			{ key = "Anchored", json = "true", obj = false },
			{ key = "Duration", json = "3.5", obj = false },
			{ key = "BrickColor", json = '{"BrickColor":"Really red"}', obj = true },
			{ key = "Color", json = '{"Color3":[1,0,0]}', obj = true },
			{ key = "CFrame", json = '{"CFrame":[0,5,0,1,0,0,0,1,0,0,0,1]}', obj = true },
		}
		for _, case in cases do
			local encoded = Json.serialize(JsonValue.value(actual[case.key]))
			expect(encoded):toBe(case.json)
			expect(Json.deserialize(encoded)):toEqual(
				if case.obj then Json.object(JsonValue.object(actual[case.key])) else actual[case.key]
			)
		end
	end)
end)

return nil
