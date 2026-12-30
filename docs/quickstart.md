# Quickstart

A component returns scene content; a host applies node operations; an owner disposes nodes and subscriptions on teardown.

## Setup

[Install Compose](../README.md#install) with Rokit and Lute. Require `@compose/src/core` and `@compose/test-scene`.

## Build, update and verify

Follow the [counter](../README.md#example) or run [its source](../examples/quickstart.luau) with the example suite.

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

`playerGui.Overlay` stays borrowed; disposal removes only added children. Components must not create nested mounts or manually parent/destroy nodes. Next: [ownership.md](ownership.md), [structure](api/structure.md#structure), [`examples/README.md`](../examples/README.md).
