# Scenes

Guide to existing nodes, 3D scene trees and engine-free tests. See [API reference](api.md), [ownership.md](ownership.md) and [roblox.md](roblox.md).

## Decorating existing nodes

- `runtime.decorate(node, props)` binds properties, attributes and events under the [active owner](ownership.md#the-ambient-owner) without changing custody (rejects children with `props/decorate-has-children`). Unmentioned props/events stay active; on borrowed nodes, disposal resets written properties to class defaults.
- `runtime.adopt(node)` transfers destruction custody to Compose (see [node custody](ownership.md#node-custody)).
- `runtime.borrow(node)` restores or asserts external custody. Mount targets keep their custody ([ownership.md](ownership.md#a-mount-target-keeps-the-custody-it-has)).

```luau
runtime.decorate(part, {
    Transparency = function(use) return if use(highlighted) then 0 else 0.5 end,
    [Compose.event("Touched")] = onTouched,
})
```

## Building a 3D scene

`runtime.constructors` creates any Roblox class by name (`Host.Part "Base" { ... }`). Select non-numeric animation codecs via [`runtime.motion`](api/context.md#runtimemotion) (see [animatable types](roblox.md#what-is-animatable)).

```luau
local Host = runtime.constructors
local cframeMotion = runtime.motion(assert(ComposeRoblox.codecs().CFrame))
local base = Host.Part "Base" { Anchored = false, CFrame = cframeMotion.spring(function(use) return use(pos) end, { period = 0.25 }) }
local top = Host.Part "Top" { Anchored = false }
return Host.Model "Assembly" {
    base, top,
    Host.WeldConstraint { Part0 = Compose.static(base), Part1 = Compose.static(top) },
    Host.PointLight "Glow" { Brightness = function(use) return if use(lit) then 2 else 0 end, Color = tint },
}
```

Wrap owned nodes passed under string keys (like `Part0`/`Part1`) in `Compose.static(...)` to avoid `props/child-under-string-key`, and build welds after both parts exist.

## Testing without an engine

Use [the simulated engine](roblox.md#the-simulated-engine) via [`RobloxEmulator.create`](api/hosts.md#robloxemulatorcreate) (see [simulation limits](roblox.md#what-the-simulation-cannot-check) and [`examples/roblox-emulator.luau`](../examples/roblox-emulator.luau)). Call `environment.step(delta)` to advance virtual time and fire `Heartbeat` for springs, tweens and timelines, then inspect with `environment.propertyOf(node, prop)`.
