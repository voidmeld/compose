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
	local depth, cursor = 1, open + 1
	while cursor <= #code and depth > 0 do
		local char = string.sub(code, cursor, cursor)
		depth += if char == "(" then 1 elseif char == ")" then -1 else 0
		cursor += 1
	end
	return cursor
end

local function adoptedClone(code: string, position: number): boolean
	local cursor = 1
	while true do
		local first, last = string.find(code, "%f[%w_]adopt%s*%(", cursor)
		if first == nil or last == nil or first >= position then
			return false
		end
		if position < closeOf(code, last) then
			return true
		end
		cursor = last + 1
	end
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

local function countPattern(code: string, pattern: string, seen: { [number]: boolean }?): number
	local found, cursor = 0, 1
	while true do
		local first, last = string.find(code, pattern, cursor)
		if first == nil or last == nil then
			return found
		end
		if seen == nil or not seen[first] then
			found += 1
			if seen ~= nil then
				seen[first] = true
			end
		end
		cursor = last + 1
	end
end

local function lintFile(path: string, contents: string, policy: Policy): { Hit }
	local hits: { Hit } = {}
	if not policy.scoped(path) then
		return hits
	end
	local code, rootMounts = Scanner.blank(contents), policy.mounts[path]
	local isRootPrefix = string.sub(path, 1, #policy.rootPrefix) == policy.rootPrefix
	if rootMounts then
		local mounts, seen: { [number]: boolean } = countPattern(code, rootMounts.sanctioned), {}
		local total = countPattern(code, APP_MOUNT, seen)
		for _, row in RULES do
			if row.rule == "mount" then
				total += countPattern(code, row.pattern, seen)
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
		local position = 1
		while true do
			local first, last = string.find(code, row.pattern, position)
			if first == nil or last == nil then
				break
			end
			position = last + 1
			if row.rule == "mount" then
				if seenMounts[first] then
					continue
				end
				seenMounts[first] = true
			end
			local snippet = snippetAt(contents, first)
			if
				(row.rule == "destroy-foreign" and policy.foreignAllowed(path, snippet))
				or (row.rule == "clone" and adoptedClone(code, first))
			then
				continue
			end
			pushHit(hits, path, contents, first, row.rule, snippet)
		end
	end
	if not isRootPrefix then
		local position = 1
		while true do
			local _, last, name = string.find(code, OPENER, position)
			if last == nil then
				break
			end
			position = last + 1
			if not OPENERS[name] then
				continue
			end
			local stop, inner = closeOf(code, last), last + 1
			while inner < stop do
				local innerFirst, innerLast, innerName = string.find(code, OPENER, inner)
				if innerFirst == nil or innerLast == nil or innerFirst >= stop then
					break
				end
				inner = innerLast + 1
				if OPENERS[innerName] then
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
