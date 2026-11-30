# ADR-0066: The factory runs on the owner's subscription through the old autopilot, made continuous, while the migration is paused inside M2

- **Status:** Accepted (2026-11-30, by the owner, after two review rounds); amends ADR-0063 (its order: what is left of M2, and M3 on, wait; D2 and its consequence "the
  bot's PAT stays until M4", for point 5's ports) and ADR-0055 Consequences point 1 (hardening frozen as superseded
  is read again for C, point 5); keeps ADR-0055's target
- **Backlog:** #0-326 (the continuous autopilot), #0-327 (`/ready`'s output)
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
     a model, extended with the new outcomes (merged and going on, stopped and why); GitHub's review request and a
     mention on a BLOCKED draft come on top, from GitHub's own app;
   - **waits for the merge** in a script that spends no model turn;
   - **then updates `main` and removes the branch** (CLAUDE.md "Delete the branch after every merge") and picks the
     next item.

   It stops, and tells the owner, on any of these:
   - BLOCKED, `NEEDS_HUMAN`, or a PR closed without a merge;
   - `NOTHING_TO_DO`, or the breaker;
   - the session's item limit, or the owner's stop flag;
   - a wait past its limit.

   It never merges: shadow mode stays.
3. **A priority lane.** A ready item of Type `bug` and Priority `High` is picked before the approved queue. The order
   becomes: a ready follow-up, then a High bug, then the approved queue (or, with no queue file, priority).
4. **Items fit for production** (#0-327). `/ready` asks for:
   - criteria a test can check;
   - the owner's manual check;
   - for a bug: the reproduction, the expected behaviour, the evidence, and a regression test as AC1;
   - the backend/frontend split, with the API and migration impact.
5. **What C shares with B is built B's way, pulled forward on purpose.** These parts come from the migration's plan
   (some from M5, before M4, against ADR-0063 D2's order) and are built as that plan says, each as an item of its own,
   so the migration gets them:
   - the run state out of the working tree (#0-236);
   - commits made by a script (#0-302);
   - answer schemas;
   - `writeScopes` and `trustedPaths` read from `main`'s blobs;
   - builder-app instead of the bot's PAT;
   - the Issues queue (#0-291, #0-292), so a bug needs no pull request;
   - the plugin's agents and an adapter's gate, for the new product.

   What is C's alone (waiting, continuing) lives in files of its own. A hardening item frozen as superseded by
   ADR-0055 that one of these ports covers (#0-236) leaves `Blocked` in the PR that ports it.
6. **The migration is paused inside M2, not dropped.** ADR-0055's target and ADR-0063's steps stand.
   - **Freeze point:** the tag `migration-b-paused-2026-11-30` on incident-platform's `main` at `b8ce915a`, and
     `factory`'s `v0.1.6` at `5f37792b`.
   - **To resume:** #0-313's trial (its minimum form in `migration.md` "Where we are"), then #0-302 and #0-304. At M4, #0-290
     removes C with the old path.
   - The build VM's scripts stay, and Factory guards keeps testing them.

## Alternatives considered

- **The subscription through the dispatcher's proxy.** Barred by the terms (the proxy stores and intermediates the
  token). It also does not work technically: an OAuth token goes in `Authorization: Bearer` with the
  `oauth-2025-04-20` beta, while the proxy sends `x-api-key` and refuses betas it has not measured.
- **The owner's login in the task container.** Code run by an agent could read it, which is the reason #0-313 exists.
- **Finishing B with API billing.** The owner chose the subscription's limits.
- **A copy of this repository for C.** Two `main`s and two backlogs of the same product; GitHub does not fork into
  the same owner; and the shared parts would be built twice.
- **Waiting for the merge inside the workflow** through `factory-ops`. Every check would be an agent call drawing on
  the subscription. A background script draws none.
- **`PushNotification` through Remote Control as the channel.** A model decides to call it, it reaches the phone
  only while Remote Control is connected, and it would double each ntfy push; `notify.sh` is called by code and runs
  already.
- **`/loop` or scheduled tasks.** The owner wants the next item to start on the merge, not on a clock, and idle loop
  turns send context too.

## Consequences

- **Isolation stays the old path's** until the shared parts are ported:
  - a test run by an agent can reach the devcontainer's Docker (#0-116), next to the owner's login;
  - the run state can be forged through git (#0-236).

  This is acceptable only while every PR waits for the owner's merge (ADR-0055 Consequences). An auto-merge on C
  needs a new ADR.
- **Throughput is bounded by the subscription's limits** (unpublished for Max, so measured with `/usage` on the first
  day) and by how fast the owner merges. One item at a time.
- **Remaining risk under the terms:** *"ordinary, individual usage"* with a session that works all day. The owner
  starts each session and approves each PR; the length of the sessions is the open question, the owner's to raise
  with Anthropic.
- **Hardening items frozen as superseded by ADR-0055** (#0-236 among them) are read again for C (point 5).
- **A reviewer recognises a violation** by any of these:
  - code of the factory that touches the owner's Claude credential;
  - C-only logic placed in a file B shares;
  - a merge made by C;
  - a second notification channel next to `notify.sh`;
  - a step of M3 or later started, other than point 5's ports, without a new decision.
