--!strict

local fs = require "@std/fs"

local Compose = require "../../src/core"
local Package = require "../../pkg"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

describe("Compose version identity", function()
	it("reports the package version and an unstamped commit from a source checkout", function()
		expect(Compose.version):toBe(Package.package.version)
		expect(Compose.commit):toBe ""
	end)

	it("keeps the identity module in the one-line form that a bundler rewrites", function()
		expect(fs.readFileToString "src/core/version.luau"):toBe(
			('--!strict\n\nreturn table.freeze { version = "%s", commit = "" }\n'):format(Package.package.version)
		)
	end)
end)

return nil
