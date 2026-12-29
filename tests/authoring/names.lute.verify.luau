--!strict
local Check = require "../../authoring/checks/names"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect
local scan = Check.scan

describe("check-compose-names", function()
	it("flags a Name prop, a Name assignment and an anonymous mounted component", function()
		local h = scan 'Host.Frame {\n\tName = "X",\n}\npart.Name = "Y"\nruntime.mount(function()\nend, root)\n'
		expect({ #h, h[1].rule, h[2].rule, h[3].rule }):toEqual { 3, "prop", "assignment", "anonymous-component" }
	end)
	it("ignores strings, comments, labels and named components", function()
		expect(#scan 'local a = "Name = 1"\n-- Name = 2\nHost.Frame({}, "Name")\nruntime.mount(Root, target)\n'):toBe(0)
	end)
	it("ignores long string contents and retains the following code line", function()
		for _, eq in { "", "=", "==" } do
			local h = scan(
				`local text = [{eq}[\npart.Name = value\nruntime.mount(function() end)\n]{eq}]\npart.Name = actual\n`
			)
			expect({ #h, h[1].rule, h[1].line }):toEqual { 1, "assignment", 5 }
		end
		expect({ #scan "local text = [=[\n]]\npart.Name = value\n]=]", #scan "local text = [=[\npart.Name = value" }):toEqual {
			0,
			0,
		}
	end)
	it("flags a component root without a name and accepts a literal or a passed name", function()
		local h = scan "local function Banner(props)\n\treturn Host.Frame {\n\t}\nend\n"
		expect({
			#h,
			h[1].rule,
			#scan "\treturn runtime.constructors.Part {}\n",
			#scan '\treturn Host.Frame({}, "Banner")\n',
			#scan "\treturn Host.Frame({}, props.name)\n",
		}):toEqual { 1, "unnamed-root", 1, 0, 0 }
	end)
	it("matches the mount method with optional spacing and an exact name", function()
		local h = scan "runtime.mount (function () end)"
		expect({ #scan "runtime.dismount(function() end)", #scan "runtime.remount(function() end)", #h, h[1].rule }):toEqual {
			0,
			0,
			1,
			"anonymous-component",
		}
	end)
	it("finds anonymous components across lines and comments at the mount line", function()
		local h = scan "local x = 1\nruntime.mount(\n-- component\nfunction() end, target)\n"
		expect({
			#h,
			h[1].rule,
			h[1].line,
			h[1].snippet,
			#scan "runtime.mount(\nRoot, target)",
			#scan "runtime.dismount(\nfunction() end)",
			#scan "local text = [[runtime.mount(\nfunction() end)]]",
		}):toEqual { 1, "anonymous-component", 2, "runtime.mount(", 0, 0, 0 }
	end)
	it("finds multiline Name writes without flagging equality comparisons", function()
		local h = scan "part.Name\n=\nvalue\nHost.Frame {\nName\n=\nvalue\n}"
		expect({
			#h,
			h[1].rule,
			h[1].line,
			h[2].rule,
			h[2].line,
			#scan "Name =\nvalue",
			#scan "part.Name\n== value\nName == value",
			#scan "part.Name -- reason\n= value",
			#scan "export type Name =\nstring\ntype Name = string",
		}):toEqual { 2, "assignment", 1, "prop", 5, 1, 0, 1, 0 }
	end)
	it("finds multiline unnamed roots at the return line", function()
		for _, ctor in { "Host.Frame", "runtime.constructors.Part" } do
			local h = scan(`local function Root()\nreturn\n{ctor}\n\{}\nend`)
			expect({ #h, h[1].rule, h[1].line, #scan(`return\n{ctor}(\n\{}, "Root")`) }):toEqual {
				1,
				"unnamed-root",
				2,
				0,
			}
		end
		expect(#scan "local function Root() return Host.Frame {} end"):toBe(1)
	end)
	it("fails only above the baseline", function()
		local failures, notes = Check.compare({ a = 2, b = 1 }, { a = 1, b = 2, c = 1 })
		expect({ #failures, #notes }):toEqual { 1, 2 }
	end)
end)

return nil
