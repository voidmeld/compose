# Writing a host adapter

A host adapter implements node operations for `Compose.createRuntime(adapter)`. Core treats `Node` as opaque (tables or userdata; never numbers, strings or functions). `TestScene.create()` provides a reference adapter with frozen empty-table nodes.

## Required and optional capabilities

```luau
export type Host = {
    name: string,
    render: Renderer,              -- required
    events: Events?,
    observation: Observation?,
    frames: Frames?,
    reducedMotion: ReducedMotion?,
    naming: Naming?,               -- { setName(node, label) }
    describeNode: ((node) -> string)?,
    typeNameOf: ((value) -> string)?, -- default typeof; override for table datatypes
}
```

`Compose.createRuntime` validates supplied capabilities once at construction. Omit unsupported optional capabilities.

### `render`, required

```luau
createNode(kind) -> Node
setProperty(node, key, value) -> ()
setAttribute(node, name, value) -> (ok, reason?) -- optional
clearProperty(node, key) -> ()
insertChild(parent, child, position?) -> ()
moveChild(parent, child, position) -> ()         -- optional
removeChild(parent, child) -> ()
destroyNode(node) -> ()
```

`removeChild` detaches only if `child` still belongs to `parent` and is safe on already detached/destroyed nodes.

### `events`, optional

`connectEvent(node, event, handler) -> Unsubscribe` and optional `classifyKey(node, key) -> "property" | "event"`. Without `classifyKey`, bare keys are properties and callers use `Compose.event(name)`.

### `observation`, optional

`readProperty(node, key)`, `observeProperty(node, key, listener) -> Unsubscribe`, plus optional pair `readStyledProperty` and `observeStyledProperty` (supply both or neither; `runtime.observe(..., { styled = true })` rejects hosts without them). Subscriptions borrow the node and release on unsubscribe.

### `frames`, optional

`onFrame(listener) -> Unsubscribe`, `now() -> number`, and optional `onPhase(phase, listener, priority?) -> Unsubscribe`. Required for animation and [`runtime.onFrame`](api/composition.md#frame-bindings). Omit `onPhase` for single-phase hosts (named phases then raise `frames/no-phases`). Core suppresses callbacks after release even within the same frame.

### `reducedMotion`, optional

Reactive boolean source used as default [reduced motion policy](api/context.md#reduced-motion); invalid values raise `animation/bad-reduced-motion`.

### Hosts with an attribute store

Omit `setAttribute` if unsupported (`Attributes` then raises `host/no-attributes`). Return `false, reason` for rejected values (reported as `props/attribute-value`); raise all other host failures. `nil` clears the attribute (used to unwind borrowed nodes).

## Positions and guarantees

Positions are 1-based target indices (beyond length appends). Core computes exact positions; do not deduplicate or reorder independently.

### Hosts that cannot order children

Omit `moveChild` (do not provide a no-op) if the host cannot reorder children (see [Roblox sibling order](roblox.md#sibling-order)). Keyed collections then skip LIS/move planning while keeping row reuse and exact reactive indices.

### Host guarantees

1. Return a distinct table or userdata from each `createNode`.
2. Complete each operation synchronously before returning.
3. Make `destroyNode` release the node and descendants; make repeated destroy and unsubscribe safe.
4. Stop delivering to unsubscribed listeners immediately, even mid-dispatch.
5. Raise on all failures except attribute-value refusal.

Test custom hosts by adapting [`tests/runtime`](../tests/runtime) and [`tests/lifecycle`](../tests/lifecycle) (use `test.failNext` to verify failure unwind).
