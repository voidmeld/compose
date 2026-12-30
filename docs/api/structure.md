# Structure API

[API reference](../api.md)

## Structure

Structural builders return directives for the array part of props tables.

### `Compose.show`
`show(condition, builder, fallback?) -> directive` — Mounts `builder` while `condition` is truthy, else `fallback`. Rebuilds only when truthiness changes. Branches may return a node, another directive, or `Compose.fragment(...)`.

### `Compose.presence`
`presence(condition, builder, options?) -> directive` — Retains a departing subtree until `options.exit(nodes)`'s returned object reports `completed` (without `exit`, same path as `show`). `builder(phase)` receives `phase.exiting` readable; returns one node or array. Re-entry during exit reclaims the same subtree (`phase.exiting` -> `false`, abandoned exit ignored). Owner disposal or a failing/invalid `exit` disposes immediately and reports errors.

### `Compose.switch`
`switch(source, branches, fallback?) -> directive` — Mounts `branches[key]` or `fallback` (missing key is empty, never an error). Branches may return nodes or directives.

### `Compose.keyed`
`keyed { from, key?, render } -> directive` — Keyed list surviving reorders (moves existing nodes instead of rebuilding). `from` is a source; `key` defaults to item identity. `render(value, index, key)` receives `value` and `index` as readables. Prefix/suffix skips minimize host moves; full input is still keyed/duplicate-checked (`O(n)`). Row factory errors unwind that row, continue remaining rows, and report all failures together (not transactional; indices match requested positions).

### `Compose.indexes`
`indexes(source, render) -> directive` — Position-keyed list (`render(value, index)` where `value` is a readable). Good for fixed slots or log tails; not for identity-preserving items.

### `Compose.OrderedCollection`
`OrderedCollection { from, key, render | recycle, mode, viewport?, layout, overscan?, measured?, follow?, status?, controls? } -> directive` — Retained list/grid in `"all"` or `"windowed"` mode (explicit, no auto-switching). Does not scroll or measure the host; publishes `status.desiredOffset` for the adapter.

- `viewport`: readable `{ offset, size, offsetRevision? }` (required in `"windowed"`).
- `render(value, placement)` or `recycle(value, placement, key)` (exactly one): `placement` is a frozen readable `{ index, row, column, offset, size, crossOffset, crossSize }`. `recycle` reuses detached rows (keeping up to one window of spares; empty window or removed keys release spares).
- `layout`: static table or reactive source of `{ kind?: "list" | "grid", columns?, itemSize, gap?, crossSize?, crossGap? }`. Equivalent tables skip geometry rebuild.
- `measured`: readable key-to-size map overriding `itemSize` estimates (incremental per changed key; grid rows take tallest item).
- Reflow: anchors first visible non-overscan key relative to viewport start, clamping to bounds (`follow = "end"` and explicit offset/`offsetRevision` changes take precedence). Pending requests accumulate until acknowledged or superseded.
- `status`: cell written only when fields change. `controls`: filled with `offsetOf(index, align, size)`, `indexOfKey(key)`, `placementOf(index)` (cached frozen table; binary-search `placementOf` for offset-to-slot).
- For arrival stagger, start a sequence in the row builder; for removal motion, retain the record while `presence` exits.

### `Compose.SpatialCollection`
`SpatialCollection { from, key, position, origin, tiers, render, cellSize?, hysteresis?, budget?, pinned?, importance?, status? } -> directive` — 2D/3D relevance-based retention (complements Roblox streaming/SLIM; does not place entities).

- `tiers`: nearest-first by ascending `radius`; beyond outermost is unretained. `render(entity, representation)` receives `{ tier, name, distance, pinned }` readable.
- `position(entity)` returns 2 or 3 coords. `hysteresis` widens exit boundaries only.
- `budget.mountsPerFrame` admits arrivals over frames (nearest/most-detailed first; requires `host.frames`, idle when drained). Departures are immediate.
- `pinned`: readable key set always retained (tier still by distance). `importance`: per-entity radius multiplier.
- `status` cell receives `{ total, retained, queried, pending, perTier, cells }`.

### `Compose.TileCollection`
`TileCollection { viewport, tileSize, read, render, overscan? } -> directive` — Owns nonempty tiles intersecting a rectangular `viewport` (`{ x, y, width, height }`, right/bottom exclusive; zero area retains nothing) on a zero-based integer grid (negative coords allowed). `tileSize` (`{ width, height }`, positive finite) and `overscan` (nonnegative integer, default 0) are construction-time. `read(use, column, row)` returns tile data (`false` valid, `nil` empty; read only, no owned resources). `render(value, placement)` builds one node with readable `value` and fixed frozen `placement { column, row, x, y, width, height }`. Cost scales with covered rectangle, not full map. Failure handling matches `keyed`. See [`../examples/tile-map.luau`](../../examples/tile-map.luau).

### `Compose.LayerStack`
`LayerStack { from, key, render, retention?, exit? } -> directive` — Keyed bottom-to-top layers. `retention` is `"all"` (default) or `"top"`. `render(value, state, key, phase)` receives `state { index, depthFromTop, top, covered }` and `phase { exiting }` readables. Optional `exit(nodes, key)` retains leaving layers until `completed` (re-entry reclaims; leaving layers have `top = false` and don't cover others; disposal/bad exit removes immediately, reporting `structure/exit-failed` or `structure/exit-not-completable`).

### `Compose.MountBudget`
`MountBudget { from, key, render, mountsPerFrame, priority?, status? } -> directive` — Admits arriving keyed items over frames (ordered by optional `priority`; removes departures immediately). Requires `host.frames` (unsubscribes when drained). `status` reports `{ total, mounted, pending }`.

### `Compose.createFocusScope`
`createFocusScope(options) -> FocusScope` — Owner-bound, host-neutral focus policy over stable enabled keys (`current`, `focus`, `clear`, `first`, `last`, `next`, `previous`, `move`, `isFocused`; pass `position` for directional moves). Adapter watches `current` to apply native focus.

### `Compose.focusNeighbor`
`focusNeighbor(from, candidates, direction) -> number?` — Pure rectangle ranking (`FocusRect = { x, y, width, height }`, finite coords, positive extents). Ahead if near edge past `from` center (and end past leading edge if no cross-axis overlap). Ranks: (1) cross-axis overlap by gap then center offset, (2) within 45 deg cone by `centerOffset + 0.028 * along`, (3) rest by `centerOffset / max(along, 1)^0.15`; ties break by smaller center offset then array index. Raises `focus-neighbor/unknown-direction`.

### `Compose.createPool`
`createPool(options) -> Pool` — Owner-bound opt-in resource pool (`maxRetained` required finite). `acquire()` -> `{ value, release }` (`release` is idempotent, calls `reset`, caps at `maxRetained`). Owner disposal destroys all idle and checked-out resources once. See [`../examples/composition-primitives.luau`](../../examples/composition-primitives.luau).

### `Compose.createKeyedCache`
`createKeyedCache(options) -> Cache` — Owner-bound LRU cache (`maxRetained` required finite). Methods: `get(key)` (builds on miss, marks MRU), `peek(key)`, `evict(key)`, `size()`, `keys()` (LRU first), optional `touch(key, value)` hook. Owner disposal destroys all entries LRU-first. Values are not leases (later inserts may evict active references).

### `Compose.geometry`
Pure rectangle math (`frame = { left, top, right, bottom, width, height }`; inputs need `left, top, right, bottom`):

| Call | Behavior |
| --- | --- |
| `safeArea(viewport, insets?, margin?) -> frame` | Viewport minus insets and margin (clamps to 0 extent). |
| `fit(available, desired, options?) -> frame` | Applies `max`, `min`, room clamp, and `anchor` in `[0, 1]` (default centered). |
| `overlaps(a, b) -> boolean` | True for shared area (touching edges are false). |
| `contains(outer, inner) -> boolean` | True when `inner` is inside `outer` (edges included). |
| `firstClear(candidates, options?) -> (rect?, index?)` | First candidate inside `within` and clear of `reserved` (preserves extra fields). |

Errors: `geometry/invalid-number`, `geometry/invalid-rect`, `geometry/invalid-size`, `geometry/invalid-insets`, `geometry/invalid-limits`, `geometry/invalid-anchor`, `geometry/invalid-candidates`.

### `Compose.fragment`
`fragment(builder) -> directive` — Places multiple sibling nodes/directives without a wrapper container.

### `Compose.portal`
`portal(target, builder) -> directive` — Mounts nodes into `target` while leaving the source slot empty and keeping source lifetime (`target` survives disposal).

### `Compose.boundary`
`boundary(builder, fallback) -> directive` — Catches subtree build/watch/formula errors and renders `fallback(failure, retry)`. Does not catch fallback errors. See [ownership.md](../ownership.md#failure-unwinds-completely).
