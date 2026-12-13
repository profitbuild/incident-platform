# ADR-0066: The factory runs on the owner's subscription through the old autopilot, made continuous, while the migration is paused inside M2

- **Status:** Accepted (2026-11-30, by the owner, after two review rounds); amended the same day by the owner (point 5:
  the interim path is designed for itself, not for the migration); point 2 amended by #0-328 (2026-12-01, the owner: a
  BLOCKED draft mentions no one, ntfy's push carries its link), and by #0-227 and #0-326 (2026-12-02, the owner: a
  risk-high item's acceptance `NEEDS_HUMAN` ships labelled `needs-decision`, and a continuous session waits for its
  merge as for any PR); amends ADR-0063 (its order: what is left of M2,
  and M3 on, wait) and ADR-0055 (while paused, neither its rules nor ADR-0063's bind the interim path); keeps
  ADR-0055's target; points 5 and 6 amended by ADR-0070 (2026-12-04, the owner: the interim path becomes the factory's
  target, a plugin for any Java and React product, built so that nothing of it is thrown away; the migration's
  dispatcher is optional, in some months)
- **Backlog:** #0-326 (the continuous autopilot), #0-327 (`/ready`'s output), #0-328 (the notifications); the whole plan, in phases, in
  `.ai/context/migration/interim.md` (amended 2026-11-30, below)
- **Date:** 2026-11-30
- **Author:** the owner, decided in an interactive session on 2026-11-30, written by Claude
- **Reversible:** yes (the migration resumes from its freeze point, below)

## Context

- **ADR-0055's target calls the model with an API key.** The dispatcher's credential proxy (#0-313, ADR-0060 D4,
  ADR-0064 point 5) holds a Console key and injects it into each task's calls, billed per token. ADR-0060 had already
  rejected a subscription token there.
- **The owner pays for a Max subscription and wants the factory to run on its limits.** Anthropic's terms
  (code.claude.com/docs/en/legal-and-compliance, read 2026-11-30) leave one way open:
  - OAuth is *"designed to support ordinary use of Claude Code"*;
  - developers *"may not collect, store, or intermediate Claude.ai credentials or session tokens"*;
  - an end user may sign in *"to the unmodified Claude Code binary with their own Claude subscription"*.

  So a proxy cannot carry the subscription. A Claude Code session the owner starts can.
- **The old path, `/backlog-autopilot`, already runs that way** (`docs/ai-factory.md` "Setup", "Running it"): in the
  owner's devcontainer on the Mac, on the owner's login. It already pushes its outcomes to the owner's phone: the
  workflow calls `scripts/factory/notify.sh` (ntfy, a no-op without `FACTORY_NTFY_TOPIC`; its host in the firewall by
  ADR-0065) on `blocked`, `not-started`, `ship-error`, `pr-ready` and `follow-up-proposed`
  (`backlog-autopilot.js` :327, :511, :851, :856, :859). As it stands it falls short of the owner's week in four ways:
  - it does one item per invocation: after `pr-ready` nothing waits for the merge or goes on;
  - `next-item.sh` takes the approved queue before priority, so a bug found in the evening waits for the queue's end;
  - a new item reaches `main` only through a pull request the owner merges;
  - it is written for this repository alone (Maven, these rules), while the new product has a frontend (ADR-0063 "the
    new product").
- **The owner's week:**
  - Sunday: about 25 items written interactively and passed through `/ready`, then a queue;
  - weekdays: the autopilot works item after item while the owner is out, and the owner merges each PR from the phone;
  - evenings: the owner tests the application, and each bug found becomes a `High` item that goes first;
  - night: the factory is stopped.
- **Where the migration stands** (`.ai/context/migration.md` "Where we are"), M2 not finished:
  - M1 is done;
  - in M2, the proxy's code is done (`factory` v0.1.6), but its trial on a VM made anew is not;
  - #0-302 and #0-304 are left.

## Decision

1. **The interim path.** The factory runs as `/backlog-autopilot` in the owner's devcontainer, in a Claude Code session:
   - started by the owner;
   - signed in with the owner's own subscription, on the unmodified binary;
   - with Remote Control on, for the owner's answers from the phone (resume, a reply), not for notifications.

   No factory code reads, stores or forwards the owner's Claude credential.
2. **Continuous within a session** (#0-326). After it ships a PR, the autopilot:
   - **tells the owner** through the one channel there is, `notify.sh` (ntfy), called by the workflow's code, never by
     a model, extended with the new outcomes (merged and going on, stopped and its category; the reason is in the
     draft, never in the push). Its push carries the PR's or the
     draft's link (#0-328), so a BLOCKED draft mentions no one: a mention would be a second push for the same event.
     GitHub's own review request comes on top, from GitHub Mobile;
   - **waits for the merge** in a script that spends no model turn;
   - **then updates `main` and removes the branch** (CLAUDE.md "Delete the branch after every merge") and picks the
     next item.

   It stops, and tells the owner, on any of these:
   - BLOCKED, `NEEDS_HUMAN` (a risk-high item's acceptance `NEEDS_HUMAN` excepted: it ships labelled `needs-decision`
     with the question on top, pushed as `needs-human`, and the session waits for its merge, the owner's answer;
     #0-227, #0-326), or a PR closed without a merge;
   - `NOTHING_TO_DO`, or the breaker;
   - the session's item limit, or the owner's stop flag;
   - a wait past its limit.

   It never merges: shadow mode stays.
3. **A priority lane.** A ready item of Type `bug` and Priority `High` is picked before the approved queue. The order
   becomes: a ready follow-up, then a High bug, then the approved queue (or, with no queue file, priority).
   Done by #0-329 (2026-12-03): `next-item.sh`'s source `high-bug`, recorded in the PR as "High bug (before the queue)".
4. **Items fit for production** (#0-327). `/ready` asks for:
   - criteria a test can check;
   - the owner's manual check;
   - for a bug: the reproduction, the expected behaviour, the evidence, and a regression test as AC1;
   - the backend/frontend split, with the API and migration impact.

   Done by #0-327 (2026-12-03): `ready.md` points 9–11, the `**Owner's check.**` and `**Reproduction.**` paragraphs;
   the owner's check is in the autopilot's PR before its summary.
5. **The interim path is designed for itself** (amended 2026-11-30 by the owner). Each of its items is chosen and
   built for what makes the owner's week effective and productive: the simplest way that works on the old path. It
   need not follow the migration's plan, prepare anything for it, or keep its files apart from it. While the
   migration is paused, neither ADR-0055's rules of the migration nor ADR-0063's steps bind it, and an item frozen as
   superseded by ADR-0055 may be reopened for it. What the migration can take from it is the migration's to decide
   when it resumes.
6. **The migration is paused inside M2, not dropped.** ADR-0055's target and ADR-0063's steps stand.
   - **Freeze point:** the tag `migration-b-paused-2026-11-30` on incident-platform's `main` at `b8ce915a`, and
     `factory`'s `v0.1.6` at `5f37792b`.
   - **To resume:** a new decision first, which reads what C built; then #0-313's trial (its minimum form in
     `migration.md` "Where we are"), #0-302 and #0-304. At M4, #0-290 removes C with the old path.
   - The build VM's scripts stay, and Factory guards keeps testing them.

## Alternatives considered

- **The subscription through the dispatcher's proxy.** Barred by the terms (the proxy stores and intermediates the
  token). It also does not work technically: an OAuth token goes in `Authorization: Bearer` with the
  `oauth-2025-04-20` beta, while the proxy sends `x-api-key` and refuses betas it has not measured.
- **The owner's login in the task container.** Code run by an agent could read it, which is the reason #0-313 exists.
- **Finishing B with API billing.** The owner chose the subscription's limits.
- **A copy of this repository for C.** Two `main`s and two backlogs of the same product, and GitHub does not fork
  into the same owner. The two are kept apart by decision instead (point 5): one repository, C free of B's plan.
- **C built the migration's way, so the migration gets its parts** (this ADR's first point 5, dropped the same day by
  the owner). Every item of C turned into a question of B's order and design; the owner wants C judged by the week
  it serves alone.
- **Waiting for the merge inside the workflow** through `factory-ops`. Every check would be an agent call drawing on
  the subscription. A background script draws none.
- **`PushNotification` through Remote Control as the channel.** A model decides to call it, it reaches the phone
  only while Remote Control is connected, and it would double each ntfy push; `notify.sh` is called by code and runs
  already.
- **`/loop` or scheduled tasks.** The owner wants the next item to start on the merge, not on a clock, and idle loop
  turns send context too.

## Consequences

- **Isolation stays the old path's** until C's own items change it (#0-236, #0-330, and #0-116 before any
  auto-merge):
  - a test run by an agent can reach the devcontainer's Docker (#0-116), next to the owner's login;
  - the run state can be forged through git (#0-236).

  This is acceptable only while every PR waits for the owner's merge (ADR-0055 Consequences). An auto-merge on C
  needs a new ADR.
- **Throughput is bounded by the subscription's limits** (unpublished for Max, so measured with `/usage` on the first
  day) and by how fast the owner merges. One item at a time.
- **Remaining risk under the terms:** *"ordinary, individual usage"* with a session that works all day. The owner
  starts each session and approves each PR; the length of the sessions is the open question, the owner's to raise
  with Anthropic.
- **Items frozen as superseded by ADR-0055 are reopened when C needs them** (point 5). Reopened with the plan
  (2026-11-30): the old path's defects a continuous session meets, #0-213, #0-227, #0-251, #0-253, #0-254. #0-236
  opens in the PR that does it (the owner reopened it on 2026-12-13, before that PR). The interim path's items, in phases with their exits, are in
  `.ai/context/migration/interim.md`.
- **A reviewer recognises a violation** by any of these:
  - code of the factory that touches the owner's Claude credential;
  - a merge made by C;
  - a second notification channel next to `notify.sh`.
