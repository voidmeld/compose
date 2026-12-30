# Benchmarks

Run correctness before timing. Benchmarks use Verify with a parity case and timing/memory collection per workload and scenario on `bench/cost-model` (deterministic counters for writes, reads, parenting, connections, events, deferred tasks; tests use [the simulated engine](roblox.md#the-simulated-engine) instead).

## Commands

```bash
lute run bench/run.luau --verify --suite all
lute run bench/run.luau --suite workloads --out build/performance/runtime
lute run bench/run.luau --suite screens --baseline build/performance/runtime/stored.json
lute run bench/run.luau --spread build/performance/first/stored.json build/performance/second/stored.json
```

Options: `--suite workloads|screens|entities|all`, `--filter text`, `--scale name`, `--out dir` (default `bench/results/scratch`), `--verify` (parity only), `--paired-round 1..6`, `--shard i/n` (balanced via `bench/shard-weights.luau`), `--baseline file` (thresholds: timing 1.5x & 5 us; heap 1.05x & 64 KiB, medians), `--spread files...`.

Pushes to `main` publish candidate medians/p95 and trends to `perf-results` via `bench/publish.luau`. Cross-library comparisons live in [luau-library-benchmarks](https://github.com/voidmeld/luau-library-benchmarks).

## Recorded work

- `tests/runtime/work.lute.verify.luau` checks exact deterministic block, scan and allocation counts in `src` against `RECORDED`. Any change fails the gate and prints new rows; investigate before updating.
- `tests/runtime/code-size.lute.verify.luau` tracks compiled instruction sizes of hot reactive functions for the pinned Lute version.

## Required CI comparison

The `Gate` check runs `Repository suite` (up to 8 workers, 1 per 2 GiB after 2 GiB reserve), 6 concurrent `Paired performance` shards and 5 concurrent `Library benchmarks` shards on Ubuntu runners.

- **Paired timing**: each shard runs `--shard i/6` of `--suite all` for 3 alternating rounds (base/candidate, candidate/base, base/candidate), extending to 6 rounds on persistent regression. Both revisions use candidate tools/benchmarks and their own `src` and `authoring`. A persistent regression must exceed 50% and 5 us in every round and pooled samples. Missing/renamed measurements or failed/unsupported runs fail the check.
- **Retained heap**: measured in a fresh worker per entry outside timing using `gc-witness-low-water/2` (up to 4 warmup lifecycles until teardown stabilizes within 1 KiB, then mounted and teardown endpoints above a live warmed host fixture). Persistent regression threshold: > 5% and > 64 KiB in every round and pooled median. Verified with a `cold-mount-100` 4 MiB planted-allocation control.
- **Library benchmarks**: checks out the pinned public [luau-library-benchmarks](https://github.com/voidmeld/luau-library-benchmarks) commit, swaps its `.lpm` Compose package for the base and candidate `src` trees, and runs [`.github/library-benchmarks/check.luau`](../.github/library-benchmarks/check.luau) in like-for-like mode. `--shard i/5` splits every scene-composition workload across the shards by that commit's `ci-weights.json`. Each workload must match the `plain` lane's observable tree. Three alternating base/candidate rounds then measure its Compose time per `plain` and mounted heap; a regression must exceed 10% time or 5% + 16 KiB heap over the base median and the highest base round. Failed runs upload `library-benchmarks-evidence-shard<n>`.
- **Evidence & calibration**: failed shards upload `performance-evidence-shard<n>` (retained 3 days). Timing allows up to 2 calibration retries (drift ceiling 25%, 100% in `--paired-round`), logged in `calibration-attempts.tsv`. Optional `lute run bench/calibration.luau` captures diagnostic CPU samples outside CI.

## Suite execution and output

Each workload/scenario runs three producers: `parity-<id>`, `timing-<id>` (fresh worker, rotated framework order, 31 measured samples for scenes/entities, untimed `beforeSample`/`afterSample`, wall clock in microseconds), and `memory-<id>`. Scenarios measure `cold`, `steady`, `burst`, `settle`, `teardown` plus untimed `.../counts` for reactive counters.

Outputs in `--out`: `stored.json` (raw samples for `--baseline`/`--spread`) and `report.json` (full Verify series: `counter.*`, `leakedInstances`/`leakedConnections` must be 0, `diagnostics`, `frame`, `round`, `liveInstancesAfterBuild`, `reactive.*`, `probe.*`).

`lute run bench/primitives.luau [outDir]` microbenchmarks runtime primitives (10 warmup, 40×200 measured). Headless CPU runs never prove native rendering, physics, networking or device input; use [engine verification](../verification/roblox/README.md). `bench/dynamic.luau` owns the checked dynamic callback boundary.
