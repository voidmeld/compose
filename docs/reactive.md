# Reactive state

Cells hold state, formulas derive values, and reactors schedule updates.

## The protocol

Every reactive function takes `use` to track reads, while `:peek()` reads a value without subscribing.

```luau
local progress = Compose.cell(100)
local percent = Compose.formula(function(use) return use(progress) / 100 end)
runtime:watch(function(use) print(use(percent)) end, "progress readout")
progress:set(90)
progress:update(function(v) return v - 10 end)
```

Bind readables directly (`Text = progress`) or transform them (`Text = function(use) ... end`). Use `Compose.sharedCell` for module-scope state and `Compose.accumulator` for event reduction ([API reference](api/reactive.md#composesharedcell)).

## Graph, lifetimes and propagation

[`src/core/reactive/graph.luau`](../src/core/reactive/graph.luau) connects producers (cells, formulas) and consumers (formulas, watches) via doubly-linked subscriber lists (O(1) removal, first-read order).

- **Lifetimes**: edges keep both ends alive. Disposing a watch releases its edges; re-runs drop unread dependencies. Formulas created under an owner dispose with it; unowned formulas use `formula:dispose()` (later reads raise `reactive/disposed-formula`).
- **Zero-alloc re-reads**: unchanged read order reuses existing dependency edges without allocation.
- **Change propagation**: writes bump an integer version counter (no `os.clock` in core) and mark direct dependents `DIRTY`, indirect `CHECK`. `CHECK` refreshes upstream versions and skips evaluation if unchanged (glitch-free diamonds). Equal formula results do not advance versions. Sole queued terminal bindings coalesce repeated writes.
- **Keyed routing**: use [`Compose.selector`](api/reactive.md#composeselector) to share one subscription across many key equality checks.

## Reactors

Each reactor has its own queue, batch depth and drain (`runtime:batch`, `runtime:settle`, `runtime:pending`). Each runtime owns one reactor; `Compose.createOwner(reactor)` attaches an owner to it. A batch or error in one reactor never blocks another. Cells belong to no reactor; writes outside a batch settle all reached reactors.

- **Shared frame clock**: runtimes sharing a host share one frame clock (`ComposeRoblox.createRuntime()` reuses the cached ambient host; pass an explicit engine to isolate). Idle hosts keep zero listeners. Verified by [`tests/lifecycle/shared-frames.verify.luau`](../tests/lifecycle/shared-frames.verify.luau).
- **Contract**: watches see coherent state after the outermost batch, and multiple changes coalesce to one queue entry. Writes during a watch can re-queue it, while runaway cascades raise. Errors clear queue and batch state before raising. Failed formulas re-raise until an upstream dependency changes, keeping dependencies attached for recovery.
- **Batches are not transactions**: writes made before a batch body raises remain committed.

## Measuring and tests

Count work with [work counters](api/diagnostics.md#composesetworkcounters), trace causes with [`Compose.profile`](api/diagnostics.md#composeprofile), and measure time with [benchmarks.md](benchmarks.md). Guarantees are pinned by [`contract.verify.luau`](../tests/reactive/contract.verify.luau), [`shared-cell.verify.luau`](../tests/reactive/shared-cell.verify.luau), [`accumulator.verify.luau`](../tests/reactive/accumulator.verify.luau) and [`falsifiers.verify.luau`](../tests/reactive/falsifiers.verify.luau).
