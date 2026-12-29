--!strict

local fs = require "@std/fs"
local json = require "@std/json"
local path = require "@std/path"
local process = require "@lute/process"
local Checks = require "@verify/src/checks"
local Test = require "../harness"

local describe, it, expect = Test.describe, Test.it, Test.expect

local function project(name: string, module: string, body: ((string, string) -> string) -> ())
	Checks.temporaryDirectory.run(Checks.temporaryDirectory.root(), name, function(root)
		local function write(file: string, contents: string): string
			fs.writeStringToFile(root .. "/" .. file, contents)
			return root .. "/" .. file
		end
		local aliases = { subject = path.format(process.cwd()) .. module }
		write(".luaurc", json.serialize { languageMode = "strict", aliases = aliases })
		body(write)
		return 0
	end)
end

local function analyze(...: string)
	return process.run { "luau-lsp", "analyze", "--flag:LuauSolverV2=true", ... }
end

describe("host node types", function()
	it("accepts opaque tables and native objects and rejects non-node values", function()
		project("compose-node-types", "/src/core", function(write)
			local definitions = write(
				"native.d.luau",
				[[declare extern type NativeNode with
	Name: string
end
declare nativeNode: NativeNode
]]
			)
			local valid = write(
				"valid.luau",
				[[--!strict
local Compose = require "@subject"
local native: Compose.Node = nativeNode
local tableNode: Compose.Node = {}
local child: Compose.Child = nativeNode
local function decorate(runtime: Compose.Runtime, properties: { [number]: Compose.Child?, Name: string? }): Compose.Node
	return runtime.decorate(nativeNode, properties)
end
local function mount(runtime: Compose.Runtime, nodes: {NativeNode})
	return runtime.mountFragment(function() return nodes end, nativeNode)
end
local function optional(runtime: Compose.Runtime, node: NativeNode?)
	return runtime.mountFragment(function() return {node, nativeNode} end, nativeNode)
end
local function fragment(nodes: {NativeNode})
	return Compose.fragment(function() return nodes end)
end
local function portal(nodes: {NativeNode})
	return Compose.portal(nativeNode, function() return nodes end)
end
local function adoptNative(runtime: Compose.Runtime): NativeNode
	return runtime.adopt(nativeNode)
end
local function adoptTable(runtime: Compose.Runtime, node: { label: string }): { label: string }
	return runtime.adopt(node)
end
return native, tableNode, child, decorate, mount, optional, fragment, portal, adoptNative, adoptTable
]]
			)
			local accepted = analyze("--definitions=" .. definitions, valid)
			expect(accepted.ok):toBe(true)
			local invalid = write(
				"invalid.luau",
				[[--!strict
local Compose = require "@subject"
local numberNode: Compose.Node = 4
local functionNode: Compose.Node = function() end
local nilNode: Compose.Node = nil
local function inspect(node: Compose.Node): string
	return node.Name
end
local function invalidProperties(runtime: Compose.Runtime)
	return runtime.decorate(nativeNode, 4)
end
local function invalidFragment(runtime: Compose.Runtime)
	return runtime.mountFragment(function() return {42} end, nativeNode)
end
local function invalidDirective()
	return Compose.fragment(function() return {42} end)
end
local function invalidPortal()
	return Compose.portal(nativeNode, function() return {42} end)
end
local function invalidAdopt(runtime: Compose.Runtime)
	return runtime.adopt(42)
end
return numberNode, functionNode, nilNode, inspect, invalidProperties, invalidFragment, invalidDirective, invalidPortal, invalidAdopt
]]
			)
			local rejected = analyze("--definitions=" .. definitions, invalid)
			expect(rejected.ok):toBe(false)
			local diagnostics = rejected.stdout .. rejected.stderr
			for _, line in { 3, 4, 5, 7, 10, 13, 16, 19, 22 } do
				expect(diagnostics):toContain(`invalid.luau({line},`)
			end
		end)
	end)
end)

describe("readable value types", function()
	it("preserves readable and shared-resource covariance and rejects nullable narrowing", function()
		project("compose-readable-types", "/src/core", function(write)
			write(
				"bridge.luau",
				[[--!strict
local Compose = require "@subject"
export type Module = typeof(Compose)
return {}
]]
			)
			local valid = write(
				"valid.luau",
				[[--!strict
local Compose = require "@subject"
local Bridge = require "./bridge"
local function widen(value: Compose.Value<string>): Compose.ReadOnlyValue<string?>
	return value
end
local function widenReadable(value: Compose.ReadOnlyValue<string>): Compose.ReadOnlyValue<string?>
	return value
end
local function read(value: Compose.Value<number>): number
	return value:peek()
end
local function widenShared(value: Compose.AcquireSharedResource<Compose.Value<string>>): Compose.AcquireSharedResource<Compose.ReadOnlyValue<string>>
	return value
end
local function acquire(value: Compose.AcquireSharedResource<string>): string
	local owned = value()
	local detached, release = value.detached()
	release()
	return owned .. detached
end
local function createShared(compose: Bridge.Module): Compose.AcquireSharedResource<Compose.ReadOnlyValue<boolean>>
	return compose.createSharedResource(function(): (Compose.ReadOnlyValue<boolean>, (() -> ())?)
		return compose.formula(function(): boolean return true end), nil
	end)
end
return widen, widenReadable, read, widenShared, acquire, createShared
]]
			)
			local accepted = analyze(valid)
			expect(accepted.ok):toBe(true)
			local invalid = write(
				"invalid.luau",
				[[--!strict
local Compose = require "@subject"
local function narrow(value: Compose.Value<string?>): Compose.ReadOnlyValue<string>
	return value
end
local function narrowReadable(value: Compose.ReadOnlyValue<string?>): Compose.ReadOnlyValue<string>
	return value
end
local function narrowShared(value: Compose.AcquireSharedResource<Compose.ReadOnlyValue<string?>>): Compose.AcquireSharedResource<Compose.ReadOnlyValue<string>>
	return value
end
local function privateState(value: Compose.AcquireSharedResource<string>): number
	return value.state.references
end
return narrow, narrowReadable, narrowShared, privateState
]]
			)
			local rejected = analyze(invalid)
			expect(rejected.ok):toBe(false)
			expect(rejected.stdout .. rejected.stderr):toContain "invalid.luau(4,9): TypeError"
			expect(rejected.stdout .. rejected.stderr):toContain "invalid.luau(7,9): TypeError"
			expect(rejected.stdout .. rejected.stderr):toContain "invalid.luau(10,9): TypeError"
			expect(rejected.stdout .. rejected.stderr):toContain "invalid.luau(13,9): TypeError"
		end)
	end)
end)

describe("Roblox engine types", function()
	it("accepts a supplied engine with narrower callbacks and extra signal capabilities", function()
		project("compose-engine-types", "/src/roblox", function(write)
			local file = write(
				"engine.luau",
				[[--!strict
local Roblox = require "@subject"
type EmittingSignal = Roblox.Signal<number> & { Fire: (number) -> () }
local function supplied(
	new: (string) -> never,
	heartbeat: EmittingSignal,
	propertyChanged: (unknown, string) -> Roblox.Signal<()>
): Roblox.Engine
	local engine: Roblox.Engine = {
		new = new,
		heartbeat = heartbeat,
		propertyChanged = propertyChanged,
		clock = function(): number return 0 end,
		typeName = function(_value: unknown): string return "Instance" end,
		destroy = function(_value: unknown) end,
		datatypes = {},
	}
	return engine
end
return supplied
]]
			)
			local checked = analyze(file)
			expect(checked.ok):toBe(true)
		end)
	end)
end)

return nil
