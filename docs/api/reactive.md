# Reactive state API

[API reference](../api.md)

## Reactive state

See [reactive.md](../reactive.md). Reactive bodies receive `use` (tracked read); outside a body, use `:peek()` (untracked).

### A value, or a source of one
- `Compose.Value<T>`: cell or formula. Read with `:peek()`; write a cell with `:set(v)` or `:update(fn)` (formulas refuse writes).
- `Compose.ReadOnlyValue<T>`: read-only side, accepting both cells and formulas.
- `Compose.Input<T>`: plain `T`, `ReadOnlyValue<T>`, or `(use: Use) -> T`.
- `Compose.Source<T>`: `ReadOnlyValue<T>` or `(use: Use) -> T` (no plain `T`).

### Type checking
See [`../CONTRIBUTING.md#rules`](../../CONTRIBUTING.md#rules). Dynamic host properties and decoded input stay `unknown` until validated. Annotate `use: Compose.Use` when passing a body where a `Source`/`Value` union is expected, use `lazyCell` to defer initializers, and annotate table literals (e.g. empty `initial` or `OrderedCollectionLayout`) when inference cannot resolve a union.

### `Compose.cell`
`cell(initial, equals?) -> Cell` — Writable reactive value. Stores a function argument without calling it. `equals` defaults to `==`; equal writes are suppressed without marking downstream or running watches.

### `Compose.lazyCell`
`lazyCell(initialize, equals?) -> Cell` — Calls `initialize` on first read or write and caches the result. `:update` reads the initialized value first. Same yield checks, comparison, ownership and write rules as `cell`.

### `Compose.sharedCell`
`sharedCell(initial, equals?) -> Cell` — Module-scope cell for deliberate process-wide state or exported reactive APIs. Needs no owner; disposal is not expected. Identical runtime behavior to `cell`; declares intent for consumer lint.

### `Compose.formula`
`formula(body, equals?) -> Formula` — Cached derived value; `body(use)` runs on first read and recomputes only when dependencies change. Equal results (`equals`, default `==`) suppress downstream notifications before scheduling consumers. Body errors stay with the reader.

- Created under an active owner: releases upstream dependencies on teardown or failed-build unwind.
- Reading an existing formula from another owner borrows it without transferring ownership.
- Outside an owner: manage via `formula:dispose()` (also valid on owned formulas, detaching cleanup immediately).
- Disposal is idempotent, clears dependencies/body/comparator/cache, runs no callbacks, and makes later `:peek()`/`use()` raise `reactive/disposed-formula`.

### `Compose.selector`
`selector(source: ReadOnlyValue<K>) -> (key: K) -> ReadOnlyValue<boolean>` — Owner-bound keyed projection comparing by table-key identity (`rawequal`, no metamethods). Same key returns the same readable; keys may be any table key or `nil`. Subscribes once to `source` and invalidates only old/new keys before watches drain. Requires an active owner; teardown releases the subscription (source stays borrowed), and later reads/requests raise `reactive/disposed-selector`. Source errors propagate and recover on subsequent source change.

### `Compose.map`
`map(source: ReadOnlyValue<T>, transform: (T) -> R) -> (use: Use) -> R` — Single-source transform body. Bound directly to a property on a new node, it uses the direct-binding path (writes `transform(value)` without dependency tracking or a watch run). `transform` must read no other reactive state.

`lute run tools/compile-map.luau --binding Compose build/client/*.luau` (`--check` for dry-run) rewrites single-return function expressions that call `use` once on an immutable local into `map` calls on build output.

### `Compose.watch`
`watch(body, label?) -> dispose` — Runs `body(use)` synchronously now and on dependency changes. Requires an active owner (otherwise use `Compose.owner.watch(owner, body, label?)` or `runtime:watch(body, label?)`). Returned disposer stops it early; owner disposal also stops it. Resources created inside follow [per-run cleanup](ownership.md#composecleanup). `label` names the watch during [`Compose.profile`](diagnostics.md#composeprofile) (not retained when off).

To react to changes only, gate the synchronous first run with a boolean flag; writes later in the same batch trigger a re-run when the batch settles.

### `Compose.accumulator`
`accumulator { from, reduce, initial?, equals? } -> Readable` — Subscribes to `from` under the active owner, calling `reduce(previous, event)` immediately with `from`'s initial value and on each change (previous state read is untracked). Two writes to `from` in one batch yield one change. Equal results (`equals`, default `==`) suppress downstream updates. If `reduce` raises, the event is dropped, previous state/subscription stay, and the error reports as a watch failure.

### `Compose.reactor`
`reactor.create() -> Reactor`, `reactor.batch(r, body)`, `reactor.settle(r)`, `reactor.pending(r) -> number` — Isolated scheduling domain with its own queue, batch depth and drain. Pass to `Compose.createOwner(reactor)`. Writes outside a batch settle every reached domain before returning; `batch` nests; `settle` is a no-op inside a batch. Needs no host (use directly for server stores, simulations or tests).

### `Compose.sample`
`sample(source) -> value` — Untracked read of a cell, formula or body (prefer `x:peek()` for one value). Raises `reactive/not-a-source` for non-sources and `reactive/not-a-node` (naming `Compose.sample`) if a body reads a non-reactive value.

### `Compose.isValue`
`isValue(value) -> boolean` — True for registered cells, formulas and selector projections; false for ordinary tables.
