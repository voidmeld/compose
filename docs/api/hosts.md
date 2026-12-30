# Host API

[API reference](../api.md)

## `test-scene`

### `TestScene.create`
`create() -> TestScene` — Isolated deterministic host with frozen empty-table nodes. Members: `adapter`, `root`, `makeNode`, `kindOf`, `propertyOf`, `attributeOf`, `nameOf`, `childrenOf`, `parentOf`, `isAlive`, `handlerCount`, `declareEvent`, `dispatch`, `poke`, `step`, `stepPhase`, `now`, `failNext`, `clearFailures`, `counts`, `resetCounts`, `liveNodes`, `liveSubscriptions`, `leaked`, `serialize`.

`step(delta)` advances clock and shared frame listeners; `stepPhase(phase, delta)` runs one phase in priority then subscription order without advancing clock. Attributes accept `string`, `number`, `boolean`, `nil`; `failNext("setAttribute")` makes the next call return a refusal instead of raising.

### `RobloxEmulator.create`
`create(environment, engine) -> Emulator` — Bridges a [Verify](https://github.com/voidmeld/verify/blob/main/docs/api.md) Roblox environment to the real `src/roblox` adapter (`test-scene/roblox`). Pass `environment` and `Verify.environmentEngine(environment)`. Members: `engine`, `adapter`, `render` (logging/fault-injecting wrapper; no `moveChild`), `environment`, `root`, `createInstance(className, props)`, `log`, `clearLog`, `failNext(op, times?)` (`setAttribute` refuses rather than raising), `clearFailures`. See [`../examples/roblox-emulator.luau`](../../examples/roblox-emulator.luau) and [simulation limits](../roblox.md#what-the-simulation-cannot-check).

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
