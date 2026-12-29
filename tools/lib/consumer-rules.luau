--!strict

local Digest = require "../../authoring/digest"
local Syntax = require "./consumer-syntax"

local escapePattern, matching, spans = Syntax.escapePattern, Syntax.matching, Syntax.spans
local memberNames, callForms, tableEntries = Syntax.memberNames, Syntax.callForms, Syntax.tableEntries
local blockEnd, innermostFunction = Syntax.blockEnd, Syntax.innermostFunction

export type Confidence = "certain" | "likely"
export type Finding = {
	code: string,
	confidence: Confidence,
	offset: number,
	why: string,
	fix: string,
	caveat: string?,
}

type Names = { [string]: true }

local STRUCTURES: { [string]: { required: string, optional: string } } = {
	keyed = { required = "from render", optional = "key" },
	TileCollection = { required = "viewport tileSize read render", optional = "overscan" },
	OrderedCollection = {
		required = "from render",
		optional = "key mode viewport direction layout overscan measured follow followThreshold status controls",
	},
	SpatialCollection = {
		required = "from position origin tiers render",
		optional = "key cellSize hysteresis importance pinned budget status",
	},
	LayerStack = { required = "from render", optional = "key retention" },
	MountBudget = { required = "from mountsPerFrame render", optional = "key priority status" },
	createFocusScope = { required = "from", optional = "key disabled position wrap initial autoFocus" },
	createPool = { required = "create destroy maxRetained", optional = "reset" },
	accumulator = { required = "from reduce", optional = "initial equals" },
}

local DIRECTIVES = {
	"show",
	"switch",
	"keyed",
	"indexes",
	"fragment",
	"portal",
	"presence",
	"boundary",
	"OrderedCollection",
	"SpatialCollection",
	"TileCollection",
	"LayerStack",
	"MountBudget",
}

local BUILD_TOOLING_DIRS = { "/tools/", "/lute/", "/bench/", "/tests/" }
local SPECIFICATION_SUFFIXES = { "%.verify%.luau$", "%.spec%.luau$" }
local INTERNAL_PATHS = { "compose.core.", "compose.roblox.", "compose.src." }
local LOCAL_ALIAS = "local%s+([%w_]+)%s*=%s*"
local REGISTRY_GENERATOR = "generator: Author.bake.registryModule (authoring/bake.luau)"

local function containsAny(text: string, needles: { string }, plain: boolean): boolean
	for _, needle in needles do
		if string.find(text, needle, 1, plain) ~= nil then
			return true
		end
	end
	return false
end

local function isBuildTooling(relativePath: string?): boolean
	if relativePath == nil then
		return false
	end
	local normalized = "/" .. (string.gsub(relativePath, "\\", "/"))
	return containsAny(normalized, BUILD_TOOLING_DIRS, true) or containsAny(normalized, SPECIFICATION_SUFFIXES, false)
end

local function normalizedPath(argument: string): string
	local dotted = string.gsub(string.lower(argument), "%[%s*['\"]([%w_%-]+)['\"]%s*%]", ".%1")
	return (string.gsub(dotted, "%s+", ""))
end

local function requiredPaths(
	contents: string,
	masked: string,
	pattern: string
): { { at: number, name: string, path: string } }
	local found = {}
	local closed = 0
	for start, open, name in spans(masked, pattern) do
		if start <= closed then
			continue
		end
		local close = matching(masked, open, "(", ")")
		if close == nil then
			break
		end
		if name ~= "" then
			closed = close
		end
		table.insert(
			found,
			{ at = start, name = name, path = normalizedPath(string.sub(contents, open + 1, close - 1)) }
		)
	end
	return found
end

local function coreAliases(contents: string, masked: string): Names
	local aliases: Names = { Compose = true }
	for _, import in requiredPaths(contents, masked, LOCAL_ALIAS .. "require%s*%(") do
		if string.find(import.path, "compose.core", 1, true) ~= nil then
			aliases[import.name] = true
		end
	end
	return aliases
end

local function collect(masked: string, pattern: string, into: Names, prefix: string?)
	for _, _, name in spans(masked, pattern) do
		into[(prefix or "") .. name] = true
	end
end

local function memberAliases(masked: string, modules: Names, member: string): Names
	local aliases: Names = {}
	for module in modules do
		collect(masked, LOCAL_ALIAS .. escapePattern(module) .. "%." .. member .. "%f[^%w_]", aliases)
	end
	return aliases
end

local function words(text: string): { string }
	return string.split(text, " ")
end

local function hasStaleDigest(contents: string, generatorAt: number): boolean
	local closeAt = string.find(contents, "]]", generatorAt, true)
	local bodyAt = if closeAt ~= nil then string.find(contents, "\n\n", closeAt, true) else nil
	if closeAt == nil or bodyAt == nil then
		return false
	end
	local expected = string.match(string.sub(contents, 1, closeAt - 1), "body digest:%s*(%x+)")
	return expected == nil or string.lower(expected) ~= Digest.digestText(string.sub(contents, bodyAt + 2))
end

local function constructorNames(source: string): Names
	local constructors: Names = {}
	local creates: Names = { create = true }
	collect(source, LOCAL_ALIAS .. "[%w_.]+%.create%f[^%w_]", creates)
	for create in creates do
		collect(source, LOCAL_ALIAS .. escapePattern(create) .. "%s*['\"]", constructors)
		collect(source, LOCAL_ALIAS .. escapePattern(create) .. "%s*%(%s*['\"]", constructors)
	end
	for owner, class in string.gmatch(source, "([%w_.]+)%.constructors%.([%a_][%w_]*)") do
		constructors[`{owner}.constructors.{class}`] = true
	end
	local namespaces: Names = { Host = true }
	collect(source, LOCAL_ALIAS .. "[%w_.]+%.constructors%f[^%w_]", namespaces)
	for namespace in namespaces do
		collect(source, "%f[%w_]" .. escapePattern(namespace) .. "%.([%a_][%w_]*)", constructors, namespace .. ".")
	end
	local cached: Names = {}
	for constructor in constructors do
		for _, stop, alias in spans(source, LOCAL_ALIAS .. escapePattern(constructor) .. "%f[^%w_]") do
			local lineEnd = string.find(source, "\n", stop + 1, true) or #source + 1
			if string.find(string.sub(source, stop + 1, lineEnd - 1), "^%s*;?%s*$") ~= nil then
				cached[alias] = true
			end
		end
	end
	for alias in cached do
		constructors[alias] = true
	end
	return constructors
end

local function scan(contents: string, relativePath: string?, masked: string?): { Finding }
	local source = masked or Syntax.mask(contents)
	local modules = coreAliases(contents, source)
	local ranges = Syntax.functionRanges(source)
	local found: { Finding } = {}
	local seen: Names = {}
	local function report(
		code: string,
		confidence: Confidence,
		offset: number,
		why: string,
		fix: string,
		caveat: string?
	)
		local key = code .. ":" .. tostring(offset)
		if seen[key] == nil then
			seen[key] = true
			table.insert(
				found,
				{ code = code, confidence = confidence, offset = offset, why = why, fix = fix, caveat = caveat }
			)
		end
	end
	local function namesOf(member: string): { string }
		return memberNames(modules, memberAliases(source, modules, member), member)
	end
	local function tableForms(names: { string }, onOther: ((number) -> ())?): { Syntax.Call }
		local forms = callForms(source, names, "{")
		for _, call in callForms(source, names, "(") do
			local _, open = string.find(source, "^%s*{", call.open + 1)
			if open ~= nil then
				table.insert(forms, { offset = call.offset, open = open })
			elseif onOther ~= nil then
				onOther(call.offset)
			end
		end
		return forms
	end

	for primitive, options in STRUCTURES do
		local required = words(options.required)
		local known = words(options.required .. " " .. options.optional)
		table.sort(known)
		local forms = tableForms(namesOf(primitive), function(offset: number)
			report(
				"CMP017",
				"certain",
				offset,
				primitive .. " takes one table of named options",
				"write " .. primitive .. " { ... } with the documented named fields"
			)
		end)
		for _, form in forms do
			local provided: Names = {}
			local dynamic = false
			for _, entry in tableEntries(source, form.open) do
				local field = string.match(entry.text, "^%s*([%a_][%w_]*)%s*=")
				if field == nil then
					dynamic = dynamic or string.find(entry.text, "%S") ~= nil
					continue
				end
				provided[field] = true
				if table.find(known, field) == nil then
					report(
						"CMP018",
						"certain",
						entry.offset,
						("%s has no option named %s"):format(primitive, field),
						"use only: " .. table.concat(known, ", ")
					)
				end
			end
			for _, field in required do
				if not dynamic and provided[field] == nil then
					report(
						"CMP025",
						"certain",
						form.offset,
						("%s requires the %s option"):format(primitive, field),
						("add %s = ... to the options table"):format(field)
					)
				end
			end
		end
	end

	for _, import in requiredPaths(contents, source, "%f[%w_]require%s*%(") do
		if containsAny(import.path, INTERNAL_PATHS, true) then
			report(
				"CMP019",
				"certain",
				import.at,
				"the import reaches through Compose's documented package entry point",
				"import compose.core or compose.roblox and use only their documented public exports"
			)
		end
		if
			string.find(import.path, "%f[%w%-]compose%-authoring%f[^%w%-]") ~= nil and not isBuildTooling(relativePath)
		then
			report(
				"CMP032",
				"certain",
				import.at,
				"the authoring layer is a build/edit-time companion -- a runtime require drags "
					.. "validation, codegen, and serialization machinery onto the hot path the library's "
					.. "performance contract protects",
				"move the use into a build tool or spec, or consume the baked artifact (generated "
					.. "module, attributes) instead"
			)
		end
	end

	local nestedMount =
		"a nested mount already belongs to the active owner; registering its disposer again changes teardown order"
	local cleanups = namesOf "cleanup"
	for _, mount in { "mount", "mountFragment" } do
		local mountCall = "%s*%(%s*[%w_.]+%." .. mount .. "%s*%("
		for _, cleanup in cleanups do
			for start in spans(source, "%f[%w_]" .. escapePattern(cleanup) .. mountCall) do
				report(
					"CMP020",
					"likely",
					start,
					nestedMount,
					"call runtime.mount or runtime.mountFragment directly inside the component; retain its disposer only for a top-level mount",
					"this is valid when the mount runs with no active owner and this cleanup is its deliberate lifetime"
				)
			end
		end
		for start in spans(source, "[%w_.]+%.own" .. mountCall) do
			report(
				"CMP020",
				"likely",
				start,
				nestedMount,
				"call the nested mount directly and let its active owner hold it",
				"this is valid when the mount ran outside that owner and is intentionally transferred into it"
			)
		end
	end

	local directives: Names = {}
	for _, directive in DIRECTIVES do
		for _, name in namesOf(directive) do
			directives[name] = true
		end
	end
	for constructor in constructorNames(source) do
		for _, form in tableForms { constructor } do
			for _, entry in tableEntries(source, form.open) do
				local trimmed = string.gsub(entry.text, "^%s+", "")
				local symbol = string.match(trimmed, "^([%w_.]+)%s*$")
				if string.match(trimmed, "^function%s*%(%s*[%w_]*%s*%)") ~= nil then
					report(
						"CMP022",
						"likely",
						entry.offset,
						"a function in child position is a directive and receives a MountPoint, not an ordinary child callback",
						"call the component and place its node here, or author an explicit directive that accepts a MountPoint",
						"this is valid if the function is intentionally a custom directive"
					)
				elseif symbol ~= nil and directives[symbol] then
					report(
						"CMP023",
						"certain",
						entry.offset,
						"a directive constructor was placed in the tree without being called",
						("call %s(...) so it returns a directive"):format(symbol)
					)
				end
			end
		end
	end

	for _, operation in { "mountFragment", "mount" } do
		for start in spans(source, "[%w_]+%s*:%s*" .. operation .. "%s*%(") do
			report(
				"CMP026",
				"likely",
				start,
				("%s is a Compose runtime table function, not a colon method"):format(operation),
				("use dot syntax: runtime.%s(...)"):format(operation),
				"this is a false positive if the receiver is not a Compose runtime"
			)
		end
	end

	for start, _, symbol in spans(source, "[%w_.]+%.mount%s*%(%s*function%s*%([^%)]*%)%s*return%s+([%w_.]+)") do
		if directives[symbol] then
			report(
				"CMP027",
				"likely",
				start,
				"runtime.mount requires one node, but this builder returns a structural directive",
				"use runtime.mountFragment for a top-level directive, or put the directive inside a node",
				"this is a false positive if mount is not Compose's runtime.mount"
			)
		end
	end

	local identity = "([%w_]+)%s*=%s*function%s*%(use[^%)]*%)%s*return%s+use%s*%(%s*[%w_.]+%s*%)%s*end"
	for start, _, field in spans(source, identity) do
		if field ~= "from" then
			report(
				"CMP024",
				"likely",
				start,
				"an identity reactive wrapper obscures a direct binding and misses its shared static sink",
				"bind the readable directly: Property = value",
				"keep the body if it is about to gain a transformation or deliberate dynamic dependencies"
			)
		end
	end

	local runtimes: Names = { runtime = true, Runtime = true }
	collect(source, "%f[%w_]" .. LOCAL_ALIAS .. "[%w_.]*createRuntime%s*%(", runtimes)
	for name in runtimes do
		if modules[name] then
			continue
		end
		for _, control in { "watch", "batch", "settle", "pending" } do
			for start in spans(source, "%f[%w_]" .. escapePattern(name) .. "%s*%." .. control .. "%s*%(") do
				local before = string.sub(source, start - 1, start - 1)
				if start == 1 or (before ~= "." and before ~= ":") then
					report(
						"CMP028",
						"certain",
						start,
						(
							"%s is a method on the runtime; the dot call binds the first argument as "
							.. "self, so a watch body passed this way is dropped without an error"
						):format(control),
						("use method syntax: %s:%s(...)"):format(name, control)
					)
				end
			end
		end
	end

	for _, opener in { "watch", "formula" } do
		for _, stop in spans(source, "%f[%w_]" .. opener .. "%s*%(%s*function%f[^%w_]") do
			local bodyClose = blockEnd(source, stop - 7)
			for start in spans(source, ":%s*peek%s*%(", stop) do
				if start > bodyClose then
					break
				end
				report(
					"CMP029",
					"likely",
					start,
					":peek() inside a reactive body reads without depending, so this "
						.. opener
						.. " will not re-run when that value changes",
					"read through the body's reader -- use(value) -- so the dependency is tracked",
					"an untracked read on purpose is legitimate: writing a cell this same watch "
						.. "sets, or a value deliberately sampled once per run"
				)
			end
		end
	end

	local cellNames = namesOf "cell"
	local states = {
		{
			name = "cell",
			calls = cellNames,
			fix = ", or state the intent with Compose.sharedCell for a deliberate singleton",
			caveat = ", and Compose.sharedCell says so in the constructor",
		},
		{ name = "formula", calls = namesOf "formula", fix = "", caveat = "" },
	}
	for _, state in states do
		for _, call in callForms(source, state.calls, "(") do
			if innermostFunction(ranges, call.offset) == nil then
				report(
					"CMP030",
					"likely",
					call.offset,
					("a %s created at module scope is shared by every consumer of the module and has no owner to dispose it"):format(
						state.name
					),
					("create the %s inside a component or mount body so its owner's lifetime bounds it"):format(
						state.name
					) .. state.fix,
					"a deliberate process-wide singleton is legitimate; module scope is then the point" .. state.caveat
				)
			end
		end
	end

	for _, name in cellNames do
		for declaredAt, _, variable in spans(source, "%f[%w_]" .. LOCAL_ALIAS .. escapePattern(name) .. "%s*%(") do
			local scope = innermostFunction(ranges, declaredAt)
			local write = "%f[%w_]" .. escapePattern(variable) .. "%s*:%s*set%s*%("
			for start, stop in spans(source, "%f[%w_]watch%s*%(%s*function%f[^%w_]", declaredAt) do
				if
					innermostFunction(ranges, start) == scope
					and string.find(string.sub(source, stop - 7, blockEnd(source, stop - 7)), write) ~= nil
				then
					report(
						"CMP031",
						"likely",
						start,
						("this watch exists to write %s from other reactive values -- an eager derivation that formula computes lazily, with equal values suppressed"):format(
							variable
						),
						(
							"replace the cell and the watch with %s = formula(function(use) return ... end); "
							.. "a merge of discrete events into running state is %s = Compose.accumulator { from = ..., reduce = ... }"
						):format(variable, variable),
						"a watch that writes a cell is legitimate when the write bridges into imperative code rather than deriving a pure value; one that accumulates history belongs in Compose.accumulator"
					)
				end
			end
		end
	end

	local generatorAt = string.find(contents, REGISTRY_GENERATOR, 1, true)
	if generatorAt ~= nil and hasStaleDigest(contents, generatorAt) then
		report(
			"CMP033",
			"likely",
			generatorAt,
			"the header's body digest no longer matches this file's body -- either the "
				.. "file was hand-edited after Author.bake.registryModule generated it, or it "
				.. "was never regenerated after the data or mapping it names changed",
			"regenerate the module with Author.bake.registryModule and commit the result "
				.. "unedited, or make the change in the entry set or mapping and regenerate from "
				.. "there",
			"this cannot tell a hand edit apart from a body digest computed by a "
				.. "different bake.luau revision -- if the generator's own emission format "
				.. "changed, regenerating once makes the header true again with no further edit "
				.. "needed"
		)
	end

	table.sort(found, function(left: Finding, right: Finding): boolean
		return if left.offset ~= right.offset then left.offset < right.offset else left.code < right.code
	end)
	return found
end

return { mask = Syntax.mask, boundLocalFunctionCalls = Syntax.boundLocalFunctionCalls, scan = scan }
