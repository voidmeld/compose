# Changelog

Compose follows [semantic versioning](https://semver.org). While the version is `0.x`, a minor release may change a public contract.

## 0.15.2

- Updated development dependency `voidmeld/verify` to `v0.35.0`.

## 0.15.1

- Updated development dependency `voidmeld/verify` to `v0.34.0`.

## 0.15.0

- Compose starts faster, updates faster and retains less. In luau-library-benchmarks like-for-like runs against `0.14.1`, `library-load` takes about 20% less time and retains 22% less memory, keyed prepends and 100-formula chains update about 15% faster, and the other update workloads run 3% to 15% faster. Mounting or clearing 1,000 rows is host-bound and stays within noise. Cold paths such as effects, multi-node mounts and host errors now load on first use, reads and writes check fewer optional fields, and direct property writes always take the short drain path.
- Fixed three defects from `0.14.1`: `Compose.keyed` and `Compose.OrderedCollection` built a row twice when its first build updated the list that was mounting it, and `recycle` rows never cleaned up the extra build; such an update now waits until the first pass ends. After a batch wrote a shared cell twice, the next batch updated only the first property bound to it. A formula whose first run failed could later return `nil` or report "has not initialized" instead of its own error.
- Reorganized the reactive graph, keyed reconciler, ownership, runtime, motion, Roblox host, API reference and CI workflow into cohesive files under 500 lines, removing every ratchet from `tools/bloat.policy`, and updated development dependency `voidmeld/verify` to `v0.33.0`. The [API reference](docs/api.md) is now an index over `docs/api/`. Public names, types and results are unchanged; disposed owners no longer carry an internal `disposed` field, so use `Compose.owner.isDisposed`. The required `Library benchmarks` check now compares every scene-composition workload across 5 shards instead of 11 workloads in one job.

## 0.14.1

- Narrowed `src/design/{source-emit-rows,source-read-value,variant-source}.luau` so consumers pinned to `luau-lsp 1.70.1` analyze cleanly with zero type errors, and updated development dependency `voidmeld/verify` to `v0.32.1`. Public APIs and runtime behavior are unchanged.

## 0.14.0

- Repinned development dependency `voidmeld/verify` to `v0.32.0` (`d013bc6`).
- Shrunk design, editor, benchmark, tooling and test suites (`97,902 -> ~85,630` lines across `#87` and this release) while removing all 25 non-hot-path bloat ratchets (including all 9 test ratchets) with firewalled reactive/runtime hot paths untouched.
- Fixed design node duplicate/paste ID remapping inside row-variant cases, prevented double `bind.row` renumbering on variant nodes during parsing, and handled `required = false` authoring inputs cleanly.

## 0.13.0

- Design documents and variants can declare still and clip references. `Design.capturePlan` lists ordered captures for comparison.

## 0.12.3

- Narrowed `datatype` in `src/design/source.luau` for clean strict typechecking under both `luau-lsp` 1.70.1 and 1.71.0. Public APIs and runtime behavior are unchanged.

## 0.12.2

- The repository gate checks file and tree sizes against `tools/bloat.policy`. Public APIs and runtime behavior are unchanged.
- Updated development dependency to Verify 0.27.0.

## 0.12.1

- Shared design tree traversal between preview and source generation, unified editor selection checks and consolidated authoring diagnostics.
- Reduced repeated test fixtures and example setup. Public APIs and core update paths are unchanged.

## 0.12.0

- Added architectural part plans, contract shorthand and sample matrices.
- Added pooled world overlays and reversible camera proximity fades.

## 0.11.0

- `Compose.formula` loads with Compose instead of on first use, so a screen that derives a value no longer charges the formula module to its own retained heap. Start-up loads one more module (`src/core/reactive/formula.luau`); in luau-library-benchmarks like-for-like runs, `derived-diamond` mounted heap falls from 34 KiB to 22 KiB and `derived-chain-100` from 118 KiB to 107 KiB, while `library-load` grows by 7 KiB.
- `formula`, `keyed`, `show`, motion, codecs and ramps load diagnostics only when they raise one, which removes about 6 KiB from every screen that uses them.
- The formula refresh path is shorter: `refreshInner` compiles to 384 instruction words instead of 434, with one dispatch for validation, the dense-read path and plain calls, and one equality branch.
- A new required `Library benchmarks` CI job checks plain and Compose parity on every luau-library-benchmarks scene-composition workload and fails on a time or heap regression against the base. See [required CI comparison](docs/benchmarks.md#required-ci-comparison).
- Compose type-checks without errors under luau-lsp `1.70.1` again, as well as `1.71.0`: `authoring/project-tree.luau` names the mount and request lists it iterates, and a scheduler spec reads its cancel handle through a typed field.
- Updated development dependency to Verify 0.23.0.

### Migration

Nothing is required. Every public name, type and result is unchanged.

## 0.10.2

- Updated development dependency to Verify 0.22.1.

## 0.10.1

- Narrowed `found` in `src/design/source.luau` for clean strict typechecking under both `luau-lsp` 1.70.1 and 1.71.0.

## 0.10.0

- Eliminated per-frame closure allocations and enabled `--!native` on `timeline`, `sequence`, `clock`, and `settled` (`sequence/one-track` p50 2.145 µs → 1.280 µs, `settled/changing` 0.520 µs → 0.435 µs, `clock/one-second` 0.435 µs → 0.395 µs).
- Compressed `docs/` by 72.9% lines / 64.2% bytes while keeping all public API entries and anchors intact, and reduced `src/design/`, `design-editor/`, `authoring/`, `examples/`, and `tests/` by ~4,800 net lines without changing public contracts.
- Updated development dependency to Verify 0.22.0.

### Migration

Nothing is required. Every public name, type and result is unchanged.

## 0.9.2

- A repeated tracked read is as fast as in 0.9.0 again. In 0.9.1, each one ran one more comparison. A formula that reads 1,000 cells took 4% longer because of it, and form validation 1%.
- An effect uses the direct protected call of 0.9.0 again, and a selector makes its projections without an extra call.
- The gate records the compiled size of the read, write and effect paths. See [recorded work](docs/benchmarks.md#recorded-work).

### Migration

Nothing is required. Every public name, type and result is unchanged.

## 0.9.1

- A program that loads Compose no longer loads code for `Compose.version` and for the reduced-motion policy that it does not use. The policy code loads when `ComposeRoblox.createRuntime` receives `reducedMotion`. The modules that run at start-up are the same as in 0.8.12.
- `Author.bake.registryModule` and the `into` rules of `Author.validate` take time in proportion to the number of entries. Both took quadratic time in a set of thousands of entries. Results and messages are the same.
- The gate now counts executed work instead of time or heap size for start-up, core updates, teardown, storage after teardown and authoring. See [recorded work](docs/benchmarks.md#recorded-work).
- The unused internal module `src/roblox/host.luau` is gone. No public entry point loaded it.
- Compose, its test scenes and its Studio plugin type-check without errors under luau-lsp `1.71.0` and still do under `1.70.1`. The internal reactive node type was an unnoticed error type that accepted anything; it is now a checked record. No new call or allocation runs on a hot path, and loading Compose runs fewer calls than in 0.8.12.
- `Compose.keyed` accepts a call without `key` under luau-lsp `1.71.0`. Its options are now one table type with an optional `key`.
- `RobloxEmulator.create` keeps the instance and environment types that you pass, and accepts a test engine whose type does not name the optional engine members.
- The [device frames](docs/design-editor.md#device-frames) of the design editor have the true size of their devices, such as 1920 × 1080 for `monitor` and 390 × 763 for `phone-portrait`. Those of the phones, the monitors, the TV and the handheld were one pixel too small.
- The repository runs on Lute `1.0.1-nightly.20261219`, luau-lsp `1.71.0`, Rojo `7.8.1` and StyLua `2.7.0`. An application still needs Lute `1.0.1-nightly.20261120` or newer.
- Verify, the development dependency, moves to `v0.21.1`.

### Migration

Nothing is required at run time. Every public name and every result of the runtime is unchanged. luau-lsp `1.71.0` itself checks more strictly than `1.70.1`, so an application that moves to it may have to do the following:

- **Emulator types.** Write `RobloxEmulator.Emulator<Verify.Instance, Verify.Environment>` and `Verify.Instance` where you named `RobloxEmulator.Emulator` and `RobloxEmulator.Instance` for a Verify environment. The analyzer reports the two copies of these recursive types as too complex to compare.
- **Optional members.** Give a cell or a table its Compose type before you pass it, for example `local start: Compose.OrderedCollectionViewport = { offset = 0, size = 400 }`. A variable whose inferred type leaves out an optional member is an error.
- **Row callbacks.** Annotate the parameters of an inline `render` or `recycle` function that reads them, for example `render = function(value: Compose.ReadOnlyValue<Item>)`. The analyzer no longer takes these types from the constructor.

A tool that pins the size of a design editor frame must take the new value from `DesignEditor.devices`, for example 1920 instead of 1919.

## 0.9.0

- `runtime.onFrame(listener, { phase?, priority? })` runs owned work on every frame and stops with its owner. Without a phase it runs on the shared frame clock in subscription order. A host can name more phases through the optional `frames.onPhase`. The Roblox host offers `PreRender`, `PreAnimation`, `PreSimulation`, `PostSimulation`, `Heartbeat` and `RenderStep` with a priority, so work can run before or after the camera update. `TestScene` gains `stepPhase(phase, delta)`.
- `ComposeRoblox.reducedMotion()` reads `GuiService.ReducedMotionEnabled` as a cell. A host can supply `reducedMotion` as the policy of every spring, tween, ramp and sequence that names none, and `ComposeRoblox.createRuntime(engine?, { reducedMotion = true })` installs the platform setting for one runtime.
- `Compose.version` reports the package version of a copy of Compose. `src/core/version.luau` holds only that string, and the gate checks it against `pkg.luau`.
- `Design.variants` keeps a family of near-identical designs as one base and small variant modules. `apply` builds a complete design from a base and a variant, `diff` records an edited design as a variant, `emit` and `parse` write and read variant modules, and `store` lets `Design.link` and the editor edit a variant while saving only its difference. A variant addresses nodes by name path, overrides properties without inputs, removes nodes and inserts nodes beside a named sibling. A recorded variant states what it expects of the base, and `apply` fails and names the path when the base no longer matches.
- `Design.document.showWhen(document, library, id, enum, options)` shows a child for some options of a static enum input or an enum item field. The condition is stored in `Node.whenIs`, emitted as enum comparisons and read back.
- `Author.bake.outputs` writes generated files into a build directory, or reports stale and extra files without writing. The new `authoring/design-views` module plans one emitted view module for each base design and each variant.
- New guides: [animation and frames](docs/animation.md) and [design documents](docs/design.md). The geometric patterns guide moved to [docs/patterns.md](docs/patterns.md). Seven new examples run in the gate: animation, frame bindings, design rendering, design imports, design variants, authoring bakes and the design build.
- The frame finding of `checks/lint-rules/compose_boundaries.luau` also suggests `runtime.onFrame`.
- Verify, the development dependency, moves to `v0.20.0`.

### Migration

Nothing is removed, and existing calls keep their behaviour. Check these points when you update:

- **Links.** `src/design/patterns.md` is now `docs/patterns.md`. Update a link to the old path.
- **Per-frame work.** Replace a hand-connected frame signal in a component with `runtime.onFrame(listener)`. The listener stops with its owner, so delete the matching disconnect. Name a phase only for work that must run at a fixed point of the frame; see [update order](docs/animation.md#update-order).
- **Reduced motion.** No runtime follows the platform setting unless you ask. To adopt it, create the interface runtime with `{ reducedMotion = true }`, or pass `ComposeRoblox.reducedMotion()` where you passed your own cell. Keep it off for a runtime that animates gameplay state, because a reduced value jumps to its target.
- **Custom hosts.** `frames.onPhase` and `reducedMotion` are optional, so a host needs no change. A host table that already has a field named `reducedMotion` for another purpose must rename it.
- **Test hosts.** `TestScene` counts phase listeners in `counts().frameListeners`. A test engine for the Roblox adapter can add the optional `phase(name, priority?)` to serve named phases.
- **Design nodes.** `Node` has the new optional field `whenIs`. Code that builds or copies node tables by hand must carry it; `Design.document.copy` already does. Emitted source for existing documents is unchanged, so no module needs regenerating.
- **Version checks.** A package that bundles Compose can compare the `Compose.version` of its copy with the version of its pin. The tag `v<version>` names the commit.
- **Lint text.** The `frame` finding has a longer message. Update a test that compares the whole message.

## 0.8.12

- Support `context.options.allow` path and glob exemptions in `checks/lint-rules/compose_boundaries.luau` so consumers can declare host-adapter files in `lint.config.luau`.

## 0.8.11

- Set a 3D Model's `primaryPart` to an existing descendant part to keep its offset and avoid creating an extra pivot. Models without a reference keep their generated pivot.

## 0.8.10

- Allow a 3D library to retain a bounded set of mesh sources for immediate reuse when the same assets appear in another scene. Existing callers keep the original loading behavior.

## 0.8.9

- Report direct `Weld` and `WeldConstraint` construction as 3D findings in the consumer boundary check. Looking up existing joints remains allowed.

## 0.8.8

- Reduce reactive graph, reactor drain, animation frame sweep, and module startup overhead across single-dependency formulas, direct and mapped property bindings, batched spring ticks, and runtime initialization.

## 0.8.7

- Preview literal Roblox3D scene modules in the Studio plugin with a private camera. Stage edits stay local to the preview.
- Read and validate scene tables without executing module code with `Design.parseScene`.

## 0.8.6

- Release removed rows and keys after reordering a list, even while its parent stays mounted.

## 0.8.5

- Reuse keyed rows during identity-preserving permutations and reduce storage for sources with a single subscriber.
- Point to the missing props table when a named builder reaches a mount or child list before its second call.

## 0.8.4

- Hide the empty mesh part while a mesh loads. An optional fallback block remains visible during loading.

## 0.8.3

- Design emits each named row factory once inside page records. Repeated children can now read a plain list input through the generated keyed binding.

## 0.8.2

- Render native 3D layers with a supplied constructor and bindings. Design documents now support lighting, viewport rigs, effects and weld offsets.
- Plain property bindings with one listener write directly again. Mapped bindings still apply their transform and check the live property before skipping a repeated value.

## 0.8.1

- A row function whose variants build different kinds declares the library's return type, so strict analysis accepts it.
- Root variants that share their content can each hold template props, such as a sheet's `header`.

## 0.8.0

- `src` now holds only `core`, `roblox` and `design`. Paths that moved:
  - `src/design-editor` is now `design-editor` (Lute: `@compose/design-editor`). A Studio authoring project mounts it beside `src`; see [Design editor](docs/design-editor.md#vendor-the-module-tree).
  - `src/test-scene` is now `test-scene` (Lute: `@compose/test-scene`).
  - `src/checks/lint-rules/compose_boundaries.luau` is now `checks/lint-rules/compose_boundaries.luau`.
- Requiring `design` no longer loads the source reader and writer, session, history, link and import modules; they load on first use.
- A 3D design child can carry `when`, and a 3D list container can repeat a row child bound to a list. Live 3D rendering mounts that content.
- A design input can have `type = "node"`, and a node field such as a 3D `WeldConstraint`'s `part1` can bind it, so a document can weld to a part the caller supplies. `Design.render` takes the binding as `{ node = readable }`.

## 0.7.6

- A 3D design `MeshPart` reports its load state in the `MeshStatus` attribute (`loading`, `ready` or `fallback`) and takes `fallback`, default `false`. With it, the part shows a massless, welded `Fallback` block of its size, colour and material until its mesh loads, and keeps it when the load fails or no mesh is named. Before, a failed load left an empty part that drew nothing.
- The 3D design library has a `SurfaceAppearance` kind with `colorMap`, `normalMap`, `roughnessMap`, `metalnessMap`, `color` and `alphaMode`. Its maps accept `asset:` IDs. The design environment's optional `surfaceAppearance(maps)` loads the maps, and `ComposeRoblox.designEnvironment()` supplies it through `AssetService:CreateSurfaceAppearanceAsync`.
- The 3D design library has a `WeldConstraint` kind whose `part0` and `part1` are node references, like `Motor6D`, with `enabled`, default `true`. `Part`, `MeshPart` and `Seat` take `massless` (`BasePart.Massless`, default `false`), so a document can describe a small fitting welded to a moving rig part.

## 0.7.5

- The 3D design library's `material` field offers every `Enum.Material` item that a part takes, such as `Plaster`, `CeramicTiles`, `Snow`, `Marble` and `Brick`. Before, `Design.document.validate` and the design editor refused all but 19 materials, although the builder rendered any of them. The builder now applies only the listed items and uses `SmoothPlastic` for any other value, so validation and rendering share one list.
- The 3D design library has a `Seat` kind. It builds a native `Seat` with the `Part` placement, shape, surface and physics fields and `disabled` (`Seat.Disabled`, default `false`). A seated occupant is runtime state and stays out of the document.

## 0.7.4

- The 3D design library and its schema live at `design/roblox-3d-library` (`{ create, schema }`, with `Sequences` and `design/environment`). A game that renders 3D design documents requires it and loads nothing from `design-editor`; the `design` module does not load it. `DesignEditor.roblox3DLibrary` and `DesignEditor.roblox3DSchema` keep working.

## 0.7.3

- The design editor draws a design whose required slot input or node-selecting input nothing binds. An unbound required slot input shows a placeholder labelled with its input ID, and an unbound `nodeFrom` input selects its first shown candidate when its preview names none. Before, the stage raised `A required slot child needs a factory` or `Node reference is not captured` and drew nothing. Rendering outside the editor is unchanged.

## 0.7.2

- A shared frame keeps its own list of listeners and its own place in it. Before, when a frame listener yielded, such as a mesh loading in a running game, a later frame could run and compact the shared list underneath the suspended frame. The suspended frame then skipped live listeners or read missing ones and raised errors while disposing owners.

## 0.7.1

- A 3D `Part` and `MeshPart` take `anchored`, default `true`. A rig's limbs set it to `false` so their `Motor6D` joints can move them.

## 0.7.0

- The 3D design library builds rigs. A `Motor6D` joins its `part0` and `part1` nodes at `C0` and `C1` frames given as position and rotation, and an `AnimationController` comes with its `Animator`, so a design can be an animated character model such as an R15 rig.

## 0.6.1

- A 3D design `MeshPart` keeps its `textureId` after its mesh loads in a running game. `MeshPart:ApplyMesh` clears the part's texture, so the builder sets the texture again after it applies the mesh.

## 0.6.0

- `src/checks/lint-rules/compose_boundaries` is a Lute lint rule for consumers. It checks presentation roots, scene constructors and clocks against Compose's ownership boundaries; register it in the consumer's `lint.config.luau`.
- A 3D design `MeshPart` loads its mesh in a running game. The design environment's optional `mesh(uri)` loads a mesh asset, and `ComposeRoblox.designEnvironment()` supplies it through `AssetService:CreateMeshPartAsync`. The part builds at once and takes the mesh through `ApplyMesh` after the build. Before, the builder wrote `MeshId`, which a running game refuses, so the part stayed empty.

## 0.5.1

- `Design.assets.library` removes a property whose asset `resolve` returns `nil`, as documented, so the builder sees it as absent. Before, the builder received the property without a value, and a 3D part with an unresolved mesh added an empty mesh and drew nothing instead of its placeholder.

## 0.5.0

- `Design.assets` lets a design name content by `asset:<semantic-id>` instead of holding it. `assets.needs` lists what a design needs for a generator, and `assets.library` resolves the IDs from a delivery manifest when the design renders.

- The Compose Design plugin opens a `ReplicatedStorage` kit module whose `ComposeDesignKit` attribute is `true`
  before any other kit. A game with its own kit beside a package kit, such as Facet's, marks its module.

## 0.4.0

- `Design.emit` writes source that StyLua keeps unchanged when `sort_requires` is enabled. It sorts each run of adjacent `local Name = require(...)` declarations by name in byte order, and each run of adjacent `local Name = game:GetService(...)` declarations the same way. Before, the header kept the library prelude, the emit prelude and the retained type imports in that order, so a formatter that sorts requires changed a generated module and the canonical source check then refused it. A blank line or any other statement ends a run, and a dependent declaration stays in place behind a blank prelude line.
- A sequence step that sets a state value, or that is wider than the source width, is written with one field on each line. A source without header declarations has one blank line after `--!strict`, not two. StyLua changed both forms under every configuration.
- Emitted bytes change for a module with one of these forms. Regenerate each generated Design module once: parse it and write the emitted source, or let the design editor rewrite it on the next edit. After that, remove the generated modules from the formatter's exclusions.
- Verify, the development dependency, moves to `v0.15.0`.

## 0.3.0

- `LayerStack` accepts `exit(nodes, key)`. A removed layer stays mounted until its exit reports
  `completed`, a returning key reclaims it without a rebuild, and `render` receives
  `phase.exiting` as `presence` builders do. Without `exit`, behaviour is unchanged.

## 0.1.1

- The package publishes the Compose skill (`.agents/skills/compose`), so a consumer that mirrors the skill reads it from the installed package.
- Verify, the development dependency, moves to 0.1.1.

## 0.1.0

- First versioned release. Compose is a `lute pkg` package: `pkg.luau` declares it, and
  consumers install it with `lute pkg install --vendor`.
- Verify is a development dependency pinned in `pkg.luau`; the custom dependency lock and sync
  script are gone. The pinned Roblox declarations for native type checks live in
  `tools/roblox-types.luau`.
- Requires Lute `1.0.1-nightly.20261120` or newer.
