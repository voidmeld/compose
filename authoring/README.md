# Build-time authoring

`authoring` checks content tables and generates source modules, layout sheets and Rojo project trees at build time, outside the application runtime. Run scripts with `lute run yourscript.luau`.

```luau
local Author = require "./path/to/authoring"
local props = Author.set { name = "props", idKey = "id", entries = { { id = "lamp", model = "wall-lamp" } } }
local ok, violations = Author.validate(props, { idPattern = "^%l[%l%d%-]*$", unique = true, required = { "model" } })
assert(ok, tostring(#violations) .. " content violations")
```

## Choose an operation

| Task | Contract |
| --- | --- |
| Group entries and query IDs or roles | [Author.set](../docs/api/authoring.md#authorset) |
| Check required fields, IDs and references | [Author.validate](../docs/api/authoring.md#authorvalidate) |
| Detect changed content | [Author.digest](../docs/api/authoring.md#authordigest) |
| Find missing handlers | [Author.coverage](../docs/api/authoring.md#authorcoverage) |
| Resolve anchors, offsets, routes, spread; check geometry | [Author.placement](../docs/api/authoring.md#authorplacement) |
| Generate Rojo project trees | [Author.projectTree](../docs/api/authoring.md#authorprojecttree) |
| Render a plan for inspection | [Layout sheets](#layout-sheets) |
| Generate runtime data or attribute application | [Registry modules](#the-generated-registry-module), [data modules](#the-generated-data-module) |
| Write generated files or check freshness | [Author.bake.outputs](../docs/api/authoring.md#authorbake) |
| Generate view modules from designs | [Design views](../docs/api/authoring.md#authoringdesign-views) |

## Compile a layout

1. Resolve placement rules with `Author.placement.resolve`.
2. Check positions with `Author.placement.check`.
3. Emit data for the application.

See the [placement API](../docs/api/authoring.md#authorplacement). Keep one source plan and regenerate outputs rather than editing generated files.

## Attribute plans

`Author.bake.attributePlan(entry, mapping)` returns `{ { key, value } }` in mapping order, skipping absent optional rows (`{ field = "size", attribute = "Size", optional = true }`) and rejecting absent required fields. Reuse the mapping with `registryModule`.

## Layout sheets

`Author.bake.layoutSheet(spec)` emits an inspection SVG from a 2D view of a plan without replacing the source plan. The spec requires `name`, `coordinateSpace`, `unit`, positive `bounds`, positive `scale` and an `Author.set` of `rect`, `point` or `polyline` entries.

```luau
local sheet = Author.bake.layoutSheet {
    name = "Site plan", coordinateSpace = "world-xz", unit = "m",
    bounds = { x = -20, y = -10, width = 40, height = 20 }, scale = 4,
    set = Author.set {
        name = "site", idKey = "id",
        entries = {
            { id = "building", kind = "rect", x = -8, y = -4, width = 16, height = 8, rotationDegrees = 15 },
            { id = "entrance", kind = "point", x = -14, y = 0, label = "Entrance" },
            { id = "path", kind = "polyline", points = { { x = -14, y = 0 }, { x = 0, y = 0 } } },
        },
    },
}
```

`transform` is `{ scale, offsetX, offsetY, width, height }` (`sheetX = x * scale + offsetX`, `sheetY = y * scale + offsetY`). Fixed header/margin/legend sizes keep geometry stable when labels change. Entries render in semantic-ID order with transparent footprints, followed by numbered marks and legend rows. Rejects duplicate IDs, mixed coordinate spaces, unknown kinds, non-finite geometry, nonpositive extents and polylines with fewer than two points; does not resolve layouts or create runtime registries.

## Build-time boundary

Authoring emits plans and source files only; core does not depend on it, and `Author` imports/exports nothing from `src` (`authoring/design-views` loads `src/design` only when generating views). Generated directives touch only `mountPoint.parent`. `tools/compose-check.luau` reports runtime authoring imports (`CMP032`) and edited registries (`CMP033`); see [docs/api.md](../docs/api.md).

## The generated registry module

`Author.bake.registryModule` emits dependency-free `--!strict` Luau with a digest header, `PLAN` keyed by ID, `planFor(id)` (rejects unknown IDs), and `apply(id, setAttribute)` (a Compose directive applying the plan to `mountPoint.parent`, e.g. `host.render.setAttribute`). For hand-written attributes, use [Attributes](../docs/api/composition.md#attributes).

## The generated data module

`Author.bake.dataModule { name, idKey, entries }` emits dependency-free `--!strict` Luau returning records keyed by ID with sorted keys (strings, finite numbers, booleans or nested tables). No commentary or digest header—compare bytes with a fresh bake to detect drift. Rejects invalid values, duplicates and missing IDs before writing.

## Verification

Tests cover sets, coverage, validation, digests, registry/data modules, placement and project trees. Follow [AGENTS.md](../AGENTS.md) for integration checks.
