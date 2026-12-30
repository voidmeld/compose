# Design editor

`design-editor` sits beside `src`; shipped games mount only `src`, while Studio authoring mounts both. All chrome and stage operations run through the supplied runtime's host without ambient engine lookups. See [API reference](api/design-editor.md#design-editor).

## Mount on Roblox

```luau
local runtime = ComposeRoblox.createRuntime()
local environment = ComposeRoblox.designEnvironment()
local library = DesignEditor.robloxLibrary(runtime, environment) -- or roblox3DLibrary
local doc = Design.document.new("Screen", library, "Stack")
local editor = DesignEditor.create(library, doc, playerGui, {
    runtime = runtime, environment = environment, stageSize = { X = 480, Y = 320 },
})
```

Mount into a sized GUI container. Chrome body text cycles 15/17/19 px via **Text** (persisted in `ComposeDesignTextSize` and Studio plugin settings) without resizing the canvas. Dragging and inspector edits commit atomically on release through `editor.session`.

### Fields, bindings and stages

- Inspector edits literals (`Design.literal`/`parseLiteral`), component inputs for numeric datatypes (`◆` cycles tokens when `tokens = true`), node pickers, `requires` dependencies, `seeds`, `tags`, `content` subtrees, and `slot` inputs. Invalid literals or render failures set `session.problem` without losing state.
- Calculate layout, metrics and environment values in the caller and pass them through typed `Contract` inputs (`luauType`, `options`, `readable`/`cell`) and `outputs`. Keep expressions and lookups out of Design source.
- Pass `bindings` to `Design.render` for live reactive rendering (`show`/`keyed`/node refs); omit for snapshot previews.
- 2D stage supports zoom, pan, fit, selection/union outlines, resize handles, Shift/Cmd+Click multi-select, marquee select, Cmd+G/Cmd+Shift+G wrap/unwrap, and Hide/Lock flags (stored in `_design.editor`).
- 3D stage opens one scene with orbit, pan, raycast pick, axis gizmo, `Pattern` ([patterns.md](patterns.md)), camera presets (`fit`, `eye-height`, `approach-20`, `close-up`, `top-down`), and `Guides` toggle. Pass `scene = { world, camera, eyeHeight? }` to overlay the live world renderer (closing restores the borrowed camera).
- Pass `options.link` (`studio/design/script-store.luau` on Roblox) for two-way source sync. `Design.imports` enables **Edit Design** / **Back to assembly** nested editing.

## Device frames

The Device control switches between profiles or **All devices** grid (UI only; 3D has one scene). All frames share one session, selection, history and link. Default profiles in `DesignEditor.devices.all`:

| ID | Viewport | Input | Text scale |
| --- | --- | --- | --- |
| `phone-portrait` / `phone-landscape` | 390×763 / 750×390 | touch | 1 |
| `tablet-portrait` / `tablet-landscape` | 820×1180 / 1180×820 | touch | 1 |
| `monitor` / `ultrawide` | 1920×1080 / 3440×1440 | mouse | 1 |
| `tv` / `vr` | 1920×1080 / 2064×2208 | gamepad / VR | 1.3 / 1.15 |

`devices.get("generic_handheld_720")` adds a 1280×720 gamepad profile. TV adds overscan safe area (96 L/R, 112 T, 54 B) atop its 58 px top inset.

- Supply `Workspace.frame(device, scale)` to build frame-local libraries; divide native GUI measurements by `scale`.
- `renderPreview(document, library, use)` projects preview state without mutating the authored document. Value inputs unwrap sample readables; readable/cell inputs keep live bindings.
- Unbound required slots render `SlotPlaceholder_<input>` in the editor only; unbound `nodeFrom` inputs fall back to preview or first shown candidate; unbound `node` inputs stay unset.
- **Actual size** sets 1:1 logical-to-host pixels per device. `backdrop` mounts an owned view behind the UI artboard. `previews` exposes selectable sample states (`select` runs before first render). `slotSamples` renders child Designs in slots.
- Screen roots project `ScreenInsets`; Billboard roots project against a centered 12-stud camera fixture.

### Editor commands

`editor.execute(request)` runs the same paths as UI controls and returns structured state (`ok`, `action`, `design`, `target`, `files`, `selection`, `camera`, `device`, `devices`, `allDevices`, `actualSize`, `zoom`, `textSize`, `previews`, `previewChoices`, optional `identity`/`source`/`prompt`/`problem`/`closed`).

| Actions | Arguments after `action` |
| --- | --- |
| `Read`, `Fit`, `Undo`, `Redo`, `Duplicate`, `Delete`, `Copy`, `Paste`, `Wrap`, `Unwrap`, `Export`, `Import`, `DiscardDrafts`, `Close` | none |
| `Camera` / `Orbit` / `Zoom` / `Pan` | `preset` / `yaw, pitch` / `scale, around?` / `x, y` |
| `ActualSize`, `AllDevices`, `Guides` | `enabled: boolean` |
| `Select` / `SelectRelative` | `ids` / `direction` (`parent`, `child`, `next`, `previous`) |
| `Change` / `ChangeMany` | `field, value?` / `changes` |
| `Insert`, `Content` | `kind` (+ `field` for `Content`) |
| `Rename`, `Tag`, `Bind` | `name` / `tags?` / `binding?` |
| `Move` / `Shift` | `id, destination, before?` / `step` |
| `Hide`, `Lock` | `id` + `hidden` or `locked` |
| `Contract`, `Replace` | `contract` / `document` |
| `Device`, `Preview`, `TextSize`, `Play` | `id` / `name, choice` / `size` (15\|17\|19) / `sequence` |
| `Theme`, `ThemeValue` | `opened` / `id, value` |
| `Prompt`, `ChooseDraft`, `Capture` | `text, count?, theme?` / `index` / `name` |

## Motion, Studio plugin and prompts

- **Motion**: libraries supply `motion = { call, roles, animate }` and `sequence = { call, toward, build }`; event `{ play = "id" }` emits `sequences.id.play`.
- **Studio plugin**: build `studio/design/plugin.project.json`. Opens selected Design module (or `ReplicatedStorage.Designs.Screen`), syncs emitted components bidirectionally, previews literal Roblox3D scenes ([`Design.parseScene`](api/design.md#designparsescene)) read-only, and discovers kits via `composeDesign(): Kit` (`ComposeDesignKit = true` prioritized; see [`DesignEditor.kit`](api/design-editor.md#designeditorkit)).
- **Prompt & theme**: `prompt` enables 1–3 side-by-side read-only variant drafts (`pick`/`discard`); `theme` exposes shared color/type/spacing token controls.

## Vendor the module tree

Keep `design-editor` beside `src` under one parent folder (editor requires `../src/core` and `../src/design`, never `studio`):

```json
{
  "ReplicatedStorage": {
    "compose": {
      "$className": "Folder",
      "src": { "$path": ".lpm/compose@<tag>/src" },
      "design-editor": { "$path": ".lpm/compose@<tag>/design-editor" }
    }
  }
}
```

## Headless verification

[Editor tests](../tests/design/editor.lute.verify.luau) (alongside `editor-scene` and `editor-selection` specs) verify geometry, layers, inspector, history, selection, zoom/fit, source links, disposal and 3D raycasts against the reflected simulation (text truncation and thumbnail text autosizing still require engine frames). Native cases (`design-editor-edits-and-outlines`, `design-scene-renders-picks-and-moves`) run via [engine verification](../verification/roblox/README.md). Preview comparison (`studio/design/preview.luau`) supports `editor-3d`, `game-3d`, `editor-ui`, `game-ui` cases via Verify's runner.
