--!strict

local Scanner = require "./lex"

export type Hit = { path: string, line: number, rule: string, snippet: string }
export type Policy = {
	scoped: (string) -> boolean,
	rootCore: string,
	runtime: string,
	rootPrefix: string,
	mounts: { [string]: { sanctioned: string, form: string } },
	foreignAllowed: (string, string) -> boolean,
}

local RULES: { { rule: string, pattern: string } } = {
	{ rule = "instance-new", pattern = "Instance%.new%s*%(" },
	{ rule = "clone", pattern = ":Clone%s*%(%s*%)" },
	{ rule = "parent-assignment", pattern = "%.Parent%s*=[^=]" },
	{ rule = "destroy", pattern = ":Destroy%s*%(%s*%)" },
	{ rule = "from-existing", pattern = "Instance%.fromExisting" },
	{ rule = "attach", pattern = "Root%.attach%s*%(" },
	{ rule = "destroy-foreign", pattern = "Root%.destroyForeign%s*%(" },
	{ rule = "mount", pattern = "[%w_]*[Rr]untime[%w_]*%.mount%s*%(" },
	{ rule = "mount", pattern = "[%w_]*[Rr]untime[%w_]*%.mountFragment%s*%(" },
	{ rule = "mount", pattern = "Compose[%w_]*%.mount%s*%(" },
	{ rule = "runtime-create", pattern = "createRuntime%s*%(" },
	{ rule = "callback-prop", pattern = "\n%s*On%a*Invoke%s*=" },
}

local APP_MOUNT = "%f[%w_]app%.mount%s*%("
local OPENER = "[%w_]*Roots?%.([%w]+)%s*%("
local OPENERS: { [string]: boolean } =
	{ add = true, addFragment = true, mountWorld = true, mountInterface = true, mountFragment = true }

local function closeOf(code: string, open: number): number
	local _, close = string.find(code, "^%b()", open)
	return (close or #code) + 1
end

local function adoptedClone(code: string, position: number): boolean
	for first, last in Scanner.spans(code, "%f[%w_]adopt%s*%(") do
		if first >= position then
			return false
		elseif position < closeOf(code, last) then
			return true
		end
	end
	return false
end

local function snippetAt(contents: string, position: number): string
	local lineStart = string.find(string.sub(contents, 1, position), "\n[^\n]*$") or 0
	local lineEnd = string.find(contents, "\n", position, true) or #contents + 1
	return string.match(string.sub(contents, lineStart + 1, lineEnd - 1), "^%s*(.-)%s*$") or ""
end

local function pushHit(hits: { Hit }, path: string, contents: string, pos: number, rule: string, snippet: string?)
	table.insert(hits, {
		path = path,
		line = Scanner.lineOf(contents, pos),
		rule = rule,
		snippet = string.sub(snippet or snippetAt(contents, pos), 1, 160),
	})
end

local function markMatches(code: string, pattern: string, seen: { [number]: boolean }): number
	local found = 0
	for first in Scanner.spans(code, pattern) do
		if not seen[first] then
			found += 1
			seen[first] = true
		end
	end
	return found
end

local function lintFile(path: string, contents: string, policy: Policy): { Hit }
	local hits: { Hit } = {}
	if not policy.scoped(path) then
		return hits
	end
	local code, rootMounts = Scanner.blank(contents), policy.mounts[path]
	local isRootPrefix = string.sub(path, 1, #policy.rootPrefix) == policy.rootPrefix
	if rootMounts then
		local mounts, seen: { [number]: boolean } = markMatches(code, rootMounts.sanctioned, {}), {}
		local total = markMatches(code, APP_MOUNT, seen)
		for _, row in RULES do
			if row.rule == "mount" then
				total += markMatches(code, row.pattern, seen)
			end
		end
		if mounts ~= 1 or total - mounts > 0 then
			table.insert(hits, {
				path = path,
				line = 1,
				rule = "root-mount-count",
				snippet = ("a root file holds exactly one %s call and no other root mount; found %d and %d other"):format(
					rootMounts.form,
					mounts,
					total - mounts
				),
			})
		end
	end

	local seenMounts: { [number]: boolean } = {}
	for _, row in RULES do
		if
			(row.rule == "mount" and (rootMounts or path == policy.rootCore))
			or (row.rule == "runtime-create" and path == policy.runtime)
			or (row.rule ~= "mount" and row.rule ~= "runtime-create" and isRootPrefix)
		then
			continue
		end
		for first in Scanner.spans(code, row.pattern) do
			local snippet = snippetAt(contents, first)
			local repeated = row.rule == "mount" and seenMounts[first]
			seenMounts[first] = seenMounts[first] or row.rule == "mount"
			if
				not repeated
				and not (row.rule == "destroy-foreign" and policy.foreignAllowed(path, snippet))
				and not (row.rule == "clone" and adoptedClone(code, first))
			then
				pushHit(hits, path, contents, first, row.rule, snippet)
			end
		end
	end
	if not isRootPrefix then
		for _, last, name in Scanner.spans(code, OPENER) do
			if not OPENERS[name] then
				continue
			end
			local stop = closeOf(code, last)
			for innerFirst, _, innerName in Scanner.spans(code, OPENER, last + 1) do
				if innerFirst >= stop then
					break
				elseif OPENERS[innerName] then
					pushHit(hits, path, contents, innerFirst, "nested-mount")
				end
			end
		end
	end
	return hits
end

local function check(
	policy: Policy,
	paths: { string },
	entries: { { read path: string, read reason: string } },
	read: (string) -> string,
	report: (string) -> ()
)
	local skip: { [string]: boolean }, missing = {}, 0
	for _, entry in entries do
		skip[entry.path] = true
		if #(entry.reason:match "^%s*(.-)%s*$" or "") < 30 then
			missing += 1
		end
	end
	if missing > 0 then
		report(("check-compose-ownership: %d exemption(s) carry no reason "):format(missing))
		return 1
	end
	local hits: { Hit }, counts: { [string]: number } = {}, {}
	for _, path in paths do
		if not skip[path] then
			for _, hit in lintFile(path, read(path), policy) do
				table.insert(hits, hit)
				counts[path] = (counts[path] or 0) + 1
			end
		end
	end
	if #hits == 0 then
		report "check-compose-ownership: clean"
		return 0
	end
	local messages: { string } = {}
	for path, count in counts do
		table.insert(messages, ("%s: %d site(s) exceeds the baseline of 0"):format(path, count))
	end
	table.sort(messages)
	table.sort(hits, function(left: Hit, right: Hit)
		return if left.path == right.path then left.line < right.line else left.path < right.path
	end)
	report(("check-compose-ownership: %d file(s) own instances outside the Compose runtime"):format(#messages))
	for _, line in messages do
		report("  " .. line)
	end
	for _, hit in hits do
		report(("    %s:%d [%s] %s"):format(hit.path, hit.line, hit.rule, hit.snippet))
	end
	return 1
end

return { check = check, lintFile = lintFile }
