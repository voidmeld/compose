# Animation and frames

Choosing an animation or per-frame primitive and understanding frame order. See [API reference](api/context.md#context) and [`examples/animation.luau`](../examples/animation.luau).

## Choose a primitive

Pick the highest row that fits; every primitive is owner-bound and stops on owner disposal:

| Work | Primitive | Frame cost |
| --- | --- | --- |
| Follow a numeric target | [`runtime.spring` / `runtime.tween`](api/composition.md#composecreateruntime) | Listener only while moving |
| Follow a vector, color or CFrame | [`runtime.motion(codec)`](api/context.md#runtimemotion) | Same |
| Move over per-retarget duration | [`runtime.ramp`](api/ownership.md#ramp) | Same |
| Shared clock across properties | [`runtime.timeline`](api/composition.md#composecreateruntime) | One listener while playing |
| Ordered waits, callbacks, tweens, parallel | [`runtime.sequence`](api/composition.md#sequences) | One listener while playing |
| Elapsed or remaining seconds | [`runtime.clock`](api/composition.md#clocks) | Listener only while observed |
| Delayed work with cancellation | [`runtime.scheduler`](api/ownership.md#owner-scheduler) | Listener only while pending |
| Wait for layout stability | [`runtime.settled`](api/composition.md#settled-snapshots) | Listener until settled |
| General per-frame world reads/writes | [`runtime.onFrame`](api/composition.md#frame-bindings) | Listener for owner lifetime |

Use `runtime.onFrame(listener, options?)` for per-frame cell updates (cameras, reticles, tracking). Writes publish in one batch per frame; never create nodes, owners or subscriptions inside the listener, and never connect raw frame signals in components (flagged by [checking.md](checking.md)). `host.frames.onFrame` is the [host implementation](host-protocol.md#frames-optional) side.

## Update order

All unphased runtime frame work shares one native subscription per runtime (active only when work exists), running in subscription order and publishing writes in one batch. Pass `{ phase = "..." }` to run in a named host phase (each phased `onFrame` is a separate engine subscription; hosts without phases raise `frames/no-phases`).

### Order on Roblox

| Phase | Side | Engine source |
| --- | --- | --- |
| none (shared clock) | Client / Server | `RunService.PreRender` / `RunService.Heartbeat` |
| `"PreRender"`, `"PreAnimation"` | Client | Matching `RunService` event |
| `"PreSimulation"`, `"PostSimulation"`, `"Heartbeat"` | Client & Server | Matching `RunService` event |
| `"RenderStep"` + `priority` | Client | `RunService:BindToRenderStep` |

Frame order: render step -> animation -> simulation -> `Heartbeat`. Camera updates at `Enum.RenderPriority.Camera` (200); use `priority = 201` to read the current camera or `< 200` / `"PreSimulation"` to move camera targets. Do not rely on shared-clock order vs `RenderStep`. Verify native timing with [engine verification](../verification/roblox/README.md).

## Reduced motion

`spring`, `tween`, `ramp` and `sequence` accept a reactive boolean `reducedMotion` source ([reference](api/context.md#reduced-motion)); when true, values snap and sequences finish immediately. On Roblox, `ComposeRoblox.createRuntime(nil, { reducedMotion = true })` sets the runtime default from `GuiService.ReducedMotionEnabled` (or read `ComposeRoblox.reducedMotion()` directly). Enable for UI runtimes; leave off for gameplay state.
