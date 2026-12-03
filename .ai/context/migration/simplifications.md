# Simplifications of the plan after M2, PROPOSALS (2026-11-24, not decided)

An analysis of the plan still ahead (ADR-0063 as amended for the new product, `migration.md`, `m3.md` … `m9-m12.md`),
asking two things:
- is anything planned that adds little now;
- can anything be done in a simpler way, keeping comparable security and efficiency.

It was written in an interactive session from a reading of the plan files only. Nothing in it is measured, reviewed or
decided. Each proposal would amend ADR-0063 and the step's plan file. The owner analyses them before M5, in a
`/research` of their own, and records each decision in the item it changes. Until then the plan files hold, not this
one.

## The proposals, by expected gain

### 1. The second build slot at M12, not at M5 (M5.3, #0-293, #0-285)
- **Planned:** `FACTORY_SLOTS=2` in M5. A second slot brings:
  - two slot users with a daemon each;
  - a second proxy port, which the task image cannot reach through ADR-0062 point 4's closed `HostConfig` table;
  - a guard against one slot's task binding the other slot's port first;
  - the memory split of R4.
- **Why it adds little now:** ADR-0063 R2.7 names the owner's reading of every PR as the factory's bottleneck until
  M12, and the WIP limit is two open PRs. A second slot fills the owner's queue faster; it does not empty it.
- **Simpler:** one slot, wiped after each task (#0-285's R1 wipe, needed anyway to end the fresh VM before every run
  that holds a token). Rebase work stays, since two open PRs still move each other's base.
- **Security:** equal or better: no second port, no race for the ports.
- **When to come back:** at M12, or when a measure shows the slot idle while `Ready` holds tasks.

### 2. A local lock and a reconcile at start instead of a lease in the Project's fields (M5.3)
- **Planned:** `Lease until` +2h, `Attempts`, a sweeper of expired leases, and a re-read that the claim is still ours.
- **Why it adds little:** a lease serves several processes or hosts competing for work. Here one dispatcher runs on
  one VM, and M2.5's per-task lock (`flock`) exists.
- **Simpler:** Status `In progress` and the local lock. After a crash the dispatcher compares GitHub with its own
  state at start. The count of attempts and `Blocked` after two failures may stay.
- **To check:** whether a second dispatcher is planned anywhere before M12 (M11's cloud would be a second host).

### 3. Trust on labels, the Project as a view only (M5.1, #0-291)
- **Planned:** the trust rule rests on who last changed a ProjectV2 field. The plan records it as an unknown ("Spike
  first: whether GraphQL names who last changed a ProjectV2 field value"), with costly fallbacks (the dispatcher's
  own record of the actor, or `Ready` set only by `bc-app`).
- **Simpler:** the owner's inputs as labels on the issue (`ready`, `P0`…). A `labeled` event of the issue's timeline
  names its actor, so "a label counts only when the owner set it" can be checked without the spike. The Project stays
  a board to look at.
- **Security:** comparable, and the rule is simpler to test.
- **Not measured:** that the timeline API names the actor of every `labeled` and `unlabeled` event, and how card order
  (G2) would be kept without the Project's position.

### 4. Items moved to Issues when they become Ready, not all at once (M5.2, #0-292)
- **Planned:** one script moves every open item (164 rows in `BACKLOG.md`'s table on 2026-11-24) and freezes
  `BACKLOG.md`.
- **Simpler:** freeze `BACKLOG.md` and move an item only when it is to become `Ready`. Many items are deferred (D6,
  R3) or closed as superseded at M4, so mapping every dependency and field at once is work for items that may never
  run.
- **Cost:** items live in two places for a while. The rule "an issue wins where one exists" covers it, and the
  dispatcher reads Issues only.

### 5. No `bc-app` (M8.1)
- **Planned:** a GitHub App for `/plan-feature`, its key on the Mac, so the trust rule reads "the owner or `bc-app`".
- **Simpler:** `/plan-feature`'s script runs with the owner's own `gh` on the Mac, as the owner. The trust rule
  becomes "the owner only".
- **Security:** comparable: the app's key and the owner's token sit on the same Mac. The app would be narrower, but
  the owner starts that script anyway. One identity, one key and one branch of the trust rule fewer.
- **To check:** whether anything else was meant to act as `bc-app` without the owner at the keyboard (an autonomous
  planner has no step, G3).

### 6. The review zone as a user on the build VM, not a VM of its own (M6.3) (least sure)
- **Planned:** a Lima instance `factory-review` (3–4 GB). R4 says it does not fit beside the build VM on 32 GB and
  leaves the memory to be balanced again at M6.
- **Simpler:** a `review` user on the build VM, without Docker or the docker group, review-app's key readable by it
  alone, its egress by uid (the split by uid exists since #0-313).
- **Security:** weaker. An escape from a task container followed by root on the VM reaches review-app's key, which a
  VM of its own would not give. review-app approves the merges of M12, so this weighs most there.
- **Proposal:** add it as an option to M6's memory decision, not change the plan now.

### 7. The verdict carried by `patch-id` after a rebase, later (G4, M6.4)
- **Planned:** after a rebase with an identical `git patch-id --verbatim`, the verdict carried to the new SHA without
  a model; otherwise a review of `git range-diff`.
- **Why later:** it saves tokens, and has traps of its own (whitespace that changes meaning, the `range-diff` read).
- **Simpler:** a new review after every rebase at first. Turn the carry on when a measure shows the cost of those
  reviews is real.

## Looked at and kept

- **#0-313's content filter in the proxy** (block types, `source.type`, the list of betas, the depth limit). A task's
  code holds its token and can send the proxy any body. Without the filter it could have Anthropic fetch a URL, around
  the egress filter. Review rounds 2 and 3 of `factory` PR #29 (sec-c41e, sec-d3e7) show it is hard to get right, not
  that it is not needed.
- **#0-285's wipe of a slot after each task** (R1). It ends the VM made anew before every run that holds a token.
- **D6 and R3's deferrals** (M7, M10, M11 and the rest). They already cut work that adds little now.

## Next

A `/research` before M5 settles proposals 1 to 5 and records them as an amendment of ADR-0063, with the changes to
`m5.md` and `m8.md`. Proposals 6 and 7 go into `m6.md` as options. Nothing here blocks M2 (#0-313, #0-302).
