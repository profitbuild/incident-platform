# ADR-0069: Every test script is run by a CI step, or exempted with its reason

- **Status:** Proposed; amended by #0-393 (2026-12-13: the plugin's tests are `profitbuild/factory`'s to run)
- **Backlog:** #0-340
- **Date:** 2026-12-04
- **Author:** human (owner's decision, plan approved 2026-12-04, drafted in an interactive session)
- **Reversible:** yes — remove the Factory guards step; the scripts and the exemption file go with it

## Context

The workflows run 56 test scripts (`.github/scripts/test-*`, `plugins/autopilot/hooks/test-hooks.sh`) by name: most as steps of
their own, ten since #0-339 as the list of Factory guards' parallel step, and one (`test-agent-commands.sh`) through
`run-agent-command-tests.sh`, which picks its cases (ADR-0050, #0-241). Nothing compared those names with the scripts
that exist: a new test script nobody wired in, or one dropped from a list while a step was edited, passed every check
untested. The architecture review of #0-339 named it as a rule gap. `check-rule-claims.rb` (ADR-0046) already decides
whether a step runs a script, for the scripts a review rule's "Enforced by" names (`runs_script?`).

## Decision

- `.github/scripts/check-test-scripts.rb`, a step of Factory guards after its own cases: every
  `.github/scripts/test-*.{sh,rb,mjs}` and `plugins/autopilot/hooks/test-*.sh` is run by a `run:` block of a workflow or a
  composite action, or named in `.github/scripts/test-scripts-exempt.txt` with its reason.
- "Runs" is `RunBlocks.runs_script?` (`run-blocks.rb`): named outside a comment, not echoed or printed, not turned green
  by `|| true` or `|| :`. It moves there from `check-rule-claims.rb`, which now calls it, so the two checks cannot
  disagree on what running a script means.
- An exemption's reason names `run by <script>`; that script must exist (`.github/scripts/`, `plugins/autopilot/hooks/`,
  `scripts/*/`), run the exempted one, read as a run block is, and be run by a step itself. It also fails on an exemption without a reason, of a
  script that does not exist, or of one a step runs anyway (stale); on two test scripts of one file name (a step names
  a script by its name); on a step that names a test script that does not exist; and on a workflow, action or
  exemption file it cannot read.
- Any workflow counts. Whether the job runs on pull requests and is required stays `check-rule-claims.rb`'s question,
  for the scripts a rule leans on.

## Alternatives considered

- **A grep of the workflows for each name**: a name in a comment, or echoed, counts as run. That is how the analysis of
  #0-340 first looked, and it is the error this check exists to stop.
- **Only Factory guards and Lint Workflows** (the item's draft): build-and-test, PostgreSQL Roles and the k8s job run
  test scripts of their own; leaving them out would leave their scripts unchecked or need an exemption each.
- **Exemptions in the checker's code**: the test cases need their own list, and a data file keeps the reasons where a
  reviewer reads them, next to the scripts.
- **A second `runs_script?` in the new checker**: two readings of "runs" would drift (ARC-02).

## Consequences

- A new test script lands with the step that runs it, or with an exemption and its reason; Factory guards fails
  otherwise, naming it. Renaming or deleting a test script fails until the steps follow.
- What it does not see: whether the step that runs a script is skipped on some pull requests (a path-gated job),
  whether a runner's call of an exempted script is reached (a branch that never runs it), and whether the script
  tests anything. Those stay review's, as in ADR-0046.
- A reviewer recognises a violation as: an exemption whose reason does not name what runs the script, or a second
  helper deciding whether a step runs a script.

**Amended by #0-346 (2026-12-04):** the hooks and their tests moved from `.claude/hooks/` to `plugins/autopilot/hooks/`
(ADR-0070); the paths above, and `check-test-scripts.rb`'s patterns, name the new place. The decision is unchanged.

**Amended by #0-393 (2026-12-13):** the autopilot plugin's tests (`plugins/autopilot/hooks/test-hooks.sh` and
`plugins/autopilot/tests/`) are no longer among the scripts this repository's CI must run: `profitbuild/factory`'s CI runs
them all on every change of the plugin (`tests/run.sh`, which finds them by name), and `.factory/plugin.pin` names a commit
of its `main`. A step here that names one of them must still name a file that exists, and no
test script here may have the name of one of them, since a step names a script by its file name. Two run here as well, each given
something of this repository's: `test-changed-paths.sh` (`GUARDS_CHECK`) and `test-run-tests.sh` (`FACTORY_CHECKOUT`).
The cases of the plugin's checks (`plugins/autopilot/checks/`) followed the same day, run by `checks/run.sh`; with them went
the one exemption, `test-agent-commands.sh`'s.
**The limit:** `check-plugin-pin.sh` proves that the pinned commit is on that `main`, not that its CI passed. The `Test`
jobs are required checks there, so only the owner's bypass merges past a red one. A step here that reads the commit's
result was considered and not taken (the owner, 2026-12-13): it would double that required check, and ask GitHub on every
pull request. Whoever moves the pin reads the commit's CI first.
