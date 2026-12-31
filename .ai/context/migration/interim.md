# The interim factory (ADR-0066): phases, items, order

The factory runs on the owner's Max subscription through `/backlog-autopilot`, made continuous, while the migration
to ADR-0055's target is paused inside M2 (ADR-0066). This file is the plan of that interim path: the items that take
it from today's old path to the owner's week, in phases, each with its exit.

**The owner's week, the goal:**
- **Sunday:** about 25 items, written interactively and passed through `/ready`, then `/plan-backlog`'s queue,
  approved.
- **Weekdays:** the autopilot works item after item, and the owner merges each PR from the phone when ntfy pushes it.
- **Evenings:** the owner tests the application, and a bug becomes a `High` item that goes before the queue.
- **Night:** the factory is stopped after the current item.

**Rules of this plan:**
- Every item here is `human-only`, because each touches an owner-only path. The owner implements it in an interactive
  session, `/review`s it and ships it.
- Each item is designed for the owner's week alone: the simplest way that works on the old path (ADR-0066 point 5).
  It need not follow the migration's plan or prepare anything for it.
- A phase is done when its exit holds. The next phase may start earlier where its items do not depend on the last.
- Each phase's record (done, why, not done, why not) goes under its heading here, in the PR that finishes it.

## Phase 0: set-up, no code (the owner)
- ntfy: the phone's app, a topic, `FACTORY_NTFY_TOPIC` (since #0-336 the file `ntfy-topic` beside the app's token, no
  variable) and `FACTORY_NTFY_SERVER` on the host, the devcontainer rebuilt, `scripts/factory/notify.sh test 0`
  (`docs/ai-factory.md` "Setup" 5).
- Remote Control from the devcontainer's session reaches the phone (`claude --remote-control`, the Claude app's Code
  tab).
- GitHub Mobile on the phone, signed in with the owner's own account, its notifications on for review requests and
  mentions. The merge and the `human:*` labels must be the owner's (the session holds the app's token and never
  merges, ADR-0066), and its review request on a `pr-ready` PR reaches the phone through it. A BLOCKED draft mentions
  no one: ntfy's push carries its link (#0-328). ntfy stays the one channel the factory itself sends on; GitHub's
  pushes come on top, from GitHub.
- The Mac kept awake while the factory works.

**Exit:** a test notification on the phone, a message from the phone reaches the session, and GitHub Mobile opens a
pull request of this repository under the owner's account.

**Record (2026-12-03, the owner, guided in an interactive session):**
- **Done, the exit shown:**
  - ntfy: the phone's app subscribed to a long random topic on `https://ntfy.sh` (an open-source app on iOS and
    Android, priorities and the PR's link as #0-328 needs; a server of our own only if the public one stops being
    enough, as only identifiers travel); `FACTORY_NTFY_TOPIC` and `FACTORY_NTFY_SERVER` in the host's `~/.zshrc`; the
    devcontainer recreated from that shell (`devcontainer up --workspace-folder . --remove-existing-container`: both
    are the container's environment and the server is the firewall's host, so they need a new container, not a
    restart); `scripts/factory/notify.sh test 0` answered `{"sent":true}` and the push reached the phone;
  - in the container: `claude` at the version of `.devcontainer/claude-code.pin` (2.1.328), `gh` signed in as the bot;
  - GitHub Mobile under the owner's account opened PR #720;
  - Remote Control: the session started with `claude --settings .claude/settings.autopilot.json --remote-control`;
    `/factory-unlock` sent from the Claude app's Code tab answered `NOT_LOCKED` on the phone;
  - `caffeinate -dis` on the host while the factory works.
- **The whole path, after phase 1's code:** `/autopilot-continuous 1` sent from the phone pushed `stopped
  nothing-to-do` (no item `ready` yet): the skill, the workflow, the preflight, ntfy and Remote Control together.
- **Found on the way:** the first try stopped at the preflight on a dirty tree, the owner's uncommitted migration notes
  in this checkout; committed (PR #721), as the factory runs from this checkout and needs it clean.
- **Not done:** nothing of phase 0. Phase 1's exit needs items `ready` in an approved queue first (`/ready`,
  `/plan-backlog`).
- **Changed the same day, after phase 0 (the owner's choice, guided):**
  - **The factory moved to a clone of its own**, `~/ash/dev/projects/incident-platform-autopilot`: the devcontainer
    is built from it and mounts it, and the owner's interactive sessions keep the working checkout. Why: both shared
    one folder, so the owner's uncommitted work stopped the preflight (above), and the autopilot's branch switches
    would land under an interactive session. Done: the old container stopped (not removed), the clone made at
    `fc6c1efc`, the devcontainer built from it (`Firewall up`), `claude` 2.1.328, `gh` as the bot (the named volumes
    carried both logins over), `notify.sh test 0` reached the phone, `/factory-unlock` from the phone answered
    `NOT_LOCKED`. `docs/ai-factory.md` "Setup" 1 says to build from a clone of its own.
  - **The ntfy topic was replaced**: `devcontainer up` prints the container's environment, the topic with it, and
    that log was pasted into a session. A new random topic in `~/.zshrc` and the phone's app, the container
    recreated. The runbook now says not to share that log.
  - **Interactive work starts on its branch** (CLAUDE.md "Working style", branch first, PR #728), so the working
    checkout's `main` stays equal to `origin/main`.

## Phase 1: continuous runs (the owner's weekday, without the priority lane)

| Order | Item | What |
|---|---|---|
| 1 | #0-328 | notifications for every outcome, a priority, a tag and the PR's link on each push, the phone routine written |
| 2 | #0-213 | an exception ends the workflow with an outcome (so a continuous session never stops silently) |
| 3 | #0-253 | a resume of a branch whose factory scripts are older than `main` stops on `main`: lock released, the fix named |
| 4 | #0-251 | a live run's lock does not turn stale after a fixed three hours |
| 5 | #0-227 | a risk-high item's real `NEEDS_HUMAN` ships as a decision (`needs-decision`, a `needs-human` push) instead of as `pr-ready` (#0-326 waits on it) |
| 6 | #0-326 | the wait for the merge with no model turn, `main` updated, the branch removed, the next item; the stops |

**Exit:** three items in a row on one session: each PR pushed to the phone, merged there, and the next started with
no hand at the Mac; a stop pushed with its reason.

**Record (2026-12-02, the PR of #0-326's second part):**
- **Done**, each through `/research`, two review rounds and the owner's merge: #0-328 (PR #714), #0-213 (#715),
  #0-253 (#716), #0-251 (#717), #0-227 (#718), #0-326 (#719 and this PR). Why: these are the defects and the missing
  wait that a continuous session meets first (ADR-0066 point 2).
- **Not done:** the exit itself. It needs phase 0 (ntfy on the phone, Remote Control, GitHub Mobile, the Mac awake)
  and a real `/autopilot-continuous` run of three items; recorded here when it has run. Two decisions changed the
  plan's wording: #0-227 ships a risk-high `NEEDS_HUMAN` as a decision (`needs-decision`) instead of stopping, and
  its resume of a shipped PR became #0-334; #0-326's loop between the steps is the session's instructions (a skill),
  every step being code.

**Record (2026-12-03, the exit):**
- **Done, the exit shown:** one `/autopilot-continuous 3` started from the phone, in the factory's own clone (phase 0's
  record), ran the approved queue (#726) alone: #0-229 shipped as PR #730 (07:21Z), #0-34 as #731 (07:47Z), #0-133 as
  #732 (08:18Z); each pushed `pr-ready`, was merged by the owner from the phone or with the merge command, and the next
  started with no hand at the Mac; after the third merge `stopped item-limit` reached the phone. All three in shadow
  mode, each through one review round. #732 was risk-high: the owner's merge, no `needs-decision` (acceptance
  accepted it); its ADR-0067 is accepted (the owner, 2026-12-03).
- **Found on the way, nothing in the code to change:**
  - #730's `pr-ready` push did not show on the phone, though the run sent it (`{"sent":true}` at 07:21:31Z in its
    factory-ops transcript); the owner's tests with and without the link arrived, and #731's `pr-ready` did: the phone's
    side (a Focus mode), not the factory. If it happens again, a second channel is its own item.
  - A red X on an autopilot PR with every check green: the owner's approval starts a Factory guards run that cancels
    the one in progress on the same commit (#0-231's concurrency); the cancelled run turns GitHub's summary icon red,
    the newest run is green and satisfies the required check. Factory guards never skips (no path filter).
  - `merged <pr> next-0-N` is a priority-2 push: silent, in the app's list only, by design.
- **Not done, and next:** the factory's clone still holds #0-133's local branch (a `--last` wait starts no run to clean
  it): the next session starts with `/autopilot-continuous <n> after 732`. The queue now stops at #0-4 (not ready).
  Phase 2 starts with #0-329. The review rule ADR-0067 lacks is #0-337 (the owner's).

## Phase 2: the first real week

| Order | Item | What |
|---|---|---|
| 7 | #0-329 | a ready High bug goes before the approved queue |
| 8 | #0-327 | `/ready` writes items the owner can check in production (manual check, bug reproduction, backend/frontend) |
| 9 | #0-254 | a resumed item that ships loses its draft's "(BLOCKED)" title |
| — | the owner | a Sunday of `/ready` and `/plan-backlog`, then the week; the subscription's use measured with `/usage` each day |

**Record of #0-329 (2026-12-03, PR #734; interactive: `/research`, plan, two review rounds, the owner's merge):**
- **Done:** `next-item.sh` takes a ready `bug` of Priority `High` after a ready follow-up and before the approved queue
  (before priority without a queue file), the first in table order that can start; one that cannot start does not
  stop the choice (the follow-up lane's shape, in the same file). Its source `high-bug` is recorded as "High bug
  (before the queue)" in the PR. Tests in `test-queue.sh` (the lane's eight cases, the fixture's `0-1` made a Medium
  bug so no other case meets it) and `test-autopilot-workflow.mjs`; `planning.md`, the runbook, the picker, the
  ship record and ADR-0066 point 3 say the order. Why: a bug found in the evening waited for a week's queue.
- **Not done:** the bug item's own contents (reproduction, regression test as AC1): #0-327, next.

**Record of #0-327 (2026-12-03, PR #735; interactive: `/research`, plan, two review rounds, the owner's merge):**
- **Done:** `.ai/rules/ready.md` points 9–11 and the `ready-checker`'s points 10–12: an `**Owner's check.**` paragraph
  (never an AC: `acceptance.md` takes no step by hand as evidence; the autopilot's PR shows it under `## Owner's
  check`, before `## Summary`), a defect's `**Reproduction.**` paragraph (a `bug`, or a `security` defect with no
  exploit steps; `Expected:`, `Evidence:` with no tenant data — the repository is public) with a regression test as
  `AC1.`, and the impact (backend, React frontend, API, migration). A frontend item is drafted the same way and stays
  `not-ready`, `Depends on: #0-333`, until the factory has a frontend gate and review rules. Shown on three samples
  (#0-4, the bug #0-15, a drafted React screen), recorded in the PR. Why: the owner checks about 25 items a week by
  hand, and an item ready for the implementer left the owner guessing what to test.
- **Not done:** a mechanical warning when a ready item lacks the paragraphs (`check-queue.sh`): kept for after the week,
  if the audit shows them missing; the issue form for bugs is #0-331; the frontend's gate and rules are #0-333.

**Record of #0-254 (2026-12-03, PR #736; interactive: `/research`, plan, two review rounds, the owner's merge):**
- **Done:** the shipper titles a BLOCKED item's draft PR with the item's conventional subject, never "(BLOCKED)": the
  `blocked` label, the draft status and the body's first line say it is blocked (as `needs-decision` does, #0-227);
  and when a resumed item ships it sets the title again (`gh pr edit <n> --title … --body-file …`), so a draft opened
  before still loses its "(BLOCKED)". The command form is in the shipper's `commands:` list, run by
  `check-agent-commands.rb`. Why: the title is the merge commit's message on `main` (the body under "Merge pull
  request #n" of a `--merge`, which the shipper uses as well as the owner since backlog #0-396); #0-58's PR #639 went ready for review titled
  "(BLOCKED)" and was retitled by hand.
- **Not done:** a check in code of the shipped title (the workflow reading it back): only if an audit shows the
  shipper going back to "(BLOCKED)". Phase 2's items are all done with this one; its exit is the owner's week.

**Exit:** one week run as the goal says. Recorded here: items done, the stops and why, the subscription's use per
day, and a High bug fixed before the queue.

**Superseded 2026-12-04 (ADR-0070, the owner):** the session runner is the factory's target, the `autopilot` plugin.
Its plan is `migration/plugin.md`, which replaces phase 4 below; phase 2's exit (the owner's week) gives way to one live
item after each of its steps; phase 3's items are done in the plugin's form only, when their turn comes.

## Phase 3: sturdier

| Order | Item | What |
|---|---|---|
| 10 | #0-236 | the run's state out of the working tree (reopened by the owner on 2026-12-13, before its PR) |
| 11 | #0-316 | a lean `CLAUDE.md`: every agent call reads it, and on a subscription each read draws on the limits |
| 12 | #0-212 | each commit says which run and agent wrote it: with #0-204 (open) since 2026-12-27; #0-396 had taken it in on 2026-12-13 |
| 13 | #0-330 | an app's token that lives an hour instead of the bot's classic PAT (its own app, not builder-app: 2026-12-13); in use since 2026-12-15; done 2026-12-31: a run on it (PR #826), the bot's PAT revoked and its Write removed |
| 14 | #0-331 | the queue in GitHub Issues: a bug from the phone, with no pull request |
| 15 | #0-263 | a bug fix's test is run on the code before the fix |
| 16 | #0-264 | a green PR is not merged on a base that moved under it |

#0-263 and #0-264 depend on stages of ADR-0055 as written. Their dependencies are re-read for the old path when
`/ready` takes them.

**Exit:** no factory state an agent's git command can forge; commits that name their run and agent; no classic PAT in
the devcontainer; a bug filed from the phone as an issue and fixed before the queue.

## Phase 4: the new product (backend and frontend)

| Order | Item | What |
|---|---|---|
| 17 | #0-332 | the autopilot product-neutral: the plugin's agents and the product's adapter (an ADR decides where the runner lives) |
| 18 | #0-333 | a frontend profile: its gate through the adapter, the review rules split |
| 19 | #0-322 | the owner told when a newer Claude Code is out, a bump in one command (the devcontainer's pin too) |
| 20 | #0-312 | Anthropic's Claude Code signing key watched, the key the devcontainer's installer checks |

**Exit:** one backend item and one frontend item of the new product through the whole run, recorded. The interim
factory is then complete.

## Optional: isolation before any auto-merge
- #0-116: code an agent runs (the gate's tests) out of reach of the owner's login, for example the gate run on the
  build VM, which has no way to Anthropic. It is required before any auto-merge, which itself needs an ADR
  (ADR-0066 Consequences).

## Not in this plan
The migration's items that need the dispatcher, the build VM's runs or the proxy stay paused (ADR-0066 point 6):
- #0-282, #0-285, #0-287 to #0-289, #0-293 to #0-298, #0-301 to #0-311, #0-313, #0-314, #0-318, #0-320, #0-321;
- #0-239, #0-242 to #0-244, #0-261, #0-262, #0-274, #0-279, #0-281;
- #0-291 and #0-292 stay the migration's items (#0-204 was one until 2026-12-13: built in the plugin, `plugin.md` "Before a
  new product"); #0-331 makes the old path's own queue in Issues.

The review panel's own improvements (`/seed-bugs`, audits, #0-171, #0-178, #0-190, #0-218, #0-219, #0-221, #0-224,
#0-255 to #0-260) are optional and fit any phase.
