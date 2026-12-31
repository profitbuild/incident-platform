---
name: myship
description: Run tests for the changed modules, and only if they pass, commit on the change's branch (creating one only when the change is still on main), push, and open a PR following this repo's CLAUDE.md conventions
argument-hint: [short description of the change]
disable-model-invocation: true
allowed-tools: Bash(git checkout -b *) Bash(git add *) Bash(git commit *) Bash(plugins/autopilot/bin/check-commit-message *) Bash(git push *) Bash(git status *) Bash(git diff *) Bash(./mvnw test *) Bash(gh pr create *)
---

Ship the current change: $ARGUMENTS

Named `myship`, not `ship`: Claude Code has a built-in `/ship` that takes the name, so the project's skill
would never start (2026-12-01).

This skill assumes the implementation is already done and reviewed in
conversation — analysis, options, and implementation happen beforehand,
per the "Working style" section of CLAUDE.md. This skill only covers testing
and getting a finished change into a PR. Don't do any design/implementation
work here even if it seems like a one-line fix — if something looks
unfinished or untested, stop and say so instead of finishing it here.

1. **Verify there's something to ship.** Run `git status` / `git diff`. If
   there are no staged or obviously-relevant uncommitted changes, stop and
   say so instead of proceeding.

2. **Run tests for every changed module — this is a gate, not a formality.**
   From the changed file paths, determine which Maven module(s) are affected
   (top-level directory: `shared`, `auth-service`, `incident-service`, etc.).
   If `shared` changed, treat all 7 services as affected, per CLAUDE.md.
   Run `./mvnw test -pl <affected-modules> -am` for exactly those modules: `-am` builds `shared` from the branch
   instead of taking the jar in `~/.m2`, which may be older than the branch (backlog #0-222).

    - If any test fails: **stop here.** Do not branch, commit, or push. Report
      which test(s) failed and the relevant failure output, and ask whether I
      want you to investigate the failure or whether I'll handle it myself.
      Never commit code with failing tests, and never skip or comment out a
      failing test to make this step pass.
    - If tests pass: continue to step 3.

3. **Branch.** A change starts on its own branch (CLAUDE.md "Working style", branch first): when the current branch
   is not `main`, stay on it, and stop and ask if its name does not fit the change, or if it is stale: run
   `git fetch origin main`, then stop when `origin/main` is not an ancestor of it (`git merge-base --is-ancestor
   origin/main HEAD` fails: it started from an old `main`, or `main` moved since) or when its upstream is gone from
   origin (`git ls-remote --heads origin <branch>` prints nothing although it was pushed: merged and deleted), so a
   stale branch is never pushed again (review of the branch-first change, round 1). Only a change still on `main`
   gets one here: pick the right prefix (`fix/`, `feat/`, `refactor/`, `docs/`,
   `test/`, `chore/`, `perf/`, `build/`, `ci/`, `style/`) and a short
   kebab-case name, based on the changed files and the description above.
   Create and switch to the branch with `git checkout -b`.
   A change made by `/autopilot:ready` or `/autopilot:plan-backlog` (only `BACKLOG.md`, or `.ai/plan/queue.md` with it) touches no Maven
   module, so step 2 runs nothing; it is already on the branch that skill created (`docs/backlog-ready-0-N`,
   `plan/<date>`), takes the commit message and the PR body that skill's last steps name, and its PR moves no backlog
   item (step 7). The PR body's `## Ready check` is the item's `**Ready check.**` paragraph, copied; a queue's table
   comes from `.ai/plan/queue.md`. An item readied without that paragraph: stop and ask the owner; never open the PR
   without it, nor write it from memory (the pipeline audit reads it, `plugins/autopilot/rules/audit.md`).

4. **Commit.** Stage only the changes relevant to this piece of work (check
   `git status`/`git diff` — don't blindly `git add -A`). Write the message in the format of
   `plugins/autopilot/rules/commit-format.md` (CLAUDE.md "Conventions"; backlog #0-396): a Conventional Commit with a
   service scope, a `Why:` and points for a code commit, the item in a `Backlog: #0-N` trailer when one applies. Write
   it to a file outside the tree (the session's scratchpad), check it with
   `plugins/autopilot/bin/check-commit-message < <that file>` once the change is staged (it reads the staged paths: a
   technical commit, all under `.ai/` or a root `BACKLOG*.md`, needs only its subject and trailers), and commit only
   when it exits 0, with `git commit -F <that file>`, so the commit holds the message that was checked. A refusal names
   what to fix; a warning past about 100 words is yours to weigh. No `--require-backlog`: an owner's commit need not
   have an item.

5. **Push.** Push the new branch to origin with `-u`.

6. **Open PR.** Use `gh pr create` with:
    - `--base main --head <branch>`
    - a title matching the commit's subject line
    - a body with `## Summary` (bullet points of what changed and why), a note
      that tests pass for the affected module(s), or that no module changed (step 3), and if relevant
      `## Notes for reviewers` (anything that could look like a mistake but
      isn't, discrepancies with docs, etc.)

7. **Backlog.** If this change finishes a backlog item, the same PR moves it: remove its row from
   `BACKLOG.md`'s table, move its section, unchanged apart from its status (`Done, PR #<number> (<date>)`),
   to the end of `BACKLOG-DONE.md`'s "Details", and add a row to `BACKLOG-DONE.md`'s table
   (`| <n> | <what was delivered>; details in [the section](#<anchor>) | PR #<number> |`, where `<anchor>` is
   GitHub's slug of the moved `### <n>. <title>` heading: lower case, punctuation dropped, spaces as `-`)
   — commit that as `chore: close backlog #<n>` with a `Backlog: #<n>` trailer after the PR exists, so the number is
   known: a technical commit (only the two backlog files), checked as in step 4.

Stop and ask before any step if:
- the changes span what looks like more than one logical commit — ask whether
  to split them
- you're unsure which branch prefix, service scope, or affected module applies
- the test run reveals the change is incomplete (e.g. a new class with no
  test, which CLAUDE.md's coverage gate will fail on anyway)