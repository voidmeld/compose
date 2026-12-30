# Compose

A reactive UI and scene library for Roblox, written in strict Luau.

Describe a UI or 3D scene with functions. Bind properties and children to cells and Compose updates only their dependents, without tree diffing or per-frame rebuilds. Each owner releases its instances, connections and subscriptions newest first.

Start with the [quickstart](docs/quickstart.md). Components run in Roblox Studio and in plain Lute with a test host. Your application supplies controls, themes, navigation, rules, data, networking, storage, assets and the game loop.

## What is inside

| Area | What it provides | Reference |
| --- | --- | --- |
| Reactive state | Cells that hold a value, formulas that derive one, watches that react, batching and settling | [Reactive state](docs/api/reactive.md#reactive-state) |
| Ownership | Owners that release instances, connections and subscriptions together, in order | [Ownership](docs/api/ownership.md#ownership) |
| Composition | Constructors for any instance class, property binding, events, mounting into a target | [Composition](docs/api/composition.md#composition) |
| Structure | Conditional children, keyed lists with reuse, ordered collections, portals, slots | [Structure](docs/api/structure.md#structure) |
| Context and animation | Shared resources down the tree, springs and tweens driven by frames | [Context](docs/api/context.md#context) |
| Diagnostics | Named errors with a fix, retention and work counters, a scene inspector | [Diagnostics](docs/api/diagnostics.md#diagnostics) |
| Roblox host | Instances, datatypes, viewport and input bound to the engine | [Roblox](docs/api/hosts.md#srcroblox) |
| Test host | A scene host that runs with no engine, for tests and benchmarks | [Test hosts](docs/api/hosts.md#test-scene) |
| Design | Visual documents that compile to components, and a visual editor for them | [Design](docs/api/design.md#design), [Design editor](docs/api/design-editor.md#design-editor) |
| Authoring | Build-time generation of content, layouts and project trees | [Authoring](docs/api/authoring.md#authoring-project-trees) |

## Example

The [runnable counter](examples/quickstart.luau) mounts a panel on the test host. Its label tracks the count through `use`.

```luau
local Compose = require "@compose/src/core"
local test = require("@compose/test-scene").create()
local runtime = Compose.createRuntime(test.adapter)
local count = Compose.cell(0)
local dispose, root = runtime.mount(function()
	return runtime.constructors.Panel {
		Title = "Clicks",
		Label = function(use): string
			return ("clicked %d times"):format(use(count))
		end,
	}
end, test.root)

count:set(3)
runtime:settle()
assert(test.propertyOf(root, "Label") == "clicked 3 times")
dispose()
```

Only the label changes. Disposing releases the panel, binding and other owned resources. On Roblox, the same constructors create real instances. See [examples](examples/README.md).

## How it fits together

| Surface | Purpose |
| --- | --- |
| [`src/core`](src/core) | State, ownership, scene construction, collections, animation and scheduling. No engine dependency. |
| [`src/roblox`](src/roblox) | The Roblox host: instances, datatypes, viewport and input. |
| [`test-scene`](test-scene) | Test hosts that run without an engine. Outside `src`, so a place never ships it. |
| [`src/design`](src/design) | Design documents, sessions and source files. |
| [`design-editor`](design-editor) | The visual editor and its libraries for 2D and 3D scenes. Outside `src`; a Studio authoring project mounts it beside `src`. |
| [`authoring`](authoring) | Content checks and file generation at build time. |
| [`checks`](checks) | The optional consumer lint rule for Lute. Outside `src`, so a place never ships it. |

The Roblox and test hosts implement the same [host protocol](docs/host-protocol.md).

## Install

Compose installs with Lute's package manager and needs Lute `1.0.1-nightly.20261120` or newer.
Pin an exact commit in your `pkg.luau`:

```luau
return {
	package = {
		dependencies = {
			compose = { sourceKind = "github", source = "https://github.com/voidmeld/compose", rev = "<commit>" },
		},
	},
}
```

Run `lute pkg install --vendor`, ignore `.lpm/`, and alias the vendored copy in `.config.luau`:

```luau
return { luau = { aliases = { compose = "./.lpm/compose@<commit>" } } }
```

Then require the public roots, such as `@compose/src/core`. For Rojo, mount
`.lpm/compose@<commit>/src` with one `$path`, or use the shipped `default.project.json`.
`src` holds only the runtime; see [Mount `src`](docs/roblox.md#mount-src). The
[Compose skill](.agents/skills/compose/SKILL.md) describes adopting it in a repository.

## Documentation

| Task | Document |
| --- | --- |
| Build your first component | [Quickstart](docs/quickstart.md) |
| Run complete examples | [Examples](examples/README.md) |
| Find public calls, types and errors | [API reference](docs/api.md) |
| Control resource lifetimes | [Ownership](docs/ownership.md) |
| Read state and schedule updates | [Reactive state](docs/reactive.md) |
| Animate values and run work on every frame | [Animation and frames](docs/animation.md) |
| Author, vary and build designs | [Design documents](docs/design.md) |
| Implement a host | [Host protocol](docs/host-protocol.md) |
| Use the Roblox host | [Roblox](docs/roblox.md) |
| Build or test a scene | [Scenes](docs/scenes.md) |
| Check consumer ownership and names | [Consumer source checks](docs/checking.md) |
| Use the visual editor | [Design editor](docs/design-editor.md) |
| Plan repeated 3D parts with Pattern | [Geometric patterns](docs/patterns.md) |
| Generate content, layouts and project trees | [Build-time authoring](authoring/README.md) |
| Measure time and memory | [Benchmarks](docs/benchmarks.md) |
| Run checks in Roblox Studio | [Engine verification](verification/roblox/README.md) |
| Change this repository | [Maintainer guide](AGENTS.md) and [contributing](CONTRIBUTING.md) |

## Performance

The [Luau library benchmarks](https://github.com/voidmeld/luau-library-benchmarks)
repository compares Compose with other libraries on the same workloads:
[results](https://github.com/voidmeld/luau-library-benchmarks/blob/main/docs/scene-composition/headless-results.md)
and [method](https://github.com/voidmeld/luau-library-benchmarks/blob/main/docs/scene-composition/method.md).
Every change to this repository is also compared with its base on the same runner for
time and retained memory; see [benchmarks](docs/benchmarks.md).

## Compatibility

The supported unit is an exact commit. The package version follows
[semantic versioning](https://semver.org) at `0.x`, so a minor release may change a contract;
[CHANGELOG.md](CHANGELOG.md) records releases. Compose supports Lute `1.0.1-nightly.20261120`
or newer. Its gate runs on the version that `rokit.toml` pins.
Exported declarations and documented error names are contracts, and a contract changes
together with its consumers. Modules under `src` that the API reference does not list are
internal. Source analysis uses Luau Solver V2, including read-only types.

## License

Copyright (c) 2026 voidmeld. [MIT License](LICENSE). The repository contains no
third-party source. Its only development dependency, Verify, is pinned in
[pkg.luau](pkg.luau) and [pkg.lock.luau](pkg.lock.luau).
