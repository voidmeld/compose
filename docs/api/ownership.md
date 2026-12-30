# Ownership API

[API reference](../api.md)

## Ownership

### `Compose.createOwner`
`createOwner(reactor?) -> Owner` — Creates a root owner (plain record with `parent` and `reactor`) that the caller must dispose via `Compose.owner.dispose`. Inside a tree, prefer `Compose.owner.createChild(owner)`. In entry points, prefer [`Compose.withRootOwner`](#composewithrootowner) or [`Compose.createRootOwner`](#composecreaterootowner). See [ownership.md](../ownership.md).

### `Compose.owner`
Operations taking `owner` as first argument:

| Function | Behavior |
| --- | --- |
| `own(owner, dispose, afterDispose?) -> Dispose` | Registers cleanup; returned function detaches and runs early. |
| `adopt(owner, dispose)` | Registers cleanup released only by the owner. |
| `watch(owner, body, label?, afterDispose?) -> Dispose` | Runs an owner-held watch. |
| `watchStatic(owner, readable, body, afterDispose?) -> Dispose` | Runs `body` with each value of one readable. |
| `watchTerminal(owner, body, afterDispose?) -> Dispose` | Runs a watch that creates no child owners. |
| `createChild(owner) -> Owner` | Creates a child owner released with `owner`. |
| `dispose(owner)` | Releases registrations newest-first, exactly once. |
| `isDisposed(owner) -> boolean` | True if released. |
| `size(owner) -> number` | Count of live registrations. |
| `checkpoint(owner) -> token` | Marks current registration watermark. |
| `rollbackTo(owner, token)` | Releases registrations after `token`, newest-first. |
| `guardWith(owner, boundary)` | Routes later watch failures to `boundary.report`. |

### `Compose.withOwner`
`withOwner(owner, body) -> ...` — Activates `owner` for `body`, restoring on return or raise. Activations are per-thread; yielding bodies keep their owner on resume. Unbound threads inherit only an unambiguous owner from a resumer; competing resumer owners raise `owner/no-active-owner` (resolve with `bindOwner` or `withOwner`). See [ownership.md](../ownership.md#which-owner-is-active-exactly).

### `Compose.bindOwner`
`bindOwner(body) -> closure` — Captures the active owner and activates it whenever the closure runs (for host callbacks, events, deferred work). Raises `owner/no-active-owner` if none active, `owner/bind-body-not-a-function` if `body` is not a function. Forwards args/returns/raises. Does not extend lifetime: on a disposed owner, late registrations dispose immediately.

### `Compose.withRootOwner`
`withRootOwner(body, reactor?) -> ...` — Creates and activates a root owner, calls `body(owner)`, and disposes newest-first on return or raise (reporting both errors if a disposer raises, body error first). Pass `runtime.reactor` to share batching; omit for a dedicated reactor.

### `Compose.createRootOwner`
`createRootOwner(body, reactor?) -> { owner, dispose }` — Creates a root owner that stays open after `body(owner)` returns; unwinds newest-first if `body` raises. Use `owner` with `withOwner` for later work, and call `dispose()` on shutdown. See `examples/root-scope.luau`.

### `Compose.currentOwner`
`currentOwner() -> Owner?` — Returns the active owner or `nil`. Prefer [`Compose.bindOwner`](#composebindowner) over capturing this for callbacks.

### `Compose.cleanup`
`cleanup(value) -> dispose` — Registers a function or `{ destroy | dispose }` table with the active owner (raises if none). Inside a watch body, the active owner is that run, releasing before the next run and on watch end. For Roblox types, use [`ComposeRoblox.cleanup`](hosts.md#composerobloxcleanup).

### Owner scheduler
`runtime.scheduler(owner?) -> Scheduler` — Delayed work bound to `owner` (default active owner; raises `owner/no-active-owner` if none). Shares the runtime frame clock; holds no listener when idle.

| Call | Behavior |
| --- | --- |
| `after(seconds, body) -> cancel` | Runs once after `seconds`; `cancel()` returns true if pending. |
| `replace(key, seconds, body) -> cancel` | Cancels pending task for `key`, then schedules. |
| `cancel(key) -> boolean` | Cancels pending task for `key`. |
| `clear()` | Cancels all pending tasks; keeps scheduler. |
| `pending() -> number` | Count of pending tasks. |
| `dispose()` | Cancels all and ends scheduler (also on owner disposal). |

- `seconds` must be finite and `>= 0` (0 runs next frame); `key` is non-nil, non-NaN. Invalid args raise `scheduler/invalid-delay`, `scheduler/invalid-body`, `scheduler/invalid-key`.
- Due tasks run in due-time then scheduling order, retired before execution so bodies can reschedule (for a later frame).
- Bodies run with the scheduler's owner active. Failing bodies do not stop siblings; failures raise after all due tasks run. Scheduling on a disposed scheduler returns a no-op cancel.

### Ramp
`runtime.ramp(initial, options?) -> { value, retarget }` — Owner-bound tween with changeable target and duration. `value` is a readable starting at `initial`. `retarget(target, seconds)` eases from current value along `options.ease` (default linear). `seconds <= 0` snaps immediately with no frame listener; non-finite `seconds` raises `ramp/invalid-seconds`.

### `Compose.createSlot`
`createSlot(owner?) -> Slot` — Holds one keyed attachment and swaps atomically (default active owner; raises `slot/no-active-owner`).

- `bind(key, attach) -> boolean`: runs `attach(owner, release)` under a fresh child owner; on success, swaps in and disposes the previous attachment. Returns `false` if `key` is already current or slot is disposed. On raise, unwinds partial resources, keeps previous attachment and re-raises.
- `release(key) -> boolean`: disposes if `key` is current (no-op while still attaching).
- `current() -> unknown`, `dispose()`.
- Keys cannot be `nil` or `NaN`. Invalid args raise `slot/invalid-key`, `slot/invalid-attach`, `slot/invalid-owner`.

### `Compose.custodyOf`
`custodyOf(node) -> "owned" | "adopted" | "borrowed"` — Reports whether Compose destroys `node`. Unseen nodes are `"borrowed"` and never destroyed.
