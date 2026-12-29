--!strict
local path = require "@std/path"
local parser = require "@std/syntax/parser"
local Rule = require "../../checks/lint-rules/compose_boundaries"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function lint(source: string, file: string?, allow: { string }?)
	local ctx = if allow then { options = { allow = allow } } else nil
	return Rule.lint(parser.parse(source).root, if file then path.parse(file) else nil, ctx)
end

describe("Compose consumer boundaries", function()
	it("respects context.options.allow path and glob exemptions", function()
		local src = 'local part = Instance.new("Part")\nRunService.Heartbeat:Connect(step)\n'
		local allow = { "src/client/audio.luau", "src/host/**", "src/adapters/*.luau" }
		for _, row in
			{
				{ "src/client/audio.luau", 0 },
				{ "/repo/src/client/audio.luau", 0 },
				{ "src/host/nested/remotes.luau", 0 },
				{ "src/adapters/sound.luau", 0 },
				{ "src/adapters/nested/sound.luau", 2 },
				{ "src/client/hud.luau", 2 },
			}
		do
			expect(#lint(src, tostring(row[1]), allow)):toBe(row[2])
		end
	end)
	it("reports hand-built joints as 3D and ignores references to existing joints", function()
		local h =
			lint 'local H = runtime.constructors\nlocal weld = Instance.new("Weld")\nlocal joint = H.WeldConstraint {}\nlocal existing = part:FindFirstChildOfClass("Weld")\nlocal other = part:FindFirstChildOfClass("WeldConstraint")\n'
		expect({ #h, h[1].category, h[2].category }):toEqual { 2, "3D", "3D" }
		expect(h[1].message):toContain "Weld"
		expect(h[2].message):toContain "WeldConstraint"
	end)
	it("distinguishes UI, 3D, clock and root entry points from owned work", function()
		local h =
			lint 'local H = runtime.constructors\nlocal card = H.Frame {}\nlocal part = Instance.new("Part")\nlocal mesh = runtime.create("MeshPart")\nlocal owner = Compose.createOwner()\nlocal scene = Roblox.createRuntime()\nruntime.mount(build, parent)\ngame:GetService("TweenService"):Create(card, info, props)\nRunService:BindToRenderStep(name, 1, step)\nRunService.Heartbeat:Connect(step)\nruntime.connect(service, "Heartbeat", step)\n'
		local clean =
			'local owner = Compose.owner.createChild(parent)\nlocal timers = runtime.scheduler(owner)\nlocal value = runtime.tween(source, options)\nreturn Design.document.render(document, library), UI.Button {}, "Host.Part"\n'
		expect({
			#h,
			#lint "Compose.createRootOwner(build) Compose.withRootOwner(run)",
			h[1].category,
			h[2].category,
			h[4].category,
			h[10].category,
			#lint(clean),
		}):toEqual { 10, 2, "UI", "3D", "root", "frame", 0 }
		expect(h[7].message):toContain "runtime.tween"
	end)
end)

return nil
