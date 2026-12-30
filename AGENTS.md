# Compose maintainer guide

Compose is a scene composition library for Luau. It owns finite scene trees through a host-neutral protocol.

## Where things are

| Task and owner | Search from the repository root |
| --- | --- |
| Compose scenes and manage ownership · [API](docs/api.md), [implementation](src/core/init.luau), [specification](tests/lifecycle/context.verify.luau) | `rg -n "createSharedResource|geometry" src/core/init.luau` |
| [Author a project](authoring/README.md) · [source](authoring/bake.luau), [check](tests/authoring/bake.lute.verify.luau) | `rg -n "planFor" authoring/bake.luau` |
| [Edit a design](docs/design-editor.md) · [source](design-editor/init.luau), [check](tests/design/editor.lute.verify.luau) | `rg -n "devices" design-editor/init.luau` |
| [Bind engine nodes](docs/roblox.md) · [source](src/roblox/init.luau), [check](tests/roblox/event-ownership.verify.luau) | `rg -n "sharedHost" src/roblox/init.luau` |
| [Animate and run frame work](docs/animation.md) · [source](src/core/runtime/on-frame.luau), [check](tests/runtime/on-frame.verify.luau) | `rg -n "onPhase" src/core/frames.luau` |
| [Vary and build designs](docs/design.md) · [source](src/design/variants.luau), [check](tests/design/variants.verify.luau) | `rg -n "local function diff" src/design/variants.luau` |
| [Update reactive values](docs/reactive.md) · [source](src/core/init.luau), [check](tests/reactive/contract.verify.luau) | `rg -n "Compose.selector|Compose.sharedCell" docs/reactive.md` |
| Adopt the library · [quickstart](docs/quickstart.md), [consumer skill](.agents/skills/compose/SKILL.md), [task index](README.md) | `ls examples` |
| Change contributor instructions · [policy](tools/agentic.policy), [checker](tools/check-agentic.luau) | `lute run tools/check-agentic.luau tools/agentic.policy` |
| Validate a change · [Gate](tools/gate.luau) | `lute run tools/gate.luau` |

## Rules

Follow the [contribution rules](CONTRIBUTING.md#rules) before editing.

## Repository

Follow the [submission procedure](CONTRIBUTING.md#pull-requests).
