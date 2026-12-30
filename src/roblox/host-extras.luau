--!strict

local Compose = require "../core"
local Engine = require "./engine"

type Node = Compose.Node

return function(
	engine: Engine.Engine,
	readMember: (unknown, string) -> unknown,
	writeMember: (unknown, string, unknown) -> ()
)
	local defaults: { [string]: unknown } = {}
	local unsampleable: { [string]: true } = {}

	local function readClassName(node: Node): string
		local name = readMember(node, "ClassName")
		assert(type(name) == "string")
		return name
	end

	local function classNameOf(node: Node): string
		local ok, name = pcall(readClassName, node)
		if ok and type(name) == "string" then
			return name
		end
		return "<unknown class>"
	end

	local function defaultFor(node: Node, key: string): unknown
		local class = classNameOf(node)
		local cacheKey = class .. "." .. key
		local cached = defaults[cacheKey]
		if cached ~= nil then
			return cached
		end
		if unsampleable[class] then
			return nil
		end

		local ok, sample = pcall(engine.new, class)
		if not ok then
			unsampleable[class] = true
			return nil
		end
		local readOk, value = pcall(readMember, sample, key)
		pcall(engine.destroy, sample)
		if not readOk then
			return nil
		end
		defaults[cacheKey] = value
		return value
	end

	local function clearProperty(node: Node, key: string)
		local default = defaultFor(node, key)
		if default ~= nil then
			writeMember(node, key, default)
		end
	end

	local function nameOf(node: Node): string
		local ok, name = pcall(readMember, node, "Name")
		return if ok and type(name) == "string" then name else classNameOf(node)
	end

	local function refuseInsert(parent: Node, child: Node, failure: unknown)
		if string.find(tostring(failure), "Parent property", 1, true) == nil then
			error(failure, 0)
		end
		error(
			Compose.formatDiagnostic(
				"host/node-destroyed",
				("%s was placed in %s after it was destroyed"):format(nameOf(child), nameOf(parent)),
				{
					node = nameOf(child),
					parent = nameOf(parent),
					cause = tostring(failure),
					contract = "a node lives in one place; destroying the branch that holds it destroys the node",
					fix = "build the node inside the builder, page or component that places it, so each "
						.. "branch makes its own; a node made once outside a show, switch or page and placed "
						.. "in two branches is gone after the first branch closes",
				}
			),
			0
		)
	end

	local function refuseEvent(node: Node, event: string)
		error(
			Compose.formatDiagnostic(
				"host/not-an-event",
				("%s has no event named %s"):format(classNameOf(node), event),
				{
					event = event,
					node = classNameOf(node),
					contract = "an event key must name something the object can be subscribed to",
					fix = "check the spelling, or use Compose.property(name) if it is a property",
				}
			),
			0
		)
	end

	local function describeNode(node: Node): string
		local ok, name = pcall(function()
			local label = readMember(node, "Name")
			assert(type(label) == "string")
			return ("%s %q"):format(readClassName(node), label)
		end)
		return if ok then name else tostring(node)
	end

	return {
		clearProperty = clearProperty,
		refuseInsert = refuseInsert,
		refuseEvent = refuseEvent,
		describeNode = describeNode,
	}
end
