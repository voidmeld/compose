# API reference

Public signatures, return values, options and failure behavior. `tools/check-public-surface.luau` checks that every public export has an entry here.

| Task | Reference |
| --- | --- |
| State & lifetimes | [Reactive state](#reactive-state), [Ownership](#ownership) |
| Nodes & structure | [Composition](#composition), [Structure](#structure) |
| Context & animation | [Context](#context), [animation.md](animation.md) |
| Diagnostics & tests | [Diagnostics](#diagnostics), [`test-scene`](#test-scene) |
| Roblox & authoring | [`src/roblox`](#srcroblox), [Authoring](#authoring-project-trees) |
| Design & editor | [Design](#design), [design.md](design.md), [Design editor](#design-editor) |

Examples assume `Compose = require "@compose/src/core"`, `TestScene = require "@compose/test-scene"`, `test = TestScene.create()`, `runtime = Compose.createRuntime(test.adapter)`, `Host = runtime.constructors`. Run owner-bound fragments inside a component or `Compose.withRootOwner`. Complete setups live in [`../examples/README.md`](../examples/README.md); contracts live in [`../tests`](../tests).

## Reactive state

See [reactive.md](reactive.md). Reactive bodies receive `use` (tracked read); outside a body, use `:peek()` (untracked).

### A value, or a source of one

- `Compose.Value<T>`: cell or formula. Read with `:peek()`; write a cell with `:set(v)` or `:update(fn)` (formulas refuse writes).
- `Compose.ReadOnlyValue<T>`: read-only side, accepting both cells and formulas.
- `Compose.Input<T>`: plain `T`, `ReadOnlyValue<T>`, or `(use: Use) -> T`.
- `Compose.Source<T>`: `ReadOnlyValue<T>` or `(use: Use) -> T` (no plain `T`).

### Type checking

See [`../CONTRIBUTING.md#rules`](../CONTRIBUTING.md#rules). Dynamic host properties and decoded input stay `unknown` until validated. Annotate `use: Compose.Use` when passing a body where a `Source`/`Value` union is expected, use `lazyCell` to defer initializers, and annotate table literals (e.g. empty `initial` or `OrderedCollectionLayout`) when inference cannot resolve a union.

### `Compose.cell`

`cell(initial, equals?) -> Cell` — Writable reactive value. Stores a function argument without calling it. `equals` defaults to `==`; equal writes are suppressed without marking downstream or running watches.

### `Compose.lazyCell`

`lazyCell(initialize, equals?) -> Cell` — Calls `initialize` on first read or write and caches the result. `:update` reads the initialized value first. Same yield checks, comparison, ownership and write rules as `cell`.

### `Compose.sharedCell`

`sharedCell(initial, equals?) -> Cell` — Module-scope cell for deliberate process-wide state or exported reactive APIs. Needs no owner; disposal is not expected. Identical runtime behavior to `cell`; declares intent for consumer lint.

### `Compose.formula`

`formula(body, equals?) -> Formula` — Cached derived value; `body(use)` runs on first read and recomputes only when dependencies change. Equal results (`equals`, default `==`) suppress downstream notifications before scheduling consumers. Body errors stay with the reader.

- Created under an active owner: releases upstream dependencies on teardown or failed-build unwind.
- Reading an existing formula from another owner borrows it without transferring ownership.
- Outside an owner: manage via `formula:dispose()` (also valid on owned formulas, detaching cleanup immediately).
- Disposal is idempotent, clears dependencies/body/comparator/cache, runs no callbacks, and makes later `:peek()`/`use()` raise `reactive/disposed-formula`.

### `Compose.selector`

`selector(source: ReadOnlyValue<K>) -> (key: K) -> ReadOnlyValue<boolean>` — Owner-bound keyed projection comparing by table-key identity (`rawequal`, no metamethods). Same key returns the same readable; keys may be any table key or `nil`. Subscribes once to `source` and invalidates only old/new keys before watches drain. Requires an active owner; teardown releases the subscription (source stays borrowed), and later reads/requests raise `reactive/disposed-selector`. Source errors propagate and recover on subsequent source change.

### `Compose.map`

`map(source: ReadOnlyValue<T>, transform: (T) -> R) -> (use: Use) -> R` — Single-source transform body. Bound directly to a property on a new node, it uses the direct-binding path (writes `transform(value)` without dependency tracking or a watch run). `transform` must read no other reactive state.

`lute run tools/compile-map.luau --binding Compose build/client/*.luau` (`--check` for dry-run) rewrites single-return function expressions that call `use` once on an immutable local into `map` calls on build output.

### `Compose.watch`

`watch(body, label?) -> dispose` — Runs `body(use)` synchronously now and on dependency changes. Requires an active owner (otherwise use `Compose.owner.watch(owner, body, label?)` or `runtime:watch(body, label?)`). Returned disposer stops it early; owner disposal also stops it. Resources created inside follow [per-run cleanup](#composecleanup). `label` names the watch during [`Compose.profile`](#composeprofile) (not retained when off).

To react to changes only, gate the synchronous first run with a boolean flag; writes later in the same batch trigger a re-run when the batch settles.

### `Compose.accumulator`

`accumulator { from, reduce, initial?, equals? } -> Readable` — Subscribes to `from` under the active owner, calling `reduce(previous, event)` immediately with `from`'s initial value and on each change (previous state read is untracked). Two writes to `from` in one batch yield one change. Equal results (`equals`, default `==`) suppress downstream updates. If `reduce` raises, the event is dropped, previous state/subscription stay, and the error reports as a watch failure.

### `Compose.reactor`

`reactor.create() -> Reactor`, `reactor.batch(r, body)`, `reactor.settle(r)`, `reactor.pending(r) -> number` — Isolated scheduling domain with its own queue, batch depth and drain. Pass to `Compose.createOwner(reactor)`. Writes outside a batch settle every reached domain before returning; `batch` nests; `settle` is a no-op inside a batch. Needs no host (use directly for server stores, simulations or tests).

### `Compose.sample`

`sample(source) -> value` — Untracked read of a cell, formula or body (prefer `x:peek()` for one value). Raises `reactive/not-a-source` for non-sources and `reactive/not-a-node` (naming `Compose.sample`) if a body reads a non-reactive value.

### `Compose.isValue`

`isValue(value) -> boolean` — True for registered cells, formulas and selector projections; false for ordinary tables.

## Ownership

### `Compose.createOwner`

`createOwner(reactor?) -> Owner` — Creates a root owner (plain record with `parent` and `reactor`) that the caller must dispose via `Compose.owner.dispose`. Inside a tree, prefer `Compose.owner.createChild(owner)`. In entry points, prefer [`Compose.withRootOwner`](#composewithrootowner) or [`Compose.createRootOwner`](#composecreaterootowner). See [ownership.md](ownership.md).

### `Compose.owner`

Operations taking `owner` as first argument:

| Function | Behavior |
| --- | --- |
| `own(owner, dispose, afterDispose?) -> Dispose` | Registers cleanup; returned function detaches and runs early. |
| `adopt(owner, dispose)` | Registers cleanup released only by the owner. |
| `watch(owner, body, label?, afterDispose?) -> Dispose` | Runs an owner-held watch. |
| `watchStatic(owner, readable, body, afterDispose?) -> Dispose` | Runs `body` with each value of one readable. |
| `watchTerminal(owner, body, afterDispose?) -> Dispose` | Runs a watch that creates no child owners. |
| `createChild(owner) -> Owner` | Creates a child owner released with `owner`. |
| `dispose(owner)` | Releases registrations newest-first, exactly once. |
| `isDisposed(owner) -> boolean` | True if released. |
| `size(owner) -> number` | Count of live registrations. |
| `checkpoint(owner) -> token` | Marks current registration watermark. |
| `rollbackTo(owner, token)` | Releases registrations after `token`, newest-first. |
| `guardWith(owner, boundary)` | Routes later watch failures to `boundary.report`. |

### `Compose.withOwner`

`withOwner(owner, body) -> ...` — Activates `owner` for `body`, restoring on return or raise. Activations are per-thread; yielding bodies keep their owner on resume. Unbound threads inherit only an unambiguous owner from a resumer; competing resumer owners raise `owner/no-active-owner` (resolve with `bindOwner` or `withOwner`). See [ownership.md](ownership.md#which-owner-is-active-exactly).

### `Compose.bindOwner`

`bindOwner(body) -> closure` — Captures the active owner and activates it whenever the closure runs (for host callbacks, events, deferred work). Raises `owner/no-active-owner` if none active, `owner/bind-body-not-a-function` if `body` is not a function. Forwards args/returns/raises. Does not extend lifetime: on a disposed owner, late registrations dispose immediately.

### `Compose.withRootOwner`

`withRootOwner(body, reactor?) -> ...` — Creates and activates a root owner, calls `body(owner)`, and disposes newest-first on return or raise (reporting both errors if a disposer raises, body error first). Pass `runtime.reactor` to share batching; omit for a dedicated reactor.

### `Compose.createRootOwner`

`createRootOwner(body, reactor?) -> { owner, dispose }` — Creates a root owner that stays open after `body(owner)` returns; unwinds newest-first if `body` raises. Use `owner` with `withOwner` for later work, and call `dispose()` on shutdown. See `examples/root-scope.luau`.

### `Compose.currentOwner`

`currentOwner() -> Owner?` — Returns the active owner or `nil`. Prefer [`Compose.bindOwner`](#composebindowner) over capturing this for callbacks.

### `Compose.cleanup`

`cleanup(value) -> dispose` — Registers a function or `{ destroy | dispose }` table with the active owner (raises if none). Inside a watch body, the active owner is that run, releasing before the next run and on watch end. For Roblox types, use [`ComposeRoblox.cleanup`](#composerobloxcleanup).

### Owner scheduler

`runtime.scheduler(owner?) -> Scheduler` — Delayed work bound to `owner` (default active owner; raises `owner/no-active-owner` if none). Shares the runtime frame clock; holds no listener when idle.

| Call | Behavior |
| --- | --- |
| `after(seconds, body) -> cancel` | Runs once after `seconds`; `cancel()` returns true if pending. |
| `replace(key, seconds, body) -> cancel` | Cancels pending task for `key`, then schedules. |
| `cancel(key) -> boolean` | Cancels pending task for `key`. |
| `clear()` | Cancels all pending tasks; keeps scheduler. |
| `pending() -> number` | Count of pending tasks. |
| `dispose()` | Cancels all and ends scheduler (also on owner disposal). |

- `seconds` must be finite and `>= 0` (0 runs next frame); `key` is non-nil, non-NaN. Invalid args raise `scheduler/invalid-delay`, `scheduler/invalid-body`, `scheduler/invalid-key`.
- Due tasks run in due-time then scheduling order, retired before execution so bodies can reschedule (for a later frame).
- Bodies run with the scheduler's owner active. Failing bodies do not stop siblings; failures raise after all due tasks run. Scheduling on a disposed scheduler returns a no-op cancel.

### Ramp

`runtime.ramp(initial, options?) -> { value, retarget }` — Owner-bound tween with changeable target and duration. `value` is a readable starting at `initial`. `retarget(target, seconds)` eases from current value along `options.ease` (default linear). `seconds <= 0` snaps immediately with no frame listener; non-finite `seconds` raises `ramp/invalid-seconds`.

### `Compose.createSlot`

`createSlot(owner?) -> Slot` — Holds one keyed attachment and swaps atomically (default active owner; raises `slot/no-active-owner`).

- `bind(key, attach) -> boolean`: runs `attach(owner, release)` under a fresh child owner; on success, swaps in and disposes the previous attachment. Returns `false` if `key` is already current or slot is disposed. On raise, unwinds partial resources, keeps previous attachment and re-raises.
- `release(key) -> boolean`: disposes if `key` is current (no-op while still attaching).
- `current() -> unknown`, `dispose()`.
- Keys cannot be `nil` or `NaN`. Invalid args raise `slot/invalid-key`, `slot/invalid-attach`, `slot/invalid-owner`.

### `Compose.custodyOf`

`custodyOf(node) -> "owned" | "adopted" | "borrowed"` — Reports whether Compose destroys `node`. Unseen nodes are `"borrowed"` and never destroyed.

## Composition

### `Compose.createRuntime`

`createRuntime(host) -> Runtime` — Validates `host` once and binds Compose to it. Methods: `runtime:batch(body)`, `runtime:settle()`, `runtime:pending()`, `runtime:watch(body, label?)`, `runtime:dispose()`. See [reactors](reactive.md#reactors) and [ownership](ownership.md#entry-points-and-what-happens-with-no-active-owner).

| Member | Behavior |
| --- | --- |
| `host` | Bound host adapter. |
| `constructors` | Lazily cached host constructors (`Host.Frame { props }`, `Host.Frame "Name" { props }`, `Host.Frame({ props }, "Name")`). |
| `create(kind)` | Constructor for a dynamic host kind. |
| `decorate(node, props)` | Applies props to an existing node without changing custody. |
| `connect(node, event, handler)` | Owner-bound event subscription on an existing node; returns idempotent unsubscribe. |
| `mount(component, target)` | Mounts one-node component into `target`. Returns `(dispose, node)`. |
| `mountFragment(fragment, target)` | Mounts sibling nodes/directives (`nil` entries skipped). Returns `(dispose, staticRoots)`. |
| `adopt(node)` | Takes destruction custody of `node`, preserving its type. |
| `borrow(node)` | Transfers destruction custody to external caller; bindings keep their owners. See [roblox.md](roblox.md#create-an-externally-owned-instance). |
| `motion(codec)` | Typed `spring`, `tween`, `ramp` and `running` for `codec`. See [`runtime.motion`](#runtimemotion). |
| `spring(source, options?)` | Numeric spring following `source`. Accepts `reducedMotion`. |
| `tween(source, options?)` | Numeric tween following `source` (`seconds` is number or source, sampled per retarget). Accepts `reducedMotion`. |
| `timeline(options?)` | Owned clock readable by many properties. |
| `ramp(initial, options?)` | Dynamic-duration tween. See [Ramp](#ramp). |
| `scheduler(owner?)` | Delayed work. See [Owner scheduler](#owner-scheduler). |
| `observe(node, property, options?)` | Shared owned readable of a host property. |
| `settled(options)` | Reports when a sampled snapshot stays equal for consecutive frames. |
| `clock(options?)` | Elapsed or remaining seconds while observed. |
| `onFrame(listener, options?)` | Per-frame callback. See [Frame bindings](#frame-bindings). |
| `sequence(options)` | Choreography of waits, callbacks, tweens, timelines and parallel groups. Accepts `reducedMotion`. |
| `running(value)` | Boolean activity readable for a spring, tween or ramp (same readable on repeated calls, no owner needed; raises `animation/not-animated` otherwise). |

Props: string keys are properties, functions bind reactively, array part is children (`Compose.event` and `Compose.static` disambiguate functions). Active frame work shares one native subscription; idle work keeps none.

`decorate` rules: each mentioned property replaces its prior binding after the first successful write (on failure, the prior binding stays), while unmentioned props and events stay active. Attributes replace independently by name; on borrowed nodes, only the current binding clears on disposal. Multi-prop apply is not transactional.

Mount targets keep their existing custody ([ownership.md](ownership.md#a-mount-target-keeps-the-custody-it-has)); non-table/non-userdata targets raise `mount/target-not-a-node`.

#### Property readables

`runtime.observe(node, property, options?) -> ReadOnlyValue<unknown>` — Requires active owner and `host.observation`. Reads initial value synchronously (may be `nil`); deduplicates by `(node, property, options)` with reference counting; node stays borrowed; unchanged values do not fire.

- Default: synchronous host notification, no frame listener/polling.
- `styled = true`: uses `readStyledProperty`/`observeStyledProperty` (both required; separate cache identity). On Roblox, reads `GetStyled` and shares one `StyledPropertiesChanged` per node plus per-property `GetPropertyChangedSignal`.
- `frame = true`: defers to shared runtime frame clock (`host.frames` required), sampling once after acquisition and publishing all pending reads in one batch.
- `poll = true` (requires `frame = true`): samples every frame after acquisition/notification until unchanged for 3 frames. Holds no frame listener when idle.

On Roblox, construction-time layout values may precede layout (client uses `PreRender`, server `Heartbeat`); gate visibility with `settled` when needed. Use `Compose.geometry` on these readables.

#### Settled snapshots

`runtime.settled { sample, frames?, equals?, restart?, ready?, timeout? } -> ReadOnlyValue<boolean>` — Requires active owner and host frames. Starts `false`; samples untracked once per frame until `frames` (default 2, positive integer) consecutive snapshots match (`equals`, default `==`). `ready()` returning `false` resets count and timeout. Optional finite nonnegative `timeout` settles after that many ready seconds even if changing. Optional reactive `restart` source resets on value change (`==`). Removes frame listener on settlement or disposal.

#### Clocks

`runtime.clock { duration?, deadline?, start?, interval?, step? } -> ReadOnlyValue<number>` — Requires active owner and host frames. Pass at most one of `duration` (countdown active seconds), `deadline` (countdown to `host.frames.now()`), or `start` (elapsed since absolute time, clamped >= 0). Default counts elapsed active seconds from 0. Countdowns clamp at 0 and release their listener. `interval` (finite >= 0, default 0) sets minimum publish interval. `step` (finite > 0, exclusive with `interval`) publishes when `math.floor(value / step)` changes; terminal 0 always publishes. Lazy: subscribes only while graph-observed (`:peek()` does not resume); elapsed/duration pause while unobserved, start/deadline catch up. Owner disposal freezes last value and releases listener.

#### Frame bindings

`runtime.onFrame(listener: (delta: number) -> (), options?: { phase?: string, priority?: number }) -> Dispose` — Requires active owner (`owner/no-active-owner`) and host frames (`frames/no-frames`). Calls `listener(delta)` each frame in a reactor batch with no active owner until owner ends or idempotent disposer runs. Without `phase`, runs on shared frame clock in subscription order. With `phase`, subscribes to named host phase ordered by `priority` (requires `frames.onPhase`, else `frames/no-phases`). Validation errors: `frames/priority-without-phase`, `frames/not-a-listener`, `frames/bad-options`. See [animation.md](animation.md) for Roblox phases.

#### Sequences

`runtime.sequence { steps, reducedMotion?, autoplay? } -> Sequence` — Requires active owner and host frames. Returns `{ running, completed, play, cancel, finish }` (`autoplay` defaults to `true`; `play` restarts). Steps accept `wait`, `run`, `onComplete`, `tween = { seconds, ease? }`, `timeline`, `sample(progress)`, `steps` (sequential) or `parallel` (waits for longest child). Finite durations; zero-length steps run synchronously. Large frames deliver crossed events by due time then declaration order. Callbacks run under sequence owner; callback errors cancel playback before raising. `finish` advances to end; `cancel` stops and clears completion; owner disposal cancels. Reduced motion finishes remaining steps immediately. No frame listener when idle.

### `Compose.version`

`version: string` — Package version (matches `pkg.luau` and `src/core/version.luau`). Two copies are identical iff `==`; cells/owners do not cross copies.

### `Compose.labelOf`

`labelOf(node) -> string?` — Returns the Compose label (`Part "Ground" {}`) or `nil`. Used in diagnostics, profiler and `inspect.node`. Not a key (duplicates allowed, no ordering effect).

### `Compose.event`

`event(name) -> key` — Marks a props key as an event subscription (unambiguous on every host).

### `Compose.property`

`property(name) -> key` — Marks a props key as a property write, overriding host event classification.

### `Compose.group`

`group(names) -> key` — Binds multiple properties from one body returning values in order, writing only changed values (one watch/queue entry). Group properties that change together; measure with [benchmarks.md](benchmarks.md). Writes nothing if body raises; borrowed nodes clear declared unreplaced names on disposal; replacing all members releases the watch. Errors: `props/group-names-an-event`, `props/group-arity`.

### Attributes

`Attributes = { [name]: value | source | (use) -> value }` — The only reserved bare string key (use `[Compose.property "Attributes"]` for a property of that name). Writes via `host.render.setAttribute` using normal reactive/static rules, with three differences: `nil` clears, writes deduplicate, and all names validate before any write (sorted order). Errors: `props/attribute-name`, `props/attribute-value`, `props/child-under-attribute`, `props/attributes-not-a-table`, `host/no-attributes`.

### `Compose.static`

`static(value) -> wrapped` — Writes a literal value (e.g. a function) to a property without calling it as a reactive body.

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

`TileCollection { viewport, tileSize, read, render, overscan? } -> directive` — Owns nonempty tiles intersecting a rectangular `viewport` (`{ x, y, width, height }`, right/bottom exclusive; zero area retains nothing) on a zero-based integer grid (negative coords allowed). `tileSize` (`{ width, height }`, positive finite) and `overscan` (nonnegative integer, default 0) are construction-time. `read(use, column, row)` returns tile data (`false` valid, `nil` empty; read only, no owned resources). `render(value, placement)` builds one node with readable `value` and fixed frozen `placement { column, row, x, y, width, height }`. Cost scales with covered rectangle, not full map. Failure handling matches `keyed`. See [`../examples/tile-map.luau`](../examples/tile-map.luau).

### `Compose.LayerStack`

`LayerStack { from, key, render, retention?, exit? } -> directive` — Keyed bottom-to-top layers. `retention` is `"all"` (default) or `"top"`. `render(value, state, key, phase)` receives `state { index, depthFromTop, top, covered }` and `phase { exiting }` readables. Optional `exit(nodes, key)` retains leaving layers until `completed` (re-entry reclaims; leaving layers have `top = false` and don't cover others; disposal/bad exit removes immediately, reporting `structure/exit-failed` or `structure/exit-not-completable`).

### `Compose.MountBudget`

`MountBudget { from, key, render, mountsPerFrame, priority?, status? } -> directive` — Admits arriving keyed items over frames (ordered by optional `priority`; removes departures immediately). Requires `host.frames` (unsubscribes when drained). `status` reports `{ total, mounted, pending }`.

### `Compose.createFocusScope`

`createFocusScope(options) -> FocusScope` — Owner-bound, host-neutral focus policy over stable enabled keys (`current`, `focus`, `clear`, `first`, `last`, `next`, `previous`, `move`, `isFocused`; pass `position` for directional moves). Adapter watches `current` to apply native focus.

### `Compose.focusNeighbor`

`focusNeighbor(from, candidates, direction) -> number?` — Pure rectangle ranking (`FocusRect = { x, y, width, height }`, finite coords, positive extents). Ahead if near edge past `from` center (and end past leading edge if no cross-axis overlap). Ranks: (1) cross-axis overlap by gap then center offset, (2) within 45 deg cone by `centerOffset + 0.028 * along`, (3) rest by `centerOffset / max(along, 1)^0.15`; ties break by smaller center offset then array index. Raises `focus-neighbor/unknown-direction`.

### `Compose.createPool`

`createPool(options) -> Pool` — Owner-bound opt-in resource pool (`maxRetained` required finite). `acquire()` -> `{ value, release }` (`release` is idempotent, calls `reset`, caps at `maxRetained`). Owner disposal destroys all idle and checked-out resources once. See [`../examples/composition-primitives.luau`](../examples/composition-primitives.luau).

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

`boundary(builder, fallback) -> directive` — Catches subtree build/watch/formula errors and renders `fallback(failure, retry)`. Does not catch fallback errors. See [ownership.md](ownership.md#failure-unwinds-completely).

## Context

### `Compose.createContext`

`createContext<T>(default: T) -> Context<T>` — Returns `{ provide(value, body) -> R, read() -> T }`. `provide` runs `body` under a new child owner; descendants (including watches, slots, collections, mounts) inherit the value without affecting siblings. `read` walks from `currentOwner()` to nearest provider or `default` (returns `default` if no active owner or disposed; allocates nothing; does not unwrap readables). On `body` raise, disposes provider owner and re-raises. Works without active owner (caller disposes created resources).

### `Compose.createSharedResource`

`createSharedResource(factory) -> acquire` — Reference-counted shared resource. `factory()` runs under the resource's own owner and returns `(value, dispose)`. Each `acquire()` registers release with the active owner; last release disposes (and nested shared resources dispose innermost-last). Failed factory unwinds and caches nothing. `acquire.detached() -> (value, release)` allows unowned manual lifetime (idempotent release).

### `Compose.easing`

Frozen table: `linear`, plus `in`, `out`, `inOut` of `Quad`, `Cubic`, `Quart`, `Quint`, `Sine`, `Expo`, `Circ`, `Back`, `Elastic`, `Bounce`. Takes progress in `[0, 1]` (`Back`/`Elastic` may overshoot).

### `Compose.cubicBezier`

`cubicBezier(x1, y1, x2, y2) -> Easing` — Cubic Bezier easing from `(0,0)` to `(1,1)` (finite coords, `x1, x2` in `[0, 1]`, `y` may overshoot; out-of-range progress clamps to endpoints).

### Reduced motion

`spring`, `tween`, `ramp` and `sequence` accept `reducedMotion` (a reactive source of boolean; invalid raises `animation/bad-reduced-motion`). When true, values snap to target on retarget with no frame listener; turning true mid-flight snaps and settles velocity; turning false starts from rest. `host.reducedMotion` sets the runtime default (validated by `createRuntime`); per-animation `reducedMotion` overrides it. On Roblox, see [`ComposeRoblox.reducedMotion`](#composerobloxreducedmotion) and [`ComposeRoblox.createRuntime`](#composerobloxcreateruntime).

#### `runtime.motion`

`runtime.motion(codec: Compose.Codec<T>) -> Motion<T>` — Typed `spring`, `tween`, `ramp` and `running` for `codec` (direct runtime methods use `Compose.numberCodec`). A codec has positive integer `arity`, `encode(value, out)`, `decode(components)` and optional `normalise(components)`. Creates no owned work on selection.

### `Compose.numberCodec`

`numberCodec: Compose.Codec<number>` — Default numeric codec for runtime motion.

### `ComposeRoblox.codecs`

`codecs(source?: CodecSource) -> Codecs` — Optional typed codecs for `Vector2`, `Vector3`, `Color3`, `UDim`, `UDim2`, `CFrame` using `source` (engine or `{ datatypes, readCFrame? }`, default ambient Roblox).

### `Compose.createSpringState`

`createSpringState(position, arity) -> State` — Pure spring state at rest at `position`.

### `Compose.stepSpring`

`stepSpring(state, target, delta, period, damping) -> simulatedSeconds` — Advances `state` in place at fixed 120 Hz internal steps; clamps huge deltas.

### `Compose.springAtRest`

`springAtRest(state, target, reference, tolerance) -> boolean` — True when settled within relative `tolerance` of initial travel.

### `Compose.springCoefficients`

`springCoefficients(period, damping) -> (stiffness, drag)` — Returns underlying spring coefficients.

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

## `test-scene`

### `TestScene.create`

`create() -> TestScene` — Isolated deterministic host with frozen empty-table nodes. Members: `adapter`, `root`, `makeNode`, `kindOf`, `propertyOf`, `attributeOf`, `nameOf`, `childrenOf`, `parentOf`, `isAlive`, `handlerCount`, `declareEvent`, `dispatch`, `poke`, `step`, `stepPhase`, `now`, `failNext`, `clearFailures`, `counts`, `resetCounts`, `liveNodes`, `liveSubscriptions`, `leaked`, `serialize`.

`step(delta)` advances clock and shared frame listeners; `stepPhase(phase, delta)` runs one phase in priority then subscription order without advancing clock. Attributes accept `string`, `number`, `boolean`, `nil`; `failNext("setAttribute")` makes the next call return a refusal instead of raising.

### `RobloxEmulator.create`

`create(environment, engine) -> Emulator` — Bridges a [Verify](https://github.com/voidmeld/verify/blob/main/docs/api.md) Roblox environment to the real `src/roblox` adapter (`test-scene/roblox`). Pass `environment` and `Verify.environmentEngine(environment)`. Members: `engine`, `adapter`, `render` (logging/fault-injecting wrapper; no `moveChild`), `environment`, `root`, `createInstance(className, props)`, `log`, `clearLog`, `failNext(op, times?)` (`setAttribute` refuses rather than raising), `clearFailures`. See [`../examples/roblox-emulator.luau`](../examples/roblox-emulator.luau) and [simulation limits](roblox.md#what-the-simulation-cannot-check).

## `src/roblox`

### `ComposeRoblox.createRuntime`

`createRuntime(engine?, options?: { reducedMotion?: boolean | Compose.ReducedMotion, guiService?: unknown }) -> Runtime` — Main Roblox entry point (omit `engine` inside Roblox). `reducedMotion = true` tracks `GuiService.ReducedMotionEnabled` until `runtime:dispose()` (use `guiService` with an injected engine); a reactive source is borrowed as-is.

### `ComposeRoblox.createHost`

`createHost(engine?) -> Host` — Returns the Roblox host adapter directly (e.g. for `Compose.createRuntime` or `host.observation`).

### `ComposeRoblox.animatableTypes`

`animatableTypes(engine?) -> { string }` — Sorted Roblox datatype names animatable on `engine` (`CFrame`, `Color3`, `UDim`, `UDim2`, `Vector2`, `Vector3`; excludes `number`).

### `ComposeRoblox.cleanup`

`cleanup(value) -> dispose` — Extends `Compose.cleanup` for `RBXScriptConnection` (disconnect), `thread` (cancel), `Instance` (destroy — ownership statement; prefer `runtime.adopt` for existing nodes), and tables with `Disconnect`/`disconnect`.

### `ComposeRoblox.createCleanup`

`createCleanup(typeName?) -> cleanup` — Creates `cleanup` bound to a custom `typeof` function for test engines.

### `ComposeRoblox.createViewport`

`createViewport(camera, engine?, options?) -> (ReadOnlyValue<{ width, height }>, ReadOnlyValue<boolean>)` — Owner-bound reactive viewport size and readiness from `camera.ViewportSize`. Ignores non-finite or `< minimumSide` sizes; starts unready with `fallback` until first valid size. `options`: `{ minimumSide? (100), fallback? ({ width = 1280, height = 720 }) }`.

### `ComposeRoblox.usableViewportSize`

`usableViewportSize(size, minimumSide?) -> boolean` — Pure check for finite dimensions `>= minimumSide` (default 100).

### `ComposeRoblox.preferredInput`

`preferredInput(inputService?, engine?) -> Value<PreferredInputClass>` — Owner-bound reactive `UserInputService.PreferredInput` (`Touch`, `KeyboardAndMouse`, `Gamepad`).

### `ComposeRoblox.reducedMotion`

`reducedMotion(guiService?, engine?) -> Value<boolean>` — Owner-bound cell tracking `GuiService.ReducedMotionEnabled` (belongs to the copy of Compose that created it).

### `ComposeRoblox.preferredInputSpec`

`preferredInputSpec(preferred) -> PreferredInputSpec` — Engine-free mapping of `PreferredInput` enum to input class and token (`touch`, `keyboard-and-mouse`, `gamepad`).

## Authoring project trees

Build/edit-time only (never inside a mount). See [`../authoring/README.md`](../authoring/README.md).

### `Author.set`

`set { name, idKey, roleKey?, entries } -> EntrySet` — Deterministic semantic entry set with `byId` and `byRole`.

### `Author.validate`

`validate(set, rules) -> (boolean, { Violation })` — Checks `idPattern`, `unique`, `required`, `refs` (`into` or `oneOf`; skips absent fields). Violations `{ setName, entryId, rule, detail }` return in entry then rule order.

### `Author.digest`

`digest(set) -> string` — 16-char lowercase hex content digest (order-independent, includes `name`, `idKey`, `roleKey`; change detection, not crypto).

### `Author.coverage`

`coverage(set, keys) -> Coverage` — Reports authored IDs and roles missing from a registry key list.

### `Author.bake`

Emitters: `attributePlan`, `layoutSheet`, `registryModule`, `dataModule`, `outputs` (see [`../authoring/README.md`](../authoring/README.md)).

`outputs({ directory, files, prune? }, mode?: "write" | "check") -> { written, stale, extra, unchanged }` — Writes or checks generated files under `directory`. Rejects non-table specs (`bake/not-a-spec`) and absolute/empty/`.`/`..`/symlink paths (`bake/bad-output`). `"write"` (default) writes only changed bytes; `"check"` writes nothing and populates `stale`; `prune = true` lists/removes unlisted files and empty dirs in `extra`.

### `authoring/design-views`

`require(<compose>/authoring/design-views)` exports `designViews({ library, designs: { { source, variants? } }, emit?, extension? }) -> { [path]: string }`. Pure function emitting `<name><extension>` (default `.luau`) for each base design and its resolved variants (pass to `Author.bake.outputs`). Duplicate names raise `bake/duplicate-id`. Loads `src/design` on demand. See [design.md](design.md#the-build-time-workflow).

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

## Design

Require `src/design` (lazy-loads `emit`, `parse`, `parseScene`, `literal`, `parseLiteral`, `history`, `session`, `link`, `imports` and edit calls). A `Library` defines `name`, `parameter`, `parameterType`, `prelude`, `returnType`, `readable`, `cell`, `kinds`, optional `containerKind` (default root kind; bundled use `Stack`/`Model`). Each kind has `fields`, `children`, `call`, `build(props, children, name)` and optional `selectionTarget(built, use)` for editor outlines.

### `Design.document`

Pure plain-data documents (max 500 nodes, 32 levels). Edits return validated copies:

- `new(name, library, rootKind)`, `copy(doc)`, `validate(doc, library)`
- `insert(doc, lib, parentId, kind) -> (doc, id)`, `change(doc, lib, id, key, Value?)`, `rename(doc, lib, id, name)`, `move(doc, lib, id, parentId, before?)`, `remove(doc, lib, id)`
- `setContract(doc, lib, contract)`, `bind(doc, lib, id, Bind?)`, `content(doc, lib, id, key, kind) -> (doc, childId)` (supports `content` fields and non-`perRow` `value` fields via `{ ["$template"] = childId }`)
- `showWhen(doc, lib, id, inputOrItemField?, options?)`: boolean condition, or text enum (`options: { string }`, subset of declared enum options; static input read once, item field reactive; `nil` clears both `when` and `whenIs`).
- `setRootVariant(doc, lib, RootVariant?)`: `{ input, value, kind, props, children? }` keyed on a required static string enum input (selection once per call; without `children`, shares one unconditional content node via `rootContent`).
- `setRowVariant(doc, lib, id, RowVariant?)`: `{ item, cases: { { value, kind, props, children } } }` on a row template root (selection once per row build; leaves >= 1 option for default row).
- `tag(doc, lib, id, tags?)`, `bindTags(doc, lib, id, Value?)`: fixed tags or bound string/string-list source (replaces applied set via `library.tags.apply`).
- `insertSlot(doc, lib, parentId, input, at?) -> (doc, id)`: inserts `$slot` node for a value slot input (emits `props.body()` or `if props.body then props.body() else nil`; no wrapper).

Fields: `type` in `string`, `number`, `boolean`, `choice`, `color`, `vector3`, `value`, `event`, `content`, `node`, `datatype`; flags `tokens`, `luauType`, `perRow`, `requires`, `seeds`. Node fields default to `reference = "readable"` (deferred capture); `reference = "native"` emits `assert(refs.id:peek(), ...)` (requires prior capture, no `nodeFrom`); both can bind a `node` input (`value` required for native).

`Value` holds one of `literal`, `input`, `item`, `output`, `token`, `state`, `node`, `nodeFrom`, `play`. `Bind` is `{ from, key, row? }` (`from` may be `"outer.field"` for nested list fields). Numeric datatype literals are component arrays of `number | { input } | { token }`.

### `Design.datatype`

`literal(components) -> Literal`, `token(literal) -> string?`, `input(literal) -> string?`, `arity` (`UDim2`, `UDim`, `Vector2`, `Vector3`, `Rect`, `NumberRange`).

### Design contracts and types

`Contract = { inputs: { Input }, outputs: { Output } }`:
- `Input`: `{ id, kind: "value" | "readable" | "cell", type: "string"|"number"|"boolean"|"color"|"image"|"list"|"record"|"slot"|"node", preview?, required?, fields?, luauType?, options? }`. `options` (>= 2 distinct strings) emits a string literal union. `luauType` overrides base type (custom `require`/`GetService` imports preserved in `Document.typeImports`). Slot inputs require `kind = "value"`.
- `Output`: `{ id, args?: { InputType }, row?: string }`. Literal markers: `{ ["$output"] = id, ["$row"] = true }`, `{ ["$input"] = id }`. Event values accept `output` + `arguments: { { item: string } | { event: number } }` (or a `cell` input).

### `Design.capturePlan`
`capturePlan(document, defaultViews?, space?) -> { CaptureItem }` returns fresh records in declaration order. Pass `library.space` for 3D designs. Space defaults to `"2d"`. Each item carries `document` (name), `space` and the target fields with `path` renamed to `targetPath`. Without targets each default view supplies both id and view for a still without a path. Without either list the plan is empty.

### `Design.emit`

`emit(document, library, options?) -> string` — Emits formatter-stable typed Luau and a plain-data contract header (round-trips through `parse` byte-for-byte). Sorts adjacent `require` and `GetService` runs in StyLua `sort_requires` order, and omits field `default` values while keeping kind `defaults`. Normalizes `UDim2`/`Vector2`/`Vector3` constructors, wraps reactive datatype input components in `function(use)`, stores `hidden`/`locked` in `_design.editor`, and emits typed capture cells for node refs (`Node reference is not captured` if unread). `EmitOptions`: `name`, `rowFunctions`, `localControls`, `controls`, `propsType`, `prelude`.

### `Design.parse`

`parse(source, library) -> Document` — Parses emitted component and validates contract without executing Luau. Normalizes `UDim2`/`UDim`/`Vector2`/`Vector3` constructors to component arrays.

### `Design.literal`
`literal(value: Literal) -> string` — Deterministic Luau literal serializer.

### `Design.parseScene`
`parseScene(source, library) -> Document` — Parses a literal Roblox3D scene module (direct return or local return, skipping prelude) for preview. No source writer; rejects tags, computed values and unsupported bindings.

### `Design.parseLiteral`
`parseLiteral(text: string) -> Literal` — Parses a plain-data Luau literal; raises on invalid input.

### `Design.render`

`render(document, library, context?) -> unknown` — Builds via `library`. `RenderContext`: `inputs`, `bindings: { [string]: Resolved }`, `outputs`, `slots`, `token`, `resolveToken` (takes precedence over `token`), `decorate`, `players`, `exclude(node) -> boolean`, `use`. `Resolved` holds `literal`, `value`, `readable`, `callback`, `slot`, `rows`, `template`, `node`, `key`. Supplying `bindings` (even `{}`) enables live `show`/`keyed` directives; omitting uses snapshot preview mode. Sources stay borrowed; failed mounts unwind normally.

### `Design.extend`

`extend(library, { kinds, prelude? }) -> Library` — Adds kinds (refuses duplicates) and deduplicates prelude lines.

### `design/roblox-3d-library`

`require(<compose>/src/design/roblox-3d-library)` exports `renderLayer`, `create(runtime, environment, sequences?)`, `schema()`, and types `Sequences`, `Environment` (avoids loading `design-editor`).

`renderLayer(construct, kind, label, fields, bindings?)` renders one native layer under the active owner (validates fields, picks part class, defaults `Anchored = true`, merges `bindings` with numeric children, applies designed props last).

### `Design.imports`

`imports(base, { [kindName]: { source, call, library?, prelude, save } }) -> Library` — Adds reusable Design components whose root name binds a required string value input (inputs -> fields, slots -> content, outputs -> events). Emits `Call(UI, { name = ..., ... })` with no wrapper. `RenderContext.use` subscribes to imported `source` readables. Editor `OpenDesign`/`CloseDesign` opens nested editing via `save(expected, generated)` (`Editor.nested()`).

### `Design.variants`

Plain-data delta from a base design (`schema = "compose-design-variant/1"`). See [design.md](design.md#variants). Paths name nodes from root (`/`, `/Roof/Thatch`, `/Post#2`; escapes `~0..~3` for `~/#?`; row/root variant paths `/Stall?grand/Pillar`, `?/Body`).

- `apply(base, variant, library) -> Document`: copies base and applies steps in order. (1) `expect` checks kinds and counts (`"Block*2"`). (2) `remove` deletes subtrees (not root). (3) `change` edits `name`, `kind`, `unset`, `props`, `clear` and `node`. (4) `insert` adds into `into` with `first?` or `after?` (refuses `at`, assigns fresh ids). (5) Updates document `name`, `previews`, `contract`, `state`, `sequences`, `targets`, `typeImports`, `rootVariant` and `clear`. Base paths resolve before edits; value refs use finished paths or base ids.
- `diff(base, edited) -> Variant`: computes minimal variant with `expect` guards for all touched/referenced nodes and ancestors.
- `emit(variant) -> string`, `parse(source) -> Variant`: deterministic round-trip module format (bare simple literals, rejects unknown fields/schemas).
- `store(base: () -> string, delta: LinkStore, library, options?) -> LinkStore`: presents resolved design to `Design.link`/editor while persisting diffs to `delta` (never writes `base`).

### `Design.assets`

Semantic asset references (`asset:<id>` where `<id>` matches `[A-Za-z0-9][A-Za-z0-9._-]*`):

- `assets.needs(document, kinds?) -> { AssetNeed }`: depth-first list of `{ id, field, kind, node, nodeKind, size? }`.
- `assets.library(library, resolve) -> Library`: wraps builders to replace `asset:` literals with `resolve(id, field)` at build time (`nil` removes prop).
- `assets.semanticId(value) -> string?`: extracts `<id>` or `nil`.

### `Design.session`

`session(library, initial) -> Session` — Owns document, `selection` (ordered ids), `selected` (focused id or `""`), `problem` (refusal reason) and history. `select(id, mode?: "replace"|"toggle"|"range")`, `selectMany(ids)`. Group edits (`change`, `changeMany`, `rename`, `tag`, `bind`, `remove`, `duplicate`, `copy`, `paste`, `shift`, `move`, `wrap`, `unwrap`, `hide`, `lock`) commit atomically as one undo step (root cannot be wrapped/unwrapped/removed/duplicated/moved). Undo/redo restore selection.

### `Design.history`

`history(initial) -> History` — `{ current, commit, undo, redo, canUndo, canRedo }` retaining up to 100 immutable documents.

### `Design.link`

`link(session, store) -> Link` — `{ status, import() -> boolean, dispose() }`. Preserves document on conflicts/custom code until an explicit `import()` succeeds.

## Design editor

### `DesignEditor.devices`

`devices.all` (8 immutable profiles), `devices.get(idOrName)`, `devices.area(profile, screenInsetsMode)`, `devices.custom(name, size)`.

### `DesignEditor.create`

`create(library, initial, parent, options) -> Editor` — Require `design-editor`. `Options`: `runtime`, `environment`, optional `devices`, `device`, `stageSize`, `frame(device, scale) -> FrameContext`, `backdrop`, `previews`, `token`, `resolveToken`, `tokens`, `slots`, `slotSamples`, `outputs`, `renderPreview`, `onExport`, `link`, `identity`, `capture`, `onClose`, `scene { world, camera, eyeHeight? }`, `prompt`, `theme`.

- Returns `{ root, session, canvas, stage, scene, execute(request), dispose() }`. See [design-editor.md](design-editor.md#editor-commands).
- `canvas`: `current()`, `device` (readable), `select(id)`, `showAll(bool)`, `frames()`, `fit()`, `zoom`, `zoomTo(scale, around?)`, `actualSize(bool)`. All frames share one session/history/link; each owns its rendered tree.
- 2D `stage`: `surface`, `overlay`, `nodes`, `zoom` (`[0.02, 8]`), `zoomTo`, `fit`, `pan`, `play`.
- 3D `scene`: `viewport`, `world`, `camera`, `nodes`, `zoom`, `zoomTo`, `fit`, `pan`, `play`, `pick(point)`, `guides(bool)`, `setCamera(preset)` (`fit`, `eye-height`, `approach-20`, `close-up`, `top-down`), `orbit`, `preset`, `readCamera`, `reframe`.
- `renderPreview(doc, lib, use) -> (doc, bindings)` projects preview state without mutating source. Sample bindings unpack `readable`/`rows` for `kind = "value"` inputs and keep reactive bindings for `readable`/`cell` inputs.
- `Environment`: `service`, `invoke`, `descendants`, `values` (`vector2`, `vector3`, `udim`, `udim2`, `color`, `font`, `enum`, `cframe`, `raycastParams`), optional `mesh(uri)` (async `ApplyMesh`) and `surfaceAppearance(maps)`.
- `prompt = { designPath, submit, theme? }` enables 1–3 variant point-and-prompt drafts; `theme = { fields, write }` enables shared color/type/spacing controls.
- Disposal releases all frames, watchers, links and restores borrowed scene cameras; failed construction unwinds.

### `DesignEditor.kit`

`kit(name, open: () -> Workspace) -> Kit` — Plugin kit returning `Workspace` (`runtime`, `environment`, `library`, `root`, plus optional editor options and `dispose`). `Kit.edit(parent, name, link?)` opens/seeds and mounts the editor. Expose via `composeDesign(): Kit` on a ModuleScript in `ReplicatedStorage` (attribute `ComposeDesignKit = true` prioritized).

### `DesignEditor.robloxLibrary`

`robloxLibrary(runtime, environment) -> Design.Library` — 2D kinds: `Frame`, `Stack`, `Text`, `Button`, `Image`, `List`. Creates no nodes until rendered.

### `DesignEditor.roblox3DLibrary`

`roblox3DLibrary(runtime, environment, sequences?, meshCapacity?) -> Design.Library` — 3D library (`space = "3d"`, `show = "Compose.show"`, `keyed = "Compose.keyed"`). Optional positive integer `meshCapacity` (inside an owner) caches up to N loaded mesh sources FIFO by URI.

- Kinds: `Model` (anchored invisible pivot unless `primaryPart = { node = id }`), `Folder`, `Part`, `MeshPart`, `Seat`, `Attachment`, `PointLight`, `SpotLight`, `SurfaceLight`, `Decal`, `Texture` and `SurfaceAppearance` (async map loading via `environment.surfaceAppearance`). Effects and joints: `ParticleEmitter`, `Beam`, `Trail`, `Fire`, `Smoke`, `Sparkles`, `Sound`, `Motor6D`, `WeldConstraint`, `Weld`, `AnimationController` (with `Animator`), `Highlight`, `WorldModel`, `Camera`, `Accessory` and `Bone`. Lighting: `Sky`, `Atmosphere`, `Clouds`, `ColorCorrectionEffect`, `DepthOfFieldEffect`, `SunRaysEffect` and `BloomEffect`. `MeshPart` writes `MeshStatus` (`loading`/`ready`/`fallback`) and supports `fallback = true` welded blocks.
- `Part`/`MeshPart`/`Seat` default `anchored = true`, `massless = false`, accept all `Enum.Material` except `Air`/`Water` (fallback `SmoothPlastic`), and support `attributes`. Joint/beam/highlight/trail refs connect on next frame and accept `node` inputs. Sequence/range props apply when `sequences` is provided.

### `DesignEditor.roblox3DSchema`

`roblox3DSchema() -> Design.Library` — Same 3D schema without a runtime (`build` raises); for headless parse/edit/emit checks.

### `ComposeRoblox.designEnvironment`

`designEnvironment(options?) -> DesignEditor.Environment` — Without options, binds ambient Roblox datatypes/services (including `CreateMeshPartAsync`/`CreateSurfaceAppearanceAsync`; raises outside Roblox). With `{ values, service, read? }`, runs against an injected/simulated engine.

For consumer lint baselines, use `tools/check-compose-ownership` (`compareCounts`) or in vendored packages `authoring/checks/names` (`scan`, `compare`) and `authoring/checks/ownership` (`lintFile`).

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

`src/design/patterns` exports `parts(kind, dimensions) -> { Row }`, `Structure` and `Dimensions`. See [part plans](patterns.md#architectural-part-plans). `src/design/roblox-3d-library` reexports `parts` and adds `decorative(fields)`, a shallow copy of native `renderLayer` fields defaulting `anchored` to true and `canCollide`, `canTouch` and `canQuery` to false.

### World visibility

Require `src/roblox/spatial-billboard-pool` or `src/roblox/camera-proximity-fade` directly. Each exports `create(options)` returning `update(targets)` and `dispose()`. See [world visibility](roblox.md#world-visibility) for callbacks.
