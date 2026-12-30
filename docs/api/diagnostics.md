# Diagnostics API

[API reference](../api.md)

## Diagnostics

### `Compose.formatDiagnostic`
`formatDiagnostic(code, summary, fields?) -> string` — Formats a diagnostic string without raising.

### `Compose.parseDiagnostic`
`parseDiagnostic(message) -> { code, summary, fields }?` — Pure inverse of `formatDiagnostic` (tolerates `error`/`pcall` location prefixes; returns `nil` for non-Compose strings).

### `Compose.setWorkCounters`
`setWorkCounters(enabled) -> ()` — Enables/disables reactive work counters (off by default; one boolean check when off).

### `Compose.readWorkCounters`
`readWorkCounters() -> WorkCounters` — Snapshot of cell writes, suppressed writes, notifications, formula recomputes/suppressed, watch runs/schedules/coalesced, drains and continuation passes.

### `Compose.resetWorkCounters`
`resetWorkCounters() -> ()` — Zeroes all work counters.

### `Compose.setYieldChecking`
`setYieldChecking(enabled) -> ()` — Runs user callbacks on fresh coroutines to pinpoint yields in reactive code (dev/test only).

### `Compose.profile`
`profile.start(now, options?)`, `stop() -> ProfileReport`, `label(node, name)`, `active() -> boolean`, `format(report, limit?) -> string`, `data(report) -> ProfileData`.

Aggregate reactive work profiler (off by default; zero fields added to nodes; records no application values). Start before building to capture labels (earlier nodes show synthetic IDs like `cell#12`). `options`: `maxNodes` (4096), `maxDrains` (256). `stop` returns report and drops state. Recorder errors mark report incomplete without impacting the app.

### `Compose.inspect`
`inspect.start(options?)`, `stop()`, `active() -> boolean`, `label(owner, name)`, `snapshot() -> InspectReport`, `owner(owner) -> InspectOwner?`, `owned(owner) -> { ownedNodes, borrowedNodes }?`, `node(node) -> InspectNode`, `format(report) -> string`, `data(report) -> InspectData`.

Reports custody, owners and retained resources (`inspect.node(n).because` explains custody). Weak-keyed; off by default; `options`: `maxOwners` (4096), `maxNodes` (16384). Owners built before `start` report totals without breakdown. Do not assert per-test deltas on process-wide `report.trackedNodes` (GC-dependent); use `inspect.owned(owner)` for exact immediate counts.

### `Compose.outstandingMounts`
`outstandingMounts() -> number` — Count of undisposed top-level mounts (assert 0 for leak checks).
