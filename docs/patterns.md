# Geometric patterns

`src/design/patterns` plans pure 3D instance layouts for the 3D editor and host adapters without creating instances or reactive state. `rows(properties)` returns stable `{ id, name, position, rotation, size, color, visible }` records (max 500 instances); `fields` describes those records for templates.

- **Modes**: `linear` (`count`, `spacing`), `radial` (`count`, `radius`, optional radian `phase`), or `grid` (`columns`, `rows`, centered `extent`, row/column `order`, optional `fit = true` dividing span minus `gap` while keeping authored Y).
- **Placement & variants**: `position`, degree `rotation`, `size`, and hex/RGB `color` set defaults. Up to 32 `variants` override offsets, rotations, sizes, colors, display names, or `visible = false` (default `true`, for sparse templates). `variantBy = "sum"` indexes by grid column + row (default: instance index). `namePattern` accepts one or two integer placeholders (e.g. `%02d`); `indexOrigin` defaults to 1. Invalid values raise.
- **3D `Pattern` & `Fragment`**: `Pattern` authors one `render` template whose membership rebuilds with the document. Use `Fragment` as the template for multi-part repeated items (its transform composes before each child; previewed as a Model with an editor-only pivot, flattened by host adapters without extra game instances). Use `Model`/`Folder` when the group belongs in the built tree.

## Architectural part plans

```luau
local Kit = require "@compose/src/design/roblox-3d-library"
local wall = Kit.parts("masonry", { count = 6, courses = 4, width = 2, height = 1 })
for _, row in wall do
    local fields = Kit.decorative({ size = vector(row.size), transform = frame(row.position, row.rotation) })
    Kit.renderLayer(construct, "Part", row.name, fields)
end
```

Supply your native vector and frame converters (angles in degrees) and constructor.
Plans use the usual Pattern rows, up to 500 parts. Position translates the local
origin, color defaults to white and prefix defaults to the kind. Count and courses
default to one. Width, height, depth and thickness default to 4, 3, 1 and 0.25.

| Kind | Geometry |
| --- | --- |
| bay | Count spans along X with shared posts of the given height and top beams above them |
| timber | Count upright posts spaced by width along X, starting at the origin |
| arch | Count tangent blocks (at least three) on a semicircle of diameter width centered at the origin in XY |
| roof | Count pairs of slopes along Z, ridge along Z at height, each pair spanning width and advancing by depth |
| masonry | Count bricks across X per course, alternating half ends to keep the width fixed. Height is per course |
