# Design API

[API reference](../api.md)

## Design

Require `src/design` (lazy-loads `emit`, `parse`, `parseScene`, `literal`, `parseLiteral`, `history`, `session`, `link`, `imports` and edit calls). A `Library` defines `name`, `parameter`, `parameterType`, `prelude`, `returnType`, `readable`, `cell`, `kinds`, optional `containerKind` (default root kind; bundled use `Stack`/`Model`). Each kind has `fields`, `children`, `call`, `build(props, children, name)` and optional `selectionTarget(built, use)` for editor outlines.

### `Design.document`
Pure plain-data documents (max 500 nodes, 32 levels). Edits return validated copies:

- `new(name, library, rootKind)`, `copy(doc)`, `validate(doc, library)`
- `insert(doc, lib, parentId, kind) -> (doc, id)`, `change(doc, lib, id, key, Value?)`, `rename(doc, lib, id, name)`, `move(doc, lib, id, parentId, before?)`, `remove(doc, lib, id)`
- `setContract(doc, lib, contract)`, `bind(doc, lib, id, Bind?)`, `content(doc, lib, id, key, kind) -> (doc, childId)` (supports `content` fields and non-`perRow` `value` fields via `{ ["$template"] = childId }`)
- `showWhen(doc, lib, id, inputOrItemField?, options?)`: boolean condition, or text enum (`options: { string }`, subset of declared enum options; static input read once, item field reactive; `nil` clears both `when` and `whenIs`).
- `setRootVariant(doc, lib, RootVariant?)`: `{ input, value, kind, props, children? }` keyed on a required static string enum input (selection once per call; without `children`, shares one unconditional content node via `rootContent`).
- `setRowVariant(doc, lib, id, RowVariant?)`: `{ item, cases: { { value, kind, props, children } } }` on a row template root (selection once per row build; leaves >= 1 option for default row).
- `tag(doc, lib, id, tags?)`, `bindTags(doc, lib, id, Value?)`: fixed tags or bound string/string-list source (replaces applied set via `library.tags.apply`).
- `insertSlot(doc, lib, parentId, input, at?) -> (doc, id)`: inserts `$slot` node for a value slot input (emits `props.body()` or `if props.body then props.body() else nil`; no wrapper).

Fields: `type` in `string`, `number`, `boolean`, `choice`, `color`, `vector3`, `value`, `event`, `content`, `node`, `datatype`; flags `tokens`, `luauType`, `perRow`, `requires`, `seeds`. Node fields default to `reference = "readable"` (deferred capture); `reference = "native"` emits `assert(refs.id:peek(), ...)` (requires prior capture, no `nodeFrom`); both can bind a `node` input (`value` required for native).

`Value` holds one of `literal`, `input`, `item`, `output`, `token`, `state`, `node`, `nodeFrom`, `play`. `Bind` is `{ from, key, row? }` (`from` may be `"outer.field"` for nested list fields). Numeric datatype literals are component arrays of `number | { input } | { token }`.

### `Design.datatype`
`literal(components) -> Literal`, `token(literal) -> string?`, `input(literal) -> string?`, `arity` (`UDim2`, `UDim`, `Vector2`, `Vector3`, `Rect`, `NumberRange`).

### Design contracts and types
`Contract = { inputs: { Input }, outputs: { Output } }`:
- `Input`: `{ id, kind: "value" | "readable" | "cell", type: "string"|"number"|"boolean"|"color"|"image"|"list"|"record"|"slot"|"node", preview?, required?, fields?, luauType?, options? }`. `options` (>= 2 distinct strings) emits a string literal union. `luauType` overrides base type (custom `require`/`GetService` imports preserved in `Document.typeImports`). Slot inputs require `kind = "value"`.
- `Output`: `{ id, args?: { InputType }, row?: string }`. Literal markers: `{ ["$output"] = id, ["$row"] = true }`, `{ ["$input"] = id }`. Event values accept `output` + `arguments: { { item: string } | { event: number } }` (or a `cell` input).

### `Design.capturePlan`
`capturePlan(document, defaultViews?, space?) -> { CaptureItem }` returns fresh records in declaration order. Pass `library.space` for 3D designs. Space defaults to `"2d"`. Each item carries `document` (name), `space` and the target fields with `path` renamed to `targetPath`. Without targets each default view supplies both id and view for a still without a path. Without either list the plan is empty.

### `Design.emit`
`emit(document, library, options?) -> string` — Emits formatter-stable typed Luau and a plain-data contract header (round-trips through `parse` byte-for-byte). Sorts adjacent `require` and `GetService` runs in StyLua `sort_requires` order, and omits field `default` values while keeping kind `defaults`. Normalizes `UDim2`/`Vector2`/`Vector3` constructors, wraps reactive datatype input components in `function(use)`, stores `hidden`/`locked` in `_design.editor`, and emits typed capture cells for node refs (`Node reference is not captured` if unread). `EmitOptions`: `name`, `rowFunctions`, `localControls`, `controls`, `propsType`, `prelude`.

### `Design.parse`
`parse(source, library) -> Document` — Parses emitted component and validates contract without executing Luau. Normalizes `UDim2`/`UDim`/`Vector2`/`Vector3` constructors to component arrays.

### `Design.literal`
`literal(value: Literal) -> string` — Deterministic Luau literal serializer.

### `Design.parseScene`
`parseScene(source, library) -> Document` — Parses a literal Roblox3D scene module (direct return or local return, skipping prelude) for preview. No source writer; rejects tags, computed values and unsupported bindings.

### `Design.parseLiteral`
`parseLiteral(text: string) -> Literal` — Parses a plain-data Luau literal; raises on invalid input.

### `Design.render`
`render(document, library, context?) -> unknown` — Builds via `library`. `RenderContext`: `inputs`, `bindings: { [string]: Resolved }`, `outputs`, `slots`, `token`, `resolveToken` (takes precedence over `token`), `decorate`, `players`, `exclude(node) -> boolean`, `use`. `Resolved` holds `literal`, `value`, `readable`, `callback`, `slot`, `rows`, `template`, `node`, `key`. Supplying `bindings` (even `{}`) enables live `show`/`keyed` directives; omitting uses snapshot preview mode. Sources stay borrowed; failed mounts unwind normally.

### `Design.extend`
`extend(library, { kinds, prelude? }) -> Library` — Adds kinds (refuses duplicates) and deduplicates prelude lines.

### `design/roblox-3d-library`
`require(<compose>/src/design/roblox-3d-library)` exports `renderLayer`, `create(runtime, environment, sequences?)`, `schema()`, and types `Sequences`, `Environment` (avoids loading `design-editor`).

`renderLayer(construct, kind, label, fields, bindings?)` renders one native layer under the active owner (validates fields, picks part class, defaults `Anchored = true`, merges `bindings` with numeric children, applies designed props last).

### `Design.imports`
`imports(base, { [kindName]: { source, call, library?, prelude, save } }) -> Library` — Adds reusable Design components whose root name binds a required string value input (inputs -> fields, slots -> content, outputs -> events). Emits `Call(UI, { name = ..., ... })` with no wrapper. `RenderContext.use` subscribes to imported `source` readables. Editor `OpenDesign`/`CloseDesign` opens nested editing via `save(expected, generated)` (`Editor.nested()`).

### `Design.variants`
Plain-data delta from a base design (`schema = "compose-design-variant/1"`). See [design.md](../design.md#variants). Paths name nodes from root (`/`, `/Roof/Thatch`, `/Post#2`; escapes `~0..~3` for `~/#?`; row/root variant paths `/Stall?grand/Pillar`, `?/Body`).

- `apply(base, variant, library) -> Document`: copies base and applies steps in order. (1) `expect` checks kinds and counts (`"Block*2"`). (2) `remove` deletes subtrees (not root). (3) `change` edits `name`, `kind`, `unset`, `props`, `clear` and `node`. (4) `insert` adds into `into` with `first?` or `after?` (refuses `at`, assigns fresh ids). (5) Updates document `name`, `previews`, `contract`, `state`, `sequences`, `targets`, `typeImports`, `rootVariant` and `clear`. Base paths resolve before edits; value refs use finished paths or base ids.
- `diff(base, edited) -> Variant`: computes minimal variant with `expect` guards for all touched/referenced nodes and ancestors.
- `emit(variant) -> string`, `parse(source) -> Variant`: deterministic round-trip module format (bare simple literals, rejects unknown fields/schemas).
- `store(base: () -> string, delta: LinkStore, library, options?) -> LinkStore`: presents resolved design to `Design.link`/editor while persisting diffs to `delta` (never writes `base`).

### `Design.assets`
Semantic asset references (`asset:<id>` where `<id>` matches `[A-Za-z0-9][A-Za-z0-9._-]*`):

- `assets.needs(document, kinds?) -> { AssetNeed }`: depth-first list of `{ id, field, kind, node, nodeKind, size? }`.
- `assets.library(library, resolve) -> Library`: wraps builders to replace `asset:` literals with `resolve(id, field)` at build time (`nil` removes prop).
- `assets.semanticId(value) -> string?`: extracts `<id>` or `nil`.

### `Design.session`
`session(library, initial) -> Session` — Owns document, `selection` (ordered ids), `selected` (focused id or `""`), `problem` (refusal reason) and history. `select(id, mode?: "replace"|"toggle"|"range")`, `selectMany(ids)`. Group edits (`change`, `changeMany`, `rename`, `tag`, `bind`, `remove`, `duplicate`, `copy`, `paste`, `shift`, `move`, `wrap`, `unwrap`, `hide`, `lock`) commit atomically as one undo step (root cannot be wrapped/unwrapped/removed/duplicated/moved). Undo/redo restore selection.

### `Design.history`
`history(initial) -> History` — `{ current, commit, undo, redo, canUndo, canRedo }` retaining up to 100 immutable documents.

### `Design.link`
`link(session, store) -> Link` — `{ status, import() -> boolean, dispose() }`. Preserves document on conflicts/custom code until an explicit `import()` succeeds.
