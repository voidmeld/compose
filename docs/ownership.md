# Ownership

Ownership defines which resources Compose destroys on disposal.

## Node custody

| Custody | Source | Destroyed on disposal? |
| --- | --- | --- |
| `owned` | Created by a runtime constructor. | Yes |
| `adopted` | Registered via `runtime.adopt(node)`. | Yes |
| `borrowed` | All other or unknown nodes. | No |

Custody is weak-keyed (`Compose.custodyOf(node)`). Each node has one owner; `adopt` rejects already-owned nodes. `runtime.borrow(node)` transfers destruction custody back to an external caller before the creating owner disposes (bindings, events and children keep their original owners; see [external Instance construction](roblox.md#create-an-externally-owned-instance)). Passing an existing node as a child does not transfer custody; releasing an old attachment preserves a newer parent.

### A mount target keeps the custody it has

`runtime.mount` and `runtime.mountFragment` never change target custody. Mounted blocks dispose before an owned/adopted target is destroyed (newest first if mounted outside an owner). Disposing a block leaves the target and its other children intact. `Compose.portal` marks its target borrowed; mount directly into owned containers. See [`examples/mount-target.luau`](../examples/mount-target.luau).

### Subscriptions are always owned

Observing or calling `runtime.decorate` on a borrowed node owns the bindings/subscriptions while keeping the node borrowed. Disposal releases subscriptions and resets written properties to class defaults (not prior values). Owned nodes are destroyed instead of reset.

## Owners

`Compose.createOwner(reactor?)` creates an owner holding cleanup functions (`own`, `createChild`, `watch`, `dispose`, `checkpoint`, `rollbackTo`). Disposal runs registrations newest-first, exactly once, continuing past errors (raising the single error or a combined summary). Cleanups registered during or after disposal run immediately. Checkpoints let failed node builds roll back partial registrations.

## The ambient owner

Node creation, cleanup, watches and structural directives bind to the active owner (activated by mounts, `Compose.withOwner`, or a watch run's per-run scope; see [`Compose.cleanup`](api/ownership.md#composecleanup)).

### Which owner is active, exactly

1. Innermost activation on the running thread.
2. Otherwise, an unambiguous innermost activation on resuming threads (including under `Compose.setYieldChecking(true)`). Different resumer owners raise `owner/no-active-owner`.
3. Otherwise, missing-owner rules apply.

Suspended coroutines keep their owner and reactive context on resume. Host callbacks started independently have no resume chain: bind them with `Compose.bindOwner(callback)` or activate with `Compose.withOwner`. Reactive bodies must not yield.

## Entry points, and what happens with no active owner

| Call without an active owner | Result | Diagnostic |
| --- | --- | --- |
| `watch`, `cleanup`, constructors, `create`, `decorate`, `connect`, `adopt`, animation, `scheduler` | Rejects | `owner/no-active-owner` |
| `accumulator` / `createPool` / `createKeyedCache` / `createFocusScope` | Rejects | `accumulator/` `pool/` `keyed-cache/` `focus-scope/` `no-active-owner` |
| Shared resource acquire / structural directives | Rejects | `async/shared-no-owner` / `structure/no-active-owner` |
| `context.provide`, `runtime:watch`, `mount`, `mountFragment` | Creates/uses root scope | None |

`runtime:dispose()` releases the runtime root owner; later mounts raise `runtime/disposed`. Top-level mounts are counted by `Compose.outstandingMounts()`; mounts inside an active owner belong to that owner. Use `Compose.withRootOwner` (auto-disposing) or `Compose.createRootOwner` (manual shutdown) for explicit roots (see [`api.md`](api/ownership.md#composewithrootowner), [`examples/root-scope.luau`](../examples/root-scope.luau)).

Dependency edges keep watches alive without retaining the returned disposer; call it only to stop early.

## Failure unwinds completely

After any failed build, property write, connection or insertion: parent children and slot counts stay unchanged, zero partial resources or subscriptions remain, and the scheduler remains usable. Verified by [`tests/lifecycle/unwind.verify.luau`](../tests/lifecycle/unwind.verify.luau).

**Checklist**: register external teardown with `Compose.cleanup`, keep external nodes borrowed unless adopting, test failing mounts, and test post-disposal registrations.
