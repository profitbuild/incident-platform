# ADR-0068: A pull request that changes nothing the build reads skips build-and-test's Maven steps

- **Status:** Accepted (the owner, 2026-12-04, on #0-340's pull request)
- **Backlog:** #0-341
- **Date:** 2026-12-03
- **Author:** human (owner's decision, option A of the analysis of 2026-12-03, drafted in an interactive session)
- **Reversible:** yes — remove the `maven` output and the `if:`s, and every pull request builds in full again

## Context

build-and-test (`ci.yml`, the required check "Build, Test & Coverage") was skipped only on a pull request that
changes Markdown alone (detect-changes' `code`). Any other file ran the whole Maven build: ~5.5 min of `verify` of
nine modules, the jar check and both coverage gates. Most pull requests are now the factory's (`.claude/`, `.ai/`,
`scripts/factory/`, `.github/scripts/`, other workflows), which no module, POM or Maven step reads: #737 and #738 paid
378 s and 372 s for nothing the build tests. Two selectors of "what this change must run" exist already:
`run-agent-command-tests.sh` (ADR-0050, #0-241: an allow-list of the check's inputs) and the autopilot gate's
`needs_all_modules`/`modules_of` (`scripts/factory/_common.sh`: modules from the paths).

## Decision

- detect-changes gets an output `maven`, on a pull request only: `.github/scripts/needs-maven.sh` on the merge
  commit's files against its first parent (`git diff --name-only --no-renames HEAD^1 HEAD`, `fetch-depth: 2`).
- The script is a **skip-list, fail closed**: a path needs Maven unless it is Markdown or under a prefix the build is
  known not to read. `.github/` is skipped with exceptions matched first: `ci.yml`, the composite actions, the scripts
  of the Maven steps, `test-log-collection.sh`. An unknown path, or no path, needs Maven.
- build-and-test still runs on every non-Markdown pull request: its structural checks read files of any kind. Its
  Maven steps run when `MAVEN` (job `env`) is true: on a push, when detect-changes did not succeed, or when the answer
  is not `false`.
- Every path of detect-changes' `infra` filter needs Maven, and the smoke test and "Upload service jars" require
  `maven == 'true'`, so the smoke test never runs without its jars. `test-needs-maven.sh` reads the `infra` list from
  `ci.yml` and fails on a pattern the script would skip, or on a wildcard pattern without an example.
- The script's own cases run before it in detect-changes, a required check: a broken classifier fails it.

## Alternatives considered

- **An allow-list of what needs Maven** (the shape of #0-241): a path the list forgot would skip the build of a
  change it reads, a silent pass of the required check. A forgotten path in a skip-list costs a build, never a test.
- **`dorny/paths-filter` with `predicate-quantifier: every`** (as `code` is computed): `every` cannot re-include
  `ci.yml` or the Maven steps' scripts under an excluded `.github/`, and the globs have no test of their own.
- **One helper shared with `_common.sh` or #0-241's selector**: the questions differ (modules to build, inputs of one
  check, whether to build at all) and live in different trust zones (CI on the runner vs the factory's scripts), so a
  shared helper would couple a required check to the autopilot's code for three lines of logic.
- **Affected modules only on a pull request** (`-pl <changed> -am`): saves less on a Java change (shared alone is
  58 s, and the smoke test needs every jar), and changes what `verify` proves on a pull request. Not taken; the
  parallel reactor (#0-342) is the next step for Java pull requests.

## Consequences

- A factory pull request runs build-and-test's structural checks only (AC1 of #0-341: under a minute).
- A new top-level path the build reads either stays unknown (it builds) or is added to the script's exceptions; a new
  prefix it does not read goes on the skip list, with a case in `test-needs-maven.sh`. A new `infra` pattern needs
  Maven, and an example when it has a wildcard, or the test fails.
- Every push to `main` builds everything: a skip-list entry that turns out wrong is caught there, after the merge.
- A reviewer recognises a violation as: a Maven step without the `env.MAVEN` condition, a `maven` read with `== 'true'`
  where it decides the build itself (it must be `!= 'false'`), or a skip-list prefix the build reads.
