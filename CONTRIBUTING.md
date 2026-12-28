# Contributing to Compose

This guide owns checkout setup and the procedure for checking and submitting a change.

## Setup

1. Install [Rokit](https://github.com/rojo-rbx/rokit).
2. Run `rokit install` in the repository root. This installs the pinned tools
   from `rokit.toml`: Lute, luau-lsp, Rojo and StyLua.
3. Run `lute setup` to install the Luau SDK type definitions.
4. Run `lute pkg install --vendor` to install Verify, the development dependency
   pinned in `pkg.luau` and `pkg.lock.luau`, into `.lpm/`. The gate runs this step too.

## Rules

Apply the [agentic standard](https://github.com/voidmeld/execute/blob/main/docs/AGENTIC-STANDARD.md) to every instruction file, and run `lute run tools/check-agentic.luau` after editing one.

Read only the reference sections that the task needs. Each fact has one owning document.

- Only the host protocol creates, changes, parents or destroys nodes. Core has no engine and no ambient clock. Preserve fine-grained updates.
- Dispose each owned resource once. Preserve borrowed resources. Unwind failed builds. Test those boundaries.
- Use public package entry points. Before you cut a surface, inspect its production, dynamic, generated, CLI and test consumers. Exports and tests alone do not justify unused machinery.
- Keep one current contract and one runnable check that can disprove it. Headless checks do not prove engine behavior or unmeasured speed improvements.
- Use existing tools. Add process only for a concrete consumer benefit.
- Write automation in Lute Luau. Declare dependencies only in `pkg.luau`, pinned to release tags and locked in `pkg.lock.luau`; the `verify` alias in `.config.luau` names the same revision.
- Add no explanatory source comments. Keep tool directives and required license notices.
- Keep files and trees within the line ceilings in the [bloat policy](tools/bloat.policy), and run the [bloat check](tools/check-bloat.luau) with `lute run tools/check-bloat.luau` after you change a file size. When a ratcheted file shrinks, lower its ratchet. Delete the ratchet when the file fits its ceiling.
- Keep adopter identity, destinations, policy and milestones out of the framework. Keep comparisons with other products out of this repository. Keep exact dependency, API and license identifiers.

- Write every test and engine check as a Verify case. Write every benchmark as a Verify benchmark.
- Use the test harness and declare `local describe, it, expect = Test.describe, Test.it, Test.expect` once per specification. Only specifications about Verify's raw harness API are excluded from this style check.
- Every maintained Luau file requires `--!strict`, zero explicit `any` and zero type assertions (`::`), including concrete casts. The required gate rejects violations without a baseline or exemptions.
- Follow the [validation procedure](CONTRIBUTING.md#check-a-change). Do not change verified bytes after the gate. Reuse evidence while its inputs stay unchanged.

### Repository

Changes to this library use a pull request to `main` and the required `Gate` check. Do not push directly to `main` or bypass a failing check.

Preserve license notices and exact consumer behavior when you simplify.

## Check a change

1. While you edit, run one specification through the gate:
   `lute run tools/gate.luau --file tests/path/name.verify.luau`. Add
   `--name text` to select cases. Use `--tier fast` for the fast tier.
   The `spec-style` producer runs `tools/check-spec-style.luau`.
   `tools/checks-config.luau` selects the specifications for that check.
2. If you add or remove a specification, run
   `lute run tools/check-test-manifest.luau --write`.
3. Commit the change.
4. Run `lute run tools/gate.luau` once on the clean commit.
   The full gate includes a fresh-clone check. That check must pass before integration.

## Pull requests

- Follow the [repository integration rules](#repository).
- The required `Gate` check includes the repository suite and paired performance.
  See [CI comparison](docs/benchmarks.md#required-ci-comparison) for its evidence and limits.
- Follow the [pull request template](.github/pull_request_template.md).
  A list of changed files is not a description.
- Keep one change in one pull request.

## License

Compose is licensed under the [MIT License](LICENSE). By contributing, you agree
that your contributions are licensed under the same license.
