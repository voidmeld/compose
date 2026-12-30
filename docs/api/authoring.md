# Authoring API

[API reference](../api.md)

## Authoring project trees

Build/edit-time only (never inside a mount). See [`../authoring/README.md`](../../authoring/README.md).

### `Author.set`
`set { name, idKey, roleKey?, entries } -> EntrySet` — Deterministic semantic entry set with `byId` and `byRole`.

### `Author.validate`
`validate(set, rules) -> (boolean, { Violation })` — Checks `idPattern`, `unique`, `required`, `refs` (`into` or `oneOf`; skips absent fields). Violations `{ setName, entryId, rule, detail }` return in entry then rule order.

### `Author.digest`
`digest(set) -> string` — 16-char lowercase hex content digest (order-independent, includes `name`, `idKey`, `roleKey`; change detection, not crypto).

### `Author.coverage`
`coverage(set, keys) -> Coverage` — Reports authored IDs and roles missing from a registry key list.

### `Author.bake`
Emitters: `attributePlan`, `layoutSheet`, `registryModule`, `dataModule`, `outputs` (see [`../authoring/README.md`](../../authoring/README.md)).

`outputs({ directory, files, prune? }, mode?: "write" | "check") -> { written, stale, extra, unchanged }` — Writes or checks generated files under `directory`. Rejects non-table specs (`bake/not-a-spec`) and absolute/empty/`.`/`..`/symlink paths (`bake/bad-output`). `"write"` (default) writes only changed bytes; `"check"` writes nothing and populates `stale`; `prune = true` lists/removes unlisted files and empty dirs in `extra`.

### `authoring/design-views`
`require(<compose>/authoring/design-views)` exports `designViews({ library, designs: { { source, variants? } }, emit?, extension? }) -> { [path]: string }`. Pure function emitting `<name><extension>` (default `.luau`) for each base design and its resolved variants (pass to `Author.bake.outputs`). Duplicate names raise `bake/duplicate-id`. Loads `src/design` on demand. See [design.md](../design.md#the-build-time-workflow).

### `Author.placement`
Build-time geometry and placement over `{ x, y, z }` (no engine state):

| Call | Result |
| --- | --- |
| `distance(a, b, space?)` | Distance in `xz` (default) or `xyz`. |
| `distanceToPath(point, path, space?)` | Nearest segment distance in `xz`. |
| `alongLateral(point, from, to, space?)` | Signed `(along, lateral, length)` in `xz`. |
| `nearest(point, items, positionOf)` | Nearest item and `xz` distance (ties keep first; empty -> `nil, math.huge`). |
| `ring(count, radius)` | Evenly spaced `{ x, z }` offsets from `+x`. |
| `spread(ordinal, step)` | Golden-angle `(dx, dz)` with radius `step * sqrt(ordinal - 1)` (1 = origin). |
| `pathPoint(path, along, lateral, y)` | Position along path (extends ends; normal `(-uz, ux)` in `xz`). |
| `resolve(spec)` | Positions keyed by entry ID. |
| `check(points, constraints)` | Violations in constraint order. |

`resolve { anchors?, routes?, spreadDistance?, entries }`: entry kinds are `absolute` (`x, y?, z`), `offset` (`from, dx, dy?, dz`), `route` (`route, along, lateral, y?`), `spread` (`from, ordinal`). Any order; `y`/`dy` default 0; anchors/routes/check-points require `y`; cycles and missing refs refuse.

`check(points, constraints)`: kinds are `separation` (`ids`, `minimum`, `tolerance?`), `clearance` (`subject`, `from`, `minimum`, `tolerance?`, `strict?`), `within` (`subject`, `anchor`, `radius`), `path` (`subject`, `path`, `halfWidth`). Violations: `{ index, kind, subject, other?, actual, required }`.

Spaces: `nil`/`"xz"` everywhere; `"xyz"` on `distance`, `separation`, `clearance`, `within` (refused on `path`, `distanceToPath`, `alongLateral`). Refusals use `placement/*` codes (`non-finite-number`, `negative-number`, `unknown-space`, `unsupported-space`, `short-path`, `degenerate-segment`, `bad-ring`, `bad-ordinal`, `bad-rule`, `duplicate-id`, `unknown-anchor`, `unknown-route`, `unknown-rule`, `cyclic-reference`, `bad-constraint`, `unknown-point`, `unknown-constraint`).

### `Author.projectTree`
`projectTree(plan) -> { documents, order, manifest }` — Pure Rojo project tree generator with `manifest.digest` (16-char hex).

- `Mount`: `{ at, name, path?, className?, properties?, attributes?, ignoreUnknownInstances?, siblings?, requires? }` (missing ancestors become `Folder`). Values in `properties`/`attributes`/`Identity.values`/`Variant.properties` are `RojoValue` (string, finite number, boolean, finite number array, or single-key tagged table like `{ Color3 = { 1, 0, 0 } }`).
- `Target`: `{ name, document, variant?, identity? }`.
- `Variant`: `{ name, excludeExact?, excludePrefixes?, excludeSuffixes?, excludeAt?, mounts? (supports `replace`), properties? }` (immutable base plan).
- Refusals: missing sibling closure, bare relative requires under default `requirePolicy = "alias-only"` (set `"any"` to allow), duplicate mount/target/identity locations, unknown variants, invalid values.

## Optional consumer lint

Register `checks/lint-rules/compose_boundaries.luau` in Lute `rulepaths` on presentation code (excluding bootstrap, builders, editor, simulation clocks) to flag `root`, `frame`, `tween`, `UI` and `3D` boundary violations (`Instance.new`, `runtime.create`, direct frame/tween/joint construction).

### Design shorthand
Both `src/design/ui` and `src/design/roblox-3d-library` export `contract(fields, outputs?) -> Contract`. Keys become input IDs in lexical order. Supply an `InputType` string or a `UI.Field` record (input fields except `id`). Defaults are `kind = "value"`, `required = true` and empty outputs. Validate and emit the resulting contract as usual.

```luau
local UI = require "@compose/src/design/ui"
local Design = require "@compose/src/design"
local contract = UI.contract({
    title = "string",
    enabled = { type = "boolean", kind = "readable", preview = false },
}, { { id = "activate" } })
local samples = Design.variants.matrix({
    size = { "small", "large" },
    state = { "ready", "disabled" },
}, function(choice)
    return { title = choice.size, enabled = choice.state == "ready" }
end)
```

`Design.variants.matrix(axes, build)` calls `build` once per combination to produce samples or `Design.Variant` records. Axis names sort lexically, the last varying fastest in declared choice order. Each axis needs distinct strings. No axes yields one call. Limit 500 combinations.

### Architectural parts
`src/design/patterns` exports `parts(kind, dimensions) -> { Row }`, `Structure` and `Dimensions`. See [part plans](../patterns.md#architectural-part-plans). `src/design/roblox-3d-library` reexports `parts` and adds `decorative(fields)`, a shallow copy of native `renderLayer` fields defaulting `anchored` to true and `canCollide`, `canTouch` and `canQuery` to false.

### World visibility
Require `src/roblox/spatial-billboard-pool` or `src/roblox/camera-proximity-fade` directly. Each exports `create(options)` returning `update(targets)` and `dispose()`. See [world visibility](../roblox.md#world-visibility) for callbacks.
