--!strict

local path = require "@std/path"
local syntax = require "@std/syntax"
local utils = require "@std/syntax/utils"

local bindings = { "describe", "it", "expect" }
type Finding = { lintname: string, sourcepath: path.Path?, message: string, location: syntax.Span, severity: "error" }

local function bindsHarness(declaration: syntax.CstStatLocal): boolean
	for index, name in bindings do
		local variable = declaration.variables[index]
		local value = declaration.values[index]
		if not variable or variable.name.text ~= name or not value then
			return false
		end
		local member = utils.isExprIndexName(value)
		local receiver = if member then utils.isExprLocal(member.expression) else nil
		if not member or member.index.text ~= name or not receiver or receiver.token.text ~= "Test" then
			return false
		end
	end
	return true
end

local function lint(root: syntax.CstStatBlock, file: path.Path?): { Finding }
	if not file or not tostring(file):match "%.verify%.luau$" then
		return {}
	end
	local count = 0
	for _, statement in root.statements do
		local declaration = utils.isStatLocal(statement)
		if declaration and bindsHarness(declaration) then
			count += 1
		end
	end
	if count == 1 then
		return {}
	end
	return {
		{
			lintname = "harness_bindings",
			sourcepath = file,
			location = root.location,
			message = "Bind describe, it and expect from Test together once at module scope.",
			severity = "error",
		},
	}
end

return table.freeze { name = "harness_bindings", lint = lint }
