--!strict

return {
	lute = {
		lint = {
			ignores = {
				"build/**",
				".lute/**",
				".lpm/**",
			},
			globals = {},
			rulepaths = {
				".lpm/verify@0c1393c225860bd8537bfcc152de8a6b2017c61a/src/checks/lint-rules/global_table_usage.luau",
				".lpm/verify@0c1393c225860bd8537bfcc152de8a6b2017c61a/src/checks/lint-rules/type_check_inside_call.luau",
				".lpm/verify@0c1393c225860bd8537bfcc152de8a6b2017c61a/src/checks/lint-rules/bad_string_escape.luau",
				".lpm/verify@0c1393c225860bd8537bfcc152de8a6b2017c61a/src/checks/lint-rules/type_boundaries.luau",
				".lpm/verify@0c1393c225860bd8537bfcc152de8a6b2017c61a/src/checks/lint-rules/source_directives.luau",
			},
			ruleconfigs = {
				source_directives = { ignores = { "pkg.lock.luau" } },
				divide_by_zero = {
					ignores = {
						"tests/animation/timeline.verify.luau",
					},
				},
				global_function_in_scope = { off = true },
				unused_variable = { off = true },
				global_table_usage = {
					options = {
						allow = {
							"tests/tools/fixtures/global-table-allowed.luau",
							"src/core/dynamic.luau",
							"bench/dynamic.luau",
						},
					},
				},
			},
		},
	},
}
