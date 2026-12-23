# Quickstart

A component returns scene content; a host applies node operations; an owner disposes nodes and subscriptions on teardown.

## Setup

1. Pin Lute `1.0.1-nightly.20261120` or newer with Rokit.
2. Add `compose = { sourceKind = "github", source = "https://github.com/voidmeld/compose", rev = "<commit>" }` to `pkg.luau`.
3. Run `lute pkg install --vendor` and alias `compose = "./.lpm/compose@<commit>"` in `.config.luau`.
4. Require `@compose/src/core` and `@compose/test-scene`.

## Build, update and verify

See [`examples/quickstart.luau`](../examples/quickstart.luau): create a scene (`TestScene.create()`), create a runtime (`Compose.createRuntime(test.adapter)`), bind `Host = runtime.constructors`, create a cell (`Compose.cell(0)`), mount (`runtime.mount(component, test.root)`), update (`count:set(3)`, `runtime:settle()`), inspect (`test.propertyOf(root, "Label")`), and call `dispose()`. Run all examples:

```bash
lute run tools/gate.luau --file tests/examples/examples.verify.luau
```

## Root operations and syntax

- One root node: `runtime.mount(component, target)`
- Sibling nodes or structural directive (`show`, `keyed`, `OrderedCollection`): `runtime.mountFragment(fragment, target)`
- Dot syntax for composition (`runtime.mount`, `runtime.create`, `runtime.decorate`); colon syntax for runtime controls (`runtime:batch`, `runtime:settle`) and cells (`:set`, `:update`, `:peek`).

## Bind state

Track dependencies through `use` ([reactive protocol](reactive.md#the-protocol)); changes update bound properties without rebuilding the scene. Bind readables directly (`Label = count`), transform with `function(use) ... end`, or read untracked with `count:peek()`. Keep per-instance state inside components; pass readables for reactive props and plain values for fixed props.

## Use Roblox

```luau
local runtime = ComposeRoblox.createRuntime()
local Host = runtime.constructors
local progress = Compose.cell(100)
local dispose = runtime.mount(function()
    return Host.Frame { Size = function(use) return UDim2.new(use(progress) / 100, 0, 0, 8) end }
end, playerGui.Overlay)
```

`playerGui.Overlay` stays borrowed; disposal removes only added children. Components must not create nested mounts or manually parent/destroy nodes. Next: [ownership.md](ownership.md), [structure](api.md#structure), [`examples/README.md`](../examples/README.md).
