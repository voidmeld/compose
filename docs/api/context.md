# Context and animation API

[API reference](../api.md)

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
`spring`, `tween`, `ramp` and `sequence` accept `reducedMotion` (a reactive source of boolean; invalid raises `animation/bad-reduced-motion`). When true, values snap to target on retarget with no frame listener; turning true mid-flight snaps and settles velocity; turning false starts from rest. `host.reducedMotion` sets the runtime default (validated by `createRuntime`); per-animation `reducedMotion` overrides it. On Roblox, see [`ComposeRoblox.reducedMotion`](hosts.md#composerobloxreducedmotion) and [`ComposeRoblox.createRuntime`](hosts.md#composerobloxcreateruntime).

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
