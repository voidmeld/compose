--!strict

local fs = require "@std/fs"
local luau = require "@lute/luau"
local parser = require "@std/syntax/parser"
local visitor = require "@std/syntax/visitor"
local Cst = require "@std/syntax/types/cst"
local Lute = require "@verify/src/lute"

type Edit = { at: number, order: number, text: string }

export type Cost = { steps: number, created: number }
export type Live = { objects: number, fields: number }
export type Work = {
	load: <T>(path: string) -> T,
	modules: () -> { string },
	count: (body: () -> ()) -> Cost,
	live: () -> Live,
}

local PARAMETERS = "local __work, __keep, require, table = ...; "
local PROVIDED: { [string]: unknown } = { ["@std/fs"] = fs }
local boundary = luau.load(luau.compile "return ...", "work-boundary")

local function instrument(source: string): string
	local lines = { 1 }
	for at in string.gmatch(source, "\n()") do
		table.insert(lines, assert(tonumber(at)))
	end
	local edits: { Edit } = {}
	local function insert(line: number, column: number, order: number, text: string)
		table.insert(edits, { at = lines[line] + column - 1, order = order, text = text })
	end
	local function keep(at: Cst.Span)
		insert(at.beginLine, at.beginColumn, 3, "(__keep(")
		insert(at.endLine, at.endColumn, 1, "))")
	end
	local declared: { [Cst.CstExprFunction]: true } = {}
	local walk = visitor.create()
	walk.visitStatBlock = function(node: Cst.CstStatBlock)
		local first = node.statements[1]
		if first ~= nil then
			insert(first.location.beginLine, first.location.beginColumn, 2, "__work.done += 1; ")
		end
		return true
	end
	walk.visitStatFunction = function(node)
		declared[node.func] = true
		return true
	end
	walk.visitStatLocalFunction = function(node)
		declared[node.func] = true
		insert(node.location.endLine, node.location.endColumn, 2, (" __keep(%s);"):format(node.name.name.text))
		return true
	end
	walk.visitExprFunction = function(node)
		if not declared[node] then
			keep(node.location)
		end
		return true
	end
	walk.visitExprTable = function(node)
		keep(node.location)
		return true
	end
	walk.visitTypeTypeof = function()
		return false
	end
	visitor.visit(parser.parse(source).root, walk)
	table.sort(edits, function(left: Edit, right: Edit): boolean
		return if left.at == right.at then left.order < right.order else left.at < right.at
	end)
	local pieces = { PARAMETERS }
	local from = 1
	for _, edit in edits do
		table.insert(pieces, string.sub(source, from, edit.at - 1))
		table.insert(pieces, edit.text)
		from = edit.at
	end
	table.insert(pieces, string.sub(source, from))
	return table.concat(pieces)
end

local function collect(directory: string, sources: { [string]: string })
	for _, entry in fs.listDirectory(directory) do
		local path = directory .. "/" .. entry.name
		if entry.type == "dir" then
			collect(path, sources)
		elseif string.match(entry.name, "%.luau$") ~= nil then
			sources[path] = instrument(fs.readFileToString(path))
		end
	end
end

local function create(counted: string, others: { string }?): Work
	local sources: { [string]: string } = {}
	collect(counted, sources)
	for _, root in others or {} do
		collect(root, sources)
	end
	local function resolve(base: string, request: string): string
		local parts: { string } = {}
		for part in string.gmatch(base .. "/" .. request, "[^/]+") do
			if part == ".." then
				table.remove(parts)
			elseif part ~= "." then
				table.insert(parts, part)
			end
		end
		local path = table.concat(parts, "/")
		for _, candidate in { path .. ".luau", path .. "/init.luau" } do
			if sources[candidate] ~= nil then
				return candidate
			end
		end
		error("no counted module at " .. path, 0)
	end
	local counter = { done = 0, created = 0 }
	local ignored = { done = 0, created = 0 }
	local kept: { [unknown]: true } = {}
	setmetatable(kept, { __mode = "ks" })
	local function instruments(into: typeof(counter))
		local function keep<T>(value: T): T
			into.created += 1
			kept[value] = true
			return value
		end
		local library = table.clone(table)
		library.find = function<T>(list: { T }, value: T, from: number?): number?
			into.done += #list
			return table.find(list, value, from)
		end
		library.concat = function<V>(list: { V }, separator: string?, from: number?, to: number?): string
			into.done += #list
			return table.concat(list, separator, from, to)
		end
		library.sort = function<T>(list: { T }, before: ((T, T) -> boolean)?)
			into.done += #list
			table.sort(list, before)
		end
		library.clone = function<T>(list: T): T
			local copy = keep(table.clone(list))
			for _ in pairs(copy) do
				into.done += 1
			end
			return copy
		end
		library.create = function<V>(size: number, value: V?): { V }
			local made: { V } = table.create(size, value)
			return keep(made)
		end
		return { counter = into, keep = keep, library = library }
	end
	local measured, unmeasured = instruments(counter), instruments(ignored)
	local cache: { [string]: { value: unknown } } = {}
	local function run(path: string): unknown
		local known = cache[path]
		if known ~= nil then
			return known.value
		end
		local directory = assert(string.match(path, "^(.*)/[^/]+$"))
		local siblings = if string.match(path, "/init%.luau$") then directory .. "/.." else directory
		local chunk = luau.load(luau.compile(sources[path]), "@" .. path)
		local tools = if string.sub(path, 1, #counted + 1) == counted .. "/" then measured else unmeasured
		local value: unknown = chunk(tools.counter, tools.keep, function(request: string): unknown
			if PROVIDED[request] ~= nil then
				return PROVIDED[request]
			elseif string.sub(request, 1, 6) == "@self/" then
				return run(resolve(directory, string.sub(request, 7)))
			end
			return run(resolve(siblings, request))
		end, tools.library)
		cache[path] = { value = value }
		return value
	end
	return {
		load = function<T>(path: string): T
			return boundary(run(resolve(".", path)))
		end,
		modules = function(): { string }
			local paths: { string } = {}
			for path in cache do
				table.insert(paths, path)
			end
			table.sort(paths)
			return paths
		end,
		count = function(body: () -> ()): Cost
			local steps, created = counter.done, counter.created
			body()
			return { steps = counter.done - steps, created = counter.created - created }
		end,
		live = function(): Live
			Lute.memory.settle { cycles = 4, maxAllocations = 2500000, deadlineSeconds = 600 }
			local objects, fields = 0, 0
			for value in kept do
				objects += 1
				if type(value) == "table" then
					for _ in next, value do
						fields += 1
					end
				end
			end
			return { objects = objects, fields = fields }
		end,
	}
end

return { create = create }
