# Design documents

This guide owns the Design workflow: the document model, reuse, variants, and the choice between rendering a
document and emitting a module from it. The [API reference](api.md#design) owns every signature, field and failure.
The [design editor guide](design-editor.md) owns the visual editor.

| Task | Example the gate runs |
| --- | --- |
| Author, emit, parse and render one document | [`design-render.luau`](../examples/design-render.luau) |
| Reuse a design as a kind, and select a root by an enum | [`design-imports.luau`](../examples/design-imports.luau) |
| Keep a family of designs as one base and small variants | [`design-variants.luau`](../examples/design-variants.luau) |
| Generate view modules at build time, with a stale check | [`design-build.luau`](../examples/design-build.luau) |

## The document model

A `Document` is plain data: a name, a contract and a tree of nodes.

- The **library** names the kinds a node can have. A kind declares its fields, how it holds children, the source call
  that the writer emits and a `build` function that renderers call. The application supplies the library.
- The **contract** declares what the component takes and reports: `inputs` (values, readables, cells, lists, slots and
  nodes) and `outputs` (callbacks).
- A **node** has an id, a kind, a name, `props` and children. Each prop holds one `Value`: a literal, an input,
  an item field of the enclosing row, an output, a token, a state or a node reference.
- **Structure** is data too. `bind` repeats a row for each item of a list, `when` shows a child conditionally,
  and a slot child calls a factory that the caller supplies.

Edit a document only through `Design.document`. Every edit returns a validated copy, so a document that exists is valid.
A document holds at most 500 nodes and 32 levels.

## Two forms of one design

| Form | What it is | Produced by |
| --- | --- | --- |
| Document | Plain data in memory | `Design.document.new` and its edit calls, `Design.parse`, `Design.variants.apply` |
| Source | A typed Luau component with a plain-data header | `Design.emit` |

`Design.parse(Design.emit(document))` returns the same design, and emitting it again returns the same bytes.
The parser reads source without running it. Source that is not in the emitted form is custom code, and the parser refuses it.

## Reuse: imports

`Design.imports(library, { Kind = import })` adds another design as a kind of the library.
The imported design keeps its own source. Its inputs become the kind's fields, its slot inputs become content fields
and its outputs become event fields. An assembly then places it like any other kind, and its emitted source calls the imported component.

Use an import when the same part appears inside several designs. An import cannot change the inside of the part.

## Variants

Three mechanisms cover designs that are nearly the same. Choose by where the difference lives.

| The difference | Mechanism | Selected |
| --- | --- | --- |
| A few nodes appear for some options of an enum | An enum condition: `Design.document.showWhen(document, library, id, input, options)` | When the component is called, or per row for an item field |
| The root, or a row's root, is another kind | [`setRootVariant` and `setRowVariant`](api.md#designdocument) | When the component or the row is built |
| Property values, removed nodes and added nodes across a family | A variant module: [`Design.variants`](api.md#designvariants) | Before rendering or emitting |

### One base and its variant modules

A variant module records how one design differs from a base design. It holds only the differences:

```luau
return {
    schema = "compose-design-variant/1",
    name = "StallBakery",
    change = { ["/Sign"] = { props = { text = "Bread" } } },
    remove = { "/Awning" },
    insert = { { into = "/", at = 2, node = { kind = "Label", name = "Oven", props = { text = "Warm" } } } },
}
```

`Design.variants.apply(base, variant, library)` returns the complete, validated document.
That document is an ordinary design: render it, emit it or open it in the editor.

- A variant addresses a node by the names on its path from the root, such as `/Roof/Thatch`.
  Node ids change when source is read again, and names do not. A second sibling with the same name is `/Post#2`.
- A property override needs no input. The base stays free of inputs that exist only to vary it.
- Adding a node to the base does not disturb its variants. Removing or renaming a node that a variant changes makes
  `apply` fail and name the path, so a stale variant cannot build silently.
- `Design.variants.diff(base, edited)` records an edited design as a variant. Applying the result rebuilds that design.

A variant module costs about as much as the difference it records. A design that shares little with the base is
smaller as its own design. The node limit applies to each resolved design, not to the family, so a base of ordinary
size supports any number of variants.

### Edit a variant in the editor

`Design.variants.store(base, delta, library)` wraps the store of a variant module as the store of a complete design.
Pass it to `Design.link` or to an editor. The editor shows and edits the resolved design, and each save writes only the
variant module. The base source is never written.

## Emit or render

Both routes build the same nodes through the same library.

| | Emit at build time | Render at run time |
| --- | --- | --- |
| Call | `Design.emit`, then `require` the module | `Design.render(document, library, context)` |
| Ships | A typed Luau module that calls the library's controls | The document, or source and the reader |
| Run-time work | None before the component runs | Reading and validating the source, then interpreting the document |
| Type checking | The module has a typed `Props` | Inputs are checked when the design renders |
| Use for | Game interface and scenes whose designs are fixed at build time | Editor previews, hot reload, and designs that arrive as data |

Prefer emitted modules in a shipped game. Render a document when the design is not known at build time.

### The build-time workflow

1. Check in the base designs as emitted source, and the variants as variant modules. Do not check in the generated views.
2. In a build script, plan the views with [`authoring/design-views`](api.md#authoringdesign-views) and write them with
   [`Author.bake.outputs`](api.md#authorbake):

   ```luau
   local files = DesignViews.designViews { library = library, designs = designs }
   local report = Author.bake.outputs({ directory = "build/views", files = files, prune = true }, mode)
   ```

3. Run the script with mode `"write"` before the build, and ignore the output directory in version control.
4. Run it with mode `"check"` in the gate. `report.stale` lists views whose inputs changed since the last write,
   and `report.extra` lists views that no design produces any more. Fail the gate when either is not empty.

The application supplies the library, so the script belongs to the application.
[`design-build.luau`](../examples/design-build.luau) is a complete script.
