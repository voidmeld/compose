--!strict

local Bindings = require "./bindings"
local Diagnostics = require "../diagnostics"
local Dynamic = require "../dynamic"
local Host = require "../host"
local Nodes = require "../ownership/nodes"
local Owner = require "../ownership/owner"
local cellModule = require "../reactive/cell"

type Node = Host.Node
type Target = Bindings.Target
type Targets = Bindings.Targets

local ATTRIBUTES = "Attributes"

type SetAttribute = (node: Node, name: string, value: unknown) -> (boolean, string?)

local function attributeWriter(host: Host.Host, node: Node): SetAttribute
	local setAttribute = host.render.setAttribute
	if setAttribute == nil then
		return Diagnostics.raise("host/no-attributes", ("host %q cannot store attributes"):format(host.name), {
			key = ATTRIBUTES,
			node = Host.describeNode(host, node),
			contract = "an Attributes prop requires the render.setAttribute capability",
			fix = "implement host.render.setAttribute, or write the value under an ordinary property key",
		})
	end
	return setAttribute
end

local function writeAttribute(host: Host.Host, node: Node, write: SetAttribute, name: string, value: unknown)
	local accepted, reason = write(node, name, value)
	if accepted then
		return
	end
	return Diagnostics.raise("props/attribute-value", "the host refused an attribute value", {
		key = ("%s.%s"):format(ATTRIBUTES, name),
		node = Host.describeNode(host, node),
		actual = Diagnostics.describe(value),
		expected = "a value this host stores as an attribute",
		detail = if reason ~= nil then reason else "the host gave no reason",
		contract = "an attribute value must be one the host's attribute store accepts; nil clears it",
		fix = ("write a value the host accepts, or move %q onto an ordinary property key"):format(name),
	})
end

local function attributeTarget(host: Host.Host, targets: Targets, node: Node): Target
	local method = attributeWriter(host, node)
	local cached = targets.attribute
	if cached ~= nil and cached.attributeWrite == method then
		return cached
	end
	local function write(target: Node, name: string, value: unknown)
		writeAttribute(host, target, method, name, value)
	end
	local target: Target = {
		registry = Bindings.attributeRegistry,
		write = write,
		clear = function(target: Node, name: string)
			method(target, name, nil)
		end,
		prefix = "Attributes.",
		deduplicate = true,
		attributeWrite = method,
	}
	targets.attribute = target
	return target
end

local function refuseNodeAttribute(host: Host.Host, node: Node, name: string, value: unknown)
	if not Nodes.isDestructible(value) then
		return
	end
	return Diagnostics.raise("props/child-under-attribute", "a node was given as the value of an attribute", {
		key = ("%s.%s"):format(ATTRIBUTES, name),
		node = Host.describeNode(host, node),
		actual = ("a node this runtime will destroy: %s"):format(Host.describeNode(host, value)),
		expected = "a value the host can store in an attribute",
		contract = "an attribute holds data; children live in the array part of the props table",
		fix = ("drop the attribute -- write the node as a positional child rather than as %s.%s"):format(
			ATTRIBUTES,
			name
		),
	})
end

return function(
	host: Host.Host,
	targets: Targets,
	node: Node,
	owner: Owner.Owner,
	source: unknown,
	applying: { key: string? }
)
	if type(source) ~= "table" then
		return Diagnostics.raise(
			"props/attributes-not-a-table",
			"the Attributes key was given something that is not a table",
			{
				key = ATTRIBUTES,
				node = Host.describeNode(host, node),
				actual = Diagnostics.describe(source),
				expected = "a table of attribute name to value",
				contract = "Attributes is a reserved key naming a table of attributes to write",
				fix = 'write Attributes = { Tier = 3 }, or [Compose.property "Attributes"] = value for a real property',
			}
		)
	end

	local table_: { [string]: Host.PropValue } = {}
	local names: { string } = {}
	for name, value in Dynamic.props(source) do
		if type(name) ~= "string" or name == "" then
			return Diagnostics.raise("props/attribute-name", "an attribute name is not a non-empty string", {
				key = ATTRIBUTES,
				node = Host.describeNode(host, node),
				actual = Diagnostics.describe(name),
				expected = "a non-empty string",
				contract = "every key of an Attributes table names one attribute",
				fix = "give the attribute a name the host can address",
			})
		end
		table_[name] = value
		table.insert(names, name)
	end

	table.sort(names)

	local target = attributeTarget(host, targets, node)
	for _, name in names do
		applying.key = ("%s.%s"):format(ATTRIBUTES, name)
		local value = table_[name]

		local literal, isStatic = Bindings.readStatic(value)
		if isStatic then
			Bindings.writeOnce(target, node, owner, name, literal)
			continue
		end

		if cellModule.isValue(value) or type(value) == "function" then
			Bindings.bind(host, target, node, owner, name, value)
			continue
		end

		refuseNodeAttribute(host, node, name, value)
		Bindings.writeOnce(target, node, owner, name, value)
	end
end
