# ADR-0077: An autopilot run leaves its cost as a trace in its clone, computed by a script from Claude Code's transcripts when the run ends

- **Status:** Accepted (the owner, 2026-12-31)
- **Backlog:** #0-204 (closes #0-212 with it)
- **Date:** 2026-12-31
- **Author:** human (the owner's session)
- **Reversible:** yes (two scripts and a file beside the run's state; no data of the product, no setting of GitHub)

## Context

The audits need what a run cost, per stage and per agent, before the factory works on a new product. ADR-0060 gave the
trace to the dispatcher, which starts and ends each call itself; the dispatcher is paused (ADR-0066) and the plugin is the
target (ADR-0070). In the plugin the run is a workflow script: Claude Code gives it no time, no token count and not its
own `wf_<id>`. The numbers exist only in the session's transcripts, whose format is Claude Code's own and which it deletes
after 90 days. Until now `scripts/factory-admin/run-summary.sh` (#0-205) read them by hand, in this repository alone.

#0-204's draft put the trace into the pull request's body, and #0-212 asked for `Factory-Run` and `Factory-Agent` trailers
on every commit, held by a hook and by CI.

## Decision

1. **A script makes the trace, at `state.sh record`:** `run-trace.sh` (the plugin's) finds the run's transcripts by the
   words `Autopilot run <run id>.`, which the workflow writes into its agents' prompts, in the session
   `CLAUDE_CODE_SESSION_ID` names, and keeps per call its stage, round, model, tokens by kind, time and commits. No agent
   copies a number.
2. **It is kept in the clone:** `traces/<run id>.json` in git's own directory, beside `state.json`, whose history entry
   names the run (`run`) and links it to the item, the outcome and the pull request.
3. **What could not be read is `not measured`, with the reason,** never zero and never left out, and measuring never stops a run.
   None or more than one directory for a run is not measured: no guess.
4. **A commit belongs to the call whose time holds it:** the agents that commit work one after another (125 of 125
   commits of 27 past runs). So #0-212's trailers are not built on the plugin's path: nothing reads them, and the trace
   answers the question. The dispatcher's (ADR-0055 stage 4, ADR-0060 D7, #0-302) are unchanged: it writes and reads them
   itself.
5. **`run-summary.sh` is the plugin's,** so every product has it. `seed-scan.sh`, which reads the same layout, stays in
   this repository with the benchmark it serves; its header names the other reader (the plugin's text names no product's
   script, so the pointer goes one way).
6. **The audit compares a period with the one of the same length before it,** both counted from the traces
   (`audit-costs.sh`), not with the previous audit's numbers: no earlier audit's data has to be kept.

## Alternatives considered

- **The trace in the pull request's body** (the draft's AC1): the shipper writes the body before the run ends, so the
  shipper's own cost would be missing, and an agent would copy the numbers.
- **A comment on the pull request after the run:** one more write to GitHub at the end of each run, for a reader that
  works in the clone anyway.
- **A `PostToolUse` logger:** records again what the transcripts hold, sits on every call and stops a run when it fails
  (#0-205).
- **The trailers** (#0-212): a hook, its cases for each committing agent, a CI check and an exemption for
  `start-item.sh`, for a value nothing reads.
- **Waiting for the dispatcher** (#0-306): paused, with no date.

## Consequences

- The traces are local: a deleted clone takes them with it, and an audit sees only the runs of its own clone.
- A change of Claude Code's transcript format gives `not measured` with a reason, not a wrong number; it is then fixed in
  `run-summary.sh` (`profitbuild/factory`) and in `seed-scan.sh` (here).
- The calls after the record (the return to `main`, the notifications) are not in the trace.
- An agent of a workflow is expected to have `CLAUDE_CODE_SESSION_ID` in its Bash: the preflight, which such an agent
  runs, refuses the run without it (`plugin_hooks_live`, #0-353). Read from the code, not yet seen in a run; without it a
  trace says `no session id`.
- `factory-ops` may run any script of the plugin's `scripts/`, so now `run-summary.sh` and `run-trace.sh` too, which read
  the session's transcripts. Both only read, and print names, paths and numbers; the call is built by the workflow's code.
  A prompt that put text from outside into their arguments would widen that.
- The trace is made in the same call as the record, after the state is written and the lock released. Should it outlast
  that call's time limit, the record's answer is an error although the state is saved.
- The dispatcher's own trace (ADR-0060, #0-306) is unchanged too, should it be resumed: from `stream-json`.
- A violation looks like a number an agent wrote into a record, a missing value shown as 0, or a trace in the tree.
