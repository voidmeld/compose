# Design editor API

[API reference](../api.md)

## Design editor

### `DesignEditor.devices`
`devices.all` (8 immutable profiles), `devices.get(idOrName)`, `devices.area(profile, screenInsetsMode)`, `devices.custom(name, size)`.

### `DesignEditor.create`
`create(library, initial, parent, options) -> Editor` — Require `design-editor`. `Options`: `runtime`, `environment`, optional `devices`, `device`, `stageSize`, `frame(device, scale) -> FrameContext`, `backdrop`, `previews`, `token`, `resolveToken`, `tokens`, `slots`, `slotSamples`, `outputs`, `renderPreview`, `onExport`, `link`, `identity`, `capture`, `onClose`, `scene { world, camera, eyeHeight? }`, `prompt`, `theme`.

- Returns `{ root, session, canvas, stage, scene, execute(request), dispose() }`. See [design-editor.md](../design-editor.md#editor-commands).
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
