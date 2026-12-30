# Composition API

[API reference](../api.md)

## Composition

### `Compose.createRuntime`
`createRuntime(host) -> Runtime` — Validates `host` once and binds Compose to it. Methods: `runtime:batch(body)`, `runtime:settle()`, `runtime:pending()`, `runtime:watch(body, label?)`, `runtime:dispose()`. See [reactors](../reactive.md#reactors) and [ownership](../ownership.md#entry-points-and-what-happens-with-no-active-owner).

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
| `borrow(node)` | Transfers destruction custody to external caller; bindings keep their owners. See [roblox.md](../roblox.md#create-an-externally-owned-instance). |
| `motion(codec)` | Typed `spring`, `tween`, `ramp` and `running` for `codec`. See [`runtime.motion`](context.md#runtimemotion). |
| `spring(source, options?)` | Numeric spring following `source`. Accepts `reducedMotion`. |
| `tween(source, options?)` | Numeric tween following `source` (`seconds` is number or source, sampled per retarget). Accepts `reducedMotion`. |
| `timeline(options?)` | Owned clock readable by many properties. |
| `ramp(initial, options?)` | Dynamic-duration tween. See [Ramp](ownership.md#ramp). |
| `scheduler(owner?)` | Delayed work. See [Owner scheduler](ownership.md#owner-scheduler). |
| `observe(node, property, options?)` | Shared owned readable of a host property. |
| `settled(options)` | Reports when a sampled snapshot stays equal for consecutive frames. |
| `clock(options?)` | Elapsed or remaining seconds while observed. |
| `onFrame(listener, options?)` | Per-frame callback. See [Frame bindings](#frame-bindings). |
| `sequence(options)` | Choreography of waits, callbacks, tweens, timelines and parallel groups. Accepts `reducedMotion`. |
| `running(value)` | Boolean activity readable for a spring, tween or ramp (same readable on repeated calls, no owner needed; raises `animation/not-animated` otherwise). |

Props: string keys are properties, functions bind reactively, array part is children (`Compose.event` and `Compose.static` disambiguate functions). Active frame work shares one native subscription; idle work keeps none.

`decorate` rules: each mentioned property replaces its prior binding after the first successful write (on failure, the prior binding stays), while unmentioned props and events stay active. Attributes replace independently by name; on borrowed nodes, only the current binding clears on disposal. Multi-prop apply is not transactional.

Mount targets keep their existing custody ([ownership.md](../ownership.md#a-mount-target-keeps-the-custody-it-has)); non-table/non-userdata targets raise `mount/target-not-a-node`.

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
`runtime.onFrame(listener: (delta: number) -> (), options?: { phase?: string, priority?: number }) -> Dispose` — Requires active owner (`owner/no-active-owner`) and host frames (`frames/no-frames`). Calls `listener(delta)` each frame in a reactor batch with no active owner until owner ends or idempotent disposer runs. Without `phase`, runs on shared frame clock in subscription order. With `phase`, subscribes to named host phase ordered by `priority` (requires `frames.onPhase`, else `frames/no-phases`). Validation errors: `frames/priority-without-phase`, `frames/not-a-listener`, `frames/bad-options`. See [animation.md](../animation.md) for Roblox phases.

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
`group(names) -> key` — Binds multiple properties from one body returning values in order, writing only changed values (one watch/queue entry). Group properties that change together; measure with [benchmarks.md](../benchmarks.md). Writes nothing if body raises; borrowed nodes clear declared unreplaced names on disposal; replacing all members releases the watch. Errors: `props/group-names-an-event`, `props/group-arity`.

### Attributes
`Attributes = { [name]: value | source | (use) -> value }` — The only reserved bare string key (use `[Compose.property "Attributes"]` for a property of that name). Writes via `host.render.setAttribute` using normal reactive/static rules, with three differences: `nil` clears, writes deduplicate, and all names validate before any write (sorted order). Errors: `props/attribute-name`, `props/attribute-value`, `props/child-under-attribute`, `props/attributes-not-a-table`, `host/no-attributes`.

### `Compose.static`
`static(value) -> wrapped` — Writes a literal value (e.g. a function) to a property without calling it as a reactive body.
