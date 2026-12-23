# Geometric patterns

`src/design/patterns` plans pure 3D instance layouts for the 3D editor and host adapters without creating instances or reactive state. `rows(properties)` returns stable `{ id, name, position, rotation, size, color, visible }` records (max 500 instances); `fields` describes those records for templates.

- **Modes**: `linear` (`count`, `spacing`), `radial` (`count`, `radius`, optional radian `phase`), or `grid` (`columns`, `rows`, centered `extent`, row/column `order`, optional `fit = true` dividing span minus `gap` while keeping authored Y).
- **Placement & variants**: `position`, degree `rotation`, `size`, and hex/RGB `color` set defaults. Up to 32 `variants` override offsets, rotations, sizes, colors, display names, or `visible = false` (default `true`, for sparse templates). `variantBy = "sum"` indexes by grid column + row (default: instance index). `namePattern` accepts one or two integer placeholders (e.g. `%02d`); `indexOrigin` defaults to 1. Invalid values raise.
- **3D `Pattern` & `Fragment`**: `Pattern` authors one `render` template whose membership rebuilds with the document. Use `Fragment` as the template for multi-part repeated items (its transform composes before each child; previewed as a Model with an editor-only pivot, flattened by host adapters without extra game instances). Use `Model`/`Folder` when the group belongs in the built tree.
