# The Roblox adapter

Connects a Compose runtime to Roblox `Instance`s while keeping `src/core` engine-free (enforced by [`tools/check-boundary.luau`](../tools/check-boundary.luau)). See [API reference](api/hosts.md#srcroblox).

```luau
local runtime = ComposeRoblox.createRuntime()
local Host = runtime.constructors
local dispose = runtime.mount(Overlay, playerGui)
```

## Ownership

Follows [ownership.md](ownership.md). `runtime.constructors` lazily caches a constructor for any creatable class (`Host.InputBinding {}`, `runtime.create(className) {}`) and returns host-neutral `Compose.Node`.

### Create an externally owned Instance

Create a bare node in a temporary owner and call `runtime.borrow` before that owner ends:

```luau
local carrier = Compose.withRootOwner(function()
    return runtime.borrow(Host.Folder {})
end, runtime.reactor)
```

`carrier` survives the temporary owner and `runtime:dispose()`. The caller or external parent must destroy it. Borrowing transfers only destruction custody (not bindings, events, children or scheduled work); use `runtime.decorate` to bind later or `runtime.adopt` to return custody to Compose.

## Events, attributes and cleanup

- **Events**: discovered by reading the member; use `[Compose.event("Activated")]` or `[Compose.property("Changed")]` when explicit disambiguation is needed. Invalid events raise `host/not-an-event`; placing a destroyed node raises `host/node-destroyed`.
- **Clearing borrowed properties**: resets to a lazily sampled, cached class default (one temporary Instance per class/property pair), not the prior value. Owned nodes are destroyed instead. See [ownership.md](ownership.md#subscriptions-are-always-owned).
- **Attributes**: written via `Instance:SetAttribute` (`nil` clears; engine errors convert to `false, reason`). See [Attributes](api/composition.md#attributes) and [attribute store rules](host-protocol.md#hosts-with-an-attribute-store).
- **Cleanup**: use [`ComposeRoblox.cleanup`](api/hosts.md#composerobloxcleanup) for connections, threads and `Instance`s.

## Sibling order

Roblox has no child-order API (`Instance.Parent` appends), so the adapter omits `moveChild` ([host protocol](host-protocol.md#hosts-that-cannot-order-children)) and does not reparent siblings. Use `LayoutOrder` (with `UIListLayout`/`UIGridLayout`) and `ZIndex`, bound to the reactive `index` from `keyed`/`indexes`.

## What is animatable

`number`, `Vector2`, `Vector3`, `Color3`, `UDim`, `UDim2` and `CFrame` (`ComposeRoblox.animatableTypes()` lists supported types). `CFrame` rotation uses normalized componentwise quaternion interpolation with shortest-path sign matching (not slerp; animate an angle for constant angular speed). No codecs exist for Enums (use `show`/`switch`), `NumberSequence`/`ColorSequence`, or skeletal animation (use `Animator`).

## The simulated engine

[`src/roblox/engine.luau`](../src/roblox/engine.luau) defines the injected engine boundary (with optional `readProperty`/`writeProperty`), letting [`tests/roblox`](../tests/roblox) run the real adapter without Roblox via [`test-scene/roblox.luau`](../test-scene/roblox.luau).

[Verify](https://github.com/voidmeld/verify/blob/main/docs/api.md) supplies Instances, signals, virtual time and disposal counts for [`RobloxEmulator.create`](api/hosts.md#robloxemulatorcreate) (example: [`examples/roblox-emulator.luau`](../examples/roblox-emulator.luau)).

### What the simulation cannot check

Default `Verify.testEnvironment()` has minimal classes and no property validation; `Verify.reflection.create` adds reflected classes, defaults and property checks. The engine remains authoritative:

| Area | Limit |
| --- | --- |
| Validation & classes | Default env skips type checks; reflection covers only its database. |
| Signals & frames | Signals fire synchronously; `step(delta)` is a manual clock. |
| Layout, physics & services | No layout engine, physics, replication, streaming or `CollectionService`. |
| Enums & animation | Enums are shapes; tracks record calls without advancing/blending/markers. |
| Memory, attributes & types | Simulated disposal/attributes do not prove native GC or datatype rules; nodes are tables, not userdata. |

Run native checks with [engine verification](../verification/roblox/README.md).

## Deploying

`default.project.json` maps `core`, `roblox` and `design` (`rojo serve default.project.json`).

### Mount `src`

`src` holds only the runtime (`core`, `roblox`, `design`); `design-editor`, `test-scene` and `checks/` sit beside it so games never ship them:

```json
{ "name": "app", "tree": { "$className": "DataModel", "ReplicatedStorage": { "Compose": { "$path": ".lpm/compose@<tag>/src" } } } }
```

Compose uses relative string requires (`./sibling`, `@self/child`) and needs no aliases or fixed DataModel path.

## World visibility

Drive both controllers from your frame owner. Pass a dense array of stable targets to `update` and register `dispose` with the owner. Supply synchronous, non-reentrant callbacks. Neither helper connects to a camera or clock.

- `spatial-billboard-pool.create(options)` takes `Options<T, B>` with `capacity`, `maxDistance`, `distance(target)`, optional `occluded(target)`, `create()`, `show(billboard, target)`, `hide(billboard)` and `destroy(billboard)`. Feed candidates in priority order, for example from a spatial collection. The first distinct visible targets up to capacity win. Distance includes the boundary and runs before occlusion. Show refreshes retained overlays. Hide clears bindings before reuse. Dispose destroys all owned overlays, including idle ones.
- `camera-proximity-fade.create(options)` takes `Options<T>` with `near`, `far`, optional `maximum` (default 1), `distance(target)`, `read(target)` and `write(target, transparency)`. Give it exclusive control of the local transparency modifier through your host. Fade interpolates linearly from maximum at near to zero at far, preserving higher initial transparency. Leaving range, omission from the next update and disposal restore the borrowed value.
