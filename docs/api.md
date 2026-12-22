# API reference

This page owns the public signatures, the return values and the failure behavior.
`tools/check-public-surface.luau` checks that each public export has an entry here.

| Task | Reference |
| --- | --- |
| Store and derive state | [Reactive state](#reactive-state) |
| Control resource lifetimes | [Ownership](#ownership) |
| Build and mount nodes | [Composition](#composition) |
| Change scene structure | [Structure](#structure) |
| Share resources and animate values | [Context](#context), [animation guide](animation.md) |
| Diagnose work and retention | [Diagnostics](#diagnostics) |
| Test without an engine | [Test hosts](#test-scene) |
| Use Roblox | [Roblox adapter](#srcroblox) |
| Generate build artifacts | [Authoring](#authoring-project-trees) |
| Author visual documents | [Design](#design), [Design guide](design.md) |
| Mount a visual editor | [Design editor](#design-editor) |

The examples assume this setup:

```luau
local Compose = require "@compose/src/core"
local TestScene = require "@compose/test-scene"

local test = TestScene.create()
local runtime = Compose.createRuntime(test.adapter)
local Host = runtime.constructors
```

The examples on this page are fragments, unless the text says otherwise.
Supply the application values and callbacks that each fragment names.
Run owner-bound fragments inside a component or `Compose.withRootOwner`.
[Executable examples](../examples/README.md) show complete setups. [Tests](../tests) exercise the contracts.
Neither a fragment nor an API inventory proves native rendering or application quality.

---

## Reactive state

The [reactive state guide](reactive.md) covers cells and formulas.
Every reactive body receives `use`, including formulas, watches, bound properties and structural sources.
A read through `use` records a dependency. Outside a body, use `:peek()` for an explicit untracked read.

### A value, or a source of one

`Compose.Value<T>` is a cell or a formula.
Read it with `:peek()`. Write a cell with `:set(value)` or `:update(change)`.
A formula refuses writes.
`Compose.ReadOnlyValue<T>` is its read side. A parameter that only reads takes a `ReadOnlyValue`, so it accepts both kinds.

`Compose.Input<T>` is the type of an argument that accepts one of three things:

- a plain `T`
- a value that reads as `T`
- a body that returns `T`

An option field uses `Input` when the field does not depend on which of the three the consumer has.

```luau
type Options = {
    seconds: Compose.Input<number>?,
}

runtime.tween(function(use) return use(opacity) end, { seconds = 0.25 })
runtime.tween(function(use) return use(opacity) end, { seconds = configuredSeconds })
```

`Source<T>` is the narrower union. It accepts a value or a body, but not a plain `T`.
If a constant is a mistake for the field, use `Source`. If a constant is correct, use `Input`.

### Type checking

The [maintainer guide](../CONTRIBUTING.md#rules) owns the repository's type policy.
Dynamic host properties and decoded input remain `unknown` until their protocol or an existing validation supplies a concrete shape.
Generic callbacks keep their argument and result types.

These habits keep consumer code checking:

- Annotate `use` in a body that you pass where a `Source` or `Value` is expected. The new solver does not infer a function parameter from a union that also holds a readable.
- Use `cell` for an initial value and `lazyCell` to defer a function that produces the initial value.
- Annotate a table literal when the call cannot infer its type. Examples include an empty `initial` table and a `layout` passed to a union-typed option.

```luau
Compose.show(function(use: Compose.Use)
    return use(progress) > 0
end, Overlay)

local settings = Compose.lazyCell(loadSettings)
local layout: Compose.OrderedCollectionLayout = { itemSize = 24 }

Compose.OrderedCollection {
    from = rows,
    layout = layout,
    render = Row,
}
```

Formula return values retain their declared literal unions. Readable receivers keep their concrete contracts.

### `Compose.cell`

`cell(initial, equals?) -> Cell`

Stores a writable value in the reactive graph. A function argument is stored without calling it.

```luau
local progress = Compose.cell(100)

progress:peek()                     --> 100   read, no dependency
progress:set(90)
progress:update(function(previous) --> 81
    return previous - 9
end)
```

`equals` decides what counts as a change. The default is `==`.
Compose suppresses a write that `equals` calls equal. Nothing downstream is marked, and no watch runs.

### `Compose.lazyCell`

`lazyCell(initialize, equals?) -> Cell`

Calls `initialize` on the first read or write and stores its result. Later reads reuse that value.
An update reads the initialized value before calling its transform. Keep initializers small and
free of side effects. Initialization uses the same yield checks as other reactive callbacks.
The resulting cell has the same comparison, ownership and write rules as `cell`.

### `Compose.sharedCell`

`sharedCell(initial, equals?) -> Cell`

Declares a cell with a module-scope lifetime.
Use it for deliberate process-wide state, an exported reactive API or a development override.
It needs no owner, and disposal is not expected. The constructor makes that lifetime explicit to readers and to consumer lint.

```luau
-- module scope is the point
local presses = Compose.sharedCell(0)

return { presses = presses }
```

It uses the same runtime behavior and execution paths as `cell`.
Diagnostics identify it as a cell. `Compose.cell` remains valid at module scope.
`sharedCell` declares intent for consumer lint. It adds no reactive capability.

### `Compose.formula`

`formula(body, equals?) -> Formula`

Creates a cached formula. `body` receives `use` and must read every dependency through it.

```luau
local percent = Compose.formula(function(use)
    return use(progress) / 100
end)

percent:peek()  --> 0.81
```

The body runs on its first read. Compose caches the result and recomputes it only when a dependency changes.
An equal result publishes no change, so downstream consumers do not run again.
With an `equals` comparator, the formula checks its result when a dependency changes.
This check occurs before Compose schedules any consumer.
An equal result costs one recomputation, regardless of the number of consumers.
A body error stays with the consumer that reads the formula.

- A formula that you create under an active owner belongs to that owner. It releases its upstream dependencies on teardown or on failed-build unwind.
- If you read an existing formula from another owner, you borrow it. The read does not transfer ownership.
- Outside an active owner, the consumer controls its lifetime with `formula:dispose()`.
- Explicit disposal also works for owned formulas. It removes their cleanup registration immediately.

Disposal is idempotent. It releases the dependencies, the body, the comparator and the cached value.
Later `:peek()` and `use(formula)` reads raise `reactive/disposed-formula`.
Disposal neither evaluates the body nor schedules downstream callbacks.
Dispose downstream consumers before their formula, or give the formula an owner that outlives those consumers.

### `Compose.selector`

`selector(source: ReadOnlyValue<K>) -> (key: K) -> ReadOnlyValue<boolean>`

Creates an owner-bound keyed projection of a cell or formula.
Each returned readable reports whether the source matches its key.
The comparison uses table-key identity (`rawequal`) and calls no equality metamethods.
Repeated requests for the same key return the same readable.
Keys can be valid table keys or nil. These include false, numbers, strings and identity keys.

```luau
local selected = Compose.cell("first")
local isSelected = Compose.selector(selected)
local firstSelected = isSelected("first")
local secondSelected = isSelected("second")
```

The selector subscribes once to its source.
A source change looks up only the old and new keys and invalidates only their projections.
Unchanged answers do not notify subscribers.
This avoids running a separate equality formula for every row.
Source formulas refresh when routing requires their value.
Routing finishes before watches drain.
Direct reads, diamonds, batches and independent reactors therefore observe coherent values.

Creation requires an active owner.
The owner retains requested keys and projections until teardown, then releases the source subscription.
Borrowed sources remain live.
Later projection reads or key requests raise `reactive/disposed-selector`.
Source failures propagate to readers. A subsequent source change permits recovery.

### `Compose.map`

`map(source: ReadOnlyValue<T>, transform: (T) -> R) -> (use: Use) -> R`

Returns a reactive body that reads one cell or formula and transforms its value.
It works anywhere a body is accepted, such as `Compose.formula` or a bound property.
A property bound directly to it on a new node takes the direct-binding path.
When the source changes, the property writes `transform(value)` without dependency tracking or a watch run.

```luau
local index = Compose.cell(1)
Host.TextLabel {
    LayoutOrder = Compose.map(index, function(at: number): number
        return at * 2
    end),
}
```

`transform` must read no other reactive state. Use a body or `Compose.formula` when the value depends on more than one source.

`tools/compile-map.luau` rewrites eligible bodies into `map` calls as a build step:

```sh
lute run tools/compile-map.luau --binding Compose build/client/*.luau
```

It changes a function expression only if all of these hold:

- It returns one expression.
- It calls its parameter exactly once, on a local that is never reassigned.
- It uses the parameter nowhere else.

Named function declarations and files without the binding local are unchanged.
Use `--check` to list changes without writing.
Run it on build output. The rewritten transform has an untyped parameter.
Type-check the source.

### `Compose.watch`

`watch(body, label?) -> dispose`

Runs `body` immediately, and again when a dependency changes.
The active owner controls its lifetime. The call refuses when there is no active owner.

```luau
Compose.watch(function(use)
    print(use(percent))
end, "progress readout")
```

To stop the watch early, call the returned disposer. You do not need to retain it to keep the watch running.
Disposing the owner stops the watch.
Resources that you create inside the body follow the [per-run cleanup contract](#composecleanup).

Outside a mount, use `Compose.owner.watch(owner, body, label?)` with an explicit owner.
Alternatively, use `runtime:watch(body, label?)`. Without an active owner, it uses the runtime root owner.
The optional label names the watch in a running [`Compose.profile`](#composeprofile) capture.
Compose does not retain it when the profiler is off.

#### Reacting to changes only

No option suppresses the first run. The first run registers the dependencies, so it must happen.
To act only on later changes, give the watch one flag:

```luau
local delivered = false
Compose.watch(function(use)
    local current = use(progress)
    if not delivered then
        delivered = true
        return
    end
    flash(current)
end, "progress flash")
```

The first run is synchronous. It happens inside the `watch` call itself, before an enclosing batch closes.
A write that you make later in that same batch is therefore a change.
The watch runs again when the batch settles. The body then reads the value that the batch left behind, not the value that it started with.

### `Compose.accumulator`

`accumulator { from, reduce, initial?, equals? } -> Readable`

Tracks one readable source. On each change, it calls `reduce(previous, event)` to update its own readable state.
This state can retain information that the event source does not carry.

```luau
local initial: Seen = {}
local seen = Compose.accumulator {
    from = signalFired,                     -- a cell or formula; each change is one event
    reduce = function(previous, event)      -- merge one event into the running state
        return withSignal(previous, event)
    end,
    initial = initial,
}
```

This combines a cell with a watch that reads and updates the cell.
The internal read of the previous state is untracked, so the accumulator cannot trigger itself through that read.

- The subscription belongs to the active owner and ends when that owner disposes.
- `reduce` runs immediately with the construction-time value of `from`, and then on every change. It does not wait for the first read, because that would miss earlier events.
- A cell stores a value, not a queue. Two writes to `from` inside one batch produce one observed change.
- An equal reduction result (`equals`, default `==`) does not mark downstream consumers.
- If `reduce` raises, the accumulator drops that event and keeps the previous state and subscription. It reports the error as a watch failure.

### `Compose.reactor`

`reactor.create() -> Reactor`, `reactor.batch(reactor, body)`, `reactor.settle(reactor)`, `reactor.pending(reactor) -> number`

Creates a scheduling domain with its own queue, batch depth and drain. Every runtime creates one.
To place an owner in that domain, pass the reactor to `Compose.createOwner(reactor)`.
Domains do not share queues or batch state, so one domain cannot block the drain of another.

```luau
local reactor = Compose.reactor.create()

Compose.reactor.batch(reactor, function() ... end)  -- watches deferred until it returns; nests
Compose.reactor.settle(reactor)                   -- run everything pending; no-op inside a batch
Compose.reactor.pending(reactor)                  -- how many watches are waiting
```

A write outside a batch settles every domain that it reached, before it returns.

A reactor needs no host. Cells, formulas and watches are the whole reactive layer, and none of them touches a host.
`Compose.createRuntime(host)` creates a reactor because a runtime also builds nodes.
Some models have no tree: a server-side store, a simulation or a test.
For such a model, create a reactor, create an owner on that reactor, and do not create a runtime.

```luau
local reactor = Compose.reactor.create()
local owner = Compose.createOwner(reactor)
local ledger = Compose.cell(0)

Compose.owner.watch(owner, function(use)
    persist(use(ledger))
end)

Compose.reactor.batch(reactor, function() ... end)
Compose.owner.dispose(owner)
```

### `Compose.sample`

`sample(source) -> value`

Reads a cell, a formula or a body without depending on anything.
Inside a reactive body, prefer `x:peek()`, which says the same thing about one value.

Compose calls a body with an untracked reader. Thus `sample(function(use) return use(count) end)` returns the current value of the body.

- An argument that is neither a reactive node nor a body raises `reactive/not-a-source`.
- A body that reads a non-reactive value raises `reactive/not-a-node`, naming `Compose.sample`.

### `Compose.isValue`

`isValue(value) -> boolean`

True for a registered cell, formula or keyed projection returned by a selector. An ordinary table that you pass as a property value is never mistaken for something reactive.

---

## Ownership

### `Compose.createOwner`

`createOwner(reactor?) -> Owner`

Creates a root owner. The consumer must dispose it. Inside a mounted tree, usually use `Compose.owner.createChild(owner)` instead.

```luau
local owner = Compose.createOwner()
Compose.withOwner(owner, function()
    Compose.watch(function(use) ... end)
end)
Compose.owner.dispose(owner)   -- releases everything registered above, newest first, exactly once
```

An `Owner` is a plain record with `parent` and `reactor`. Use the functions in [`Compose.owner`](#composeowner) on it.
See [`ownership.md`](ownership.md).

In an entry point, prefer [`Compose.withRootOwner`](#composewithrootowner) or [`Compose.createRootOwner`](#composecreaterootowner).
They follow the same ownership rules, with setup unwind and an explicit shutdown boundary.

### `Compose.owner`

The operations on an owner. Each function takes the owner as its first argument.

| Function | Result |
| --- | --- |
| `own(owner, dispose, afterDispose?) -> Dispose` | Registers a cleanup. The result detaches and runs it early. |
| `adopt(owner, dispose)` | Registers a cleanup that only the owner releases. |
| `watch(owner, body, label?, afterDispose?) -> Dispose` | Runs a watch held by the owner. |
| `watchStatic(owner, readable, body, afterDispose?) -> Dispose` | Runs `body` with each value of one readable. |
| `watchTerminal(owner, body, afterDispose?) -> Dispose` | Runs a watch that creates no child owners. |
| `createChild(owner) -> Owner` | Creates a child that the owner releases. |
| `dispose(owner)` | Releases everything registered, newest first, exactly once. |
| `isDisposed(owner) -> boolean` | Tells if the owner is released. |
| `size(owner) -> number` | Counts the live registrations. |
| `checkpoint(owner) -> token` | Marks the current registrations. |
| `rollbackTo(owner, token)` | Releases the registrations made after the token, newest first. |
| `guardWith(owner, boundary)` | Reports failures of later watches to `boundary.report`. |

### `Compose.withOwner`

`withOwner(owner, body) -> body's results`

Runs `body` with `owner` active. It ends that activation even if `body` raises.
Use it to call owner-bound primitives from imperative code outside a mount.

- An activation belongs to the thread that opened it.
- A yielding body keeps its owner when it resumes, regardless of intervening mounts.
- A thread without its own activation inherits only an unambiguous owner from a resumer.
- Competing owners on distinct resumer threads raise `owner/no-active-owner`. To resolve this, bind the child with `Compose.bindOwner` or activate its owner with `Compose.withOwner`.
- A thread with neither has no active owner.

See [`ownership.md`](ownership.md#which-owner-is-active-exactly).

### `Compose.bindOwner`

`bindOwner(body) -> a closure with the same arguments and results`

Captures the active owner. The returned closure activates that owner whenever it calls `body`.
Use it for host callbacks, event handlers, deferred work or completions that run without an active owner.

```luau
local onArrived = Compose.bindOwner(function(child)
    runtime.connect(child, "Changed", handle)   -- owned by the component that bound it
end)
runtime.connect(container, "ChildAdded", onArrived)
```

- It raises `owner/no-active-owner` if there is no owner to capture.
- It raises `owner/bind-body-not-a-function` if `body` is not a function.
- The bound closure passes its arguments through and returns the results of the body. A raise propagates unchanged.
- Binding does not extend a lifetime. If the owner is already disposed, the closure immediately releases anything that the callback registers, as with any late registration.

### `Compose.withRootOwner`

`withRootOwner(body, reactor?) -> body's results`

Creates a root owner and makes it the active owner for `body`.
It disposes the owner, newest first, exactly once, when `body` returns **or** raises.
It calls `body` with the owner and returns the results of `body`.
A raise propagates unchanged. If a disposer also raises during the unwind, Compose reports both failures. The failure of the body comes first.

Use this form for an entry point with no ambient owner, such as a server main, a boot module or a one-shot job.
It combines owner creation, activation and guaranteed disposal.

```luau
local report = Compose.withRootOwner(function(owner)
    local pool = Compose.createPool { ... }   -- accepted: the root owner is active
    return measure(pool)
end)
-- the pool is destroyed here, whether `measure` returned or raised
```

To put the root in an existing scheduling domain, pass `reactor`. Usually pass `runtime.reactor`, so that the root batches with the trees that you mount under it.
If you omit it, the owner gets its own reactor.

### `Compose.createRootOwner`

`createRootOwner(body, reactor?) -> RootScope`

Creates a root that stays open after `body` returns. The body runs with the owner active.
If it raises, Compose disposes the partly built root newest first and propagates the failure.

It returns `{ owner, dispose }`. The `dispose` field is a function bound to that owner.
To activate the scope for later work, use `owner` with `Compose.withOwner`.

```luau
local app = Compose.createRootOwner(function(owner)
    local connection = connect()
    Compose.cleanup(connection)
    runtime.mount(Overlay, test.root)
end, runtime.reactor)

-- ... the process runs ...

app.dispose()   -- releases everything above, newest first
```

The two root APIs have fixed return types.
`withRootOwner` returns the results of the body and closes the root.
`createRootOwner` returns a scope that the consumer must dispose.

`examples/root-scope.luau` runs both.

### `Compose.currentOwner`

`currentOwner() -> Owner?`

Returns the active owner, or nil. Library code uses it to behave differently inside and outside a tree.
To carry that owner into a callback that runs later, prefer [`Compose.bindOwner`](#composebindowner) over a pair of this call and `Compose.withOwner`.

### `Compose.cleanup`

`cleanup(value) -> dispose`

Registers teardown with the active owner. It accepts a function, or a table with a `destroy` or `dispose` method.
It raises when there is no active owner.
Inside a watch body, from `Compose.watch`, `owner.watch` or `runtime:watch`, the active owner is that run.
Its cleanups and resources are released before the next run and when the watch ends.

```luau
runtime.mount(function()
    local subscription = someService:subscribe(handler)
    Compose.cleanup(function()
        subscription:cancel()
    end)
    return Host.Frame {}
end, test.root)
```

For Roblox connections, threads and Instances, use [ComposeRoblox.cleanup](#composerobloxcleanup).

### Owner scheduler

`scheduler(owner?) -> Scheduler`

Binds delayed work to an owner. If you omit `owner`, it uses the active owner. It raises `owner/no-active-owner` when there is none.
The scheduler shares the runtime frame clock and holds no frame listener while nothing is pending.

| Call | Meaning |
| --- | --- |
| `after(seconds, body) -> cancel` | Runs `body` once after `seconds`. `cancel()` returns true if the task was still pending. |
| `replace(key, seconds, body) -> cancel` | Works like `after`, but first cancels any pending task under the same key. |
| `cancel(key) -> boolean` | Cancels the pending task under `key`. |
| `clear()` | Cancels every pending task and keeps the scheduler. |
| `pending() -> number` | Returns the count of pending tasks. |
| `dispose()` | Cancels everything and ends the scheduler. Owner disposal does the same. |

- `seconds` is finite and zero or more. A zero delay runs on the next frame, never inside the call.
- A bad delay, body or key raises `scheduler/invalid-delay`, `scheduler/invalid-body` or `scheduler/invalid-key` and schedules nothing.
- A key is any value except nil or NaN.
- Tasks that fall due on one frame run in due-time order, and then in scheduling order.
- Compose retires a task before its body runs, so the body can schedule more work, including under its own key. New work waits for a later frame.
- The body runs with the scope of the scheduler active. Resources that it creates end with the owner.
- A body that raises does not stop its siblings. After every due task has run, the scheduler raises the failure. Several failures raise one summary, like an owner disposal.
- Scheduling on a disposed scheduler returns a cancel that does nothing.

```luau
local timers = runtime.scheduler(owner)
timers.replace("notice", 2.5, function()
    notice:set(nil)
end)
timers.cancel("notice")
```

### Ramp

`ramp(initial, options?) -> { value, retarget }`

A tween whose target and duration change together.

- `value` is a readable that starts at `initial`.
- `retarget(target, seconds)` moves it from its current value to `target` along `options.ease` (default linear).
- A `seconds` of zero or less jumps at once and holds no frame listener.
- Any other non-finite `seconds` raises `ramp/invalid-seconds`.
- It needs an active owner.

### `Compose.createSlot`

`createSlot(owner?) -> Slot`

Holds the attachment for one current key and replaces it atomically.
If you omit `owner`, it uses the active owner. It raises `slot/no-active-owner` when there is none.

- `bind(key, attach) -> boolean` runs `attach(owner, release)` under a fresh child owner. When it succeeds, that owner becomes current and Compose disposes the previous attachment. It returns false for the key that is already current, or after disposal, without running `attach`.
- If `attach` raises, Compose releases its partial resources, the current attachment stays and Compose raises the failure unchanged.
- `release(key) -> boolean` disposes the attachment if `key` is current. The `release` callback that `attach` receives does the same. It does nothing while that attachment is still being attached.
- `current() -> unknown` reads the current key (nil when empty). Narrow it before you use key members.
- `dispose()` ends the slot. Owner disposal does the same.
- A key is any value except nil or NaN. Bad arguments raise `slot/invalid-key`, `slot/invalid-attach` or `slot/invalid-owner`.

### `Compose.custodyOf`

`custodyOf(node) -> "owned" | "adopted" | "borrowed"`

Reports whether Compose destroys this node. Anything that Compose has not seen is `"borrowed"`, and Compose never destroys borrowed nodes.

---

## Composition

### `Compose.createRuntime`

`createRuntime(host) -> Runtime`

Binds Compose to a host. It validates the host once at construction, so missing methods fail before rendering starts.

A `Runtime` exposes the composition members below. Its controls use method syntax:
`runtime:batch(body)`, `runtime:settle()`, `runtime:pending()`, `runtime:watch(body, label?)` and `runtime:dispose()`.
For scheduling, see [reactors](reactive.md#reactors).
For root lifetimes, see [ownership](ownership.md#entry-points-and-what-happens-with-no-active-owner).

| Member | Meaning |
| --- | --- |
| `host` | The host that the runtime renders to. |
| `connect(node, event, handler)` | Subscribes to an event on an existing node. Returns the unsubscribe. |
| `constructors` | A string-keyed table of lazily cached constructors that are bound to this runtime. Every host kind uses the same constructor path. The Roblox host accepts every class that its engine can create. Use `Host.Frame { props }` or `Host[className] { props }`. |
| `create(kind)` | Selects a constructor for a dynamic host kind. Call it with props to build a node. |
| `decorate(node, props)` | Applies props to an existing node. |
| `mount(component, target)` | Mounts a one-node component. Returns `(dispose, node)`. |
| `mountFragment(fragment, target)` | Mounts top-level sibling nodes and structural directives. Returns `(dispose, staticRoots)`. |
| `adopt(node)` | Takes responsibility for destroying an existing node and returns that node with its input type preserved. |
| `borrow(node)` | Returns the node and transfers destruction responsibility to its external owner. A constructor-created node survives its creating owner when borrowed before disposal. Bindings and other owned resources keep their original owners. See [external Instance construction](roblox.md#create-an-externally-owned-instance). |
| `motion(codec)` | Selects typed `spring`, `tween` and `ramp` methods for the codec's value type. |
| `spring(source, options?)` | Follows a numeric reactive body with spring physics. |
| `tween(source, options?)` | Follows a numeric reactive body along an easing curve. `seconds` is a number or a source of seconds that Compose samples at each retarget. |
| `timeline(options?)` | Creates one owned clock that many properties can read. |
| `ramp(initial, options?)` | Creates a value that moves to each new target over a duration that you choose for each retarget. See [Ramp](#ramp). |
| `scheduler(owner?)` | Creates owner-bound delayed work with cancellation and keyed replacement. See [Owner scheduler](#owner-scheduler). |
| `observe(node, property)` | Shares an owned readable of a host property. |
| `settled(options)` | Reports when a sampled snapshot stays equal for consecutive frames. |
| `clock(options?)` | Reads elapsed seconds, or remaining seconds for a duration or deadline, while observed. |
| `onFrame(listener, options?)` | Runs owned work on every frame, optionally in a named host phase. See [Frame bindings](#frame-bindings). |
| `sequence(options)` | Owns a choreography of waits, callbacks, tweens, timelines and parallel groups. |

`running(value)` returns the boolean activity readable for a spring, tween or ramp value.
It is false initially and true while frame work is scheduled.
Completion, reduced-motion snapping and owner disposal set it to false.
Retargeting an active animation keeps it true.
Repeated queries return the same readable and need no active owner.
A value that is not animated raises `animation/not-animated`.
The typed methods from `motion(codec)` also expose `running(value)`.

```luau
local opacity = runtime.tween(function(use) return use(opacityTarget) end, { seconds = 0.25 })
local running = runtime.running(opacity)
```

A fragment can return a typed array of native nodes or a mixture of nodes and directives. Compose reads the array without changing it. Nil entries omit children.

The `spring`, `tween` and `sequence` option tables accept `reducedMotion`, a [reduced motion policy](#reduced-motion).

#### Property readables

`runtime.observe(node, property, options?) -> ReadOnlyValue<unknown>` requires an active owner and `host.observation`.

The Roblox host shares one engine connection for each instance/property signal across subscribers and runtimes using that host. It disconnects after the last subscriber releases. Listeners run in subscription order; removals take effect during delivery, new listeners wait for the next signal, and one failing listener does not block the others.
It reads the initial property synchronously. Repeated acquisitions in a runtime return the same readable for the same node, property and options, with one host subscription.
Each acquisition holds one reference until its owner disposes; the last release disconnects and forgets the entry. The node is borrowed.
An unchanged value produces no reactive update. A property may contain nil. A failed construction unwinds its acquisitions.
By default, the readable updates synchronously when the host delivers that property's notification. No frame listener or polling is added.
`ObserveOptions.styled = true` selects `host.observation.readStyledProperty` and `observeStyledProperty`; both are required. It reads the effective value, including raw overrides. Styled and raw observations have separate cache identities. The same frame and polling options apply to either source.
`ObserveOptions.frame = true` defers notifications to the shared runtime frame clock and requires `host.frames`.
Compose reads all pending properties before it publishes their values in one batch of the runtime's reactor. Notifications emitted by a read wait for a later frame.
`ObserveOptions.poll = true` requires `frame = true`. After acquisition and after each notification, it also samples the property each frame, including when the host sends no notification, until the value is unchanged for three frames.
Frame observation samples once after acquisition. It holds no frame listener when no samples are pending and no polling reader is settling.
The last holder releases the property subscription, pending samples and polling work.
`Compose.geometry` remains the pure rectangle operations: derive their inputs from these readables rather than maintaining another observation system.

```luau
local size = runtime.observe(panel, "AbsoluteSize", { frame = true, poll = true })
Compose.watch(function(use)
    print(use(size))
end)
```

On Roblox, notification timing follows the engine's layout pass; construction-time values can precede layout.
Styled observation reads `GetStyled` after raw or style changes. Each observation uses `GetPropertyChangedSignal(property)` for raw changes. Observers on one node share a `StyledPropertiesChanged` connection. Each release disconnects its raw subscription; the last release also disconnects the style connection. Nodes remain borrowed.
A notification means the property changed, not that every dependent layout property has settled.
Client runtimes use `PreRender` for their shared frame clock; server runtimes use `Heartbeat`.
To read before the next visible frame, sample `host.observation.readProperty` in a client frame callback or in `settled.sample`, after parenting and supplying the layout inputs.
Reading a property can only return what the engine has calculated at that point. Compose neither forces a layout pass nor promises that asynchronous text or asset measurement finishes before the first frame.
Keep content hidden until `settled` reports true when that guarantee is required. The engine validation must establish whether the particular layout can settle before its first visible frame.

#### Settled snapshots

`runtime.settled { sample, frames?, equals?, restart?, ready?, timeout? } -> ReadOnlyValue<boolean>` requires an active owner and host frames.
It starts false and samples once per frame until `frames` consecutive snapshots compare equal (default two, a positive integer).
The first sample counts as one. Equality defaults to `==`; supply `equals` for newly allocated records.
`ready()` returning false resets the consecutive count, allowing empty or incomplete layout to remain unsettled.
An optional finite nonnegative `timeout` also permits settlement after that many ready seconds, even if snapshots keep changing. Omit it when equality is mandatory; time spent not ready resets the timeout.
An optional reactive `restart` source resets the result and starts sampling again when its value changes (`==`). An equal result of a source body leaves the sampling run alone. Sampling itself is untracked.
Settling and owner disposal remove the frame listener. Without `restart`, a settled result remains true.

```luau
local ready = runtime.settled {
    sample = function() return size:peek() end,
    restart = contentRevision,
    frames = 2,
}
```

#### Clocks

`runtime.clock { duration?, deadline?, start?, interval?, step? } -> ReadOnlyValue<number>` requires an active owner and host frames; the table is optional.
With neither duration nor deadline it reads elapsed active seconds, initially zero. `duration` counts down active seconds from a finite nonnegative duration.
`deadline` counts down to an absolute finite time in the units and epoch of `host.frames.now()`. `start` reads elapsed time since an absolute finite start, clamped at zero before the start. Supply at most one of duration, deadline and start.
The result clamps countdowns at zero and releases its frame listener there.
`interval` is the minimum publication interval in seconds (default zero, every frame); it must be finite and nonnegative. A terminal zero publishes immediately even between intervals.
Frames accumulate fractional time without reactive writes between publications. A large frame publishes once and retains the interval remainder.
`step` publishes only when `math.floor(value / step)` changes, so a whole-second readout updates once per second and exactly at each boundary. It must be finite and positive and cannot be combined with `interval`. A terminal zero still publishes.
No subscription exists until a reactive consumer reads the clock. Removing the last graph subscriber pauses it; `:peek()` does not resume it.
Elapsed and duration clocks exclude unobserved time. Absolute start and deadline clocks catch up on the next subscription.
Formulas retain their upstream subscriptions until disposed, as specified in Reactive state. Owner disposal freezes the last clock value and releases its listener even if another owner still reads it.

```luau
local remaining = runtime.clock { duration = 60, interval = 1 }
Compose.watch(function(use) print(math.ceil(use(remaining))) end)
```

#### Frame bindings

`runtime.onFrame(listener: (delta: number) -> (), options: { phase: string?, priority: number? }?) -> Dispose`
requires an active owner and host frames. Without one it raises `owner/no-active-owner` or `frames/no-frames`.

It calls `listener` with the frame's delta in seconds on every frame until the owner ends.
The returned function stops it earlier and is safe to call twice.
Without `phase`, the listener runs on the shared frame clock after earlier subscribers and before later ones.
Motion, timelines and schedulers use that clock.
With `phase`, the host subscribes the listener to that named point of its frame, ordered by `priority` where the phase has one.
A host without `frames.onPhase` raises `frames/no-phases`. A `priority` without a `phase` raises `frames/priority-without-phase`.
A listener that is not a function raises `frames/not-a-listener`.
Options that are not a table, a phase that is not a string and a priority that is not a number raise `frames/bad-options`.
A released listener never runs again, even when its release happens earlier in the same frame.
Either way, the writes of one call publish in one batch of the runtime's reactor.
The listener runs with no active owner, so create nodes and subscriptions outside it.

```luau
runtime.onFrame(function(delta)
    heading:set(heading:peek() + turnRate * delta)
end)
runtime.onFrame(trackCamera, { phase = "RenderStep", priority = 201 })
```

[Animation and frames](animation.md) owns the choice between this and the animation primitives.
It also owns the phase names and their order on Roblox.

#### Sequences

`runtime.sequence { steps, reducedMotion?, autoplay? } -> Sequence` requires an active owner and host frames.
It returns `running` and `completed` readables and `play()`, `cancel()` and `finish()` controls. Autoplay defaults to true; `play` restarts from the beginning.
A step accepts `wait` seconds, `run`, `onComplete`, `tween = { seconds, ease? }`, `timeline`, `sample(progress)`, `steps` or `parallel`. `run` is a callback at the step's start. `steps` runs children in order. `parallel` starts them together.
Tween samples receive eased normalized progress; use it to write cells or interpolate the values your scene needs. Timeline samples use the existing timeline repeat, direction, delay and scale behavior.
Parallel groups start together and the next step waits for their longest child. Durations must be finite; zero-length waits, tweens and callbacks run synchronously in order. A large frame delivers crossed events by due time, then declaration order. Callback failure cancels playback before reporting the failure.
`finish` advances an active sequence to its end. `cancel` stops it and clears completion without running later steps. Owner disposal cancels it, including from inside a callback.
Callbacks run with the sequence owner active. Resources they create end with that owner.
Reduced motion finishes all remaining steps in order at once, including when the policy changes during playback. Completion and cancellation retain no frame listener; tracks use paused timelines and the shared runtime clock.

```luau
local cue = runtime.sequence { steps = {
    { wait = 0.2 },
    { tween = { seconds = 0.3, ease = Compose.easing.outQuad },
      sample = function(progress) opacity:set(progress) end },
    { run = function() enabled:set(true) end },
} }
```

Active runtime frame work shares one native subscription. This includes motion, timelines, scheduling, collection admission, settled sampling and clocks. Idle work keeps no subscription.

Bind `local Host = runtime.constructors` once and use the host-kind fields directly.
Reading a field lazily caches its constructor. Calling it builds through the host and the ownership rules of this runtime:

```luau
local Host = runtime.constructors

local dispose, root = runtime.mount(function()
    return Host.Frame {
        Title = "Summary",
        Label = function(use)
            return tostring(use(count)) .. " items"
        end,
        [Compose.event("Activated")] = function() ... end,

        Host.Text { Text = "a static child" },
        Compose.show(isOpen, Details),
    }
end, test.root)
```

Pass an optional label as the second argument: `Host.Frame({ ... }, "Summary")`, or use `Host.Frame "Summary" { props }`. The name-first call returns a reusable constructor and creates no node until it receives props. `create(kind)` returns the same constructor contract.

`Host.Frame { props }` is ordinary Luau. The single table argument permits omitting parentheses, so it is exactly `Host.Frame({ ... })`.
For a dynamic kind, use `runtime.create(className) { props }`.

The core `Compose` module supplies reactive and ownership helpers. It has no host constructors.
An application can export the `constructors` table of its runtime as its own `Compose` module and write `Compose.Text { props }` where that host supports `Text`.
If the component also needs core helpers, require core separately as `ComposeCore`.
Each constructor table belongs to one runtime.

Props: string keys are properties, function values bind reactively, and the array part is children.
Two wrappers cover the cases where a function is ambiguous: `Compose.event` and `Compose.static`.

`decorate` is for something that already exists: a mount target, a model, or a layer that someone else owns.
Bindings and subscriptions belong to the active owner.
Decoration does not change node custody.

- Each mentioned property replaces its previous binding after the first successful host write, even when the replacement starts with the same value. The previous source stops writing that property.
- Unmentioned properties and event subscriptions remain active.
- Attributes replace bindings by attribute name, separately from properties.
- Only the current binding clears the value of a borrowed property when its owner disposes. Disposing an older owner cannot clear a newer value. Disposing the replacement does not restore an older binding.
- If the first write of the replacement fails, the previous binding remains active.
- Applying several props is not a transaction. A later failure does not restore bindings that Compose already replaced.

`connect` subscribes to an event on an existing node:

```luau
runtime.connect(part, "Touched", onTouched)
```

The subscription belongs to the active owner, so Compose releases it when the subtree is released.
Calling the returned unsubscribe is optional. It is safe to call twice.

#### The custody of a mount target

Mounting preserves the custody of the target.
[Ownership](ownership.md#a-mount-target-keeps-the-custody-it-has) owns the destruction order, multiple mounted blocks and the distinction from portals.
A target that is neither a table nor userdata raises `mount/target-not-a-node`.
See the [mount-target example](../examples/mount-target.luau) for a complete lifecycle.

### `Compose.version`

`version: string` is the package version of this copy of Compose, such as `"0.9.2"`. It equals `package.version` in `pkg.luau`, and the gate checks that.
The release of that version is the tag `v<version>`, which names one commit.
Compose does not report a commit, because a commit cannot contain its own id. The install path and the lockfile name it.

`src/core/version.luau` holds only that string, as `return "<version>"`, so a tool can read it without running Compose.
Compose does not load that file at run time.
A package that bundles Compose can compare the `version` of its copy with the version of its pin.
A consumer can compare `Bundled.version` with its own `Compose.version` to find two different releases in one program.
Two tables that are equal by `==` are one loaded copy. Cells and owners of one copy are not values of another copy.

### `Compose.labelOf`

`labelOf(node) -> string?`

Returns the label under which a node was built, `Part "Ground" {}`, or nil if it was built anonymously.

A label belongs to Compose. Compose records it whether or not the host has any notion of a name.
It is the name that a node uses in a diagnostic, in the profiler and in [`Compose.inspect.node`](#composeinspect).
It is **not a key**. Duplicates are legal, it never affects ordering, and keyed collections still identify rows by their key function.

### `Compose.event`

`event(name) -> key`

Marks a props key as an event subscription. It is unambiguous on every host. It is required on hosts that cannot tell events from properties at runtime.

```luau
Button { [Compose.event("Activated")] = function() ... end }
```

### `Compose.property`

`property(name) -> key`

Marks a props key as a property write and overrides the host classification.
Use it for a member that looks connectable but that you want to *write*.

### `Compose.group`

`group(names) -> key`

Binds several named properties from one body.
The body returns one value for each name, in order. Compose writes each value only when it differs from what this group last wrote there.

```luau
Part {
    [Compose.group { "Position", "Transparency", "Color" }] = function(use)
        local unit = use(state)
        return unit.position, unit.fade, unit.tint
    end,
}
```

One watch, one dependency set and one queue entry replace one of each for every property.

**Group properties that change together.**
One watch replaces several, but a change to any dependency recomputes every value in the group.
Shared dependencies can reduce scheduling work. Independent dependencies can cause unnecessary recomputation.
Measure the actual workload with the [benchmark protocol](benchmarks.md). CPU results of core do not establish native rendering or device performance.

- Compose writes nothing until the body has returned every value, so a body that raises part-way leaves the node as it was.
- On a borrowed node, Compose clears exactly the declared names on disposal, unless a later binding replaced that name.
- If you replace one group member, the other members stay reactive. If you replace the last member, Compose releases the group watch.
- A name that the host classifies as an event raises `props/group-names-an-event`.
- A body that returns the wrong number of values raises `props/group-arity`.

### Attributes

`Attributes = { name = value | source | use -> value }`

The one **reserved string key**. Its value is a table of attribute names and values. Compose writes each one through `render.setAttribute` of the host, not as a property.

```luau
Part {
    Attributes = {
        Level = 3,
        Category = category,                  -- a cell: rewritten when it changes
        Label = function(use)
            return ("level %d"):format(use(level))
        end,
    },
}
```

Attributes follow the same rules as properties, through the same `bind` and `write-once` split.
A cell or a function binds reactively. Compose writes anything else once. `Compose.static(value)` writes a function value literally.
Three differences apply:

- **`nil` clears.** Setting an attribute to nil removes it. This is also how Compose undoes a binding on a borrowed node when its owner disposes.
- **Writes deduplicate.** A recompute that produces the value that Compose already wrote reaches no host. `Compose.group` does this for properties. A plain property binding does not.
- **Names are checked first.** Compose checks all attribute names before the first write. An invalid name leaves the node unchanged. Writes follow sorted name order.

These failures apply:

- A name that is not a non-empty string raises `props/attribute-name`.
- A value that the host does not store raises `props/attribute-value`, with the reason of the host in `detail`.
- An owned node raises `props/child-under-attribute`.
- A non-table raises `props/attributes-not-a-table`.
- A host whose renderer omits `setAttribute` raises `host/no-attributes`.

`Attributes` is reserved only as a *bare* string key.
On a host that has a property of that name, `[Compose.property "Attributes"]` writes the property and is never reserved.

### `Compose.static`

`static(value) -> wrapped`

Marks a value as literal, so Compose writes a function value to the property and does not call it.

```luau
Widget { OnRequest = Compose.static(handler) }
```

---

## Structure

The structural builders return **directives** for the array part of a props table.
Each directive manages its own range of children through the host-neutral protocol.
This section also describes the focus, pool and cache helpers.

### `Compose.show`

`show(condition, builder, fallback?) -> directive`

Displays one subtree while `condition` is truthy.

```luau
Screen {
    Compose.show(isLoading, Spinner),
    Compose.show(hasError, ErrorPanel, EmptyState),
}
```

Compose rebuilds the subtree only when the *truthiness* of the condition changes.
A counter inside a `show` survives when its condition goes 1, 2, 3.

A branch can return a node or another directive directly. This keeps nested structure flat:

```luau
Compose.show(isOpen, function()
    return Compose.keyed { from = rows, key = keyOf, render = Row }
end)
```

When one branch contributes several sibling nodes, return `Compose.fragment(...)`.

### `Compose.presence`

`presence(condition, builder, options?) -> directive`

Retains a departing subtree until its exit completes. Without `exit`, it follows the same execution path as `show`.

```luau
Frame {
    presence(isOpen, Panel, {
        exit = function(nodes)
            return runtime.timeline { duration = 0.2 }
        end,
    }),
}
```

The builder receives `phase` and can return one node or an array of nodes.
`phase.exiting` is a readable that stays true while the subtree is leaving.

`exit` is called once, with the nodes that are leaving, at the moment the condition goes false.
The subtree stays mounted and owned until the object that `exit` returns reports `completed`. Compose then removes and disposes the subtree exactly once.
Anything with a `completed` readable works. A timeline is the obvious choice.

`presence` does not animate. Bindings in the retained subtree must read the exit progress and convert it into host values.

**Re-entry reclaims.** If the condition becomes true during exit, Compose keeps the same subtree and sets `phase.exiting` to false.
An animation that is bound to that value can reverse from its current position.
Compose neither rebuilds nor disposes the subtree. The abandoned exit cannot remove it later.

**Disposal wins.** An owner that is disposed during an exit releases the leaving subtree immediately.
A subtree on its way out never outlives the tree that made it.
An `exit` that raises, or that returns something with no `completed`, releases the subtree and reports the failure.
A broken exit must not become a leak.

### `Compose.switch`

`switch(source, branches, fallback?) -> directive`

Selects one subtree by key. A key without a branch mounts `fallback`, or nothing.
This is deliberately not an error. A key space that grows at runtime must degrade to empty and must not crash a frame.

```luau
Compose.switch(screen, {
    list = ListScreen,
    detail = DetailScreen,
    error = ErrorScreen,
}, Loading)
```

Like `show`, each branch can return either a node or another directive.

### `Compose.keyed`

`keyed { from, key?, render } -> directive`

A collection whose rows survive reordering.
`render(value, index, key)` receives the value and the index as **readables**, so a row renders again in place when its data or its position changes.

```luau
keyed {
    from = items,
    key = function(item)
        return item.id
    end,
    render = function(item, index)
        return Row {
            Name = function(use) return use(item).name end,
            LayoutOrder = index,
        }
    end,
}
```

The named `key` and `render` fields distinguish two callbacks that both accept a value.
Use the field names to keep identity selection separate from row construction.

`from` accepts a cell, a formula or a body. `key` defaults to the value itself.
If values are structural copies and not stable objects, supply a key function.

If the source is reordered, Compose **moves** the existing nodes. It does not destroy and rebuild them.
This keeps a text field focused, an animation running and a scroll position still.

Reconciliation skips matching key prefixes and suffixes when planning mounts, removals and moves. Every input item is still keyed and checked for duplicates before rows change, and retained row values and requested indices stay current. Full-array input therefore requires O(n) inspection even for one append; host work follows the changed range.

If a row factory raises, that row unwinds while reconciliation continues with independent rows.
Compose mounts or reorders the successful rows, and then reports all factory failures together.

- The update is not a transaction. Successful rows remain tracked for later reuse or removal.
- Clearing the source releases all rows.
- Row indices still refer to positions in the requested source list, including positions whose factory failed.

### `Compose.indexes`

`indexes(source, render) -> directive`

A collection keyed by position. The row at position 3 is always the same row. Only its value changes.
It is right for a window onto changing data, a log tail or a fixed set of slots.
It is wrong when items have an identity that must follow them around.

```luau
Compose.indexes(function(use)
    return use(logLines)
end, function(line, index)
    return Text { Text = function(use) return use(line) end }
end)
```

### `Compose.OrderedCollection`

`OrderedCollection { from, key, render | recycle, mode, viewport, layout, ... } -> directive`

Retains an ordered population in full or through a moving window.
It computes row sizes, grid wrapping and overscan.
It can follow the newest message, or preserve the position of the reader when earlier history loads.

```luau
OrderedCollection {
    from = messages,
    key = function(message)
        return message.id
    end,

    mode = "windowed",
    viewport = viewport,
    layout = { itemSize = 52 },
    overscan = 6,
    follow = "end",

    render = function(message, placement)
        return Row {
            Offset = function(use)
                return use(placement).offset
            end,
            Text = function(use)
                return use(message).body
            end,
        }
    end,
}
```

`mode` is explicit and has no threshold. `"all"` mounts everything. `"windowed"` mounts the visible rows plus `overscan`.
Population changes do not switch the retention policy.

`viewport` is a readable `{ offset: number, size: number, offsetRevision: number? }` in the unit that your host measures. `"windowed"` requires it.
`render` receives the `placement` of the row, a readable that carries its `index`, `row`, `column`, `offset`, `size`, `crossOffset` and `crossSize`.

Pass `recycle` instead of `render` to reuse mounted rows.
`recycle` receives the value, the placement and the key as readables.
When a key leaves the window, Compose can reuse its row for an arriving key. It updates the row's readables instead of destroying and rebuilding the row.
A recycled collection also keeps at most one retained window's worth of detached spare rows. This avoids remounting when fractional scrolling changes the visible count. An empty window releases every spare. Spare rows retain their subscriptions until reused or released.
When a key leaves the source, Compose releases its unused spare row and subscriptions.
A key that stays in the window keeps its row.
Use `recycle` only when the row reads its key and value through these readables and keeps no state that belongs to one key.
Pass exactly one of `render` and `recycle`.

Collections reconcile source membership immediately. For arrival stagger, start a sequence in the row builder using its placement index as the delay. For removal motion, keep the row record in the source while `presence` runs its exit, then remove the record when that motion completes. The [collection motion specification](../tests/structure/ordered-collection.verify.luau) exercises this composition and cancellation during teardown.

`layout` accepts a static options table, a cell or formula that holds that table, or a body that takes `use` and returns it.
The options are `kind` (`"list"` or `"grid"`), `columns`, `itemSize`, `gap`, `crossSize` and `crossGap`. For example:

```luau
layout = function(use)
    local metrics = use(themeMetrics)
    return {
        kind = "grid",
        columns = math.max(1, math.floor(use(viewportWidth) / metrics.tileWidth)),
        itemSize = metrics.tileHeight,
        gap = metrics.spacing,
        crossSize = metrics.tileWidth,
        crossGap = metrics.spacing,
    }
end,
```

- If resolved layout values change, Compose updates the placement, the extent, the controls and the retained window.
- Keys that are present in both windows keep their nodes, owners and component state. Keys that leave the window dispose normally.
- In `"all"` mode, every surviving key keeps its state through reflow.
- Static tables are construction-time options. To publish changes, use a readable or a body.

`itemSize` is the fixed size for a fixed collection and the estimate for a measured collection.
To correct the estimate as rows report their real sizes, pass `measured`, a readable of key-to-size.
A grid row is as tall as its tallest item. Measurements remain authoritative by key through reflow.
If a width or theme change invalidates them, publish cleared or updated measurements with the layout change in one batch.

**It does not scroll or measure the host.**
It computes placement and publishes requested scroll changes through `status.desiredOffset`.
The adapter reads the scroll position, measures rows and moves the viewport.
Supply `status`. Have the adapter apply its requested offset and publish the actual offset through `viewport`.

Reflow works as follows:

- It anchors the first visible key, excluding overscan, and preserves its offset relative to the viewport start.
- Compose clamps the requested offset to the new scroll bounds.
- End-following takes precedence. An explicit viewport offset change takes precedence over key anchoring.
- If the anchor key disappears, Compose preserves the current offset, within those bounds.
- The mounted window immediately covers the requested offset.
- The request remains pending while the reported offset and optional `offsetRevision` are unchanged, so repeated reflows accumulate without losing the anchor.
- If the adapter reports the requested offset, it acknowledges the request. If it reports a different offset, Compose treats that as an explicit scroll.
- An adapter can change `offsetRevision` for each explicit offset decision, even when `offset` stays the same. A revision change counts as an explicit scroll: Compose drops the pending request, computes the window at the reported offset and anchors from that window. End-following still takes precedence. Keep the revision unchanged on passive viewport reports. Adapters that omit it keep the offset-only behavior.
- Compose performs no host scroll.

`status` is a cell. The collection writes it **only when one of its fields differs**, not on every pass.
A scroll that keeps the retained range, the geometry and the measurements writes nothing.
An adapter that watches `status` therefore stays asleep on a frame with nothing to apply.
`controls` is a table that the collection fills with `offsetOf(index, align, size)`, `indexOfKey(key)` and `placementOf(index)`, to drive your own viewport.

`placementOf(index)` returns a frozen placement.
It returns the same table for the same index until the geometry or a measurement moves that index.
The placement readable of a retained row holds the same table, so a repaint that changes nothing allocates nothing.

`controls` has no `slotAt(offset)` and no `boundaryBetween(a, b)`. Both values derive from `placementOf`, so core does not carry them.

- The boundary before slot `index` is `placementOf(index).offset`.
- The boundary after that slot is `.offset + .size`.
- To find the slot at an offset, run a binary search over `placementOf`. The offset of a placement rises with the index, and each probe costs one tree descent:

```luau
local function slotAt(controls, total, offset)
    local low, high = 1, total
    while low < high do
        local middle = (low + high) // 2
        local placement = controls.placementOf(middle)
        if offset < placement.offset + placement.size then
            high = middle
        else
            low = middle + 1
        end
    end
    return low
end
```

`follow = "end"` keeps the view at the newest item. It disengages when the reader scrolls away. It stays active when new content arrives.

Scrolling costs the retained slice, not the population. The range is a division for uniform rows and a tree descent otherwise.
Work on the whole list occurs when list identity changes or changed layout values require new measured geometry.
An equivalent layout table does not rebuild geometry.

A change to the measured size of one row is incremental.
If you publish a new `measured` table, Compose walks the keys of that table to find what differs.
Each size that did change costs one row maximum and one prefix-tree update. That is a tree descent, not a rebuild.
Compose rebuilds the geometry only when the list identity or a layout value changes.

### `Compose.SpatialCollection`

`SpatialCollection { from, key, position, origin, tiers, render, ... } -> directive`

A world population that Compose retains by relevance, not by count, for 2D or 3D.

```luau
SpatialCollection {
    from = entities,
    key = function(entity)
        return entity.id
    end,
    position = function(entity)
        return entity.x, entity.y, entity.z
    end,

    origin = cameraPosition,
    cellSize = 64,
    hysteresis = 24,
    tiers = {
        { name = "full", radius = 80 },
        { name = "simplified", radius = 180 },
        { name = "marker", radius = 300 },
    },
    budget = { mountsPerFrame = 8 },

    render = function(entity, representation)
        return Marker {
            entity = entity,
            tier = function(use)
                return use(representation).name
            end,
        }
    end,
}
```

It decides **which entities have a representation and at what detail**. It does not place them.
The mounted item owns its own transform, so a moving entity keeps its nodes and updates its own bindings. Compose does not rebuild it.

- `tiers` are listed nearest first, by ascending radius. Past the outermost radius, an entity is not retained.
- `render` receives a `representation` readable that carries `tier`, `name`, `distance` and `pinned`.
- `position` returns two or three coordinates. A 2D world does not return a third.
- `hysteresis` widens a boundary **in the direction of leaving only**. An entity that oscillates on a tier radius settles and does not mount and dispose on alternate frames. An entity that has genuinely come closer is promoted immediately.
- `budget.mountsPerFrame` admits newly relevant entities over successive frames, nearest and most detailed first. Arriving in a dense area then fills the scene in and does not stall one frame. It needs the host `frames` capability. It subscribes only while there is a backlog.
- Departures are never budgeted. Keeping something that must be gone is a correctness problem, not a scheduling problem.
- `pinned` is a readable set of keys that Compose always retains, whatever the distance. Their tier is still what distance earns, so a pinned entity far away is a marker and not a full model.
- `importance` multiplies the radii of one entity, so a landmark stays relevant further out without a tier of its own.

After every pass, the collection writes `total`, `retained`, `queried`, `pending`, `perTier` and `cells` to the `status` cell.
Compare `queried` with `total` to see how much of the population the spatial index excluded from the query.

On Roblox, this collection complements instance streaming and SLIM. It does not restage them.
The engine already decides what it replicates and how it draws distant models.
The engine cannot infer which entities deserve a label, audio or a group marker, and how much construction one frame can do.
Ordinary geometry must still be streamed geometry.

### `Compose.TileCollection`

`TileCollection { viewport, tileSize, read, render, overscan? } -> directive`

Owns the nonempty tiles that intersect a rectangular camera view.
Coordinates are zero-based integers, including negative coordinates.
Each `(column, row)` is a stable identity within one collection. Use one collection for each map layer.

```luau
Compose.TileCollection {
    viewport = camera,
    tileSize = { width = 32, height = 32 },
    overscan = 1,
    read = function(use: Compose.Use, column: number, row: number): string?
        local rowCells = map[row]
        local tile = if rowCells ~= nil then rowCells[column] else nil
        return if tile ~= nil then use(tile) else nil
    end,
    render = function(tile: Compose.ReadOnlyValue<string>, placement: Compose.TileCollectionPlacement)
        return Host.Tile {
            Image = tile,
            X = placement.x,
            Y = placement.y,
        }
    end,
}
```

`viewport` is a cell, a formula or a body that returns `TileCollectionViewport = { x, y, width, height }` in the same units as `tileSize`.

- The grid origin is `(0, 0)`.
- Dimensions must be finite. Tile dimensions must be positive. Viewport dimensions must be non-negative.
- A zero-area viewport retains nothing, including overscan.
- The right and bottom edges are exclusive. A tile that partially intersects is included.
- Optional `overscan` is a non-negative integer number of extra rows and columns on every side. The default is zero.
- `tileSize` and `overscan` are construction-time options.
- Apply camera translation and zoom through the host. Publish the corresponding rectangle in grid-world units.
- Derived coordinate bounds must be safely representable integers.

`read(use, column, row)` supplies application data for each covered coordinate.

- Return `nil` for an empty or out-of-map coordinate. `false` is valid tile data.
- Read reactive inputs through `use`, including a cell that holds `nil` while an empty coordinate can become occupied.
- If the application replaces the map structure, read a reactive map or revision before you look up its cells. A plain table mutation alone does not publish a change.
- `read` must only read data. Create owned resources in `render`.

`render(value, placement)` builds one host node.

- `value` is readable and changes in place.
- `placement` is a frozen `TileCollectionPlacement` that contains `column`, `row`, `x`, `y`, `width` and `height`. It stays fixed for the mounted lifetime of that coordinate.
- Bind host properties to the readable value. Publish replacement values for changed records. The default equality is `==`.
- If `read` returns `nil`, or if the tile leaves the retained rectangle, Compose disposes the tile. If `read` later returns data, Compose builds the tile again. Persistent application state belongs in the map of the application.

A camera change or an observed data change reads the covered rectangle, including empty coordinates, and then reconciles its occupied tiles.
The cost depends on that rectangle, not on the full map.
A single visible edit still reads that rectangle again. Only changed bindings write to the host.
Per-coordinate reactive inputs outside the rectangle have no collection subscription.
When one node for each tile would be too expensive for the host, use chunk coordinates and a chunk renderer.

The collection delegates creation, placement and destruction to its host.
Storage, loading, atlas interpretation, terrain matching and collision remain concerns of the application or the adapter.
Build failures use the cleanup and partial-success contract of `keyed`.
The runnable [`tile-map` example](../examples/tile-map.luau) checks bounded reads, edits, camera churn and teardown with the test host.
It does not establish native rendering performance.

### `Compose.LayerStack`

`LayerStack(options) -> directive`

Retains stable keyed layers from bottom to top.
Each layer receives a readable state with `index`, `depthFromTop`, `top` and `covered`, so visibility and input policy update without a rebuild of the covered scene.
`retention = "top"` mounts only the top layer. The default `"all"` preserves covered state.

`render(value, state, key, phase)` also receives the same `phase` as `presence`: `phase.exiting` is a readable that stays true while the layer is leaving.
Without `exit`, a removed layer is disposed at once and `phase.exiting` never changes.

```luau
LayerStack {
    from = screens,
    key = function(screen) return screen.id end,
    exit = function(nodes, key)
        return runtime.timeline { duration = 0.2 }
    end,
    render = function(screen, state, key, phase)
        return Screen { leaving = phase.exiting }
    end,
}
```

`exit(nodes, key)` is called once, with the leaving layer's node, when its key leaves `from`.
The layer stays mounted and owned in its last position until the returned object reports `completed`. Compose then disposes it exactly once.
While it leaves, its state reports `top = false` and `covered` only when a remaining layer is above it, and it never counts toward the `top` or `covered` of the remaining layers.
If the key returns before the exit completes, Compose keeps the same layer and sets `phase.exiting` to false; the layer is not rebuilt.
Disposing the stack disposes leaving layers at once. An exit that raises or returns nothing with `completed` removes the layer and reports `structure/exit-failed` or `structure/exit-not-completable`.
Under `retention = "top"`, a popped top layer keeps leaving while the new top layer mounts.

### `Compose.MountBudget`

`MountBudget(options) -> directive`

Admits newly present keyed items over frames, ordered by the optional numeric `priority`. It removes departures immediately.
`mountsPerFrame` is required.
A backlog takes one frame subscription and releases it when drained. `status` reports `total`, `mounted` and `pending`.
`SpatialCollection` shares the same admission engine.

### `Compose.createFocusScope`

`createFocusScope(options) -> FocusScope`

Creates an owner-bound, host-neutral focus policy over stable enabled keys.
The controller exposes `current`, `focus`, `clear`, `first`, `last`, `next`, `previous`, `move` and `isFocused`.
For directional movement, pass `position`.
An adapter watches `current` and applies native focus, so noninteractive collections pay nothing.

### `Compose.focusNeighbor`

`focusNeighbor(from, candidates, direction) -> number?`

Returns the index that the rectangle ranking policy of Compose selects for a move from `from`, or `nil` when no candidate lies ahead.
Rectangles are `FocusRect = { x, y, width, height }`. `direction` is a `FocusDirection`.

- A candidate is ahead if its near edge is past the center of `from`. Without cross-axis overlap, it must also end past the leading edge of `from`.
- Candidates that overlap `from` on the cross axis rank first, by gap and then by center offset.
- Next come the candidates whose center lies within 45 degrees of the move, measured from the middle of the leading edge of `from`. They rank by center offset plus 0.028 times their distance along the move.
- The rest rank last, by center offset divided by `max(distanceAlongMove, 1)^0.15`.
- Equal scores prefer the smaller center offset, and then the first candidate in the array.
- Supply finite coordinates and positive widths and heights in the same units.
- An unknown direction raises `focus-neighbor/unknown-direction`.

This is a pure function. An adapter that owns focus geometry calls it with host rectangles.
Native focus parity needs a separate comparison on that host. This policy does not guarantee it.
It does not change the point-based navigation policy of `createFocusScope`.

```luau
local nextIndex = Compose.focusNeighbor(
    { x = 0, y = 0, width = 40, height = 40 },
    { { x = 60, y = 0, width = 40, height = 40 } },
    "right"
) -- 1
```

### `Compose.createPool`

`createPool(options) -> Pool`

Creates an owner-bound, opt-in pool for expensive resources.

- `acquire` returns `{ value, release }`.
- `release` is idempotent. It calls `reset`, and it retains at most the required finite `maxRetained`.
- Owner disposal destroys idle and checked-out resources exactly once.
- Compose never pools nodes automatically, because structural identity and cleanup remain explicit.

For owner lifetimes, see [ownership](ownership.md). For a complete example, see [composition-primitives.luau](../examples/composition-primitives.luau).

### `Compose.createKeyedCache`

`createKeyedCache(options) -> Cache`

Creates an owner-bound cache with arbitrary keys and a finite `maxRetained` limit.
When the cache is full, it evicts the least-recently-used entry.

- `get(key)` builds on a miss. On a hit, it returns the retained value and marks it most-recently-used.
- `peek(key)` reads without building or changing recency.
- `evict(key)` destroys one retained entry. It does nothing if the key is absent.
- `size()` returns the retained count.
- `keys()` returns the retained keys, least-recently-used first.
- Optional `touch(key, value)` observes every hit or miss without affecting retention.

Owner disposal destroys each retained value exactly once, least-recently-used first.
Cache values are not leases. A consumer holds references only while the cache retains them.
If you add a newer key, the cache can evict a value that a consumer still references.

This is the primitive for expensive, identity-keyed builds that a host must not repeat on every use.
For example, build one mesh for each distinct item. Reuse that mesh for every instance of the item.

### `Compose.geometry`

Pure rectangle arithmetic with no host and no state.
A frame is `{ left, top, right, bottom, width, height }`. Inputs need only `left`, `top`, `right` and `bottom`.
Applications supply the layout choices (sizes, margins, preference order). Compose does not choose them.

| Call | Meaning |
| --- | --- |
| `safeArea(viewport, insets?, margin?) -> frame` | Returns the viewport `{ width, height }` minus `insets { left?, top?, right?, bottom? }` and `margin` on every side. An overflowing inset gives a zero extent, never a negative one. |
| `fit(available, desired, options?) -> frame` | Places a `desired { width, height }` panel inside `available`. It caps the panel by `options.max`, raises it to `options.min`, and then limits it to the room. `options.anchor { x, y }` in `[0, 1]` places it (default centered). |
| `overlaps(a, b) -> boolean` | True only for shared area. Touching edges are clear. |
| `contains(outer, inner) -> boolean` | True when `inner` lies inside `outer`, edges included. |
| `firstClear(candidates, options?) -> (rect?, index?)` | Returns the first candidate that is inside `options.within` and clear of every `options.reserved` rect. It returns nil when all are blocked, so the consumer chooses the fallback. |

`firstClear` preserves extra candidate fields in its return type.
It validates `within`, the candidates and the reserved records as bounds at runtime.

Calls refuse bad input with these diagnostics:

- `geometry/invalid-number`: non-finite, or negative where a size or inset is expected
- `geometry/invalid-rect`: missing, or right before left, or bottom before top
- `geometry/invalid-size`
- `geometry/invalid-insets`
- `geometry/invalid-limits`: minimum above maximum
- `geometry/invalid-anchor`
- `geometry/invalid-candidates`

```luau
local area = Compose.geometry.safeArea(viewport, insets, 12)
local panel = Compose.geometry.fit(area, { width = 420, height = 600 }, { max = { width = 480, height = 640 } })
```

### `Compose.fragment`

`fragment(builder) -> directive`

Places several nodes where one child is expected, without a container that the layout did not ask for.
The builder may return a typed array of native nodes. Compose reads this array without changing it.

### `Compose.portal`

`portal(target, builder) -> directive`

A subtree that lives elsewhere in the host tree, such as tooltips, modals and world-space markers.
Its own slot stays empty. Its nodes go into `target`.
Its lifetime is unchanged. If you dispose the component that wrote the portal, Compose removes exactly what the portal added and leaves `target` standing.
The builder may return a typed array of native nodes. Compose reads this array without changing it.

### `Compose.boundary`

`boundary(builder, fallback) -> directive`

Contains subtree failures while the rest of the screen continues to run.
`fallback(failure, retry)` renders the failure.
The builder and fallback can return a node or a structural directive.
Use a directive to group children without a native wrapper.
A failure is anything that the subtree raises while it builds, while its watches run, or while its bound properties read a formula.

```luau
Compose.boundary(Summary, function(failure, retry)
    return ErrorPanel {
        Text = "Summary failed: " .. tostring(failure),
        [Compose.event("Activated")] = retry,
    }
end)
```

The boundary catches failures in its builder and in the watches beneath it.
These include property bindings, structural updates and user watches.
It does not catch a failure in its own fallback.
For the resource-unwind guarantees, see [failure cleanup](ownership.md#failure-unwinds-completely).

---

## Context

### `Compose.createContext`

`createContext<T>(default: T) -> Context<T>`

Creates a context with these methods:

- `context.provide<R>(value: T, body: () -> R) -> R`
- `context.read() -> T`

`provide` runs the body under a new owner and returns its result.
Owners created inside the body inherit the value. Children created later under those owners also inherit it.
This includes watch runs, slots, keyed children, OrderedCollection rebuilds and calls to `runtime.mount` or `runtime.mountFragment`.
Each nested provider has its own value. A provider does not change the value of a sibling owner.

`read` starts at `Compose.currentOwner()` and walks its parent owners.
It returns the nearest provided value, or the default if no provider is found.
With no active owner, or when the walk reaches a disposed owner, it returns the default.
The walk takes time proportional to the owner depth and allocates no storage.

```luau
local theme = Compose.createContext("light")

local dispose = theme.provide("dark", function()
    return runtime.mount(function()
        return Host.Label { Text = theme.read() }
    end, target)
end)
```

The value can be a cell or another readable. `read` returns that object unchanged.
It does not read the object or record a reactive dependency. Use `use(context.read())` to read a provided readable in a reactive body.

`provide` restores the previous active owner when the body returns or raises.
If the body raises, Compose disposes the provider owner and raises the original failure.
After a successful body, the provider owner stays with its creating owner so that later children can inherit its value.
With no active owner, `provide` can still run. The caller must release the resources created by the body.
Disposal clears the values stored on an owner and its link to its parent.

### `Compose.createSharedResource`

`createSharedResource(factory) -> acquire`

Creates a resource that several consumers share. Compose releases it after the last consumer leaves.

```luau
local useCatalogue = Compose.createSharedResource(function()
    local catalogue = buildCatalogue()
    return catalogue, function()
        catalogue:destroy()
    end
end)

-- In a component:
local catalogue = useCatalogue()
```

Each call acquires a reference and registers its release with the active owner.
When the last reference is released, Compose disposes the resource. A later acquisition builds a fresh resource.

The factory runs under the resource's own owner.
If the factory of A acquires B, A keeps that reference to B.
The first departing consumer of A releases neither resource. The last consumer releases both, innermost last, exactly once.
A failed factory releases its partial acquisitions and caches nothing.

`acquire.detached()` returns the value **and** its release, for a consumer with no owner and a lifetime of its own to manage.
Calling that release twice is safe. If you forget it, the resource stays held for the life of the process. That is why you must ask for this form.

### `Compose.easing`

The frozen table contains `linear`. It also contains `in`, `out` and `inOut` variants of `Quad`, `Cubic`, `Quart`, `Quint`, `Sine`, `Expo`, `Circ`, `Back`, `Elastic` and `Bounce`.
Each takes normalized progress in `[0, 1]`.
The `Back` and `Elastic` variants can return values outside that range to produce overshoot.

```luau
runtime.tween(function(use) return use(opacity) end, { seconds = 0.25, ease = Compose.easing.outQuad })
```

### `Compose.cubicBezier`

`cubicBezier(x1, y1, x2, y2) -> Easing`

Creates an easing function with endpoints `(0, 0)` and `(1, 1)` and the supplied control points. All control points must be finite; x coordinates must be in `[0, 1]`. The y coordinates may produce overshoot. Progress outside `[0, 1]` returns the corresponding endpoint.
The function solves the curve's x coordinate for each progress value, then returns its y coordinate. Pass it as `ease` to a tween, ramp or sequence.

```luau
runtime.tween(function(use) return use(opacity) end, { seconds = 0.25, ease = Compose.cubicBezier(0.42, 0, 1, 1) })
```

### Reduced motion

`spring` and `tween` both accept `reducedMotion`.
The policy is a cell, a formula or a body that reads a boolean.
It is a source, not a plain boolean, because the setting changes while the application runs.
A value that is neither raises `animation/bad-reduced-motion`.

```luau
local calm = Compose.cell(GuiService.ReducedMotionEnabled)
runtime.spring(function(use) return use(progress) end, { period = 0.3, reducedMotion = calm })
```

- While the policy reads true, the animated value reaches each new target on the frame that retargets it. Compose interpolates nothing, holds no frame listener, and writes once for each change instead of once for each frame.
- If the policy turns true in mid-flight, the value lands on its current target at once and the integrator settles.
- A policy that turns false again therefore starts from rest, not from a stale velocity.
- An absent or false policy leaves the animation unchanged.

Core reads the policy. It does not discover the setting, because core cannot read an accessibility preference.
A host can supply one: `host.reducedMotion` is the policy of every `spring`, `tween`, `ramp` and `sequence` that names none.
`createRuntime` raises `animation/bad-reduced-motion` for a host policy that is neither a cell, a formula nor a function.
An animation's own `reducedMotion` replaces it. A body that returns `false` keeps that animation moving.
On Roblox, [`ComposeRoblox.reducedMotion`](#composerobloxreducedmotion) reads the platform setting and
[`ComposeRoblox.createRuntime`](#composerobloxcreateruntime) can install it as the host policy.

#### `runtime.motion`

`runtime.motion(codec: Compose.Codec<T>) -> Motion<T>`

Selects a typed codec for `spring`, `tween` and `ramp`.
Each method retains the selected value type.
The runtime's direct `spring`, `tween` and `ramp` methods animate numbers using `Compose.numberCodec`.
For `spring` and `tween`, pass a reactive body that reads the target through `use`.
For `ramp`, pass the initial value.

A codec has `arity`, `encode(value, out)`, `decode(components)` and an optional `normalise(components)`. Its arity is a positive integer. `encode` writes into an existing buffer; `decode` returns the same type accepted by `encode`. Selecting a codec creates no owned work or frame subscription. Animations retain the runtime's ownership, shared clock and reduced-motion behavior.

```luau
local motion = runtime.motion(assert(ComposeRoblox.codecs().Color3))
local colour = motion.spring(function(use)
    return use(targetColour)
end, { period = 0.3 })
```

### `Compose.numberCodec`

`numberCodec: Compose.Codec<number>`

The numeric codec used by the direct runtime motion methods.

### `ComposeRoblox.codecs`

`codecs(source?: ComposeRoblox.CodecSource) -> ComposeRoblox.Codecs`

Returns typed optional codecs for `Vector2`, `Vector3`, `Color3`, `UDim`, `UDim2` and `CFrame`. The source supplies `datatypes` constructors and an optional `readCFrame` function. It can be a complete engine or a record of the required datatype capabilities. Without a source it uses the ambient Roblox engine. Each codec uses its source's constructors and is passed explicitly to the runtime. `ComposeRoblox.animatableTypes(engine?)` lists the engine's available datatype names, sorted.

### `Compose.createSpringState`

`createSpringState(position, arity) -> State`

Creates a spring state at rest at `position`.
The integrator is pure and public, so you can drive it yourself or test against it.

### `Compose.stepSpring`

`stepSpring(state, target, delta, period, damping) -> simulatedSeconds`

Advances `state` towards `target`, in place.
It integrates at a fixed 120 Hz internally, so the same animation produces the same curve at 30 fps and 240 fps.
It clamps a very large delta and does not simulate it. It returns the seconds that it actually simulated.

### `Compose.springAtRest`

`springAtRest(state, target, reference, tolerance) -> boolean`

Reports whether the spring has settled close enough to stop simulating.
The tolerance is relative to the initial travel distance. Springs with different travel distances can thus settle at the same relative point in their motion.

### `Compose.springCoefficients`

`springCoefficients(period, damping) -> (stiffness, drag)`

Returns the coefficients behind the model, for anyone who integrates it.

---

## Diagnostics

### `Compose.formatDiagnostic`

`formatDiagnostic(code, summary, fields?) -> string`

Formats a diagnostic without raising it. Adapters use it to report errors in the same format as core.

### `Compose.parseDiagnostic`

`parseDiagnostic(message) -> Diagnostic?`

Parses a Compose diagnostic into `{ code, summary, fields }`.
Use this inverse of `formatDiagnostic` instead of a separate parser for thrown messages.

```luau
local ok, err = pcall(build)
if not ok then
    local diagnostic = Compose.parseDiagnostic(tostring(err))
    if diagnostic ~= nil and diagnostic.code == "owner/no-active-owner" then
        -- diagnostic.fields.fix is the one-line remedy the message carried
    end
end
```

This pure function reads a string. It does not intercept, change or suppress the original failure.
Parsing adds no work to code that does not call it.

It returns nil for non-Compose diagnostics.
It accepts a source-location prefix, including the prefix that `error` produces at a non-zero level and that `pcall` often returns.

### `Compose.setWorkCounters`

`setWorkCounters(enabled) -> ()`

Turns work counting on. It is off by default. When it is off, it costs one boolean read, so a timing run measures the runtime and not the instrumentation.

### `Compose.readWorkCounters`

`readWorkCounters() -> WorkCounters`

Returns a snapshot of these counts: cell writes, writes suppressed, notifications, formula recomputations, recomputations suppressed, watch runs, watch schedules, schedules coalesced, drains and continuation passes.

```luau
Compose.setWorkCounters(true)
Compose.resetWorkCounters()
runtime:batch(function()
    for value = 1, 10 do count:set(value) end
end)
Compose.readWorkCounters().watchRuns   --> 1
```

### `Compose.resetWorkCounters`

`resetWorkCounters() -> ()`

Resets every counter to zero.

### `Compose.setYieldChecking`

`setYieldChecking(enabled) -> ()`

Runs every user function on a fresh coroutine, so that Compose reports a yield inside reactive code at the point of the yield.
It costs a coroutine for each user call. Use it for development and tests, not for a shipped frame loop.

### `Compose.profile`

`profile.start(now, options?) -> ()`
`profile.stop() -> ProfileReport`
`profile.label(node, name) -> ()`
`profile.active() -> boolean`
`profile.format(report, limit?) -> string`
`profile.data(report) -> ProfileData`

Records the work that each reactive write causes: cell changes, formula recomputations, watch runs and host property writes.
The report uses the graph labels that you provide.

The profiler is off until you start it. Its hooks share the work-counter branch and add no fields to nodes.
**Compose records labels only while the profiler runs.**
Start it before you build the screen, to capture those labels.
Earlier nodes still report work and fan-out under synthetic names such as `cell#12`.

- `start` takes the clock, because core does not read time on its own. Pass whatever your host uses to measure elapsed seconds.
- `options` bounds capture: `maxNodes` (default 4096) and `maxDrains` (default 256).
- Capture is aggregate and not a log, so nothing grows with the number of writes. **Compose records no application value.** The report holds counts, IDs and the labels that you supplied.
- `stop` returns the report and drops everything that the recorder held.
- `format` renders the report deterministically for a terminal. `data` returns the same content as plain tables that are ready for JSON.
- A failure inside the recorder cannot reach the application. The recorder marks itself broken, stops recording, and the report says that the numbers are incomplete.

```luau
Compose.profile.start(elapsedSeconds)

local level = Compose.cell(100)
Compose.profile.label(level, "item.level")

local dispose = runtime.mount(App, root)
-- ... drive a few seconds of the thing you are debugging ...

print(Compose.profile.format(Compose.profile.stop()))
```

```
compose profile: 4.017 s, 63 node(s) tracked

  writes 480 (12 suppressed) | recomputations 480 (61 published) | watch runs 61 | host writes 61
  schedules 61 (0 coalesced)

hottest:
  item.level                         480 writes, 12 suppressed, fan-out 1
      -> levelPercent                x480
  levelPercent                       480 recomputes (61 published)
      -> Frame.Size                  x61
  Frame.Size                         61 runs, 61 host writes
```

The report lists total work and the busiest nodes. Arrows identify the downstream work that each node causes.

### `Compose.inspect`

`inspect.start(options?) -> ()`
`inspect.stop() -> ()`
`inspect.active() -> boolean`
`inspect.label(owner, name) -> ()`
`inspect.snapshot() -> InspectReport`
`inspect.owner(owner) -> InspectOwner?`
`inspect.owned(owner) -> InspectOwnedCounts?`
`inspect.node(node) -> InspectNode`
`inspect.format(report) -> string`
`inspect.data(report) -> InspectData`

Reports node custody, owners and their retained resources, to explain why a resource remains alive.

```luau
Compose.inspect.start()
local dispose = runtime.mount(App, root)
-- ... the thing you expected to be gone is not ...
print(Compose.inspect.format(Compose.inspect.snapshot()))
print(Compose.inspect.node(suspiciousNode).because)
```

```
compose inspect: 1 outstanding mount(s), 402 node(s) with recorded custody, 0 pending

mounts:
  Dashboard  holding 1
    tree: 401 nodes owned, 1 adopted, 0 borrowed, 60 watches, 0 cleanups, 41 owners
    1 child owner
    owner#2  holding 42
      1 owned node, 40 child owners
```

`inspect.node(node).because` describes the ownership relationship in a sentence.

The inspector is off until you start it. When it is off, no field exists on any owner or node, no label exists, and nothing holds a reference.
The cost follows the same rule as [`Compose.profile`](#composeprofile):
**an owner that you build before `start` reports its total but not its breakdown.**
The report says which case applies. It does not report zeroes as though they were measurements.

`options` bounds capture: `maxOwners` (default 4096) and `maxNodes` (default 16384).
Every table that the inspector keeps is weakly keyed, so inspecting something never keeps it alive, and `stop` drops all of it.
Compose records no application value.

**`report.trackedNodes` counts nodes across the process. Do not assert per-test deltas on it.**
It counts a weak-keyed table of nodes whose custody Compose recorded.
The count falls when the collector reclaims entries, on its own schedule.
It can include nodes from unrelated tests that the collector has not yet reclaimed.
Identical operations can therefore produce different deltas. Use it only as a rough diagnostic count.

For exact owner-scoped deltas, use `inspect.owned(owner)`. It returns `{ ownedNodes, borrowedNodes }`.
`ownedNodes` counts the nodes that the owner created or adopted and will destroy on disposal.
`borrowedNodes` counts borrowed nodes while the owner holds them.

These counts decrease immediately when disposal calls `forget`. They do not wait for collection.
Other owners and allocation churn do not affect them:

```luau
Compose.inspect.start()
local owner = Compose.createOwner()
Compose.withOwner(owner, function()
	runtime.constructors.Frame { Name = "Kept" }
end)

Compose.inspect.owned(owner) --> { ownedNodes = 1, borrowedNodes = 0 }
```

Like `inspect.owner`, it returns `nil` while the inspector is not running.

For custody and disposal rules, see [ownership](ownership.md).

### `Compose.outstandingMounts`

`outstandingMounts() -> number`

Returns how many top-level mounts are not yet disposed. A test that asserts this is zero is a leak check.

---

## `test-scene`

### `TestScene.create`

`create() -> TestScene`

Creates an isolated, deterministic scene with a host adapter and inspection helpers.
Its nodes are frozen empty tables, so core code that reaches around the protocol fails immediately and does not work by accident.

```luau
local test = TestScene.create()
local runtime = Compose.createRuntime(test.adapter)

test.declareEvent("Button", "Activated")
test.dispatch(button, "Activated")
test.step(1 / 60)
test.failNext("insertChild")

test.counts().setProperty
test.liveNodes()
test.serialize(test.root)
```

The scene exposes these members: `adapter`, `root`, `makeNode`, `kindOf`, `propertyOf`, `attributeOf`, `nameOf`, `childrenOf`, `parentOf`, `isAlive` and `handlerCount`. It also exposes `declareEvent`, `dispatch`, `poke`, `step`, `stepPhase`, `now`, `failNext`, `clearFailures`, `counts`, `resetCounts`, `liveNodes`, `liveSubscriptions`, `leaked` and `serialize`.

`step(delta)` advances the clock and runs the shared frame listeners.
`stepPhase(phase, delta)` runs the listeners of one named phase in priority order, then subscription order, and leaves the clock alone.
The host accepts any phase name, and `counts().frameListeners` includes phase listeners.

It stores attributes for `string`, `number`, `boolean` and `nil`. It refuses anything else with a reason.
`failNext("setAttribute")` is the exception to the usual meaning of `failNext`.
It makes the next `setAttribute` *report* a refusal and not raise, because that is what the protocol asks that verb to do.

### `RobloxEmulator.create`

`create(environment, engine) -> Emulator`

Connects a [Verify Roblox test environment](https://github.com/voidmeld/verify/blob/main/docs/api.md) to the real Roblox adapter, from `test-scene/roblox`.
Verify owns the simulated engine: Instances, classes, signals, virtual time, disposal accounting and unsupported-member errors.
Compose adds operation logging and failure injection.
Pass the environment and `Verify.environmentEngine(environment)`. Verify supplies datatype conversion without wrapping objects or signals.
Compose does not require Verify at runtime.
The emulator keeps the types of the environment that you pass. To name its type, write `RobloxEmulator.Emulator<Verify.Instance, Verify.Environment>`.
The [runnable emulator example](../examples/roblox-emulator.luau) shows the complete setup.

The surface is `engine`, `adapter`, `render`, `environment`, `root`, `createInstance`, `log`, `clearLog`, `failNext` and `clearFailures`.
Use `environment` for time (`step`, `now`), engine-side changes (`poke`, `fire`), inspection (`childrenOf`, `propertyOf`, `liveObjects`, `liveConnections`) and `defineClass`.

- `adapter` uses `ComposeRoblox.createHost(emulator.engine)`.
- `render` wraps the renderer of that adapter, to log operations and inject failures. Tests therefore exercise the adapter in `src/roblox/init.luau` itself. Like that adapter, it has no `moveChild`.
- `createInstance(className, props)` also takes children in the array part and sets them before the parent.
- `log()` returns the ordered render operations `createNode`, `setProperty`, `setAttribute`, `clearProperty`, `insertChild`, `removeChild`, `destroyNode` and `setName`, each with the node and its class name.
- `failNext(operation, times?)` makes those verbs raise, except `setAttribute`, which reports a refusal instead, exactly as `TestScene` does.

See [simulation limits](roblox.md#what-the-simulation-cannot-check).

---

## `src/roblox`

### `ComposeRoblox.createRuntime`

`createRuntime(engine?, options?: { reducedMotion: (boolean | Compose.ReducedMotion)?, guiService: unknown? }) -> Runtime`

Returns a runtime that is bound to the Roblox host. This is the usual entry point.
Inside Roblox, call it with no argument. To run the adapter anywhere else, pass an engine.

```luau
local runtime = ComposeRoblox.createRuntime()
local dispose = runtime.mount(Overlay, playerGui)
```

`options.reducedMotion` sets the [reduced motion policy](#reduced-motion) of animations in this runtime that name none.
`true` follows `GuiService.ReducedMotionEnabled` until `runtime:dispose()`, which releases the connection. A source is used as given and stays borrowed.
`guiService` replaces the ambient service for `true`; pass it with an injected engine.
Absent or `false` leaves animations unchanged. The runtime shares the host's frame clock and property signals either way.

```luau
local interface = ComposeRoblox.createRuntime(nil, { reducedMotion = true })
```

### `ComposeRoblox.createHost`

`createHost(engine?) -> Host`

Returns the host itself. Pass it to `Compose.createRuntime` directly, or use it to reach a capability without a runtime, for example `host.observation.observeProperty`.

### `ComposeRoblox.animatableTypes`

`animatableTypes(engine?) -> { string }`

Returns every Roblox datatype that this engine can animate, sorted.
The available codecs are `CFrame`, `Color3`, `UDim`, `UDim2`, `Vector2` and `Vector3`.
The list excludes the core `number` codec.

### `ComposeRoblox.cleanup`

`cleanup(value) -> dispose`

`Compose.cleanup`, extended for Roblox:

- It disconnects an `RBXScriptConnection`.
- It cancels a thread.
- It destroys an `Instance`.
- It disconnects a table with `Disconnect` or `disconnect`.
- It passes everything else to the core.

Passing an Instance is an ownership statement.
For something that you did not create, `runtime.adopt` says it more clearly.
For something that you must *not* destroy, say nothing. Borrowed is the default.

### `ComposeRoblox.createCleanup`

`createCleanup(typeName?) -> cleanup`

Returns a `cleanup` that is bound to a particular way of naming types.
Inside Roblox, the default is the global `typeof`, which is what you want.
A test engine supplies its own, so that the real branches of the adapter are the ones under test.

### `ComposeRoblox.createViewport`

`createViewport(camera, engine?, options?) -> (Compose.ReadOnlyValue<{ width, height }>, Compose.ReadOnlyValue<boolean>)`

Returns a reactive `{ width, height }` that stays current from `camera.ViewportSize` through `GetPropertyChangedSignal`. Compose releases it on owner disposal.
Give the first result to a layout formula.
`camera` is anything with a `ViewportSize` property that has the shape of a Vector2. Ordinarily it is `workspace.CurrentCamera`.

A camera can report a placeholder before the client viewport exists.

- A size below `minimumSide` on either axis, or with non-finite dimensions, is unknown.
- The source ignores invalid updates and keeps its last valid size.
- Readiness starts false until the first valid size arrives, and then stays true.
- Before any valid size arrives, the source returns the fallback. Consumers never receive nil.

`options` is `{ minimumSide: number?, fallback: { width, height }? }`, with the defaults `100` and `{ width = 1280, height = 720 }`.
Read readiness when the difference matters, to hold a first layout or a fade-in. Ignore it when it does not matter.

### `ComposeRoblox.usableViewportSize`

`usableViewportSize(size, minimumSide?) -> boolean`

Checks viewport size without creating an observation subscription.
It is true when `size` is a pair of finite numbers at or above `minimumSide` on both axes. The default is `100`.

### `ComposeRoblox.preferredInput`

`preferredInput(inputService?, engine?) -> Value<PreferredInputClass>`

Returns the reactive input class for `UserInputService.PreferredInput`: `Touch`, `KeyboardAndMouse` or `Gamepad`.
It follows property changes for the lifetime of the current owner.
The optional arguments make adapter tests explicit. For ordinary Roblox use, call `ComposeRoblox.preferredInput()`.

### `ComposeRoblox.reducedMotion`

`reducedMotion(guiService?, engine?) -> Value<boolean>`

Returns a cell that holds `GuiService.ReducedMotionEnabled`.
It follows property changes for the lifetime of the current owner.
Pass it as a `reducedMotion` policy, or read it in a formula that combines it with an application setting.
This is the only place where Compose reads the setting, so a control library and its application can share one reading.
The cell belongs to the copy of Compose that made it. A package that bundles another copy must call its own copy's function.
The optional arguments make adapter tests explicit.

```luau
local calm = ComposeRoblox.reducedMotion()
runtime.spring(function(use) return use(progress) end, { reducedMotion = calm })
```

### `ComposeRoblox.preferredInputSpec`

`preferredInputSpec(preferred) -> PreferredInputSpec`

Returns style-selection data without an engine dependency.
It maps a `PreferredInput` enum value to its input class and its stable token: `touch`, `keyboard-and-mouse` or `gamepad`.

---

## Authoring project trees

`authoring` runs at build and edit time, never inside a mount.
The package guide is [`../authoring/README.md`](../authoring/README.md). This section owns the project-tree generator.

### `Author.set`

`set(options) -> EntrySet`

Wraps an authored entry array as a semantic entry set that `name` names, keyed by `idKey`, and optionally grouped by `roleKey`.
The set answers `byId` and `byRole` deterministically.

```luau
local props = Author.set { name = "props", idKey = "id", entries = { { id = "lamp" } } }
```

### `Author.validate`

`validate(set, rules) -> (boolean, { Violation })`

Checks a set against `idPattern`, `unique`, `required` and `refs`.
Violations return in entry order, and then in the rule order that this paragraph lists. Each is `{ setName, entryId, rule, detail }`.
`refs` skips absent fields. To reject them, use `required`.
A reference names either a target set with `into` or allowed values with `oneOf`.

```luau
local ok, violations = Author.validate(props, { idPattern = "^%l[%l%d%-]*$", unique = true })
```

### `Author.digest`

`digest(set) -> string`

Computes a content digest of a set: 16 lowercase hex characters, stable across key order and entry order.
The declaration name, `idKey` and `roleKey` are part of it, so a rename changes the digest.
This is change detection, not cryptography.

### `Author.coverage`

`coverage(set, keys) -> Coverage`

Reports authored IDs and roles that are missing from a registry key list. Use it to find entries without handlers before runtime.

### `Author.bake`

`bake` holds the emitters: `attributePlan`, `layoutSheet`, `registryModule`, `dataModule` and `outputs`.
The package guide [`../authoring/README.md`](../authoring/README.md) states what each one produces and what the package refuses to do.

`outputs(spec: { directory, files, prune? }, mode: ("write" | "check")?) -> OutputReport` writes generated text below one build directory, or checks it.
`files` maps a relative path to its text. A path that is absolute, empty or contains `.`, `..` or an empty segment raises `bake/bad-output`.
So does a path that passes through a symbolic link inside the directory. A spec that is not a table raises `bake/not-a-spec`.
The report is `{ written, stale, extra, unchanged }`, with sorted path lists.

- `"write"`, the default, creates folders and writes each file whose bytes differ. It leaves an equal file untouched, so build tools see no change.
- `"check"` writes nothing. `stale` lists each planned file that is missing or differs.
- With `prune = true`, `extra` lists files below the directory that the plan does not name. `"write"` removes them, with each folder that this leaves empty, and `"check"` only lists them.

### `authoring/design-views`

`require(<compose>/authoring/design-views)` exports `designViews(spec) -> { [path]: string }`.
The spec is `{ library, designs: { DesignSource }, emit: Design.EmitOptions?, extension: string? }`.
A `DesignSource` is `{ source: string, variants: { string }? }`: the emitted source of a base design and the text of its [variant modules](#designvariants).

The result maps `<design name><extension>` to `Design.emit` of the base and of each resolved variant. The extension defaults to `.luau`.
Two views with one name raise `bake/duplicate-id`, so each variant needs its own `name`.
Source that does not parse and a variant that does not fit its base raise the reader's or `Design.variants.apply`'s error.
The function reads and writes no files. Pass its result to `Author.bake.outputs`.
This module loads `src/design`. `Author` itself does not, so a build that generates no views never loads it.
[The Design guide](design.md#the-build-time-workflow) owns the workflow.

### `Author.placement`

Build-time geometry and semantic placement resolution over positions `{ x, y, z }`.
The consumer supplies content, anchor positions, routes and thresholds.
Compose resolves generic rules and checks the result without application policy or engine state.

| Call | Result |
| --- | --- |
| `distance(a, b, space?)` | Distance in xz (default) or xyz. |
| `distanceToPath(point, path, space?)` | Distance to the nearest segment in xz. |
| `alongLateral(point, from, to, space?)` | Signed `(along, lateral, length)` for one segment in xz. |
| `nearest(point, items, positionOf)` | Nearest item and xz distance. Ties keep the first item. An empty list returns `(nil, math.huge)`. |
| `ring(count, radius)` | Evenly spaced `{ x, z }` offsets, starting on the positive x axis. |
| `spread(ordinal, step)` | Golden-angle `(dx, dz)` offset with radius `step * sqrt(ordinal - 1)`. Ordinal 1 is the origin. |
| `pathPoint(path, along, lateral, y)` | Position along a path. It extends the end segments when needed. Positive lateral uses the segment normal `(-uz, ux)` in xz. The result uses the supplied height. |
| `resolve(spec)` | Positions keyed by entry ID. |
| `check(points, constraints)` | Violations in constraint order. |

#### Resolve rules

`resolve` takes `{ anchors?, routes?, spreadDistance?, entries }`.
Anchors map IDs to positions. Routes map IDs to paths of at least two positions.
Each entry is `{ id, kind, ... }`:

| Kind | Fields | Position |
| --- | --- | --- |
| `absolute` | `x`, `y?`, `z` | The stated position. |
| `offset` | `from`, `dx`, `dy?`, `dz` | The referenced position plus the offset. |
| `route` | `route`, `along`, `lateral`, `y?` | `pathPoint` on the named route. |
| `spread` | `from`, `ordinal` | The referenced position plus `spread(ordinal, spreadDistance)`, keeping its height. |

- `from` names an anchor or another entry.
- Entries can appear in any order. Cycles and missing references refuse.
- The result contains one new position for each entry. It does not echo anchors and does not change inputs.
- The rule fields `y` and `dy` default to zero.
- Anchor, route-vertex and check-point positions require `y`.
- A spread rule requires a finite, non-negative `spreadDistance` and a positive integer ordinal.

```luau
local positions = Author.placement.resolve {
    anchors = { origin = { x = 0, y = 0, z = 0 } },
    entries = {
        { id = "lamp", kind = "offset", from = "building", dx = 4, dz = 0 },
        { id = "building", kind = "offset", from = "origin", dx = 20, dz = 10 },
    },
}
```

#### Check constraints

Pass resolved positions directly to `check`, or supply your own table keyed by ID.
Each constraint declares a `kind` and its required fields:

| Kind | Fields | Requirement |
| --- | --- | --- |
| `separation` | `ids`, `minimum` | At least two IDs. Every pair is at least `minimum` apart. |
| `clearance` | `subject`, `from`, `minimum` | `from` is nonempty. Its nearest point is at least `minimum` from the subject. |
| `within` | `subject`, `anchor`, `radius` | The subject is within `radius` of the anchor. |
| `path` | `subject`, `path`, `halfWidth` | The subject is within `halfWidth` of the path. |

- `separation` and `clearance` accept a non-negative `tolerance`. The default is zero.
- `clearance` with `strict = true` rejects a distance that equals `minimum` and does not apply tolerance.
- Each violation is `{ index, kind, subject, other?, actual, required }`. `index` names the constraint.

```luau
local violations = Author.placement.check(positions, {
    { kind = "clearance", subject = "lamp", from = { "building" }, minimum = 8 },
})
```

#### Spaces and refusals

`nil` means `"xz"`. `distance`, `separation`, `clearance` and `within` also accept `"xyz"`.
`path`, `distanceToPath` and `alongLateral` accept only `nil` or `"xz"` and refuse `"xyz"`.

- Coordinates and numeric inputs must be finite.
- Thresholds, tolerance, ring radius and spread step must be non-negative.
- Ring count and spread ordinal must be positive integers.
- `pathPoint` rejects a zero-length segment anywhere in its path. `alongLateral` requires distinct endpoints in xz.

Refusals use `placement/` codes: `non-finite-number`, `negative-number`, `unknown-space`, `unsupported-space`, `short-path`, `degenerate-segment`, `bad-ring`, `bad-ordinal`, `bad-rule`, `duplicate-id`, `unknown-anchor`, `unknown-route`, `unknown-rule`, `cyclic-reference`, `bad-constraint`, `unknown-point` and `unknown-constraint`.
Missing required constraint fields and undersized ID lists raise `placement/bad-constraint` with the constraint index and field.

### `Author.projectTree`

`projectTree(plan) -> { documents, order, manifest }`

Generates a Rojo project tree document for each target in one mount plan. It also returns a manifest of mounted paths and its digest.
The function is pure. It reads no files, so the consumer supplies the source facts as data and gets the same result for the same plan.

```luau
local Author = require(path.to.compose.authoring)

local result = Author.projectTree {
    mounts = {
        { at = { "ReplicatedStorage" }, name = "Shared", path = "source/shared" },
        { at = { "ServerScriptService" }, name = "Boot", path = "source/server/boot.luau" },
    },
    variants = {
        { name = "release", excludePrefixes = { "source/fixtures/" } },
    },
    targets = {
        { name = "alpha", document = "build/alpha.project.json" },
        {
            name = "beta",
            document = "build/beta.project.json",
            variant = "release",
            identity = { at = { "ReplicatedStorage" }, name = "BuildIdentity", values = { commit = "abc123" } },
        },
    },
}
```

A `Mount` names its tree location as `at`, an array of ancestor names, then `name`, and then a source `path`, a `className`, or both.
It can also carry `properties`, `attributes`, `ignoreUnknownInstances`, `siblings` and `requires`.
A missing ancestor becomes a `Folder`.

A `properties`, `attributes` or `Identity.values` entry, and a `Variant.properties` entry, each take a `RojoValue`:

- a string
- a finite number
- a boolean
- an array of finite numbers
- a table with exactly one string key whose value is itself a `RojoValue`

The tagged-table shape names a Rojo type. Each of `{ Enum = 2 }`, `{ Color3 = { 1, 0, 0 } }` and `{ CFrame = { 0, 0, 0 } }` is one `RojoValue`, and nesting composes them freely.
A table with two or more keys, or a non-finite number anywhere in the shape, is refused.

A `Target` names the document to write and can take a `variant` and an `identity`.
Two targets can share a mount plan and have different identity values. The caller supplies each build identity to the same generator.

A `Variant` is data:

- `excludeExact`, `excludePrefixes` and `excludeSuffixes` drop source paths.
- `mounts` adds mounts.
- `properties` merges properties into a named tree location.
- `excludeAt` drops a mount by its tree location, `at` plus `name`, and every mount nested under that location. This reaches a mount that carries a class and no path.
- A mount in `mounts` can set `replace` to overwrite a base mount at the same `at` plus `name` location. It rejects replacement if no base mount exists there.
- The base plan never changes, so one target that takes a variant leaves the others alone.

The generator refuses a plan and does not emit a tree that breaks at runtime.

- **Sibling closure.** A mount that declares `siblings` requires all those source paths under the same parent. The mounted module uses those sibling paths at runtime.
- **Bare relative requires.** The default `requirePolicy` is `alias-only`. It rejects requests that start with `./` or `../`. Relative requests can break when a module moves. Set `requirePolicy` to `any` to allow them.
- **Collisions.** The generator rejects duplicate mount locations, duplicate target names and identity records at occupied locations. It also rejects unknown variants, mounts without a path or class name, and invalid property values.

`manifest.digest` is 16 lowercase hex characters over the manifest. It is change detection, not cryptography.

## Design

Require `src/design`. It loads only what validating and rendering a document need; `emit`, `parse`, `parseScene`, `literal`, `parseLiteral`, `history`, `session`, `link`, `imports` and the document edit calls load their modules on first use. A `Library` provides `name`, `parameter`, `parameterType`, `prelude`, `returnType`, `readable`, `cell` and `kinds`. Each kind declares `fields`, `children`, a source `call` and `build(props, children, name) -> unknown`. Builders use the supplied runtime under the active owner. They own subscriptions and created nodes. Inputs, token tables and mount targets stay borrowed.

`library.containerKind` names the default list container for wrapping. Without it, wrapping uses the root kind, which must accept a list of children. The bundled libraries use `Stack` and `Model`.

### `Design.document`

`new(name, library, rootKind) -> Document` creates a document. Edits return copies that pass validation. The edit calls are `insert(value, library, parentId, kind) -> (Document, id)`, `change(value, library, id, key, Value?)` and `rename(value, library, id, name)`. They also include `move(value, library, id, parentId, before?)`, `remove(value, library, id)`, `setContract(value, library, contract)` and `bind(value, library, id, Bind?)`. `showWhen(value, library, id, inputOrItemField?, options?)` sets the display condition. `content(value, library, id, key, kind)` adds a content subtree. `validate(value, library)` rejects invalid fields, bindings, references and structure. Documents contain plain data only, with at most 500 nodes and 32 levels. `copy(value)` copies a document. Literal copying, literal validation and sequence lookup remain private implementation helpers.

`showWhen` without `options` names a boolean input, state or item field in `Node.when`, and the child shows while it is true. With `options: { string }`, `when` names a text enum and `Node.whenIs` holds the options that show the child. The enum is a static string input with `options`, or a string item field with `options` inside a row. List at least one option and fewer than all of them, each a distinct option of that enum. A state, an input without `options`, an unknown option and `whenIs` without `when` are rejected. An input enum is read once when the component is called, as a root variant selector is. An item enum follows its row reactively. Emission writes one comparison for each option, joined by `or`, on one line: `return props.season == "autumn" or props.season == "winter"`. The parser reads that form back. A conditional child still belongs in a list container, outside its row. Passing `nil` as the condition clears both fields.

`setRootVariant(value, library, RootVariant?)` sets the document's optional `rootVariant = { input, value, kind, props, children?}`. The selector is a required static string input with `options`. When it equals `value`, the alternative `kind` and its own `props` replace the root kind and props. Other enum options use the ordinary root. Both kinds must accept list or slot children. With `children`, the alternative owns a separate tree, including an empty tree; its node ids must be distinct from the ordinary tree. Without `children`, both roots share exactly one unconditional content node, emitted through one `rootContent` function. Either root can still hold template props; their nodes sit in the root's children beside the shared node, and each root renders only its own. They keep the root's name, `nameInput` and tags. Both forms return the selected named root directly and build only its content. Selection occurs once per component call or render; it is not reactive.

When a container repeats children from a list input, the emitted keyed directive
reads a plain value through `function() return props.items end` and accepts a
cell or readable directly. Each named row factory is emitted once, including
inside a page record.

`setRowVariant(value, library, id, RowVariant?)` sets a row template root's `rowVariant = { item, cases }`. The item field must declare string `options`. Each `VariantCase` is `{ value, kind, props, children }`, with its own props and child tree. Cases select distinct enum options and leave at least one option for the ordinary row root. All alternatives keep that root's name and tags. Emission uses a fixed enum selection at the start of the row factory, in inline and named row functions. When a case builds a different kind, the row function declares the library's `returnType`. Selection occurs once when the row is built; other item bindings remain reactive. Include the discriminant in the caller's key when changing it must replace a retained row. Variants on descendants outside a row factory, undeclared enum fields and arbitrary conditions are rejected.

`tag(value, library, id, tags?)` sets fixed style tags. `bindTags(value, library, id, Value?)` binds tags to an input or item field and replaces fixed tags. `Node.tagBinding` holds that binding. A source supplies a prepared string or list of strings; list sources declare `type = "list"` and a named string-list `luauType` such as `Tags`, defined as `{ string }` in the library prelude. No tag selection expression is stored in the document. Emission passes the binding to the library's tag call. Direct rendering normalizes a string to a one-element list and calls `library.tags.apply` with the current complete tag list. With live bindings, readable sources update through an owned watch, which ends on disposal or failed-build unwind. Libraries must replace the applied set on each call. Sources remain borrowed.

`insertSlot(value, library, parentId, input, at?) -> (Document, id)` inserts a slot factory at an ordinary child position in a list container. The node is `{ id, kind = "$slot", name = input, slot = input, props = {}, children = {} }`. It accepts only a value slot input and carries no props, tags, bindings or children. Required slots emit `props.body()`; optional slots emit `if props.body then props.body() else nil`. This presence check is restricted to the declared slot factory. Rendering calls the supplied factory at that position under the active owner, with normal failed-build unwind. A missing optional factory contributes no child; a missing required factory raises an error. No runtime wrapper node is added.

`content(value, library, id, key, kind) -> (Document, childId)` also accepts a `value` field without `perRow`. Its top-level `{ ["$template"] = childId }` marker supplies one authored node directly, emitted as `item = UI.Kind "Name" { props }` and resolved as `Resolved.value` before the receiving kind builds. The child remains editable and owned by the active owner. Content fields and nested record templates retain their lazy factory form; node references retain their deferred capture form.

A field's `type` is `string`, `number`, `boolean`, `choice`, `color`, `vector3`, `value`, `event`, `content`, `node` or `datatype`. `value` accepts plain tables, including attribute maps. `datatype` supplies a name such as `UDim2` or `Enum.AutomaticSize`. The source writer converts these literals into constructor calls. Kind builders interpret literals during direct rendering. `tokens = true` permits token bindings. `luauType` annotates emitted table literals. `perRow` makes a literal a row function. `requires` controls dependent fields. `seeds` provides children on insertion.

A `node` field defaults to `reference = "readable"`, emitting a deferred `function(use)` that asserts the captured value. Set `reference = "native"` for controls that take a native node directly: a `{ node = id }` binding emits `assert(refs.id:peek(), "Node reference is not captured")`. The target must already be captured when that field is evaluated; forward references and ancestors are unavailable then. Native fields reject `nodeFrom` selection. The reader preserves these assertions and byte-exact emission without casts. Direct rendering still supplies `Resolved.node`; the library samples it before calling its native control. A `node` field can also bind an input whose `type` is `node`, so a document can reference a node the caller supplies, such as a part of a rig loaded at runtime. The input's `kind` is `value` or `readable`, it carries no `preview`, `fields` or `options`, and a native field needs a `value` input. Emission writes `props.<input>`, typed as the library's `returnType` unless `luauType` names another type. Direct rendering passes the binding through, so bind it with `{ node = readable }`. An unbound node input leaves the field unset, and the design editor draws the rest of the design. Node inputs cannot be state, item fields or output arguments, and other fields cannot bind them.

A `Value` holds exactly one of `literal`, `input`, `item`, `output`, `token`, `state`, `node`, `nodeFrom` or `play`. Event outputs can provide fixed `args` and current item `fields`. A `content` field binds a slot input or a content subtree. `Bind` is `{ from, key, row?}`. `from` names a list input or the enclosing row's list field. `key` names its stable key. `row` selects the template child. Row variants of different kinds can share a `nameField`; each selected root reads that same field directly. Other children stay beside the repeated content. Template kinds receive `rows` and `template` values through the properties named by `source` and `template`.

`Bind.from` also accepts `"pages.rows"` when the current outer collection is `pages` and its row declares a `rows` list field. The qualifier must name that current collection, rather than another input or an arbitrary ancestor. This form emits a local `row_pages` alias and reads `use(row_pages).rows`, retaining the qualified address through parsing. Unqualified row list fields remain supported. Inner rows keep their own keys, bindings and ownership when the outer row changes.

Numeric datatype literals are component arrays. Each component accepts a number or `{ input = "offset" }` naming a required numeric input. With `tokens = true`, it also accepts `{ token = "size.pill" }`. For example, `{ literal = { 1, 0, 0, { token = "size.pill" } } }` describes `UDim2.new(1, 0, 0, T.size.pill)` when `library.token = "T."`. Names follow the library's token syntax. Plain `value` tables keep their usual meaning. Input components bind a whole number; callers prepare arithmetic results.

### `Design.datatype`

`literal(components: { DatatypeComponent }) -> Literal` copies a typed component array into a document literal. `DatatypeComponent` is `number | { token: string } | { input: string }`. `token(literal) -> string?` and `input(literal) -> string?` read valid component references containing exactly the named field. `arity` lists component counts for `UDim2`, `UDim`, `Vector2`, `Vector3`, `Rect` and `NumberRange`.

### Design contracts and types

`Kind.selectionTarget(built, use) -> unknown` is an optional editor hook. Return the current visual GuiObject for the object returned by `build`, or `nil` when no surface is presented. Read live target state with `use` so outlines update when a portal opens, closes or replaces its surface. The editor reads native bounds and hides outlines for detached or hidden targets outside its stage. Kinds without this hook use their built object. The hook does not change emitted source or authored node references.

`Contract` is `{ inputs: { Input }, outputs: { Output } }`. An input has `id`, `kind` (`value`, `readable` or `cell`), `type`, optional plain-data `preview`, `required`, `fields` and `luauType`. Input types are `string`, `number`, `boolean`, `color`, `image`, `list`, `record`, `slot` and `node`. List and record `fields` recursively declare `{ id, type, fields?, luauType?, options?}`. String item fields can declare at least two distinct nonempty enum options, which emit a string literal union and cannot override `luauType`. Emitted list items and nested records retain these shapes.

`luauType` overrides the emitted base type of an input or item field. It accepts identifiers and qualified type names, such as `UDim2` and `Controls.Geometry`. `kind` still wraps that type in the library's readable or cell type. Named imports can come from the library prelude or static `local Name = require(...)` declarations before the Design header. Parsing retains additional declarations in `Document.typeImports`; copying, editing and emission preserve them without duplicating imports supplied by the library or emit prelude. Imports accept string module paths, named paths with literal string indexing, and `game:GetService("Service")` paths. Computed module paths are custom code. This annotation does not convert previews or runtime values. Slot inputs require `kind = "value"` and emit `() -> <luauType or library.returnType>`; an optional slot makes the factory optional. This permits native model factories inside a UI Design without changing its return type. Validation rejects invalid type paths.

A static string input can declare `options: { string }` with at least two distinct nonempty strings. It emits a union of those string literals and retains the options in the contract header. A preview must be one of the options. Root selection reads only this enum; no expressions or arbitrary value conditions are part of the format. Direct rendering rejects missing or unknown root selections and readable selector bindings.

An output has `id`, optional `args: { InputType }` or `row` naming a list input with fields. Outputs emit optional typed callbacks; a row output receives the exported list item type. An output marker inside a literal is `{ ["$output"] = "onPick", ["$row"] = true }` to pass the current row. A literal record field can read an input with `{ ["$input"] = "title" }`, which emits `props.title`. The marker contains only `$input` and must name a declared input. It works beside `$template` factories in page records, including typed hoisted records. Direct rendering forwards the supplied value or readable, so the receiving control owns its normal binding behavior. Slots and outputs keep behavior in the consumer while the document owns structure.

An event field binds an output, or a `cell` input for a control that accepts a writable value in place of a callback; the control receives the cell. An event Value can set `output` and ordered `arguments: { ActionArgument }`, with each argument either `{ item: string }` or `{ event: number }`. For `(rowKey, text)`, use `{ output = "onChange", arguments = { { item = "id" }, { event = 1 } } }`; for focus, use only `{ item = "id" }`. Declare the output's `args` in that same order. Item types must match; event indices are positive, contiguous and refer to native event positions. Repeated event indices must agree on type. Emission writes typed `event1`, `event2` parameters and preserves the list order through parse/emit and rendering. Row fields are read at invocation. This form cannot mix with legacy constant `args` or `fields`.

### `Design.emit`

`emit(document, library, options?) -> string` writes a typed Luau component and its plain-data contract header. The parser reads it without execution. Supported edits keep the same result after writing and reading. The literal functions convert plain data. Invalid source or literals raise an error.

Typed reference-cell tables wrap at the configured source width, including multiple forward references. The writer emits formatter-stable reference declarations and preserves parse/emit bytes. Library preludes and supplied source snippets must already follow the consumer's formatter settings.

The writer sorts each run of adjacent `local Name = require(...)` declarations by name in byte order. It sorts each run of adjacent `local Name = game:GetService(...)` declarations the same way. This is the order that StyLua `sort_requires` keeps, so a formatter with that option does not change the header. A blank line or any other statement ends a run. Put a blank prelude line between two declarations when the second reads the first. A sequence step that sets a state value, or that is wider than the source width, has one field on each line. A source without header declarations has one blank line after `--!strict`.

The writer omits a literal only when it equals its field's declared `default`, the value the called control uses when the prop is absent. Kind `defaults` are values a new node starts with, so the writer keeps them. It also omits a template wrapper's key when it equals the key field's declared default. `UDim2` uses `fromOffset` for zero scales and `fromScale` for zero offsets. Other values use `new`. All-zero and all-one vectors use `zero` and `one`. Token components stay as token expressions, even when their resolved value is zero.

Datatype input components emit `props.offset` for static inputs. If any component reads a readable or cell input, the entire constructor emits inside `function(use) return ... end`, reading those inputs through `use(props.offset)`. This keeps updates on the affected property. The numeric input must be required and cannot override its Luau type with a nonnumeric type.

Nodes may carry `hidden` and `locked` editor flags. Source stores these flags by child path in `_design.editor`. They do not become builder properties or remove nodes from the emitted component.

`EmitOptions` accepts `name`, `rowFunctions`, `localControls`, `controls`, `propsType` and `prelude`. The generated component accepts the library controls parameter and typed `Props`. Readable inputs pass directly to controls. `library.show` and `library.keyed` name structural functions in generated source. A `library.token` ending in `.` writes token paths (`Tokens.font.title`); other token names become resolver calls. Token tables belong to the consumer and may contain host datatypes and reactive values. Attributes use an ordinary `value` field forwarded by the kind to the runtime's reserved `Attributes` property; Design adds no host attribute policy.

Node references use `library.cell<library.returnType?>` cells with explicitly typed `library.newCell` construction and a typed capture function. The emitted binding is a formula that asserts capture and returns a non-nil `library.returnType`, matching fields that require a node. References may point forward in the tree; consume them after their targets are built. Reading an uncaptured target raises `Node reference is not captured`, including an unknown selected name. Selected references use a string-indexed table of `library.readable<library.returnType?>` internally. The library return type must describe nodes accepted by its node fields; no casts or host-specific node types are inserted by Design. Direct rendering enforces the same capture boundary.

### `Design.parse`

`parse(source, library) -> Document` reads an emitted component and validates its contract without executing source.

It accepts `UDim2.new`, `UDim2.fromOffset`, `UDim2.fromScale`, `UDim.new` and vector `new` calls with numeric, token or input arguments, including constructors wrapped in datatype input formulas. It also accepts `Vector2.one`, `Vector2.zero`, `Vector3.one` and `Vector3.zero`. These forms normalize to component arrays. Emitting, parsing and emitting again preserves the emitted bytes.

### `Design.literal`

`literal(value: Literal) -> string` writes plain data as a deterministic Luau literal.

### `Design.parseScene`

`parseScene(source, library) -> Document` reads a literal Roblox3D scene for preview.
Pass the 3D library or its schema. The module can return the table directly or
return a local immediately after its literal initializer. A qualified type name
on the local is optional. The reader skips the prelude without executing it.
Use double-quoted strings, plain data and literal, input, item, node or token
properties. Rows and root variants keep their preview values and child trees.
An unsupported property binding, a tag, a computed value or a document that
fails validation raises an error. This reader does not provide a source writer.

### `Design.parseLiteral`

`parseLiteral(text: string) -> Literal` reads a plain-data Luau literal and raises on invalid input.

### `Design.render`

`render(document, library, context?) -> unknown` builds through the library. `RenderContext` accepts `inputs` (plain snapshot values), `bindings: { [string]: Resolved }`, `outputs` (handlers receiving an argument array), `slots` (owned content factories), `token(name) -> Literal`, `resolveToken(name) -> Resolved`, `decorate(node, built)` and `players(players)`. `resolveToken` takes precedence over `token` and supplies native or reactive tokens directly to kind builders without a second token representation.

Datatype component tokens must resolve to numbers. `resolveToken` can supply a numeric `value`, `literal` or `readable`. Reactive components produce a readable component array. The builder converts the resolved array to its host datatype.
Input components use `bindings` before snapshot inputs and previews and must also resolve to numbers. A reactive input component produces a readable array, preserving borrowed inputs and updating only consumers of that datatype.

`exclude(node) -> boolean` skips a node and its subtree. The editor uses it for hidden nodes. Rendering without this callback includes hidden nodes.

`Resolved` supplies `literal`, opaque `value`, `readable`, `callback`, `slot`, `rows`, `template`, `node` and `key`. A binding takes precedence over snapshot inputs and previews and reaches the kind builder without conversion. Use `readable` for live plain values, `rows` for a live row collection, and `value` for an opaque host value or formula that the builder understands. Bindings do not transfer ownership of sources. Builders must consume the appropriate resolved member and pass structural children to runtime constructors.

Supplying `bindings`, including an empty table, enables live conditional children and keyed repeated children through Compose structural directives. Template kinds receive reactive row formulas, including nested item lists. Replacing a keyed row updates its item bindings and event arguments; removing it disposes its owned subtree. Without `bindings`, rendering uses snapshots for list structure and conditions, as an editor preview does. Mount live designs under an owner and dispose their mount normally. Failed mounts unwind slots, nodes and subscriptions through the runtime.

### `Design.extend`

`extend(library, { kinds, prelude? }) -> Library` adds kinds and deduplicates prelude lines; duplicate kinds refuse.

### `design/roblox-3d-library`

`renderLayer(construct, kind, label, fields, bindings?)` renders one emitted native layer under the caller's active owner. Supply native values for the design fields, including enum items, vectors, colours, sequences and a CFrame for `transform`. Resolve assets before calling. The function checks the field names against the schema, maps them to native properties, chooses the part class and calls `construct(className, props, label)` once. It returns the constructor's result. Supply runtime references, events and already built children in `bindings`. The renderer copies that table, appends numeric children from the layer and applies the designed properties last. A part defaults to anchored. Use an explicit mesh child for this path. Use `create` with `Design.render` for literal conversion, structural templates, asset loading and deferred references.


`require(<compose>/src/design/roblox-3d-library)` exports `renderLayer` and the same `create` and `schema` functions as [`DesignEditor.roblox3DLibrary`](#designeditorroblox3dlibrary) and `DesignEditor.roblox3DSchema`, with the types `Sequences` and `Environment` (from `design/environment`). `create(runtime: Compose.Runtime, environment: Environment, sequences: Sequences?) -> Design.Library` builds the 3D library; `schema() -> Design.Library` builds the schema without a runtime. A game that renders 3D design documents requires this module and loads nothing from `design-editor`. The `design` module does not load it, so games that never render 3D pay nothing for it.

### `Design.imports`

`imports(base, { [kindName]: Import }) -> Library` adds reusable Design kinds. An `Import` supplies `source: Compose.ReadOnlyValue<string>`, `call`, optional `library` (defaults to `base`), `prelude` and `save(expected, generated) -> boolean`. `call` names a component with the standard `(controls, Props)` signature; its require belongs in `prelude`. Each source must parse independently and bind its root name to a required string value input. Other inputs become fields, slot inputs become named content fields, and outputs become event fields. Value/readable/cell input bindings retain their declared types and input kinds; a cell can supply a readable. Prepare reactive values in the caller.

```luau
local assemblyLibrary = Design.imports(library, {
    Wall = {
        source = wallSource,
        call = "Wall",
        prelude = { 'local Wall = require(script.Parent.Wall)' },
        save = saveWall,
    },
})
```

An authored `Wall` node emits `Wall(UI, { name = "WestWall", ... })`, using the library's controls parameter and the imported root's name input. Geometry remains in the imported source; the call adds no wrapper. Named slots use `document.content` or slot input bindings. Rendering forwards resolved inputs, outputs and token resolvers under the active owner. Source contracts and the root name input stay stable while linked; rebuild the library after changing that interface.

`RenderContext.use` subscribes the rendering watch to imported source readables, including transitive imports. Editor stages supply it automatically. Sources stay borrowed. An editor's **Edit Design** action (`OpenDesign`) opens the selected import's canonical layers in a nested editor; `CloseDesign` or **Back to assembly** returns to the assembly. `Editor.nested()` exposes the open editor. Editing requires `save`, which must compare the expected bytes, persist the generated source and publish it through `source`. The existing source-link conflict checks apply. Source changes refresh all consuming instances while the assembly and nested selections retain their layer identities.

### `Design.variants`

A `Variant` records how one design differs from a base design, as plain data. [The Design guide](design.md#variants) owns when to use one.

```luau
type Variant = {
    schema: "compose-design-variant/1",
    expect: { [path]: string }?,
    name: string?,
    previews: { [inputId]: Literal }?,
    contract: Contract?, state: { State }?, sequences: { Sequence }?, typeImports: { string }?, rootVariant: RootVariant?,
    clear: { string }?,
    remove: { path }?,
    change: { [path]: VariantChange }?,
    insert: { { into: path, after: string?, first: boolean?, node: Node } }?,
}
type VariantChange = {
    name: string?, kind: string?,
    props: { [string]: Value }?, unset: { string }?,
    node: VariantFields?, clear: { string }?,
}
```

A path names a node of the base by the node names from the root: `/` is the root and `/Roof/Thatch` is a grandchild.
The second sibling with one name is `/Post#2`. In a name, `~0`, `~1`, `~2` and `~3` stand for `~`, `/`, `#` and `?`.

`apply(base, variant, library) -> Document` copies the base, applies the variant and validates the result. The base is unchanged. It applies in this order:

1. `expect` is checked first. Each entry names a base node and its kind, such as `["/Roof/Thatch"] = "Block"`. A node whose name several siblings share is written `"Block*2"`, with the number of those siblings. A missing node, another kind or another count raises an error that names the path and both values.
2. `remove` deletes each named subtree. The root cannot be removed.
3. `change` edits each named node. `name` and `kind` replace those fields. `unset` removes props, then `props` sets them. `clear` removes node fields, then `node` sets them. The node fields are `when`, `whenIs`, `tags`, `bind`, `nameField`, `nameInput`, `hidden`, `locked`, `tagBinding`, `rowVariant` and `slot`.
4. `insert` adds each node, with its subtree, to the children of `into`: first with `first = true`, directly after the sibling that `after` names, or at the end with neither. `after` is the last segment of that sibling's path among the children at that moment, such as `Sign` or `Post#2`, so it can name a base node or an earlier insertion. Unlike `remove`, `change` and `into`, which read base paths, `after` is read after this variant's removals and renames. An insertion that carries an index `at` is refused. A missing sibling raises an error that names it. Inserted nodes get new ids; any `id` they carry is ignored.
5. `name` renames the document. `previews` replaces the preview of each named input. `contract`, `state`, `sequences`, `typeImports` and `rootVariant` replace those document fields, and the document-level `clear` removes the last four.

Paths in `remove`, `change` and `into` are read against the base before any step runs, so a rename does not move the address of a later step.
A value in a variant refers to another node by that node's path in the finished design, in `node`, `nodes`, `bind.row` and `$template`. An id of a base node also works.
An unknown path raises an error that names it, such as `A variant changes unknown node /Roof/Tiles`. Every other mistake raises the validation error of the finished document.

`diff(base, edited) -> Variant` records `edited` as a variant of `base`. Applying the result to `base` rebuilds `edited`, except for node ids.
It matches children by name in order. A node whose name changed in place, with the same kind, is a `change` with `name`. Any other unmatched node is a `remove`, or an `insert` anchored to the sibling before it.
It records `expect` for every base node that the variant changes, removes, inserts into or anchors to, for every base node that a value written into the variant refers to, and for every ancestor of those nodes.
A referenced node inside a row variant case has a path such as `/Stall?grand/Pillar`, and one inside a root variant has a path such as `?/Body`.
A moved node is a removal and an insertion. A contract that differs only in previews becomes `previews`. A changed row or root variant is replaced whole.
Both documents use one library. Ids need not correspond, so either document can come from `Design.parse`.

`emit(variant) -> string` writes a variant as a module that returns one table, with sorted keys. `parse(source) -> Variant` reads it without running it.
Emitting a parsed module returns the same bytes. In a module, a prop that holds only a literal that is text, a number, a boolean or an array is written bare: `text = "Bread"` and `size = { 2, 4, 2 }`.
An inserted node can omit `id`, and `props` or `children` when they are empty. Another schema raises an error.
So does a field that the format does not have: at the top level, in a change, in its `node` table, in an insertion or in an inserted node.
A contract whose `inputs` or `outputs` are not lists of records is refused too.

`store(base: () -> string, delta: LinkStore, library, options: EmitOptions?) -> LinkStore` presents a variant module as the source of the resolved design.
`read` returns `Design.emit` of the base with the variant applied, and resolves again when the base text or the variant text changed.
`write(expected, generated)` stores `emit(diff(base, generated))` through `delta.write`. Before it stores, it applies that variant to the base and compares the result with `generated`. It returns false when `expected` is stale, when that comparison fails or when the delta write fails.
`watch` and `defer` are the delta store's, so `watch` does not report a change of the base. `base` is never written.
Pass the result to `Design.link` or to an editor's link, which then edits the variant as a whole design.

### `Design.assets`

A design names content it does not hold, such as a mesh, texture, clip or sound, with a literal `asset:<semantic-id>`. The ID starts with a letter or digit and continues with letters, digits, `.`, `_` and `-`.

- `assets.needs(document, kinds?) -> { AssetNeed }` lists each named asset in depth-first order, with sorted fields per node. A need carries `id`, `field`, `kind`, `node`, `nodeKind` and the node's literal `size` when it has three numbers. `kinds` maps a field to a kind name, such as `{ meshId = "mesh" }`; without a mapping the kind is the field name. A generator turns the list into work; the design holds no prompts or raw geometry.
- `assets.library(library, resolve) -> Library` returns a copy whose builders replace each `asset:` literal with `resolve(id, field)` before building. Other values reach the builder unchanged. A `nil` result removes the property, so the builder sees it as absent and keeps its default. `resolve` runs at build time, so a manifest can change between renders without editing designs.
- `assets.semanticId(value)` returns the ID of an `asset:` literal, or `nil`.

### `Design.session`

`session(library, initial) -> Session` owns document, selection and edit history. Edit methods return success and put refusals in `problem` without replacing the current document.

`selection` holds node ids in document order. `selected` holds the focused id, or `""` for an empty selection. Read these cells and use `select(id, mode?)` or `selectMany(ids)` to change selection. Modes are `replace` (the default), `toggle` and `range`. A range includes siblings between the anchor and the target. A target outside the anchor's siblings toggles instead. `selectMany({})` clears selection. Selection changes add no history.

`change`, `changeMany`, `rename`, `tag` and `bind` apply to every selected node. `change(key, value)` also accepts a function `(node) -> Value?` for edits that preserve each node's other values. A group edit commits once or refuses as a whole. `remove`, `duplicate`, `copy`, `paste` and `shift` operate on selected subtrees in document order. Selecting an ancestor and its child processes that subtree once. `move(id, destination, before?)` moves the selection when it contains `id`; otherwise it moves only `id`. `before` indexes the destination after removing the moving nodes. Copying does not add history. Undo and redo restore selection along with the document.

`wrap()` replaces selected siblings with a default list container at the first selected position. `unwrap()` replaces selected list containers with their children. The root cannot be wrapped, unwrapped, removed, duplicated or moved. `hide(id, boolean)` and `lock(id, boolean)` set editor flags. Each successful command is one undo step. Locking limits stage interactions; session edits and layer selection remain available.

### `Design.history`

`history(initial) -> History` supplies `current`, `commit`, `undo`, `redo`, `canUndo` and `canRedo`, retaining at most 100 past documents. Treat committed documents as immutable.

### `Design.link`

`link(session, store) -> Link` supplies reactive `status`, `import() -> boolean` and `dispose()`. Source conflicts and custom code preserve the document until an explicit import succeeds.

## Design editor

### `DesignEditor.devices`

`devices.all` contains the eight immutable device profiles. `devices.get(idOrName)` finds a named profile or matching captured Verify identifier. Each profile supplies its viewport size, aspect, insets, input mode, text scale and field of view. `devices.area(profile, screenInsetsMode)` returns the logical GUI rectangle; `devices.custom(name, size)` creates an explicit custom canvas profile.

### `DesignEditor.create`

`create(library: Design.Library, initial: Design.Document, parent: Compose.Node, options: Options) -> Editor`

Require `design-editor`.
`Options` requires `runtime: Compose.Runtime` and `environment: Environment`.
`devices` selects named profiles from `DesignEditor.devices.all`.
`device` names the initial profile.
Without `devices`, an explicit `stageSize: Point` creates a custom Canvas profile.
Otherwise, all eight standard profiles are available.

`previews`, `token`, `resolveToken`, `tokens`, `slots`, `onExport` and `link` retain the protocols of `Design.render` and `Design.link`.
`tokens` lists inspector token paths.
`onExport(source: string)` receives generated source.
Optional `backdrop: () -> unknown` builds an owned view behind the UI artboard, including in a frame context.

Each `Preview` is `{ name: string, choices: { string }, initial: string?, select: (choice: string) -> () }`.
Names and choices are nonempty and unique.
The editor applies the initial choice (or first choice) before it builds frames.
A failed selection preserves the displayed choice.

`Editor` returns `root`, `session`, `canvas`, `execute(request)` and an idempotent `dispose()`.
See [editor commands](design-editor.md#editor-commands) for commands and structured results.
Optional `identity = { commit, path }` binds results to source.

`canvas.current()` returns the active `Frame`, with `device`, `root`, `scale` and either `stage` or `scene`.
`canvas.select(id)` opens a profile.
`showAll(enabled)` switches UI grid mode.
`frames()` lists open frames, and `fit()` fits visible frames.
`canvas.zoom` follows the active view. `zoomTo(scale, around?)` controls it.

A 3D Design always opens one full-size scene.
Optional `scene = { world, camera, eyeHeight? }` borrows a host world and camera for a viewport overlay.
The overlay uses normal world rendering and lighting.
The scene adds `setCamera(preset)`, `orbit(yawDegrees, pitchDegrees)`, `preset`, `readCamera()` and `reframe()`.
Presets are `fit`, `eye-height`, `approach-20`, `close-up` and `top-down`.

All frames share one session, selection, history and source link.
Each frame owns its rendered tree and layout context.
Editor disposal releases every frame and context, watcher, subscription and source link.
It also restores a borrowed scene camera.
The supplied runtime, parent and services remain borrowed.
Failed construction unwinds resources and raises the original failure.

`editor.stage` and `editor.scene` read the active canvas frame's `stage` and `scene`. A UI Design supplies only `stage`; a 3D Design supplies only `scene`. These aliases follow device selections and frame clicks immediately. Read them again after switching frames to reach the active view and its mounted nodes.

A 2D `stage` exposes `surface`, `overlay`, `nodes`, `zoom`, `zoomTo(scale, around?)`, `fit()` and `play(sequence)`. A 3D `scene` exposes `viewport`, `world`, `camera`, `nodes`, `zoom`, `zoomTo(scale, around?)`, `fit()` and `pick(point)`. Node handles are opaque `Compose.Node` values. `nodes` maps document ids to rendered nodes. Points are plain `{ X: number, Y: number }` records. A 2D zoom clamps to `[0.02, 8]`. Fit reserves space for editing controls and resets pan. A 3D fit uses the frame's aspect and field of view. `pick` returns a document id or nil and excludes scene guides and gizmos.

Each frame exposes `actualSize: Compose.Value<boolean>`. `canvas.actualSize(enabled)` sets one UI frame to scale 1 or returns it to fit. Layout preserves this mode per device; Fit and zoom clear it for affected frames. Both stage types expose `pan(offset: Point)` and `play(sequence)`; an unknown sequence raises. A scene's `guides(enabled)` attaches or detaches its owned grid and selection helpers for captures. `Workspace` also accepts `backdrop` and forwards it to each UI frame.

`frame(device, scale) -> FrameContext` supplies a library and optional bindings, token resolvers, slots and disposal for one frame. Missing bindings and resolvers inherit the editor defaults. Construct the library with the game's viewport, inset, input and typography seams driven by `device`. `scale` reports displayed pixels per device pixel; measurements taken from scaled native GUI bounds must divide by it. This preserves layout decisions when zooming. A library's `provide(content)` wraps its 2D render.

`Options`, `Workspace` and `FrameContext` accept `slotSamples: { [string]: SlotSample }`, where `SlotSample = (library: Design.Library, device: Device) -> unknown`. Each factory runs under the frame's active owner with its projected library; render a child Design there with its live bindings. Return fresh owned content per call. Explicit slots and slot bindings take precedence. Editor-level names must name contract slot inputs. Keep factories and sample selection callbacks outside the logic-free Design source.

`Options`, `Workspace` and `FrameContext` also accept `outputs: { [string]: (args: { Design.Literal }) -> () }`, using the `Design.render` protocol. Every stage forwards native control callbacks to those handlers with the same ordered action arguments as runtime rendering. Frame outputs override editor defaults.

`renderPreview: RenderPreview` in `Options`, `Workspace` or `FrameContext` projects
the render without editing source. Its signature is
`(document: Design.Document, library: Design.Library, use: Compose.Use) -> (Design.Document, { [string]: Design.Resolved })`.
It runs under each render owner with the projected library. Use it to read sample
state and return a preview document and bindings, including owned cells and slot
factories. Changing a tracked sample releases the old render. The session,
source link and undo history keep the authored document; explicit editor commands
still edit that document. Frame callbacks override the editor callback.

Editor sample bindings respect the preview document's input kinds. For `kind = "value"`, a
`readable` or `rows` binding supplies its current plain value and is tracked by the render
owner; changing that sample releases and rebuilds the preview. Inputs with `kind = "readable"`
or `kind = "cell"` keep their reactive bindings. This applies to both stages, device frames
and draft comparisons. Supplied binding tables and sources remain borrowed.

`Capture { name }` calls optional `capture(name, frame) -> { string }` and returns the host's actual capture paths in `files`. The identically named Capture control uses the Design name. `Close` disposes the editor once, then calls optional `onClose()`; subsequent Read returns `closed = true`. Other commands then return an actionable failure. Both controls share `execute`. Every result includes `target` (the identity path or Design name), optional `commit` and `path`, and `files`; commands without capture return an empty file list. `Workspace.capture` supplies kit captures; closing also releases the workspace once.

`Environment` contains `service(name: string) -> unknown`, `invoke(node: unknown, method: string, ...unknown) -> ...unknown`, `descendants(node: unknown) -> { unknown }` and `values: Values`. `Values` supplies `vector2(x, y)`, `vector3(x, y, z)`, `udim(scale, offset)`, `udim2(xScale, xOffset, yScale, yOffset)`, `color(r, g, b)` with normalized channels, `font(family, weight)`, `enum(category, item)`, `cframe(components)` with twelve position/rotation components, and `raycastParams(include, instances)`. Each constructor returns an opaque value. The optional `mesh(uri)` loads a mesh asset and returns a source mesh part. `ComposeRoblox.designEnvironment()` loads it through `AssetService:CreateMeshPartAsync`. With `mesh`, a 3D `MeshPart` whose `meshId` names a mesh builds at once and receives the mesh after the build through `ApplyMesh`, since a running game cannot write a mesh part's mesh directly. Without `mesh`, the builder writes `MeshId` as before. The optional `surfaceAppearance(maps)` takes `{ ColorMap?, NormalMap?, RoughnessMap?, MetalnessMap? }` URIs and returns a new `SurfaceAppearance`; `ComposeRoblox.designEnvironment()` loads it through `AssetService:CreateSurfaceAppearanceAsync`, since a running game cannot write an appearance's maps. Without it, the builder writes the maps and ignores a refused write. `invoke` must preserve method results and failures. Service lookup supplies `UserInputService`; a source store supplies any ScriptEditorService integration separately.

`prompt = { designPath, submit, theme? }` enables point-and-prompt. `submit(request: PromptRequest) -> PromptResult` receives the Design path, selected ancestor path of `{ id, name, kind }` segments, current authored props, token references, emitted source, active device profile, request text and a count of one to three variants. The editor snapshots these before deferring the callback. The provider captures the frame, invokes its agent and persists approved source. Return a status string for a single result, or `{ message, variants = { { title, source } }, pick(index) -> string, discard?() }` for two or three drafts. Drafts render in separate read-only sessions with the same frame context and no source link. Choosing a draft calls `pick`; `discard` releases remote draft storage. The optional `theme` callback receives the same selection context and returns a status string. Requests containing “two variants” or “three variants” select that count; the count control also sets it.

`theme = { fields, write }` enables shared colour, type and spacing controls. Each `ThemeField` has `id`, `label`, `kind` (`color`, `type` or `spacing`), `read(use) -> string | number`, and optional numeric `minimum` and `maximum`. `write(id, value) -> boolean` persists a change. Colours use `#RRGGBB`; numbers must be finite and within the field's range. The provider validates again at its write boundary and updates the reactive inputs used by every frame. These controls do not change the editor chrome theme.

`canvas.device` is a reactive read-only value containing the active profile. The toolbar follows direct frame selections and cycles from that profile.

### `DesignEditor.kit`

`kit(name: string, open: () -> Workspace) -> Kit`

Makes a design kit that the Compose Design plugin can open. `Workspace` has `runtime`, `environment`, `library`, `root` (the kind of a new document's root), and optional `devices`, `device`, `frame`, `prompt`, `theme`, `previews`, `token`, `resolveToken`, `tokens`, `slots` and `dispose`. Kits default to all eight standard profiles. `Kit.edit(parent, name, link?)` calls `open`, creates a document with that name, and mounts the editor. An empty linked source is seeded with generated source. Disposing the editor also calls `Workspace.dispose`.

A package exposes its kit to the plugin through an exported `composeDesign(): Kit` function. The plugin looks for it on the ModuleScripts in `ReplicatedStorage` and in its folders. It opens a module whose `ComposeDesignKit` attribute is `true` before any other. Without a package kit, it opens the built-in Roblox library.

### `DesignEditor.robloxLibrary`

`robloxLibrary(runtime: Compose.Runtime, environment: Environment) -> Design.Library`

Returns the 2D kinds `Frame`, `Stack`, `Text`, `Button`, `Image` and `List`. Builders create nodes through the supplied runtime's Host constructors under the active Compose owner. Constructing the library creates no scene nodes. Use the same runtime and environment when mounting its editor or rendering its documents.

### `DesignEditor.roblox3DLibrary`

`roblox3DLibrary(runtime: Compose.Runtime, environment: Environment, sequences: DesignEditor.Sequences?, meshCapacity: number?) -> Design.Library`

For repeated static meshes, pass a positive integer as `meshCapacity` when creating the library inside a Compose owner. Each library keeps up to that many successful mesh sources, keyed by resolved URI. A later part can apply the source during construction. The oldest insertion leaves first. The owner destroys retained sources at disposal. Leave the capacity at zero or omit it to load each request separately, including when previewing changed content at the same URI. Concurrent cold loads can still overlap.

Returns the 3D kinds `Model`, `Folder`, `Part`, `MeshPart`, `Seat`, `Attachment`, `PointLight`, `SpotLight`, `SurfaceLight`, `Decal`, `Texture`, `SurfaceAppearance`, `ParticleEmitter`, `Beam`, `Fire`, `Smoke`, `Sparkles`, `Sound`, `Motor6D`, `WeldConstraint` and `AnimationController` with `space = "3d"`. A `Motor6D` joins its `part0` and `part1` nodes at `C0` and `C1` frames given by `c0Position`, `c0Rotation`, `c1Position` and `c1Rotation`; an `AnimationController` comes with its `Animator`, so a design can be an animated rig. A `WeldConstraint` joins its `part0` and `part1` nodes, connected on the next host frame, and carries `enabled`. A joint or beam reference can bind a `node` input, so a document can weld its parts to a part the caller supplies at render time. `Part`, `MeshPart` and `Seat` carry `canCollide`, `canQuery`, `canTouch`, `castShadow`, `anchored`, which defaults to `true`, and `massless`, which defaults to `false`; `Model`, `Part`, `MeshPart` and `Seat` carry `attributes`. Their `material` offers every `Enum.Material` item a part takes, which is every item except `Air` and `Water`; the builder applies only those items and uses `SmoothPlastic` for any other value. A `Seat` builds a native `Seat` with the `Part` placement, shape, surface and physics fields and `disabled`, which defaults to `false`; its occupant is runtime state and stays out of the document. A `MeshPart` writes its `MeshStatus` attribute: `loading` while its mesh loads, `ready` once applied, and `fallback` when it has no mesh or the load fails. While the environment loads a mesh, the mesh part stays transparent. Once loading finishes it uses the latest authored transparency, including changes made during the load. With `fallback = true`, it shows a child `Fallback` block of its size, colour and material whenever the status is not `ready`; the block is massless, welded to the part, and neither collides, queries nor touches. A `SurfaceAppearance` under a `MeshPart` takes `colorMap`, `normalMap`, `roughnessMap` and `metalnessMap` URIs, which accept `asset:` IDs, plus `color` and `alphaMode`. With the environment's `surfaceAppearance`, it loads its maps on the next host frame, adopts the loaded appearance in its place and releases it with the build. Attachments retain their children. The library declares `show = "Compose.show"` and `keyed = "Compose.keyed"`, so a child can carry `when` and a `Model` or other list container can repeat a row child bound to a list. `Model`, `Folder`, `Part`, `MeshPart`, `Seat` and `Attachment` pass their children to the runtime constructor. So `Design.render` with `bindings` mounts the `Compose.show` and `Compose.keyed` content that it produces. A `Model` places the parts that such content mounts later at its own frame, as it places its other parts. Beam `attachment0` and `attachment1` are node references connected on the next host frame; its width, curve, texture, light and sequence fields use the native Beam properties. Sequence and range properties of `ParticleEmitter` and `Beam` apply only when `sequences` supplies `numberSequence`, `colorSequence` and `numberRange` constructors. Its ownership and runtime requirements match `robloxLibrary`.

A `Model` creates an invisible anchored pivot by default. Set `primaryPart = { node = "n2" }` to use an existing descendant `BasePart` as its primary part and omit the extra pivot. The model transform preserves the part's authored offset. A reference outside the model or to a different class fails during construction.

A `Weld` joins two node references, `part0` and `part1`. It accepts the same transform operations as a part for each of its offsets, `c0` and `c1`. With `renderLayer`, pass a native CFrame for each offset.

Lighting designs support `Sky`, `Atmosphere`, `Clouds`, `ColorCorrectionEffect`, `DepthOfFieldEffect`, `SunRaysEffect` and `BloomEffect`. Place each under its native host. Viewport and rig designs can include `WorldModel`, `Camera`, `Accessory` and `Bone`. A `Highlight` links its `adornee` like a beam links its endpoints. A `Trail` links two attachments and accepts width, length, colour, texture and lifetime fields. Particle emitters accept brightness, squash, z-offset, flipbook layout and mode, and locking to the parent part.


### `DesignEditor.roblox3DSchema`

`roblox3DSchema() -> Design.Library`

Returns the same library without a runtime. Its kinds parse, edit and emit, and every `build` raises. Use it to check a 3D module headlessly.

### `ComposeRoblox.designEnvironment`

`designEnvironment(options?) -> DesignEditor.Environment`

Without options, resolves the ambient Roblox datatype constructors and services through the Roblox engine boundary. It raises outside Roblox. With `{ values: DesignEditor.Values, service: (name: string) -> unknown, read?: (subject: unknown, property: string) -> unknown }`, uses those injected constructors and services and supplies property access, method dispatch and descendant traversal for Roblox-shaped nodes and values. Omit `read` to use native property access. The injected form runs against the simulated engine without an ambient Roblox engine. The factory creates no scene nodes and owns no services.

For a single allowance per file across ownership or naming rules, pass the
observed and allowed counts to `compareCounts(counts, baseline)` on
`tools/check-compose-ownership`. The two returned lists identify increases
and allowances that can be lowered, including files whose findings disappeared.

In a vendored package, use `authoring/checks/names.scan(source)` and
`names.compare(counts, baseline)` for label checks. Use
`authoring/checks/ownership.lintFile(path, source, policy)` for lifecycle
checks. Supply composition roots, sanctioned mount patterns, a scope predicate
and any foreign-call exemptions. Findings include their source lines.

## Optional consumer lint

Register `checks/lint-rules/compose_boundaries.luau` under the installed package in Lute's `rulepaths` to enforce a shared presentation root and document-authored scenes. Scope the rule to presentation code. Keep the runtime bootstrap, document builders, editor and simulation clocks outside that scope.

The rule flags common runtime and root creation calls, direct frame and tween APIs and references to UI or world constructors through `Instance.new`, `runtime.create` and host tables. Direct `Weld` and `WeldConstraint` construction counts as `3D`. Looking up existing joints is allowed. Use the existing root, `runtime.scheduler`, `runtime.motion` and `Design.document.render`. A policy wrapper can group findings by `category` (`root`, `frame`, `tween`, `UI`, `3D`) and path. Static spelling checks cannot count live roots or resolve computed class names.
