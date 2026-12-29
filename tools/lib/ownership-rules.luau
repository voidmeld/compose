--!strict

local Syntax = require "./consumer-syntax"
local parser = require "@std/syntax/parser"
local visitor = require "@std/syntax/visitor"
local syntax = require "@std/syntax"

export type Finding = { path: string, line: number, rule: string, message: string, snippet: string }
export type Naming = {
	hosts: { string },
	forbidName: boolean?,
	namedMounts: boolean?,
	namedRender: boolean?,
	namedReturns: boolean?,
	rootLabel: boolean?,
	component: { typeName: string, field: string, definitionPath: string }?,
}
export type Pattern = { rule: string, pattern: string }
export type Count = { path: string, rule: string, pattern: string, count: number }
export type Options = {
	ownership: boolean?,
	naming: Naming?,
	patterns: { Pattern }?,
	counts: { Count }?,
	nestedCalls: { string }?,
	enabled: ((path: string, rule: string) -> boolean)?,
}

local function member(node: syntax.CstExpr): string?
	if node.tag == "indexname" then
		return node.index.text
	elseif node.tag == "index" and node.index.tag == "string" then
		return node.index.value.text
	end
	return nil
end

local function instanceMember(node: syntax.CstExpr): boolean
	return (node.tag == "indexname" or node.tag == "index")
		and node.expression.tag == "global"
		and node.expression.name.text == "Instance"
end

local function lineStarts(source: string): { number }
	local starts = { 1 }
	for _, stop in Syntax.spans(source, "\n") do
		table.insert(starts, stop + 1)
	end
	return starts
end

local function textMask(root: syntax.CstStatBlock, source: string, range: (syntax.Span) -> (number, number)): string
	local chars = string.split(source, "")
	local function blank(location: syntax.Span)
		local first, last = range(location)
		for index = first, last do
			if chars[index] ~= "\n" then
				chars[index] = " "
			end
		end
	end
	local masking = visitor.create()
	masking.visitToken = function(token: syntax.CstToken)
		for _, trivia in { token.leadingTrivia, token.trailingTrivia } do
			for _, item in trivia do
				if item.tag ~= "whitespace" then
					blank(item.location)
				end
			end
		end
		return true
	end
	masking.visitExprConstantString = function(node: syntax.CstExprConstantString)
		blank(node.location)
		return true
	end
	masking.visitExprInterpString = function(node: syntax.CstExprInterpString)
		for _, segment in node.strings do
			blank(segment.location)
		end
		return true
	end
	visitor.visit(root, masking)
	return table.concat(chars)
end

local function ownershipRule(name: string?, node: syntax.CstExprCall): (string?, string)
	if name == "new" and instanceMember(node.func) then
		return "instance-new", "use a runtime constructor"
	elseif name == "Clone" or name == "Destroy" then
		return string.lower(name), "use the configured ownership boundary"
	elseif name == "createRuntime" or (node.func.tag == "global" and node.func.name.text == "createRuntime") then
		return "runtime-create", "create runtimes at the configured boundary"
	elseif name == "mount" or name == "mountFragment" or name == "app" then
		return "mount", "mount at the configured ownership boundary"
	end
	return nil, ""
end

local function scan(path: string, source: string, options: Options): { Finding }
	local root = parser.parse(source).root
	local starts = lineStarts(source)
	local function range(location: syntax.Span): (number, number)
		return starts[location.beginLine] + location.beginColumn - 1, starts[location.endLine] + location.endColumn - 2
	end
	local code = textMask(root, source, range)
	local function text(location: syntax.Span): string
		return string.sub(source, range(location))
	end
	local function masked(location: syntax.Span): string
		return string.sub(code, range(location))
	end
	local naming, ownership = options.naming, options.ownership ~= false
	local forbidName = naming ~= nil and naming.forbidName == true
	local findings: { Finding } = {}
	local function report(line: number, rule: string, message: string)
		if options.enabled ~= nil and not options.enabled(path, rule) then
			return
		end
		local start = starts[line] or 1
		local stop = string.find(source, "\n", start, true) or #source + 1
		table.insert(findings, {
			path = path,
			line = line,
			rule = rule,
			message = message,
			snippet = string.sub(source, start, stop - 1),
		})
	end
	for _, row in options.patterns or {} do
		for first in Syntax.spans(code, row.pattern) do
			local _, newlines = string.gsub(string.sub(source, 1, first - 1), "\n", "")
			report(newlines + 1, row.rule, "forbidden source pattern")
		end
	end
	for _, row in options.counts or {} do
		if row.path == path then
			local count = 0
			for _ in Syntax.spans(code, row.pattern) do
				count += 1
			end
			if count ~= row.count then
				report(1, row.rule, ("expected %d occurrence(s), found %d"):format(row.count, count))
			end
		end
	end
	local convention = if naming ~= nil then naming.component else nil
	local hosts: { string } = if naming ~= nil then naming.hosts else {}
	local aliases: { [string]: string } = {}
	local collect = visitor.create()
	collect.visitStatTypeAlias = function(node: syntax.CstStatTypeAlias)
		aliases[node.name.text] = text(node.type.location)
		return true
	end
	visitor.visit(root, collect)
	local function hasHost(body: string): boolean
		for _, host in hosts do
			if string.find(body, "%f[%w_]" .. Syntax.escapePattern(host) .. "%.") ~= nil then
				return true
			end
		end
		return false
	end
	local function named(annotation: string, typeName: string, seen: { [string]: boolean }): boolean
		local pattern = "%f[%w_]" .. Syntax.escapePattern(typeName)
		if string.find(annotation, pattern .. "%s*%?") ~= nil then
			return false
		elseif string.find(annotation, pattern .. "%f[^%w_]") ~= nil then
			return true
		end
		for alias in string.gmatch(annotation, "[%a_][%w_]*") do
			if aliases[alias] ~= nil and not seen[alias] then
				seen[alias] = true
				if named(aliases[alias], typeName, seen) then
					return true
				end
			end
		end
		return false
	end
	local function component(func: syntax.CstExprFunction)
		local parameter = func.parameters[1]
		if convention == nil or parameter == nil or parameter.annotation == nil then
			return
		end
		local body = masked(func.body.location)
		local annotation = text(parameter.annotation.location)
		if not hasHost(body) then
			return
		end
		local includes = named(annotation, convention.typeName, {})
		if
			parameter.name.text ~= "props"
			and not includes
			and not string.find(annotation, "Props")
			and not string.match(annotation, "^%s*{")
		then
			return
		end
		if not includes then
			report(func.location.beginLine, "component-type", "component props must include " .. convention.typeName)
		end
		local label = parameter.name.text .. "." .. convention.field
		if string.find(body, "%(" .. Syntax.escapePattern(label) .. "%)%s*{") == nil then
			report(func.location.beginLine, "component-label", "use the component label " .. label)
		end
	end
	local calls: { syntax.CstExprCall } = {}
	local walk = visitor.create()
	walk.visitStat = function(node: syntax.CstStat)
		if node.tag == "assign" then
			for _, target in node.variables do
				local key = member(target)
				if ownership and key == "Parent" then
					report(target.location.beginLine, "parent-assignment", "parent nodes through Compose")
				elseif forbidName and key == "Name" then
					report(target.location.beginLine, "name-assignment", "use a constructor label")
				end
			end
		elseif node.tag == "return" and naming ~= nil then
			for _, value in node.expressions do
				if naming.namedReturns and value.tag == "function" then
					report(value.location.beginLine, "anonymous-component", "return a named function")
				elseif
					naming.rootLabel
					and value.tag == "call"
					and value.func.tag == "indexname"
					and hasHost(masked(value.func.location))
					and #value.arguments == 1
					and value.arguments[1].tag == "table"
				then
					report(value.location.beginLine, "unnamed-root", "give the root constructor a label")
				end
			end
		elseif node.tag == "localfunction" or node.tag == "function" then
			component(node.func)
		elseif node.tag == "typealias" and convention ~= nil then
			local final = string.match(convention.typeName, "([%w_]+)$")
			if node.name.text == final and path ~= convention.definitionPath then
				report(node.location.beginLine, "component-type-definition", "import the shared component type")
			end
		end
		return true
	end
	walk.visitExpr = function(node: syntax.CstExpr)
		if node.tag == "call" then
			local name = member(node.func)
			local rule, message = ownershipRule(name, node)
			if ownership and rule ~= nil then
				report(node.location.beginLine, rule, message)
			end
			if
				naming ~= nil
				and naming.namedMounts
				and name == "mount"
				and node.arguments[1] ~= nil
				and node.arguments[1].tag == "function"
			then
				report(node.location.beginLine, "anonymous-component", "mount a named function")
			end
			for _, pattern in options.nestedCalls or {} do
				if string.match(masked(node.func.location), pattern) ~= nil then
					table.insert(calls, node)
					break
				end
			end
		elseif ownership and member(node) == "fromExisting" then
			if instanceMember(node) then
				report(node.location.beginLine, "from-existing", "use the configured ownership boundary")
			end
		elseif node.tag == "table" and naming ~= nil then
			for _, entry in node.entries do
				local key = if entry.kind == "record"
					then entry.key.text
					elseif entry.kind == "general" and entry.key.tag == "string" then entry.key.value.text
					else nil
				if forbidName and key == "Name" then
					report(entry.location.beginLine, "name-field", "use a constructor label")
				elseif naming.namedRender and key == "render" and entry.value.tag == "function" then
					report(entry.location.beginLine, "anonymous-render", "use a named render function")
				end
			end
		end
		return true
	end
	visitor.visit(root, walk)
	for _, inner in calls do
		local at = range(inner.location)
		for _, outer in calls do
			local first, last = range(outer.location)
			if first < at and at <= last then
				report(inner.location.beginLine, "nested-mount", "build children in the current mount")
				break
			end
		end
	end
	return findings
end

return { scan = scan }
