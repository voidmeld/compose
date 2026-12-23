# Consumer source checks

Run `lute run path/to/compose/tools/compose-check.luau --root roblox` for Compose API diagnostics.

Require `tools/check-compose-ownership.luau` from a consumer Lute check for ownership and naming rules (pure read-only module; never modifies source or baselines):

```luau
local Check = require "../path/to/compose/tools/check-compose-ownership"
local result = Check.check {
    roots = { "roblox", "shared" },
    options = {
        naming = { hosts = { "Host", "constructors" }, forbidName = true, namedMounts = true, rootLabel = true },
        enabled = function(path, rule) return not (path == "roblox/Runtime.luau" and rule == "runtime-create") end,
    },
    exemptions = { { path = "shared/External.luau", rule = "destroy", reason = "Releases external resources" } },
}
```

## Calls and selection

- `Check.check(config) -> Result`: scans `.lua`/`.luau` files under `config.roots` (deduplicated; missing root or syntax error raises).
- `Check.evaluate(files, config) -> Result`: checks an in-memory `{ [path]: source }` map.
- `Check.scan(path, source, options) -> { Finding }`: scans one file without exemptions or baselines.

`Result` has sorted `findings` (`{ path, line, rule, message, snippet }`) and `notes` (unused exemptions, baseline reductions; non-failing). `config.include(path)` filters files (default: all files). `config.options.enabled(path, rule)` filters rules per file.

## Ownership rules

Enabled by default (disable with `options.ownership = false`). Static source checks (ignore comments/strings, check interpolated expressions; do not resolve aliases):

`instance-new` (`Instance.new`), `clone` (`Clone`), `destroy` (`Destroy`), `parent-assignment` (`Parent` write), `from-existing` (`Instance.fromExisting`), `runtime-create` (`createRuntime`), `mount` (`mount`, `mountFragment`, `app`).

## Naming and custom rules

Set `options.naming = { hosts = { "Host", "UI", "constructors" }, ... }` (all boolean flags off by default):

- `forbidName`: reject `Name` writes/fields (use constructor labels).
- `namedMounts` / `namedRender` / `namedReturns`: reject anonymous functions in `mount`, `render`, or returns.
- `rootLabel`: reject returned host constructors without a label.
- `component = { typeName, field, definitionPath }`: require props type inclusion and `Host.Kind(props[field]) { ... }`; only `definitionPath` may declare the alias.

Additional rules: `options.patterns` (`{ rule, pattern }` on comment/string-stripped source), `options.counts` (`{ path, rule, pattern, count }` exact match), `options.nestedCalls` (patterns flagging nested calls as `nested-mount`).

## Exemptions and baselines

- `config.exemptions`: `{ path, reason, rule?, snippet? }` (`config.minimumReasonLength` sets min reason length; stale entries emit notes; missing file or invalid reason fails with `configuration`).
- `config.baseline`: `{ [path]: { [rule]: allowedCount } }`; only counts above baseline fail, and reductions emit notes.
