--!strict

local Check = require "../../authoring/checks/names"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("check-compose-names", function()
	it("flags a Name prop, a Name assignment and an anonymous mounted component", function()
		local hits =
			Check.scan 'Host.Frame {\n\tName = "X",\n}\npart.Name = "Y"\nruntime.mount(function()\nend, root)\n'
		expect(#hits):toBe(3)
		expect(hits[1].rule):toBe "prop"
		expect(hits[2].rule):toBe "assignment"
		expect(hits[3].rule):toBe "anonymous-component"
	end)

	it("ignores strings, comments, labels and named components", function()
		local hits =
			Check.scan 'local a = "Name = 1"\n-- Name = 2\nHost.Frame({}, "Name")\nruntime.mount(Root, target)\n'
		expect(#hits):toBe(0)
	end)

	it("ignores long string contents and retains the following code line", function()
		for _, equals in { "", "=", "==" } do
			local source = "local text = ["
				.. equals
				.. "[\npart.Name = value\nruntime.mount(function() end)\n]"
				.. equals
				.. "]\npart.Name = actual\n"
			local hits = Check.scan(source)
			expect(#hits):toBe(1)
			expect(hits[1].rule):toBe "assignment"
			expect(hits[1].line):toBe(5)
		end
		expect(#Check.scan "local text = [=[\n]]\npart.Name = value\n]=]"):toBe(0)
		expect(#Check.scan "local text = [=[\npart.Name = value"):toBe(0)
	end)

	it("flags a component root without a name and accepts a literal or a passed name", function()
		local hits = Check.scan "local function Banner(props)\n\treturn Host.Frame {\n\t}\nend\n"
		expect(#hits):toBe(1)
		expect(hits[1].rule):toBe "unnamed-root"
		expect(#Check.scan "\treturn runtime.constructors.Part {}\n"):toBe(1)
		expect(#Check.scan '\treturn Host.Frame({}, "Banner")\n'):toBe(0)
		expect(#Check.scan "\treturn Host.Frame({}, props.name)\n"):toBe(0)
	end)

	it("matches the mount method with optional spacing and an exact name", function()
		expect(#Check.scan "runtime.dismount(function() end)"):toBe(0)
		expect(#Check.scan "runtime.remount(function() end)"):toBe(0)
		local hits = Check.scan "runtime.mount (function () end)"
		expect(#hits):toBe(1)
		expect(hits[1].rule):toBe "anonymous-component"
	end)

	it("finds anonymous components across lines and comments at the mount line", function()
		local hits = Check.scan "local x = 1\nruntime.mount(\n-- component\nfunction() end, target)\n"
		expect(#hits):toBe(1)
		expect(hits[1].rule):toBe "anonymous-component"
		expect(hits[1].line):toBe(2)
		expect(hits[1].snippet):toBe "runtime.mount("
		expect(#Check.scan "runtime.mount(\nRoot, target)"):toBe(0)
		expect(#Check.scan "runtime.dismount(\nfunction() end)"):toBe(0)
		expect(#Check.scan "local text = [[runtime.mount(\nfunction() end)]]"):toBe(0)
	end)

	it("finds multiline Name writes without flagging equality comparisons", function()
		local hits = Check.scan "part.Name\n=\nvalue\nHost.Frame {\nName\n=\nvalue\n}"
		expect(#hits):toBe(2)
		expect(hits[1].rule):toBe "assignment"
		expect(hits[1].line):toBe(1)
		expect(hits[2].rule):toBe "prop"
		expect(hits[2].line):toBe(5)
		expect(#Check.scan "Name =\nvalue"):toBe(1)
		expect(#Check.scan "part.Name\n== value\nName == value"):toBe(0)
		expect(#Check.scan "part.Name -- reason\n= value"):toBe(1)
		expect(#Check.scan "export type Name =\nstring\ntype Name = string"):toBe(0)
	end)

	it("finds multiline unnamed roots at the return line", function()
		for _, constructor in { "Host.Frame", "runtime.constructors.Part" } do
			local hits = Check.scan("local function Root()\nreturn\n" .. constructor .. "\n{}\nend")
			expect(#hits):toBe(1)
			expect(hits[1].rule):toBe "unnamed-root"
			expect(hits[1].line):toBe(2)
			expect(#Check.scan("return\n" .. constructor .. '(\n{}, "Root")')):toBe(0)
		end
		expect(#Check.scan "local function Root() return Host.Frame {} end"):toBe(1)
	end)

	it("fails only above the baseline", function()
		local failures, notes = Check.compare({ a = 2, b = 1 }, { a = 1, b = 2, c = 1 })
		expect(#failures):toBe(1)
		expect(#notes):toBe(2)
	end)
end)

return nil
