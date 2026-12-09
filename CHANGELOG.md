# Changelog

Compose follows [semantic versioning](https://semver.org). While the version is `0.x`, a minor
release may change a public contract.

## Unreleased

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
