--!strict

local fs = require "@std/fs"

local Compose = require "../../src/core"
local Package = require "../../pkg"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("Compose version identity", function()
	it("reports the package version", function()
		expect(Compose.version):toBe(Package.package.version)
	end)

	it("keeps the version in one module that a tool can read without running it", function()
		expect(fs.readFileToString "src/core/version.luau"):toBe(
			('--!strict\n\nreturn "%s"\n'):format(Package.package.version)
		)
	end)
end)

return nil
