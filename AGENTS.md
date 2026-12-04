# Compose maintainer guide

Compose is a scene composition library for Luau. It owns finite scene trees through a host-neutral protocol.

First, run `git status --short` to inspect current work.

## Where things are

| Task and owner | Search from the repository root |
| --- | --- |
| Compose scenes and manage ownership · [API](docs/api.md), [implementation](src/core/init.luau), [specification](tests/lifecycle/context.verify.luau) | `git ls-files 'src/core/init.luau' 'tests/lifecycle/context.verify.luau'` |
| [Author a project](authoring/README.md) · [source](authoring/bake.luau), [check](tests/authoring/bake.lute.verify.luau) | `git ls-files 'authoring/bake.luau' 'tests/authoring/bake.lute.verify.luau'` |
| [Edit a design](docs/design-editor.md) · [source](src/design-editor/init.luau), [check](tests/design/editor.lute.verify.luau) | `git ls-files 'src/design-editor/init.luau' 'tests/design/editor.lute.verify.luau'` |
| [Bind engine nodes](docs/roblox.md) · [source](src/roblox/init.luau), [check](tests/roblox/event-ownership.verify.luau) | `git ls-files 'src/roblox/init.luau' 'tests/roblox/event-ownership.verify.luau'` |
| [Update reactive values](docs/reactive.md) · [source](src/core/init.luau), [check](tests/reactive/contract.verify.luau) | `git ls-files 'src/core/init.luau' 'tests/reactive/contract.verify.luau'` |
| Adopt the library · [quickstart](docs/quickstart.md), [consumer skill](.agents/skills/compose/SKILL.md), [task index](README.md) | `git ls-files 'examples/*.luau'` |
| Change contributor instructions · [policy](tools/agentic.policy), [checker](tools/check-agentic.luau) | `rg -n 'missing-route' tools/check-agentic.luau` |
| Validate a change · [Gate](tools/gate.luau) | `rg -n 'agentic' tools/gate.luau` |

## Rules

Follow the [contribution rules](CONTRIBUTING.md#rules) before editing.

## Repository

Follow the [submission procedure](CONTRIBUTING.md#pull-requests).
