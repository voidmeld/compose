# Design documents

Workflow for plain-data Design documents, reuse, variants and build-time emission. See [API reference](api/design.md#design) and [design-editor.md](design-editor.md).

Examples run by the gate: [`design-render.luau`](../examples/design-render.luau), [`design-imports.luau`](../examples/design-imports.luau), [`design-variants.luau`](../examples/design-variants.luau), [`design-build.luau`](../examples/design-build.luau).

## Capture references

Set `document.targets` on a new document or a `Design.document.copy` and validate before committing it to history. Each target has a unique lower camel case `id`, a `kind` of `"still"` or `"clip"`, and a relative `path` of up to 256 bytes with no parent segments. Use forward slashes. Optional fields are `view`, `sequence` (a declared sequence id), `audio` (only clips can enable it) and `note`. A variant replaces the whole list or clears it with `clear = { "targets" }`.

`Design.capturePlan(document, { "front", "side" }, library.space)` uses the views only when no targets are declared. The caller owns capture, file access and comparison.

## Document model and forms

A `Document` is plain data: a name, a `Contract` (`inputs` and `outputs`), and a tree of nodes (`id`, `kind`, `name`, `props`, `children`, plus structural `bind`, `when` and `$slot`). The application supplies the `Library` of kinds. Edit only through [`Design.document`](api/design.md#designdocument) so every document stays valid.

- **Document** (in memory): created by `Design.document`, `Design.parse`, or `Design.variants.apply`.
- **Source** (typed Luau + header): produced by `Design.emit` and read back without execution by `Design.parse` (byte-stable after first parse; custom code is refused).

## Reuse: imports

`Design.imports(library, { Kind = import })` exposes another Design as a kind (inputs -> fields, slots -> content fields, outputs -> events) emitting component calls without duplicating geometry. Use imports for shared parts whose internals stay fixed.

## Variants

Choose by where the variation lives:

| Difference | Mechanism | Selected |
| --- | --- | --- |
| Conditional child nodes on an enum | `Design.document.showWhen(..., options)` | Component call or per row |
| Alternate root or row root kind | [`setRootVariant` / `setRowVariant`](api/design.md#designdocument) | Component or row build |
| Overrides, removals, additions across a family | Variant module ([`Design.variants`](api/design.md#designvariants)) | Before render or emit |

A variant module (`schema = "compose-design-variant/1"`) addresses base nodes by name paths (`/Roof/Thatch`, `/Post#2`) so ids can change safely. `Design.variants.apply(base, variant, library)` returns a complete validated document; `Design.variants.diff(base, edited)` records a variant with `expect` guards (kind + sibling count for all touched/referenced nodes and ancestors).

- `apply` fails loudly if an expected node is missing, changed kind, changed sibling count, or an insertion anchor is missing. Unrelated base edits pass cleanly.
- If a base node is repurposed with the same name and kind, review its variants; if a new same-named sibling is added, re-record the variant.
- `Design.variants.store(base, delta, library)` lets `Design.link` or the editor edit a variant as a complete design while writing only the delta (reopen/import after base changes).

## Emit or render

Prefer `Design.emit` at build time for shipped games (typed `Props`, zero parse/interpret overhead). Use `Design.render` for editor previews, hot reload or dynamic data.

### The build-time workflow

1. Check in base designs (emitted source) and variant modules; keep generated views out of version control.
2. In your build script, plan views with [`authoring/design-views`](api/authoring.md#authoringdesign-views) and write/check with [`Author.bake.outputs`](api/authoring.md#authorbake):

```luau
local files = DesignViews.designViews { library = library, designs = designs }
local report = Author.bake.outputs({ directory = "build/views", files = files, prune = true }, mode)
```

3. Run with `"write"` before building; run with `"check"` in CI and fail if `report.stale` or `report.extra` is nonempty. See [`examples/design-build.luau`](../examples/design-build.luau).
