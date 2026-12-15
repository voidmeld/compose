# Changelog

Compose follows [semantic versioning](https://semver.org). While the version is `0.x`, a minor
release may change a public contract.

## Unreleased

- **Migration:** `src` holds only the runtime (`core`, `roblox`, `design` and `design-editor`), so a game mounts it with one Rojo `$path` and ships no development modules. The headless test scene and the consumer lint rule moved beside it, and the package still publishes both:
  - `src/test-scene` is now `test-scene`: require `@compose/test-scene` and `@compose/test-scene/roblox` instead of `@compose/src/test-scene` and `@compose/src/test-scene/roblox`. The `TestScene` and `RobloxEmulator` exports point there.
  - `src/checks/lint-rules/compose_boundaries.luau` is now `checks/lint-rules/compose_boundaries.luau`: change the entry in the consumer's `lint.config.luau` `rulepaths`.
  - A package that copies Compose's `src` into its own tree must copy `test-scene` and `checks` beside it if its consumers use them.
- A 3D design child can carry `when`, and a 3D `Model` or other list container can repeat a row child bound to a list input. The 3D library declares `show` and `keyed`, and its `Model`, `Folder`, `Part`, `MeshPart`, `Seat` and `Attachment` builders pass their children to the runtime constructor, so `Design.render` with `bindings` mounts the `Compose.show` and `Compose.keyed` content and a `Model` places parts mounted later at its frame. Before, validation refused `when` and bound children in a 3D document, and live rendering would have handed the directives to the host as nodes, so conditional structure in a live scene needed an `Array` with `rowVariant` cases.
- A design input can have `type = "node"`, and a `node` field such as a 3D `WeldConstraint`'s `part0` and `part1` can bind it. A document can then weld its parts to a part that the caller supplies, such as the `Head` of a rig loaded at runtime: `Design.render` takes the binding as `{ node = readable }`. Before, `Design.document.validate` refused any input on a node field with `part1 references another node`, so such a weld had to be built by hand. An unbound node input leaves the joint unconnected, and the design editor draws the rest of the design.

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

- `Design.emit` writes source that StyLua keeps unchanged when `sort_requires` is enabled. It sorts each run of
  adjacent `local Name = require(...)` declarations by name in byte order, and each run of adjacent
  `local Name = game:GetService(...)` declarations the same way. Before, the header kept the library prelude, the
  emit prelude and the retained type imports in that order, so a formatter that sorts requires changed a generated
  module and the canonical source check then refused it. A blank line or any other statement ends a run, and a
  dependent declaration stays in place behind a blank prelude line.
- A sequence step that sets a state value, or that is wider than the source width, is written with one field on
  each line. A source without header declarations has one blank line after `--!strict`, not two. StyLua changed
  both forms under every configuration.
- Emitted bytes change for a module with one of these forms. Regenerate each generated Design module once: parse it
  and write the emitted source, or let the design editor rewrite it on the next edit. After that, remove the
  generated modules from the formatter's exclusions.
- Verify, the development dependency, moves to `v0.15.0`.

## 0.3.0

- `LayerStack` accepts `exit(nodes, key)`. A removed layer stays mounted until its exit reports
  `completed`, a returning key reclaims it without a rebuild, and `render` receives
  `phase.exiting` as `presence` builders do. Without `exit`, behaviour is unchanged.

## 0.1.1

- The package publishes the Compose skill (`.agents/skills/compose`), so a consumer that mirrors
  the skill reads it from the installed package.
- Verify, the development dependency, moves to 0.1.1.

## 0.1.0

- First versioned release. Compose is a `lute pkg` package: `pkg.luau` declares it, and
  consumers install it with `lute pkg install --vendor`.
- Verify is a development dependency pinned in `pkg.luau`; the custom dependency lock and sync
  script are gone. The pinned Roblox declarations for native type checks live in
  `tools/roblox-types.luau`.
- Requires Lute `1.0.1-nightly.20261120` or newer.
