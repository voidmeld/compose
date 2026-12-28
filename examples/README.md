# Examples

Self-checking programs using public Compose packages (start with [quickstart](../docs/quickstart.md) and [store-scene.luau](store-scene.luau)). Listed in the order of [`init.luau`](init.luau), then [`build-time.luau`](build-time.luau):

```bash
lute run tools/gate.luau --file tests/examples/examples.verify.luau --file tests/examples/build-time.lute.verify.luau
```

| Example | What it shows |
| --- | --- |
| [`quickstart.luau`](quickstart.luau) | Building, updating and disposing one component. |
| [`profiling.luau`](profiling.luau) | Finding formulas that recompute often and publish rarely with `Compose.profile`. |
| [`lifetime.luau`](lifetime.luau) | Finding a subscription that outlived its screen with `Compose.inspect`. |
| [`accumulator.luau`](accumulator.luau) | `sharedCell` module state and `accumulator` event reduction. |
| [`store-scene.luau`](store-scene.luau) | Owned external state, local state, keyed collection and one mount ([API](../docs/api.md)). |
| [`collections.luau`](collections.luau) | Windowed log and relevance-retained field doing visibility-proportional work. |
| [`tile-map.luau`](tile-map.luau) | Camera window over a million-tile map, local edits, edge admission and rectangle focus. |
| [`composition-primitives.luau`](composition-primitives.luau) | Layers, bounded admission, logical focus and resource reuse. |
| [`mount-target.luau`](mount-target.luau) | Mounting a second producer and adopted clone into an already-owned node. |
| [`attributes.luau`](attributes.luau) | Static/reactive `Attributes`, dedupe, `nil` clearing and value rejection. |
| [`root-scope.luau`](root-scope.luau) | Long-lived process root and scoped boot-job root. |
| [`roblox-emulator.luau`](roblox-emulator.luau) | Headless Instance emulator: refs, methods, signals, animation tracks and fault unwinding. |
| [`animation.luau`](animation.luau) | Spring, tween and sequence over frames and under reduced motion ([animation](../docs/animation.md)). |
| [`frame-binding.luau`](frame-binding.luau) | Owned per-frame work on the shared clock and a named phase. |
| [`design-render.luau`](design-render.luau) | Authoring, emitting, parsing and rendering a design document ([design](../docs/design.md)). |
| [`design-imports.luau`](design-imports.luau) | Importing a reusable design as a kind and selecting a root variant. |
| [`design-variants.luau`](design-variants.luau) | Base design, diff-based variant and enum-gated visibility. |
| [`author-bake.luau`](author-bake.luau) | Validating a set, baking registry/data modules and byte-comparing freshness (build time). |
| [`design-build.luau`](design-build.luau) | Emitting base and variant view modules into a build directory with stale checks (build time). |

[scene.luau](scene.luau) creates a fresh test host, runtime and constructors. Design examples share [`cards.luau`](cards.luau); build-time examples require Lute. All other examples use [`../test-scene`](../test-scene) (or [`../test-scene/roblox.luau`](../test-scene/roblox.luau) for `roblox-emulator.luau`) and target [`../src/roblox`](../src/roblox) by swapping the adapter:

```luau
local runtime = Compose.createRuntime(TestScene.create().adapter)   -- here
local runtime = ComposeRoblox.createRuntime()                    -- in Roblox
```
