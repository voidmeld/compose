--!strict

local Test = require "../harness"
local fs = require "@std/fs"
local process = require "@lute/process"
local parser = require "@std/syntax/parser"
local path = require "@std/path"
local HarnessBindings = require "../../tools/lint-rules/harness_bindings"

local describe, it, expect = Test.describe, Test.it, Test.expect

local CONFIG = "lint.config.luau"
local ROOTS = { "src", "authoring", "tests", "tools", "bench", "examples", "verification" }

local NAN_IDIOM_WITNESS = "tests/animation/timeline.verify.luau"

local function codesOf(gated: boolean, ...: string): { string }
	local result = process.run { "lute", "lint", table.unpack(if gated then { "-c", CONFIG, ... } else { ... }) }
	local codes: { string } = {}
	for code in string.gmatch(result.stdout, "\n?%a+%[([%a_]+)%]:") do
		table.insert(codes, code)
	end
	table.sort(codes)
	return codes
end

local function reports(name: string, source: string, ...: string)
	local expected = { ... }
	it(name, function()
		expect(codesOf(true, "-s", source)):toEqual(expected)
	end)
end

local function upstream(name: string, source: string, ...: string)
	local expected = { ... }
	it(name, function()
		expect(codesOf(false, "-s", source)):toEqual(expected)
	end)
end

local OWNED_RULES = { "harness_bindings", "global_table_usage", "type_check_inside_call", "bad_string_escape" }

local GLOBAL_TABLE_EXEMPT = "tests/tools/fixtures/global-table-allowed.luau"

local FORWARD_DECLARED_RECURSION = table.concat({
	"local function build()",
	"\tlocal step: (number) -> number",
	"\tfunction step(n: number): number",
	"\t\treturn if n <= 0 then 0 else step(n - 1)",
	"\tend",
	"\treturn step",
	"end",
	"return build",
}, "\n") .. "\n"

local ASSIGNMENT_TARGET_BASE = "local held = {}\nlocal alias = held\nalias.field = 1\nreturn held\n"

local NESTED_ASSIGNMENT_TARGET_BASE = "local held = { a = {} }\nlocal alias = held\nalias.a.c = 1\nreturn held\n"

local COMPOUND_INDEX_ASSIGNMENT =
	'local held: { [string]: number } = {}\nlocal alias = held\nalias["key"] += 1\nreturn held\n'

local UNDERSCORE_UNUSED = "local _deliberate = 1\nreturn nil\n"

describe("lint contract", function()
	describe("the gate policy reports the defects it claims to report", function()
		reports("reports almost_swapped", "local a, b = 1, 2\na = b\nb = a\nreturn a + b\n", "almost_swapped")
		reports(
			"reports constant_table_comparison",
			"local q: unknown = nil\nreturn q == {}\n",
			"constant_table_comparison"
		)
		reports("reports duplicate_keys", "return { alpha = 1, alpha = 2 }\n", "duplicate_keys")
		reports("reports empty_if_block", "local q: unknown = nil\nif q then\nend\nreturn q\n", "empty_if_block")
		reports(
			"reports parenthesized_conditions",
			"local q: unknown = nil\nif (q) then\n\treturn 1\nend\nreturn 0\n",
			"parenthesized_conditions"
		)
		reports("reports divide_by_zero", "local ratio = 5 / 0\nreturn ratio\n", "divide_by_zero")
		reports("reports global_table_usage", "return _G\n", "global_table_usage")
		reports("reports type_check_inside_call", "local a, b = 1, 2\nreturn type(a == b)\n", "type_check_inside_call")
		reports("reports bad_string_escape", 'return "\\q"\n', "bad_string_escape")
	end)
	describe("the gate policy accepts what this repository writes on purpose", function()
		it("accepts the 0 / 0 NaN idiom on the one spec that manufactures poison values", function()
			expect(codesOf(false, NAN_IDIOM_WITNESS)):toContain "divide_by_zero"
			expect(codesOf(true, NAN_IDIOM_WITNESS)):toEqual {}
		end)
		reports(
			"still reports a literal zero divisor outside that one path",
			"local ratio = 5 / 0\nreturn ratio\n",
			"divide_by_zero"
		)
		reports("accepts forward-declared recursion inside a nested scope", FORWARD_DECLARED_RECURSION)
		reports("accepts a local used only as an assignment-target base", ASSIGNMENT_TARGET_BASE)
		reports("accepts a local used only as a nested assignment-target base", NESTED_ASSIGNMENT_TARGET_BASE)
		reports("accepts a local mutated only through a compound index assignment", COMPOUND_INDEX_ASSIGNMENT)
		reports("accepts an underscore-prefixed deliberately unused binding", UNDERSCORE_UNUSED)
	end)
	describe("repository-owned rules", function()
		it("requires one real harness declaration in specifications", function()
			local file = path.join("tests", "sample.verify.luau")
			local source = "local Test = {}\nlocal describe, it, expect = Test.describe, Test.it, Test.expect\n"
			local function count(contents: string, at: path.Path): number
				return #HarnessBindings.lint(parser.parse(contents).root, at)
			end
			expect(count(source, file)):toBe(0)
			expect(count(source .. source, file)):toBe(1)
			expect(count("return 'Test.describe, Test.it, Test.expect'", file)):toBe(1)
			expect(count("return true", path.join("src", "module.luau"))):toBe(0)
		end)
		describe("global_table_usage", function()
			reports("reports a read of _G", "local held = _G\nreturn held\n", "global_table_usage")
			reports("reports a write through _G", "_G.slot = 1\nreturn nil\n", "global_table_usage")
			reports("reports shared as well as _G", "return shared\n", "global_table_usage")
			reports(
				"reports every occurrence rather than the first",
				"_G.slot = 1\nreturn shared\n",
				"global_table_usage",
				"global_table_usage"
			)
			reports("accepts a table record key spelled _G", "return { _G = {} }\n")
			reports("accepts a local named shared", "local shared = 1\nreturn shared\n")
			it("exempts the one path named in options.allow", function()
				expect(fs.exists(GLOBAL_TABLE_EXEMPT)):toBe(true)
				expect(codesOf(true, GLOBAL_TABLE_EXEMPT)):toEqual {}
			end)
			reports(
				"keeps that exemption narrow to the named path",
				fs.readFileToString(GLOBAL_TABLE_EXEMPT),
				"global_table_usage",
				"global_table_usage"
			)
		end)
		describe("type_check_inside_call", function()
			reports(
				"reports a comparison inside type",
				"local a, b = 1, 2\nreturn type(a == b)\n",
				"type_check_inside_call"
			)
			reports(
				"reports a comparison inside typeof",
				"local a, b = 1, 2\nreturn typeof(a ~= b)\n",
				"type_check_inside_call"
			)
			reports(
				"sees through redundant parentheses",
				"local a, b = 1, 2\nreturn type((a < b))\n",
				"type_check_inside_call"
			)
			reports("accepts the comparison written outside the call", 'local a = 1\nreturn type(a) == "number"\n')
			reports(
				"accepts a two-argument call, which is luau-lsp's arity finding",
				"local a, b = 1, 2\nreturn type(a, b)\n"
			)
			reports("does not claim an and/or argument", "local a, b = 1, 2\nreturn type(a and b)\n")
			reports(
				"does not claim a shadowed local named type",
				"local type = tostring\nlocal a, b = 1, 2\nreturn type(a == b)\n"
			)
		end)
		describe("bad_string_escape", function()
			reports("reports an undefined escape in a double-quoted string", 'return "\\q"\n', "bad_string_escape")
			reports(
				"reports an undefined escape in an interpolated string segment",
				"local a = 1\nreturn `pattern \\w {a}`\n",
				"bad_string_escape"
			)
			reports(
				"accepts every escape Luau actually defines",
				'return "\\a\\b\\f\\n\\r\\t\\v\\z \\\\ \\" \\065 \\x41 \\u{1F600}"\n'
			)
			reports("accepts an escaped backslash followed by a plain letter", 'return "\\\\q"\n')
			reports("accepts an undefined escape inside a long-bracket string, which is raw", "return [[\\q]]\n")
		end)
	end)
	describe("upstream lint behavior behind the two disabled rules", function()
		upstream("upstream accepts an assignment-target base", ASSIGNMENT_TARGET_BASE)
		upstream("upstream accepts a nested assignment-target base", NESTED_ASSIGNMENT_TARGET_BASE)
		upstream("upstream accepts a compound-index-assigned local", COMPOUND_INDEX_ASSIGNMENT)
		upstream(
			"upstream still misreports forward-declared recursion",
			FORWARD_DECLARED_RECURSION,
			"global_function_in_scope",
			"unused_variable"
		)
	end)
	describe("the checked-in configuration", function()
		it("keeps the three contested rule decisions written down", function()
			local source = fs.readFileToString(CONFIG)
			expect(source):toContain "divide_by_zero"
			expect(source):toContain "global_function_in_scope = { off = true }"
			expect(source):toContain "unused_variable = { off = true }"
		end)
		it("loads every repository-owned rule, and each file exists", function()
			local source = fs.readFileToString(CONFIG)
			for _, rule in OWNED_RULES do
				expect(fs.exists(`tools/lint-rules/{rule}.luau`)):toBe(true)
				expect(source):toContain(`tools/lint-rules/{rule}.luau`)
			end
		end)
		it("names the global_table_usage exemption as a path that exists", function()
			expect(fs.exists(GLOBAL_TABLE_EXEMPT)):toBe(true)
			expect(fs.readFileToString(CONFIG)):toContain(GLOBAL_TABLE_EXEMPT)
		end)
		it("narrows divide_by_zero to a path that exists", function()
			expect(fs.exists(NAN_IDIOM_WITNESS)):toBe(true)
			expect(fs.readFileToString(CONFIG)):toContain(NAN_IDIOM_WITNESS)
		end)
		it("is clean over every gate lint root at HEAD", function()
			local result = process.run { "lute", "lint", "--sequential", "-c", CONFIG, table.unpack(ROOTS) }
			if not result.ok then
				error(("lint policy is not clean:\n%s%s"):format(result.stdout, result.stderr), 0)
			end
			expect(result.ok):toBe(true)
		end)
	end)
end)

return nil
