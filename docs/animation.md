# Animation and frames

This guide owns the choice of an animation or per-frame primitive, and the order in which frame work runs.
The [API reference](api.md#context) owns the signatures and failures.
[`examples/animation.luau`](../examples/animation.luau) runs a spring, a tween and a sequence, then all three under reduced motion.

## Choose a primitive

Start at the top of the table. Use a lower row only when the rows above it cannot express the work.

| Work | Use | Frame cost |
| --- | --- | --- |
| A value that follows a target | [`runtime.spring` or `runtime.tween`](api.md#composecreateruntime) | A frame listener only while the value moves. |
| A vector, colour or frame that follows a target | [`runtime.motion(codec)`](api.md#runtimemotion) | The same. |
| A value that moves over a duration chosen at each retarget | [`runtime.ramp`](api.md#ramp) | The same. |
| Many properties that read one clock | [`runtime.timeline`](api.md#composecreateruntime) | One listener while the timeline plays. |
| Steps in order: waits, callbacks, tweens, groups | [`runtime.sequence`](api.md#sequences) | One listener while it plays. |
| Elapsed or remaining seconds | [`runtime.clock`](api.md#clocks) | A listener only while something reads it. |
| Work after a delay, with cancellation | [`runtime.scheduler`](api.md#owner-scheduler) | A listener only while work is pending. |
| Wait for a layout to stop changing | [`runtime.settled`](api.md#settled-snapshots) | A listener until it settles. |
| Anything else that must run on every frame | [`runtime.onFrame`](api.md#frame-bindings) | One listener for as long as its owner lives. |

Every row is owned. Each one stops when its owner ends, and none of them needs a manual disconnect.

## Per-frame work in game code

Use `runtime.onFrame(listener, options?)` for work that reads the world and writes cells on every frame.
Examples are a follow camera, an aim reticle, a billboard that tracks a part, and a simulation step.

```luau
local function Reticle(): Compose.Node
    local position = Compose.cell(startPosition)
    runtime.onFrame(function(delta)
        position:set(project(aimPoint()))
    end)
    return Host.Frame { Position = position }
end
```

- The listener belongs to the owner that is active when you call `onFrame`. It stops when that owner ends.
- The writes of one frame publish together, so a watch sees one coherent update for each frame.
- Do not create nodes, owners or subscriptions inside the listener. Create them once and write cells in the listener.
- Do not connect a frame signal by hand in a component. The [consumer lint rule](checking.md) reports that as a `frame` finding.

`host.frames.onFrame` is the host's side of the same clock. Only a [host implementation](host-protocol.md#frames-optional) defines it.

## Update order

A host has one shared frame clock. Springs, tweens, ramps, timelines, sequences, clocks, schedulers, settled sampling,
collection admission and `runtime.onFrame` without a phase all run on it.

- Each runtime holds one native subscription while it has frame work, however many listeners it runs.
- Listeners run in subscription order. A component that subscribes earlier runs earlier in each frame.
- Each runtime publishes the writes of a frame in one batch, after its listeners ran.

To run at another point of the frame, name a phase: `runtime.onFrame(listener, { phase = "PreSimulation" })`.
The host defines the phase names. A host with one phase raises `frames/no-phases`.

### Order on Roblox

| Phase | Where it runs | Engine source |
| --- | --- | --- |
| none (the shared clock) | Client | `RunService.PreRender` |
| none (the shared clock) | Server | `RunService.Heartbeat` |
| `"PreRender"`, `"PreAnimation"` | Client | The `RunService` event of that name |
| `"PreSimulation"`, `"PostSimulation"`, `"Heartbeat"` | Client and server | The `RunService` event of that name |
| `"RenderStep"` with `priority` | Client | `RunService:BindToRenderStep` at that priority |

In each engine frame the render step runs first, then animation and simulation, then `Heartbeat`.
The engine's task scheduler reference owns that order.
The camera scripts update the camera in the render step at `Enum.RenderPriority.Camera`, which is 200.

- For work that must read the camera of the current frame, use `{ phase = "RenderStep", priority = 201 }`.
  A value above 200 runs after the camera update, and a value below 200 runs before it.
- For work that moves what the camera follows, use a priority below 200, or `"PreSimulation"`.
- The shared clock on a client is a `PreRender` connection. The engine does not document its order against
  render-step bindings, so do not use the shared clock for work that depends on that order.
- A named phase is a separate engine subscription for each `onFrame` call. The shared clock is one subscription for each runtime.

A headless test cannot show engine frame order. The [engine verification](../verification/roblox/README.md) runs on a native client.

## Reduced motion

`spring`, `tween`, `ramp` and `sequence` accept a `reducedMotion` policy, which is a source of a boolean.
While it reads true, a value reaches its target on the frame that retargets it, and a sequence finishes its remaining steps at once.
The [reduced motion reference](api.md#reduced-motion) owns the exact behaviour.

A host can supply one policy for every animation of a runtime that names none.
On Roblox, `ComposeRoblox.createRuntime(nil, { reducedMotion = true })` follows the platform setting for that runtime.
`ComposeRoblox.reducedMotion()` is the same reading as a cell, for a component or a control library that combines it with its own setting.
A cell belongs to the copy of Compose that made it, so a package that bundles its own copy reads the setting through that copy.

Use the runtime policy for interface motion. Leave it off for a runtime that animates gameplay state,
because a reduced value jumps to its target.
