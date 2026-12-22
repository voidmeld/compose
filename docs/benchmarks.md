# Benchmarks

Run correctness before timing.
The benchmarks use the Verify testing library. Each workload and each scenario has one parity case and one benchmark collection.
The runtime suite covers construction, reactive updates, identity, events, animation, unwind and teardown.
The scene suite combines UI, 2D and 3D content, virtualized collections and keyed-entity churn.
Both implementations run in the benchmark cost-model environment with deterministic input.
That environment is `bench/cost-model`. It is for benchmarks only. The tests use the simulated engine instead.
It models only the members that the benchmarks use.
It counts property writes and reads, parent changes, connections, events and deferred tasks.
It also supplies the global table for the plain-Luau implementation.
The simulated engine has neither those counters nor that global table, so the benchmarks do not run on it. See [the simulated engine](roblox.md#the-simulated-engine).

## Commands

One entry point runs every suite.

```bash
lute run bench/run.luau --verify --suite all
lute run bench/run.luau --suite workloads --out build/performance/runtime
lute run bench/run.luau --suite entities --filter entities-integrated --scale medium --out build/performance/entities
lute run bench/run.luau --suite screens --baseline build/performance/runtime/stored.json
lute run bench/run.luau --spread build/performance/first/stored.json build/performance/second/stored.json
```

| Option | Meaning |
| --- | --- |
| `--suite workloads\|screens\|entities\|all` | The suite. The default is `workloads`. |
| `--filter text` | Runs the workloads or scenarios whose id contains the text. |
| `--scale name` | Runs one scale of each scenario. |
| `--out directory` | Receives the results. The default is `bench/results/scratch`. |
| `--verify` | Runs only the parity cases. The gate runs this form as the producer `benchmark-parity`. |
| `--paired-round n` | Runs one paired round from 1 to 6 with the paired sample budget and drift ceiling. `bench/run-paired.luau` sets it. |
| `--shard index/count` | Runs one shard. `bench/shard-weights.luau` balances workloads and scenarios by measured seconds. Unknown ids use the median weight. |
| `--baseline file` | Compares timing and retained heap with a stored run. Timing uses a ratio of 1.5 and a floor of 5 microseconds. Heap uses a ratio of 1.05 and a floor of 64 KiB. Both use the median. |
| `--spread file file ...` | Prints the spread of the same benchmarks across stored runs. It runs no benchmark. |

Use `--filter` and `--scale` for focused diagnostics. Do not claim that a filtered run covers all cases.

## Published results

Each push to `main` publishes the candidate measurements from its paired performance shards to the `perf-results` branch.
Publication also runs when a shard fails its verdict.
A manual run of the workflow on `main` publishes too.
`bench/publish.luau` keeps one file per commit under `results/`. It writes `README.md` with each benchmark's latest median and p95. The page also shows changes from the previous commit and trend charts for Compose timings.
The runner is the CI Ubuntu runner, so compare values from the same branch history only.

## Library comparison

The comparison with other Roblox scene composition libraries is in the [Luau library benchmarks](https://github.com/voidmeld/luau-library-benchmarks) repository.

## Recorded work

`tests/runtime/work.lute.verify.luau` counts the work of start-up, row creation, a row swap, a value change in every frame, a hundred springs and teardown.
It counts executed blocks of `src`, elements that `table` functions scan, and tables and functions that `src` creates.
The counts do not depend on the speed or load of the machine, so the check compares them exactly with the numbers in its `RECORDED` table.
A change of work fails the gate and prints the new rows.
Find the cause first. When the change is intended, replace the rows of `RECORDED` with the printed rows and give the reason in the pull request.

`tests/runtime/code-size.lute.verify.luau` records the compiled size of the functions that run on every read, write and effect.
A function can run the same blocks with more instructions in them, which the block counts do not see.
The sizes belong to the pinned Lute version. Update them together with a new Lute version, and otherwise only for an intended change.

## Required CI comparison

The required `Gate` check waits for `Repository suite` and the six `Paired performance` shards.
These jobs run concurrently on separate Ubuntu runners.
The suite shares a process budget between commands and isolated test workers.
Each completed check frees a worker slot.
The limit is eight workers, with one per 2 GiB after a 2 GiB reserve.
Each shard runs its timing serially on its own runner.

Each paired shard measures three complete rounds on one runner.
It runs its `--shard index/6` share of `--suite all`.
Order alternates base/candidate, candidate/base, base/candidate.
The timing and CPU-reference sample budgets span those rounds.
A persistent regression continues through six rounds with the same alternating order.
Calibration or execution failure stops comparison.
A pull request uses its exact base commit.
A main push uses the previous commit. A manual run uses its parent.
Both revisions use the candidate's pinned tools, Verify dependency, benchmarks, fixtures and maintainer tools.
The evidence includes the measurement archive and its hash.
Each revision uses its own production `src` and `authoring`.

Every pull request runs both jobs, including documentation-only changes.
Verify compares timed medians with matching names, units and environments. A persistent regression must exceed both 50 percent and 5 microseconds in every paired round and the pooled samples. Raw reports retain `/counts` passes, but their durations do not enter timing comparison. Missing or renamed measurements fail the check. Every individual run must pass completely. Failed, skipped or unsupported producers cannot qualify the candidate. If benchmark changes prevent comparison, review those changes and provide a compatible comparison. Do not omit the CI step.

Each entry measures retained Compose Luau heap while mounted and after disposal in a fresh worker, outside timing. Warmup repeats at most four lifecycles. It stops when two consecutive teardown readings agree within 1 KiB. This excludes initial process growth from retention. Each paired round then records one memory lifecycle with Verify's bounded `gc-witness-low-water/2` estimator. Each endpoint uses eight collection witness cycles. Temporary 8 KiB buffers advance collection. Reports retain raw heap readings and collection progress. A persistent regression must exceed both 5 percent and 64 KiB in every round and the pooled median. Missing mounted or teardown measurements fail the check. These are retained Luau heap estimates. They do not measure exact reachable bytes, RSS or engine memory. Separate workers test the comparison with the `cold-mount-100` lifecycle and a retained 4 MiB allocation through the real lifecycle adapter. This control holds its scene until the mounted endpoint and disposes it before the teardown endpoint.

Each lifecycle creates its host environment, runtime and mount container, then rehearses one complete scene lifecycle before the baseline reading. It retains that fixture through teardown. This includes warmed host registry capacity in the baseline. Scene construction, updates and disposal occur inside the measured interval. Both revisions therefore measure scene growth above a live host fixture. Global codec or engine references cannot change the fixture's lifetime, and leaked host resources remain observable after scene disposal. The planted-allocation control injects its allocation only in the measured lifecycle.

A failed shard uploads `performance-evidence-shard<n>` with raw runs, full reports and failed attempts. GitHub keeps it for three days. The log records the comparison and source identities. Coverage includes construction, updates, identity, events, animation, failed construction and disposal. It also includes all UI, 2D, 3D, virtualized collection and entity scenarios at their declared scales. Measurements include headless host dispatch costs. They do not prove native rendering, physics, networking, input latency or application quality. Changes below the thresholds can pass. Paired runs avoid a historical-machine baseline but cannot remove hosted-runner noise.

`lute run bench/calibration.luau` optionally captures three diagnostic collections for each of two workloads. It records raw CPU endpoint samples and invalidation reasons. These diagnostics are outside normal CI. They do not replace a check or change its verdict. The heap estimator permits at most 2.5 million pressure allocations and 10 seconds per endpoint for the large fixtures.

## What a run does

The command builds one Verify gate. For each workload or scenario scale it declares three producers.

1. `parity-<id>` runs one case on a Verify worker. The case builds the same scene in every framework and compares the tree snapshots.
2. `timing-<id>` runs one benchmark collection in a fresh Verify worker process. It runs exclusively,
   only after its parity case passes. Allocation and collection inside that workload remain timed;
   prior unrelated collections cannot leave their allocation debt in its process.
3. `memory-<id>` runs the Compose lifecycle in a fresh worker after parity. It records mounted and teardown heap measurements outside timing. A CPU calibration failure does not block it. It does not run in `--verify` mode.

A collection has one member per framework. Member order rotates by one position for each workload. The comparison timing workers apply the same rotation. Before calibration, Verify runs one unmeasured complete sample per member to prepare its fixture and lifecycle. It retains all declared warmup and measured samples. It measures the CPU reference before and after the members. Each endpoint warms up for 16 batches. It then records 32 samples of 64 calls each as time per call. Median drift above 25 percent makes members unsupported. A paired round with `--paired-round` permits 100 percent drift. Both arms alternate within each round. This ceiling rejects a broken machine rather than ordinary drift.

Paired execution divides the 32 CPU samples and 16 warmup batches across the first three rounds. It also divides each member's timing samples. A 31-sample scene uses 11, 10 and 10 samples. Six-round confirmation repeats that budget. Each round includes diagnostic count passes and fixture preparation. Process startup and preparation add overhead.

Each timing collection permits two retries for calibration failures through Verify. Drift or spread rejection can retry only if workloads completed without failures or other invalid measurements. `calibration-attempts.tsv` retains every attempt. A third calibration rejection fails. Valid measurements, workload failures and paired regressions do not retry. Retries do not change the ceiling.

Scene and entity members use 31 complete measured samples. The shared suite sets that budget. Each scenario sets its inputs and warmup. Samples span several allocation and collection cycles. This reduces dependence on one short allocation phase. It does not remove hosted-runner noise or prove native performance.

Each member keeps these properties:

- Warmup runs whole samples (`warmupScope = "sample"`).
- `beforeSample` builds a fresh cost-model environment, loads the framework and prepares the scene. It is not timed.
- The timed region runs the workload for `iterations` runs. For a workload it then drains the environment (`finalize`).
- `afterSample` reads the counters, releases the scene, drains the environment and records leaks. It is not timed.
- The clock is a wall clock. The unit is microseconds.

A workload member times `iterations` runs plus one drain as one sample. A scenario member has the phases `cold`, `steady`, `burst`, `settle` and `teardown`.
Each phase is its own measurement named `<scenario>.<scale>/<framework>/<phase>`.
A scenario with a framework that has reactive work counters or a probe also has a member `.../counts`. It runs the whole scenario once with the work counters enabled.
Its time is not a measurement. The reactive work counters never run inside the timed samples of the other members. The cost-model counters always run, because they are part of the environment.

## Recorded quantities

Each sample records these series with `sampler.series`. Each series holds one array per sample.

| Series | Meaning |
| --- | --- |
| `counter.<name>` | The cost-model counters at the end of the run: `instancesCreated`, `instancesDestroyed`, `propertyWrites`, `propertyReads`, `parentChanges`, `connectionsMade`, `connectionsBroken`, `eventsFired` and `tasksDeferred`. |
| `leakedInstances`, `leakedConnections` | Live instances and connections after release, less the count before the scene. Both must be zero. |
| `diagnostics` | The number of diagnostics that the framework emitted. |
| `frame` | The duration of each steady frame, in microseconds. Scenarios only. |
| `round` | The duration of each burst round, in microseconds. Scenarios only. |
| `liveInstancesAfterBuild` | Live instances after the cold build. Scenarios only. |
| `reactive.<name>`, `probe.<name>` | The reactive work counters and the probe values of the `counts` member. |

A workload time is the time of one sample. Divide it by the `iterations` of the workload for a time per run.
The `steady` phase time is the time of all steady frames. Divide it by the frame count for a time per frame.
A scenario that declares a steady budget has that budget enforced at the scale `large`. The budget applies to the median of the `steady` phase.
Every other measurement is measured only. No framework is judged against another.

## Conditions

Before you compare timings, check these conditions:

- Observable trees match. The `parity-<id>` case checks this.
- Inputs are fixed.
- Each framework has warmup and runs in rotated order.
- The reactive work counters run in their own member, apart from timing.
- Disposal leaves no retained nodes or connections.

Report the absolute time and the noise. A stored run holds the raw samples, so `--spread` shows the noise across runs.

Record the source commit and tree, the dirty state, the runtime and environment, the command and the concurrency outside the active source tree.
The stored run is named with the commit. The environment label names the operating system, the architecture, the processor and the thread count.
Keep failed and noisy attempts too. Do not automatically use historical samples as baselines.
A baseline from another environment label fails the comparison.
Benchmark ids name the workload. A renamed workload is a different id, so an older baseline that uses an old id does not compare by name.

## Output

The run writes two files to the output directory.

- `stored.json` is the stored run that `--baseline` and `--spread` read. It holds the raw samples of every measurement.
- `report.json` is the full Verify report. It holds the series of every measurement.

CPU proof of core does not establish native rendering, physics, networking, device input or played quality.

`lute run bench/primitives.luau` measures the runtime primitives through Verify benchmarks, with 10 warmup samples and 40 measured samples of 200 operations. Setup and disposal are outside timing.
These microbenchmarks include fake-host dispatch. Re-run for the current machine and revision; they do not prove native rendering or speedup.
The command stores raw Verify samples and source/environment context in `bench/results/primitives`; an optional first argument chooses another evidence directory.
Separate Verify cases count subscriptions and publications. One hundred observation holders share one property connection. Mixed active frame work shares one native listener. Settled, completed, cancelled and unobserved work keeps no listener. The one-second clock test observes one publication across four quarter-second frames. It performs no reactive writes between intervals.
Before you update the framework pin of a consumer, verify the affected consumers.
An engine claim needs its own authentic execution. See [engine verification](../verification/roblox/README.md).
Do not relabel an earlier receipt as evidence of new source.

The common measurement harness owns its checked dynamic callback boundary in `bench/dynamic.luau`. Its intrinsic bootstrap has a global-table lint allowance. It imports no new private product helper, so the comparison base keeps its product source unchanged. The syntax gate still requires strict source, zero explicit `any` and zero casts in this module.
