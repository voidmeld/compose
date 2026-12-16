--!strict

local parser = require "@std/syntax/parser"
local Rule = require "../../checks/lint-rules/compose_boundaries"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("Compose consumer boundaries", function()
	it("reports hand-built joints as 3D and ignores references to existing joints", function()
		local hits = Rule.lint(
			parser.parse([[
			local H = runtime.constructors
			local weld = Instance.new("Weld")
			local joint = H.WeldConstraint {}
			local existing = part:FindFirstChildOfClass("Weld")
			local other = part:FindFirstChildOfClass("WeldConstraint")
		]]).root,
			nil
		)
		expect(#hits):toBe(2)
		expect(hits[1].category):toBe "3D"
		expect(hits[1].message):toContain "Weld"
		expect(hits[2].category):toBe "3D"
		expect(hits[2].message):toContain "WeldConstraint"
	end)

	it("distinguishes UI, 3D, clock and root entry points from owned work", function()
		local function inspect(source: string)
			return Rule.lint(parser.parse(source).root, nil)
		end
		local hits = inspect [[
			local H = runtime.constructors
			local card = H.Frame {}
			local part = Instance.new("Part")
			local mesh = runtime.create("MeshPart")
			local owner = Compose.createOwner()
			local scene = Roblox.createRuntime()
			runtime.mount(build, parent)
			game:GetService("TweenService"):Create(card, info, props)
			RunService:BindToRenderStep(name, 1, step)
			RunService.Heartbeat:Connect(step)
			runtime.connect(service, "Heartbeat", step)
		]]
		expect(#hits):toBe(10)
		expect(#inspect "Compose.createRootOwner(build) Compose.withRootOwner(run)"):toBe(2)
		expect(hits[1].category):toBe "UI"
		expect(hits[2].category):toBe "3D"
		expect(hits[4].category):toBe "root"
		expect(hits[7].message):toContain "runtime.tween"
		expect(hits[10].category):toBe "frame"
		expect(#inspect [[
			local owner = Compose.owner.createChild(parent)
			local timers = runtime.scheduler(owner)
			local value = runtime.tween(source, options)
			return Design.document.render(document, library), UI.Button {}, "Host.Part"
		]]):toBe(0)
	end)
end)

return nil
