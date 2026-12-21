--!strict

local fs = require "@std/fs"

local Diagnostics = require "./diagnostics"

export type OutputSpec = {
	directory: string,
	files: { [string]: string },
	prune: boolean?,
}

export type OutputMode = "write" | "check"

export type OutputReport = {
	written: { string },
	stale: { string },
	extra: { string },
	unchanged: number,
}

local function present(directory: string, into: { [string]: true }, prefix: string)
	if not fs.exists(directory) then
		return
	end
	for _, entry in fs.listDirectory(directory) do
		local relative = prefix .. entry.name
		if entry.type == "dir" then
			present(directory .. "/" .. entry.name, into, relative .. "/")
		else
			into[relative] = true
		end
	end
end

local function outputs(spec: OutputSpec, mode: OutputMode?): OutputReport
	local directory: unknown, planned: unknown = spec.directory, spec.files
	if type(directory) ~= "string" or directory == "" then
		return Diagnostics.raise("bake/missing-directory", "the output spec names no directory", {
			expected = "a table with directory and files",
		})
	end
	if type(planned) ~= "table" then
		return Diagnostics.raise("bake/missing-files", "the output spec has no files table", {
			actual = Diagnostics.describe(planned),
			expected = "a table of relative path to generated text",
		})
	end
	local wanted = mode or "write"
	if wanted ~= "write" and wanted ~= "check" then
		return Diagnostics.raise("bake/unknown-mode", "outputs either writes or checks", {
			actual = Diagnostics.describe(wanted),
			expected = '"write" or "check"',
		})
	end
	local root = (string.gsub(spec.directory, "/+$", ""))
	local paths: { string } = {}
	for path, content in spec.files do
		local segments = string.split(path, "/")
		local safe = type(path) == "string" and path ~= "" and string.sub(path, 1, 1) ~= "/"
		for _, part in segments do
			safe = safe and part ~= "" and part ~= "." and part ~= ".." and string.find(part, "\\", 1, true) == nil
		end
		if not safe or type(content) ~= "string" then
			return Diagnostics.raise("bake/bad-output", ("output %q cannot be written"):format(tostring(path)), {
				key = tostring(path),
				expected = "a relative path below the directory, mapped to text",
				contract = "generated files stay inside their build directory",
			})
		end
		table.insert(paths, path)
	end
	table.sort(paths)

	local report: OutputReport = { written = {}, stale = {}, extra = {}, unchanged = 0 }
	for _, path in paths do
		local target = root .. "/" .. path
		local content = spec.files[path]
		if fs.exists(target) and fs.type(target) == "file" and fs.readFileToString(target) == content then
			report.unchanged += 1
		elseif wanted == "check" then
			table.insert(report.stale, path)
		else
			local parent = string.match(target, "^(.*)/[^/]+$")
			if parent ~= nil then
				fs.createDirectory(parent, { makeParents = true })
			end
			fs.writeStringToFile(target, content)
			table.insert(report.written, path)
		end
	end
	if spec.prune == true then
		local found: { [string]: true } = {}
		present(root, found, "")
		for path in found do
			if spec.files[path] == nil then
				table.insert(report.extra, path)
			end
		end
		table.sort(report.extra)
		if wanted == "write" then
			for _, path in report.extra do
				fs.remove(root .. "/" .. path)
			end
		end
	end
	return report
end

return {
	outputs = outputs,
}
