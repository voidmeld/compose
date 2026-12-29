--!strict

local Records = require "./lib/records"

export type Finding = {
	code: string,
	confidence: string,
	path: string,
	line: number,
	excerpt: string,
	why: string,
	fix: string,
	caveat: string?,
}

export type Disposition = {
	code: string,
	consumerId: string,
	reactiveBodyName: string,
	reason: string,
}

local function bodyNameOf(finding: Finding): string
	return string.match(finding.excerpt, "^[:%.]?%s*([%a_][%w_]*)%s*%(") or ""
end

local function key(code: string, path: string, name: string): string
	return ("%s\0%s\0%s"):format(code, path, name)
end

local function keyOf(finding: Finding): string
	return key(finding.code, finding.path, bodyNameOf(finding))
end

type FindingIdentity = { code: string, path: string, excerpt: string }

local function findingsOf(document: unknown): { FindingIdentity }
	local record = Records.read(document)
	local findings = if record ~= nil and record.schemaVersion == 1 then Records.read(record.findings) else nil
	if findings == nil then
		error("dispositions: the compose-check report is malformed", 0)
	end
	local read: { FindingIdentity } = {}
	for _, finding in findings do
		local fields: { [unknown]: unknown } = Records.read(finding) or {}
		local code, path, excerpt = fields.code, fields.path, fields.excerpt
		if type(code) ~= "string" or type(path) ~= "string" or type(excerpt) ~= "string" then
			error("dispositions: a compose-check finding is malformed", 0)
		end
		table.insert(read, { code = code, path = path, excerpt = excerpt })
	end
	return read
end

local function validate(dispositions: { Disposition })
	for index, disposition in dispositions do
		if
			type(disposition) ~= "table"
			or type(disposition.code) ~= "string"
			or type(disposition.consumerId) ~= "string"
			or type(disposition.reactiveBodyName) ~= "string"
			or disposition.reason == nil
			or disposition.reason == ""
		then
			error(("dispositions: entry %d is not a complete disposition"):format(index), 0)
		end
	end
end

local function apply(findings: { Finding }, dispositions: { Disposition }): ({ Finding }, { Disposition })
	validate(dispositions)

	local available: { [string]: { number } } = {}
	for index, disposition in dispositions do
		local identity = key(disposition.code, disposition.consumerId, disposition.reactiveBodyName)
		local bucket = available[identity] or {}
		available[identity] = bucket
		table.insert(bucket, index)
	end

	local spent: { [number]: true } = {}
	local remaining: { Finding } = {}
	for _, finding in findings do
		local bucket = available[keyOf(finding)]
		local index = if bucket ~= nil then table.remove(bucket, 1) else nil
		if index ~= nil then
			spent[index] = true
		else
			table.insert(remaining, finding)
		end
	end

	local stale: { Disposition } = {}
	for index, disposition in dispositions do
		if not spent[index] then
			table.insert(stale, disposition)
		end
	end

	return remaining, stale
end

local function describe(disposition: Disposition): string
	return ("%s %s/%s -- %s"):format(
		disposition.code,
		disposition.consumerId,
		disposition.reactiveBodyName,
		disposition.reason
	)
end

return {
	apply = apply,
	bodyNameOf = bodyNameOf,
	describe = describe,
	findings = findingsOf,
	keyOf = keyOf,
}
