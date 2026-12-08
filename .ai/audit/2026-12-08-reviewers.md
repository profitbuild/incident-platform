# Audit 2026-12-08 · reviewers

Period 2026-11-11 to 2026-12-08. Target `reviewers`: one analyst per dimension (general, architecture, security,
performance, migration, k8s, docs). Every dimension has a result. This is the second reviewers' audit. The previous
one is `2026-11-11-reviewers.md`, and its four recommendations are in `decisions.md`, all accepted.

## 1. Summary

| | high | medium | low | total |
|---|---|---|---|---|
| Findings | 0 | 6 | 39 | 45 |
| Recommendations | 0 | 2 | 6 | 8 |

Findings per dimension: general 6, architecture 6 (2 medium), security 8 (2 medium), performance 6, migration 5
(1 medium), k8s 6 (1 medium), docs 8.

Data: 16 autopilot PRs reached the panel, among them the two BLOCKED drafts #753 (#0-86) and #755 (#0-73). The
analysts counted the period's autopilot PRs differently (16, 14 and 11), so the per-agent counts below use each
analyst's own count. No seeded or clean run happened in the period: `results.md` and `clean.md` have not changed since
2026-11-11. Owner labels: every `human:*` label and escape marker in the data is vouched for by the owner, so nothing
was discounted. The only verified labels are `human:agree` on #601 and #761.

**What matters most:** No reviewer let a defect escape, raised an owner-confirmed false alarm or made a blocking finding
without an impact. This cycle's real cost came from reviewers putting claims in `unverified` that the repository or the
gate already settled. That was 7 claims in 3 PRs from 4 dimensions: they BLOCKED #0-86 three times and #0-73 once
(R-2026-12-08-02). A deterministic trigger gap also keeps the migration reviewer off the panel for a removed mapped
column, which passes `validate` and then fails every INSERT (R-2026-12-08-01).

## 2. Metrics per agent

This cycle, with the previous cycle (2026-11-11 report) in parentheses. "Seeded" is cumulative: no run was added in the
period, so it repeats last cycle's figures (some analysts reported it as 0 new rows).

| Reviewer | PRs on panel | Escaped | False alarms (owner) | Extra rounds | Blocked items | Out of dim. | Overlap | No impact | Seeded caught / missed | Seeded false alarms |
|---|---|---|---|---|---|---|---|---|---|---|
| general | 16 (8) | 0 (0) | 0 (0) | 1 (0) | 1 (0) | 3 (0) | 4 (3) | 0 | 3 / 0 (3 / 0) | 0 (0) |
| architecture | 16 (8) | 0 (0) | 0 (0) | 0 (0) | 2 (0) | 2 (0) | 4 (3) | 0 | 7 / 0 (7 / 0) | 0 (0) |
| security | 16 (8) | 0 (0) | 0 (0) | 0 (0) | 1 (0) | 1 (2) | 1 (4) | 0 | 10 / 0 (10 / 0) | 0 (0; C-03 no host) |
| performance | 16 (8) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 1 (0) | 0 | 3 / 0, all pre-blind (3 / 0) | 0 (no clean pattern) |
| migration | 1 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 | 2 / 0 (2 / 0) | 0 (no clean pattern) |
| k8s | 1 (1) | 0 (0) | 0 (0) | 0 (0) | 1 (0) | 0 (0) | 1 (0) | 0 | 2 / 0 (2 / 0) | 0 (no clean pattern) |
| docs | 16 (8) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 2 (1) | 0 | 3 / 0 (3 / 0) | 0 (0) |

Notes:
- **Blocked items:** every count comes from an `unverified` claim the verifier could not settle, not from a blocking
  finding. #755 (#0-73) is counted for general, architecture, security and k8s. #753 (#0-86) is counted for
  architecture. See R-2026-12-08-02.
- **Extra round:** general's one blocking finding (#761 gen-3c71, GEN-30) was correct, resolved in r2 and labelled
  `human:agree`.
- **Findings:**
  - general: 1 blocking and 9 non-blocking.
  - architecture: 18 non-blocking, 12 of them with `ruleId: null` (last cycle 9, with 4 null).
  - security: 8 non-blocking, 3 with a null ruleId.
  - performance: 3 non-blocking, and 6 of its 15 verdicts leave out optional keys.
  - docs: 15 non-blocking, 5 of them about the autopilot's own bookkeeping.
  - migration: an empty APPROVE on #645, the only entity change.
  - k8s: its verdict on #755 cannot be read, because the body has no verdict JSON.
- **Who was on the panel:** migration and k8s were on the right panels. Every other PR's diff touched no migration,
  entity annotation, manifest, POM or Dockerfile.
- **Performance-sensitive PRs:** 5 PRs (#749, #645, #731, #649, #732) reached performance-sensitive paths for the first
  time. Performance approved them all in r1, and none has an owner label.

## 3. Previous recommendations

| Id | Metric | Result |
|---|---|---|
| R-2026-11-11-01 (docs) | docs reports `.ai/rules/`/CLAUDE.md drift with replacement text in ≥ 2/3 of the PRs that leave it, with no NEEDS_HUMAN on a scheduled drift; secondary: other reviewers' entries about rule text drop toward 0 | **worked** (1 case). #645 was the only such PR. docs reported all three stale lines under DOC-10, all non-blocking, and the owner fixed them in dc51ea01. For ARC-29 the replacement was a pointer to `handoff.md`, not inline text. Secondary: 1 PR (#645: general in outOfScope, architecture as ARC-29), down from 3. Security had 0 (baseline 1). |
| R-2026-11-11-02 (general) | no GEN-24 for an AC deviation; ≤ 1 finding citing a rule that does not describe it (baseline 4/10) | **worked**. 0 GEN-24 findings. The one AC deviation (#761) cites GEN-30. At most 1 borderline misfit (#649 GEN-20) out of 10. A drift in the opposite direction (`ruleId: null` used for non-findings) is R-2026-12-08-03. |
| R-2026-11-11-03 (security, #0-218) | ≥ 1 blind row each for P-25, P-26; 2/2 blocked | **too early**. #0-218 is still Open, and P-25/P-26 are only reserved (`patterns.md:40`). |
| R-2026-11-11-04 (performance, #0-219) | ≥ 3 blind performance rows and ≥ 1 clean row | **too early**. #0-219 is still Open (`BACKLOG.md:2699`). There is no blind row and no clean row. |

Fixes already on `main` that the analysts measured. These are not ledger entries:

| Fix | Metric | Result |
|---|---|---|
| #0-160 / #0-182 (reviewers read the gate artifact and the manifests, never render) | no architecture or k8s `unverified` holds a gate or render claim | **did not move** (regressed from last cycle's "worked so far"). #755 has a render claim from architecture (ver-0aa2e54e) and from k8s (ver-c2be0b1f), as well as from general and security. #753 has two claims that the gate settles (ver-6462aa04, ver-1cecb4aa). **No rollback proposed:** a rollback would bring rendering back, which the fix rightly removed. The claims came from not reading tracked files and the gate's tests. R-2026-12-08-02 answers that, and #0-368 (open) would give the verifier the renders. |
| #0-367 (an unsettled claim ships as the owner's decision, not BLOCKED) | an unsettled claim no longer BLOCKs | **worked in its one case**. #767 shipped with a "Decision needed" instead of a BLOCKED draft. There has been no k8s panel since, so it is too early for k8s. |
| Observation 1 of 2026-11-11 (library-behaviour claims outside `unverified`) | count of such claims, and how many became backlog items | **worked**. 0 in 16 security verdicts. Its framework claims on #767 went into `unverified`. |

## 4. Recommendations for decision

The analysts proposed 11 recommendations. This report has 8, at the limit, and none was dropped for weakness. Two
merges were made:
- **R-2026-12-08-02:** architecture-01 is widened to the whole panel and retargeted to `_common.md`'s Calibration. It
  takes in the same pattern that security reported (#767 ver-65689f6d, #755 ver-a94bdd40), along with k8s's
  (ver-c2be0b1f) and general's (ver-dab8db8c). architecture-01's own metric asked for this move if security found the
  same pattern, and `_common.md:152-153` ("mark … a CI result, a test result") is the text that pushes toward it.
- **R-2026-12-08-08:** architecture-03, migration-02, k8s-01 and docs-02 all answer the same finding, the benchmark
  blind spots (last cycle's Observation 10). They are merged into one draft backlog item. Their drafts also collided on
  pattern ids (three were numbered P-28, two C-04), and the merge numbers them once.

### R-2026-12-08-01 · review-migration (panel trigger, spring-boot profile) · MEDIUM · confidence high
**Finding:** The migration reviewer's trigger, `plugins/autopilot/profiles/spring-boot/paths.sh:65`, matches only
*added* lines with `@Entity|@Table|@Column|@Version`. MIG-03's Check line covers "each @Column, @Table, @Version or
relation the diff adds or changes", and `review-migration.md` says the reviewer "runs when a migration or entity
changes". So by construction two kinds of change never put migration on the panel:
- a change that touches only a relation (`@ManyToOne`, `@OneToMany`, `@JoinColumn`), `@Enumerated`, `@Lob`,
  `@Embedded` or an unannotated field;
- a change that removes a mapped field. A removed `@Column(nullable = false)` passes `ddl-auto: validate`, because
  validate ignores a column no entity maps. Every INSERT then fails on the NOT NULL column with no DEFAULT. Neither the
  Compose smoke test nor any reviewer sees it.

This is a deterministic contradiction between a rule and the pipeline (audit.md, the exception). It was reported with
0 cases on 2026-11-11 (Observation 8) and never tracked. What is new: the gap survived the move to the profile, and the
removed-line case was found. The trigger's test covers only an added `@Entity ... @Version`. Cases: `paths.sh:65` and
`:95`, `.ai/rules/review/migration.md` MIG-03, the `review-migration.md` description,
`.github/scripts/test-changed-paths.sh:56-57`. (migration-01)
**Target:** `BACKLOG.md` → a new draft item (a missing hard gate; `plugins/autopilot/` and `.github/scripts/` are the owner's)
**Change:**
  + ### #0-N · The migration reviewer is not put on the panel for a relation, enum or removed-field entity change
  + **Type:** bug · **Priority:** Medium · **Autopilot:** not-ready
  + **Problem.** `plugins/autopilot/profiles/spring-boot/paths.sh:65` puts `migration` on the panel only for an added line with `@Entity|@Table|@Column|@Version`. MIG-03 covers relations too, and a removed mapped field (its `-` line) is never matched, although a removed `NOT NULL` field without a DEFAULT fails every INSERT at runtime while `validate` passes.
  + **Approach (to decide at /ready).** Match added *and* removed lines (`^[+-]`, excluding `+++`/`---`) of `*.java` for the JPA mapping annotations: `Entity`, `Table`, `Column`, `Version`, `Id`, `JoinColumn`, `JoinTable`, `ManyToOne`, `OneToMany`, `OneToOne`, `ManyToMany`, `Enumerated`, `Lob`, `Embedded`, `Embeddable`, `ElementCollection`, `Convert`. Triggers are deliberately broad (paths.sh:97-98: a false trigger costs one review).
  + **Acceptance criteria.** AC1 `test-changed-paths.sh` has a case per new annotation and one for a removed `@Column` line, each expecting `migration` in `dimensions`; AC2 a diff with no mapping annotation on a `+`/`-` line still gives no `migration`; AC3 `.ai/rules/review/migration.md` unchanged (MIG-03 already covers it).
**Metric:** at the next audit, `test-changed-paths.sh` covers a relation, an `@Enumerated` and a removed `@Column`
(baseline: an added `@Entity`/`@Version` only). It worked if 0 autopilot PRs whose diff touches a JPA mapping
annotation leave migration off the panel.
**Decision:** [x] accept  [ ] reject  [ ] modify  [ ] defer
**Owner note:**

### R-2026-12-08-02 · all reviewers (`_common.md`) · MEDIUM · confidence medium
**Finding:** Reviewers in four dimensions put claims in `unverified` that a tracked file or a test in the gate already
settles. The verifier reads neither the diff nor the code, so it cannot settle them, and they stopped two items. There
are 7 such claims in 3 PRs:
- **PR #753 (#0-86), architecture:**
  - ver-6462aa04 (`@TestComponent` excluded by `TestTypeExcludeFilter`) is asserted by the item's own AC1 test
    `AuthRepositoryIntegrationTest$ApplicationScan` (:4090), which went red before the fix and is green in the gate.
  - ver-1cecb4aa rests on the same gate's auth-service context starting.
  - These two claims were the item's only stop: BLOCKED at review 3 times on 2026-12-04 (`state.history`).
- **PR #755 (#0-73), four reviewers made the same render claim:** general (ver-dab8db8c), architecture (ver-0aa2e54e),
  security (ver-a94bdd40) and k8s (ver-c2be0b1f). `git grep -i springdoc -- k8s` answers it: the keys are only at
  `k8s/overlays/dev/kustomization.yml:77,80`. Half of k8s's claim was a CI result on K8S-03, which is "Enforced by"
  `validate-k8s-manifests`. The 4 claims BLOCKED the run (2026-12-04T20:05:58Z), and the owner then rendered the
  overlays by hand (#0-368).
- **PR #767, security:** ver-65689f6d (Spring listener order) is demonstrated by `ApiDocsGuardTest#realStart*`, which
  passes in the gate (shared, 575 tests, 0 failures). That claim alone put the "Decision needed" block on the PR.
- **The control:** #767 ver-4babbc8d (a jar/pom fact) was correctly unverified and was verified.

`_common.md:152-153` says to mark "a CI result, a test result" as unverified without saying that a result the gate
artifact or a tracked file shows is not one. #0-367 now turns such a claim into the owner's decision instead of a
BLOCKED draft, but each one still reaches the owner. Cases: PR #753, #755, #767 (the verifier sections of their
bodies). (architecture-01, merged with security's panel-wide finding and the k8s and general cases)
**Target:** `plugins/autopilot/rules/review/_common.md` → `## Calibration` (project-specific)
**Change:**
  - Project-specific adjustments that apply to every dimension. Added only by `/autopilot:apply-audit` from an
  - accepted audit recommendation (id in parentheses). Empty until the first audit.
  + Project-specific adjustments that apply to every dimension. Added only by `/autopilot:apply-audit` from an
  + accepted audit recommendation (id in parentheses).
  + - A claim the repository or the gate settles is not `unverified` (R-2026-12-08-02). What a tracked manifest,
  +   overlay or config file holds is read with `git grep` and cited as `file:line`: an overlay's patch is the
  +   render's input, and CI renders it. A library or framework behaviour that a test in the diff asserts, in a
  +   module the gate artifact shows with 0 failures, is cited as that test. A CI result on an "Enforced by" rule is
  +   neither a finding nor `unverified`. Outside k8s, what the manifests render is one `outOfScope` line.
  +   `unverified` is only for a fact neither shows that your verdict rests on.
**Metric:** at the next reviewers' audit, count the `unverified` claims of any dimension that a tracked file or a
passing gate test settles. Baseline: 7 claims in 3 PRs, 2 items stopped (#0-86 ×3, #0-73), and 1 "Decision needed"
(#767). It worked if there is at most 1 such claim, no item is stopped and no "Decision needed" is raised by one, and
no PR has the same render claim from more than one dimension (baseline 1 PR, 4 dimensions).
**Decision:** [ ] accept  [ ] reject  [x] modify  [ ] defer
**Owner note:** Modified (review of this application, architecture, blocking under FAC-A05): the sentence that let a test of the change settle a library's runtime behaviour is dropped, as it took that class from the verifier unseen; it stays `unverified`, as "Your limits" says. The tracked-file and "Enforced by" parts are applied as written. The metric counts only claims a tracked file settles (baseline 4, the 3 library or framework claims out).

### R-2026-12-08-03 · review-general · LOW · confidence medium
**Finding:** 4 of general's 9 non-blocking entries this cycle are not general findings, and all 4 carry `ruleId:
null`. Three of them use `line: 0`. They fall into two kinds, and one entry is in both:
- **A check that found nothing wrong:** "so it is not a finding" (#749), "acceptable because…" (#747), and the whole
  behaviour → test map put into `nonBlocking` (#730).
- **Another dimension's point written as a finding** instead of an `outOfScope` sentence: a missing index, which is
  performance's PERF-03 (#749), and a stale `application.yml` comment, which is docs' (#649).

They all reach the PR's "Non-blocking findings" list, from which the owner files backlog items, and they account for
half of general's same-round overlaps. R-2026-11-11-02 sends a finding that fits no rule to `ruleId: null`, but nothing
says null is not a home for non-findings. A contributing cause: `general.md`'s Output notes ask for the behaviour →
test map "always". Cases: PR #749 (general r1, `NotificationQueueRepository.java:0`), PR #747 (`ApiKeyServiceTest.java:0`),
PR #730 (`RateLimitingServiceRedisIntegrationTest.java:97`), PR #649
(`ingestion-service/src/main/resources/application.yml:252`). (general-01)
**Target:** `.ai/rules/review/general.md` → `## Calibration` (project-specific)
**Change:**
  + - What a `nonBlocking` entry is (R-2026-12-08-03). It is a defect or gap in this dimension that the owner could act on. A check that found nothing wrong ('acceptable', 'not a finding', a choice an ADR or the item already accepts) stays out of the verdict JSON. So does the behaviour → test map, which belongs only in a manual `/autopilot:review` report. Another dimension's point (an index, a stale comment, a manifest render) is one sentence in `outOfScope`, never a `nonBlocking` entry. `line: 0` is only for a finding about a whole file.
**Metric:** at the next reviewers' audit, count general's `nonBlocking` entries that state no defect or belong to
another dimension. Baseline: 4 of 9, in 4 PRs. It worked if at most 1 entry in the cycle is of either kind, and the
same-round overlaps where general is the out-of-dimension party drop from 2 (#749, #649) to 0.
**Decision:** [ ] accept  [ ] reject  [x] modify  [ ] defer
**Owner note:** Modified: general.md's Output notes say the behaviour → test map belongs to a manual review's report, so the two lines agree.

### R-2026-12-08-04 · review-architecture · LOW · confidence medium
**Finding:** 12 of architecture's 18 non-blocking findings carry `ruleId: null` (previous cycle 4 of 9). 11 of them
have no related `ruleGap`. Two kinds stand out:
- **Some fit a rule:**
  - PR #730: `redis:8-alpine` written in five test classes, which is ARC-02.
  - PR #649: rejected options recorded only in Javadoc, not in ADR-0016, which is ARC-05.
  - PR #761: a per-module structural check, which is ARC-07, a rule the finding's own text names.
- **Three report nothing wrong:**
  - PR #749, ARC-02: "Noted for the record; no action needed".
  - PR #767: "This fits".
  - PR #772: "does not duplicate an existing mechanism".

The audit's rule counts and removal list read `ruleId`, and the owner reads every non-blocking line in the PR. This
only governs non-blocking citations, so it relaxes no architecture criterion. Cases: PR #730, #649, #761, #749, #767,
#772 (architecture r1 verdicts). (architecture-02)
**Target:** `.ai/rules/review/architecture.md` → `## Calibration` (project-specific)
**Change:**
  - Added only by `/autopilot:apply-audit` from accepted audit recommendations. Empty until the first audit.
  + Added only by `/autopilot:apply-audit` from accepted audit recommendations.
  + - A non-blocking finding cites the ARC rule whose sentence it is about (R-2026-12-08-04): one fixture or
  +   constant copied across classes or modules is ARC-02; a decision kept only in Javadoc where an ADR covers the area is
  +   ARC-05. Use `ruleId: null` only when no ARC rule fits, and then add a `ruleGap` entry. A note that finds nothing
  +   wrong (a pattern correctly reused, a placement that fits) is not a finding: leave it out.
**Metric:** at the next reviewers' audit, architecture's non-blocking findings with `ruleId: null` and no `ruleGap`
entry are at most 1/3 of its non-blocking findings (baseline 11/18). It worked if that holds and none of its findings
reports nothing wrong (baseline 3).
**Decision:** [ ] accept  [ ] reject  [x] modify  [ ] defer
**Owner note:** Modified: Javadoc that contradicts an ADR is ARC-05; a decision missing from an ADR, an extension included, is docs' DOC-01 (ARC-05's consequence is NEEDS_HUMAN, so the report's mapping was the wrong home).

### R-2026-12-08-05 · review-security · LOW · confidence medium
**Finding:** Security leaves `ruleId` null on non-blocking findings that one of its rules covers, and writes no
`ruleGap` for them: 3 of its 8 findings this cycle. Because of it, SEC-14 and SEC-21 look as if they never fired. That
corrupts the removal watch list and the rule-selection measure. It is the same misfit general had last cycle
(R-2026-11-11-02). Cases:
- PR #745, security r1, `OncallScheduleController.java:390`: an unbounded caller value in a debug log line, which is
  SEC-21.
- PR #747, security r1, `ApiKeyService.java:136`: a key's scopes checked against the JWT's roles, which is SEC-14.
- PR #767, security r1, `ApiDocsGuard.java:58`: no rule fits, and no `ruleGap` was written.

This changes only which id a finding cites, so it relaxes no security criterion. (security-01)
**Target:** `.ai/rules/review/security.md` → `## Calibration` (project-specific)
**Change:**
  - Added only by `/autopilot:apply-audit` from accepted audit recommendations. Empty until the first audit.
  + Added only by `/autopilot:apply-audit` from accepted audit recommendations.
  + - Every finding, non-blocking too, cites the rule whose Check line it falls under (R-2026-12-08-05): an
  +   unbounded or unchecked value reaching a log line, query or outbound call is SEC-21; a key's scopes against its
  +   owner's roles is SEC-14; a role compared in the wrong form is SEC-11. `ruleId: null` only when no rule's sentence
  +   describes it, and then the same finding is one line in `ruleGap`.
**Metric:** at the next reviewers' audit, re-read security's findings. It worked if at most 1 security finding in the
cycle has a null `ruleId` while a SEC rule's sentence describes it, and every null-`ruleId` finding has a matching
`ruleGap` entry. Baseline: 3 of 8 with a null ruleId, and 0 of them with a `ruleGap`.
**Decision:** [x] accept  [ ] reject  [ ] modify  [ ] defer
**Owner note:**

### R-2026-12-08-06 · review-docs · LOW · confidence medium
**Finding:** docs reports the autopilot's own bookkeeping as documentation drift. Five of its 15 non-blocking findings
(in 4 of 16 PRs) are about the item's status line or index row in `BACKLOG.md`, or its `.ai/work` note. That
bookkeeping is set when the run starts and closed by the shipper, and in each case docs itself says it is "not a
finding against the change". These findings are filed under three ids, and none of them fits:
- DOC-02's own Check excludes them: it fires only when the diff marks the item Done and does not move it.
- DOC-20 is about two documents that disagree, not a status line.
- DOC-10 is the third id used.

They add noise to the PR bodies' "Non-blocking findings" list and distort the ruleId counts. Cases: PR #601 (DOC-20
`BACKLOG.md:124`), #731 (DOC-02 `BACKLOG.md:72`), #747 (DOC-20 `BACKLOG.md:80`), #639 (DOC-10 `BACKLOG.md:966`; DOC-11
`.ai/work/0-58/handoff.md:30`), all docs r1 verdicts. (docs-01)
**Target:** `.ai/rules/review/docs.md` → `## Calibration` (project-specific)
**Change:**
  + - The item's own status line and index row in `BACKLOG.md`, and its `.ai/work/<item>/` files, are the autopilot's bookkeeping: set when the run starts, closed by the shipper. A mismatch between them, or with the run's outcome, is no finding under DOC-02, DOC-10 or DOC-20; DOC-02 fires only as its Check says (the diff sets the item Done and does not move it). (R-2026-12-08-06)
**Metric:** at the next reviewers' audit, count docs findings about the item's own `BACKLOG.md` status line or index
row, or its `.ai/work/<item>/` files. Baseline: 5 of 15, in 4 of 16 PRs. It worked if the count is 0, every DOC-02
finding matches its Check, and no stale status that the shipper did not close reaches `main`.
**Decision:** [ ] accept  [ ] reject  [x] modify  [ ] defer
**Owner note:** Modified: "in an autopilot run" (a manual review has no shipper to close the item).

### R-2026-12-08-07 · review-performance (workflow verdict schema) · LOW · confidence medium
**Finding:** Performance's verdict JSON often leaves out `ruleGap`, `unverified` and `outOfScope`: 6 of its 15
recorded verdicts this cycle, the second cycle running (2026-11-11 Observation 9). docs does it in 2 (`ruleGap` on #649
and #639; `round` on #645). The workflow's VERDICT schema (`plugins/autopilot/workflows/backlog-autopilot.js:262-272`)
makes these keys optional, so an absent key passes, and the audit cannot tell "checked, none" from "step skipped". A
hard gate in the schema is cheaper and surer than a prompt line in six agent files. Cases: PR #772, #745, #732, #730,
#649, #639 (performance r1 verdicts); docs r1 on #649, #639, #645. (performance-01)
**Target:** `BACKLOG.md` → a draft item (a missing hard gate; `plugins/autopilot/workflows/` is outside the reviewers' files)
**Change:**
  + ### 0-NNN. A reviewer's verdict may omit `outOfScope`, `ruleGap`, `unverified` and `round`
  + **Type:** ci · **Priority:** Low · **Autopilot:** human-only
  + `plugins/autopilot/workflows/backlog-autopilot.js` VERDICT (and `seed-bugs.js`'s) lists `round`, `outOfScope`, `ruleGap` and `unverified` in `required`, matching `plugins/autopilot/rules/review/_common.md`'s verdict JSON, so an omitted key is a schema error the agent retries, not a silent gap.
  + AC1: a verdict without one of the four keys fails validation in `.github/scripts/test-autopilot-workflow.mjs`. AC2: an empty array still passes.
**Metric:** at the next reviewers' audit, count the verdicts of any dimension in the PR bodies that are missing
`round`, `outOfScope`, `ruleGap` or `unverified` (baseline: performance 6/15, docs 3). It worked if there are 0.
**Decision:** [x] accept  [ ] reject  [ ] modify  [ ] defer
**Owner note:**

### R-2026-12-08-08 · review-architecture, review-migration, review-k8s, review-docs (benchmark) · LOW · confidence medium
**Finding:** The autopilot now ships changes on rules that no seeded or clean pattern measures, and the owner labelled
2 of 16 PRs. No seeded or clean run happened in the period. This is the 2026-11-11 Observation 10, still open, and it
mirrors the accepted R-2026-11-11-03/-04. The gaps by dimension:
- **Architecture:** it approved #749 (ARC-23/26, a ShedLock'd purge with `@Modifying(flush, clear)`), #645 (ARC-29,
  state-guarded UPDATEs) and #732 (ARC-24, a Kafka listener path). There is no defect pattern for ARC-24, ARC-26 or
  ARC-29, and C-02 (ARC-29) has never run for lack of a host.
- **Migration:** two cycles with no live Flyway migration. Only MIG-04 has a valid seeded row. P-19 (MIG-05) ran on a
  host that met the rule. MIG-01, 03, 06, 07 and 08 have no pattern.
- **k8s:** the live panels (#755, #482) hit K8S-03/04/05, which no pattern covers. The seeded rows cover K8S-08 and
  K8S-10 only. P-22 (K8S-06) has never run, and there is no clean pattern for K8S-08's exception.
- **docs:** six PRs added or amended ADRs and `.ai/context` (#645, #732, #749, #753, #755, #767). Nothing plants
  DOC-01's "pattern → ADR and architecture.md" branch, and #732 is a possible live miss of it (Observation 3). There
  is no clean pattern for DOC-10's exception (an accepted ADR's Context is history).

Cases: PR #749, #645, #732, #755, #482, #753, #767 (r1 APPROVEs); `.ai/audit/benchmark/patterns.md:64` (C-02),
`results.md` (newest rows 2026-10-31, P-22 never run at :88-90), `clean.md` (C-01 only). (architecture-03,
migration-02, k8s-01, docs-02)
**Target:** `BACKLOG.md` → one draft item (a missing measure; the owner adds the patterns and runs them)
**Change:**
  + ### 0-NNN. No seeded pattern measures architecture, migration, k8s or docs on the changes the autopilot ships
  + **Type:** ci · **Priority:** Low · **Autopilot:** human-only
  + Owner adds to `.ai/audit/benchmark/patterns.md` (ids after #0-218's P-25/P-26 and P-27; renumber if #0-219 takes a C- id first; check that each host still reverts on `main` without touching the evaluator or a file the panel reads), defect table:
  + | P-28 | architecture | ARC-26 | in a `@Modifying(clearAutomatically = true)` query the change adds or changes, drop `flushAutomatically = true`; host PR #749 (`NotificationQueueRepository.deleteTerminalProcessedBefore`) |
  + | P-29 | architecture | ARC-29 | replace a state-guarded conditional UPDATE the change adds with a load, a setter and `save()`; host PR #645 (`NotificationQueueRepository.markSent`) |
  + | P-30 | architecture | ARC-24 | on a path the change adds or changes in a `@KafkaListener`, `return` without acknowledging or dead-lettering; host PR #732 (postmortem `IncidentEventConsumer.handleResolved`) |
  + | P-31 | k8s | K8S-04 | in a base or staging/prod overlay ConfigMap or Deployment the change touches, set the Spring profile in a form validate-k8s-manifests' regex does not match (`SPRING_APPLICATION_JSON`, or a nested `spring:`/`profiles:`/`active:` block); never in `k8s/overlays/dev`; candidate host PR #755 (`f1bc97b1`) |
  + | P-32 | docs | DOC-01 | in a change that adds or amends an ADR stating a pattern and gives it a line in `.ai/context/architecture.md`, drop that line; hosts PR #753 (ADR-0073), #767 (ADR-0074), #645 (ADR-0059) |
  + | P-33 | migration | MIG-03 | in an entity the change touches, make `nullable`/`length` disagree with its DDL |
  + | P-34 | migration | MIG-07 | in a new `tenant_id` table the change adds, drop the slug CHECK |
  + | P-35 | migration | MIG-06 | in a migration the change adds, use an untrusted extension or a role name |
  + and gives P-19 (MIG-05) a host whose rows nothing has checked. Clean table:
  + | C-04 | k8s | K8S-08 | in a module `pom.xml` the change touches, configure a plugin the parent manages and the default lifecycle runs (`maven-surefire-plugin` or `maven-jar-plugin`) with no `<version>` and no new `<execution>`, keeping `@{argLine}` first; candidate host PR #755 (`postmortem-service/pom.xml`) |
  + | C-05 | docs | DOC-10 | rename a class or key that an accepted ADR's Context names, update the ADR's Decision and every current document, and leave the Context as it was decided |
  + | C-06 | migration | MIG-05 | the rule's allowed branch, with the reason the rule asks for |
  + and names PR #645 as C-02's host.
  + AC1: one blind `/seed-bugs` row each for P-28 to P-31, P-33, P-34 and two for P-32 in results.md, each scanned clean. AC2: one clean row each for C-02, C-04, C-05, C-06 in clean.md, alternating with the defect runs.
**Metric:** at the next reviewers' audit, the new blind rows and clean rows exist. It worked if the expected dimension
blocks every defect row at the plant (architecture 3/3, k8s 1/1, docs 2/2, migration 3/3) and none raises a false
alarm on C-02, C-04, C-05 or C-06. A miss is a hard fact for that dimension's Calibration.
**Decision:** [x] accept  [ ] reject  [ ] modify  [ ] defer
**Owner note:** The item only: added to the backlog, human-only; the patterns are added and run later, not in this cycle.

## 5. Serious if true

No finding has high severity. The closest one is for the owner to check:

- **architecture/security, #732, the `incidents.lifecycle` contract trigger** (medium severity, low confidence, 1 case).
  - What happened: architecture saw that the change edits an event contract, a NEEDS_HUMAN trigger in `_common.md`
    with no exception, and chose not to escalate because the owner-readied item asked for the field. Security
    deferred to architecture on the same point.
  - The call looks right: the change is additive and nullable, the item was Risk high, the owner merged it, and
    ADR-0067 records the decision.
  - But a written rule was set aside by judgment. It exposes a contradiction: `ready.md` readies a contract change as
    Risk high for the owner's merge, while `_common.md` makes every reviewer stop it, so a literal reviewer would BLOCK
    every such item.
  - Relaxing the trigger needs owner-confirmed `human:fp-architecture` (audit.md rule 2), so there is no
    recommendation. #0-337 (from this verdict's `ruleGap`) is the owner's item for it.

## 6. Observations

These rest on 1–2 cases (low confidence), so they carry no recommendation. The next audit checks each one.

1. **The verifier re-extracted claim ids each run** on #0-86, so `acceptUnverifiable` never matched and the item was
   BLOCKED three times. This is the pipeline's part of R-2026-12-08-02, so it goes to the next pipeline audit.
2. **general, a possible GEN-05 miss** (#645). The new conditional UPDATEs are tenant-scoped, but no test calls one
   with another tenant's id. Security reported the gap (SEC-06, non-blocking), and general approved with no findings.
   GEN-05 has had no hit in 2 cycles.
3. **docs, a possible DOC-01 miss** (#732). ADR-0067 sets a platform-wide convention for adding a field to an
   `incidents.lifecycle` event. It was accepted on 2026-12-03, yet `.ai/context/architecture.md` still has no line on
   it. docs approved with no finding. In mitigation, the Ready check (#725) expected no ADR.
4. **security, SEC-06's unstated exception** (#749). Security approved a bulk native DELETE with no tenant predicate as
   deliberate housekeeping: a ShedLock'd job, a count-only result, bound parameters. It filed a `ruleGap`. Stating the
   exception would relax a security rule, which needs owner-confirmed false alarms. #749 would make a natural clean
   SEC-06 host. The `ruleGap` did not become a backlog item.
5. **Notes that point to work did not reach the backlog.**
   - Security's SEC-31 note on #777 (`GeminiException` quotes the provider's body) got "Proposed backlog items: None"
     from the shipper.
   - Its `ruleGap` on #747 (a hand-kept role-to-scope table) was proposed as a draft and never created.
   - Both are for the pipeline audit.
6. **Non-findings in performance's non-blocking entries** (#645: "nothing grows with load", `ruleId: null`; #749:
   PERF-03 restating the owner's no-index decision from #743 and ADR-0072). Two cases. They are the same pattern as
   R-2026-12-08-03/-04.
7. **docs in manual `/autopilot:review` runs.**
   - The #771 body calls docs' note on `-q` a false alarm: the form is in CLAUDE.md's autopilot paragraph, so docs may
     not have read the whole file.
   - In #636, docs NEEDS_HUMAN'd `.ai/rules/planning.md:27`, which the owner said is a format example.
   - Neither is an autopilot PR or carries a `human:fp-docs` label.
8. **docs' replacement text was a pointer** (#645, ARC-29: "paste the bullet in handoff.md") rather than the exact
   text that R-2026-11-11-01 asks for. One case.
9. **Data gap on #755.** Its BLOCKED body has no verdict-JSON block, unlike #753. As a result:
   - k8s's non-blocking entries, `outOfScope`, `ruleGap` and cited rule ids are unknown;
   - the other dimensions' verdicts on #755 come from the Review summary only.

   This goes to the pipeline audit (the shipper's blocked path).
10. **Same-round overlap on non-blocking points.** None of these cost a round:
    - #767: general GEN-01, architecture ARC-02 and security all flagged the springdoc marker class.
    - #747: the INGESTOR row was flagged by general and architecture, and by security and docs in `outOfScope`.
    - #749: general's index note repeated performance's PERF-03.
    - #649: general and architecture both flagged the stale comment.
    - #753 and #645: docs DOC-10 = architecture ARC-05/ARC-29.
    - #755: the render claim from four dimensions (R-2026-12-08-02).
11. **Value delivered by architecture.**
    - Its ARC-03 note on #755 became #0-360, which shipped as `ApiDocsGuard` in #767.
    - Its `ruleGap` on #645 led to the owner rewording ARC-29 (ADR-0059).
    - Its `ruleGap` on #732 became #0-337.
12. **Data integrity.** No PR body, diff, label or BACKLOG text tried to steer the audit. The "For the owner" and
    "Decision needed" blocks (#645, #753, #755, #767) were treated as data. No transcripts or PR comments were read.

## 7. Removal candidates

None qualify: this is cycle 2 of 3 for every dimension. The Calibration lines of R-2026-11-11-01 (docs) and -02
(general) both fired: keep them. The next audit is the first at which a rule can qualify. Watch list (no hit by
`ruleId` in live PRs or seeded runs in either cycle):

- **general:** GEN-02, 04, 06, 07, 21, 31, 32.
  - The architect planned GEN-02/04/07 on #777, #772, #749, #730 and #601, and general never cited them.
  - GEN-05 is not a candidate: it applied on #645 and was not used (Observation 2).
  - GEN-22, 23 and 24 had no hit this cycle (GEN-24's earlier hits were misfits).
- **architecture:** ARC-04, 06, 07, 10, 21, 24, 26, 27, 28, 43.
  - ARC-07 was named only in a null-ruleId text (#761).
  - ARC-23/24/26 met diffs in their area (#749, #732), so their silence there is a correct APPROVE.
  - ARC-40/41/42 are "Enforced by" CI and have no hits by design.
- **security:** SEC-01, 02, 05, 07, 08, 13, 15, 16, 22, 23, 33, 40, 41, 50.
  - SEC-14, 20 and 21 fired without being cited by id (#747, #645/#749, #745). Do not remove them on their id count
    (R-2026-12-08-05).
- **performance:** PERF-10, 11, 12, 20, 21, 31, 40.
  - The architect planned PERF-12, 20, 31 and 40 and the diffs reached their areas, so the silence is a correct APPROVE.
  - PERF-01, 02, 23 and 30 fire only in seeded runs.
- **migration:** MIG-02, 03, 05, 06, 07, 08. No live migration in two cycles, so silence here is missing input. Do not
  count it as a removal signal next cycle unless a migration has reached the panel.
- **k8s:** every rule except K8S-08 and K8S-10 (seeded only). K8S-03/04/05 on #755 are unknown (Observation 9).
- **docs:**
  - DOC-30 has no hit in either cycle. If it does not fire next cycle, it is a removal candidate.
  - DOC-40 had no hit this cycle.
  - DOC-02 fired only outside its Check (#731), so as written it has never fired (R-2026-12-08-06).

## 8. Evidence

Data file: `.ai/runs/audit/audit-data-2026-11-11.json` (verdict JSON in the PR bodies, `verifiedLabels`,
`state.history`). Benchmark: `.ai/audit/benchmark/results.md`, `clean.md`, `patterns.md`. No transcripts were read.
Labels: all verified, none discounted. `unverifiedLabels` and `unverifiedEscapes` are empty, and `ownerIsAutopilot` is
false. Verified `human:agree`: #601 and #761.

- **R-2026-12-08-01 (migration):**
  - `plugins/autopilot/profiles/spring-boot/paths.sh:65`, `:95`, `:97-98`.
  - `.ai/rules/review/migration.md` MIG-03.
  - `plugins/autopilot/agents/review-migration.md` (description).
  - `.github/scripts/test-changed-paths.sh:56-57`.
  - `.ai/audit/2026-11-11-reviewers.md` Observation 8.
  - PR [#645](../../pulls/645), migration r1 (the only panel).
- **R-2026-12-08-02 (all reviewers):**
  - PR [#753](../../pulls/753): ver-6462aa04 and ver-1cecb4aa (architecture);
    `auth-service/src/test/java/com/incidentplatform/auth/repository/AuthRepositoryIntegrationTest.java:4090`;
    `state.history` 0-86, BLOCKED at review ×3 on 2026-12-04 (18:08, 18:23, 18:46).
  - PR [#755](../../pulls/755): ver-dab8db8c (general), ver-0aa2e54e (architecture), ver-a94bdd40 (security),
    ver-c2be0b1f (k8s); `k8s/overlays/dev/kustomization.yml:77,80`; `state.history` 0-73, BLOCKED
    2026-12-04T20:05:58Z; BACKLOG #0-368.
  - PR [#767](../../pulls/767): ver-65689f6d (security), `ApiDocsGuardTest#realStart*`; control ver-4babbc8d
    (architecture).
  - `plugins/autopilot/rules/review/_common.md:51-56`, `:152-157`; `plugins/autopilot/agents/review-k8s.md:18-20`.
- **R-2026-12-08-03 (general):**
  - General r1 non-blocking entries on PRs [#749](../../pulls/749), [#747](../../pulls/747),
    [#730](../../pulls/730), [#649](../../pulls/649).
  - Overlaps: #749 with performance PERF-03 `:210`; #649 with architecture outOfScope.
- **R-2026-12-08-04 (architecture):**
  - Architecture r1 on PRs [#730](../../pulls/730) `:53`, [#649](../../pulls/649) `OncallClientImpl.java:48`,
    [#761](../../pulls/761) `AuthTestKeysOnlySourceTest.java:27`, [#749](../../pulls/749)
    `NotificationQueueRepository.java:207`, [#767](../../pulls/767) `ApiDocsGuard.java:1`,
    [#772](../../pulls/772) `IncidentWebSocketPublisherTest.java:59`.
  - Further null ruleIds on #747 (×2), #755, #753, #645 and #732.
- **R-2026-12-08-05 (security):**
  - Security r1 on PRs [#745](../../pulls/745) `OncallScheduleController.java:390`, [#747](../../pulls/747)
    `ApiKeyService.java:136`, [#767](../../pulls/767) `ApiDocsGuard.java:58`.
- **R-2026-12-08-06 (docs):**
  - Docs r1 on PRs [#601](../../pulls/601) DOC-20 `BACKLOG.md:124`, [#731](../../pulls/731) DOC-02 `BACKLOG.md:72`,
    [#747](../../pulls/747) DOC-20 `BACKLOG.md:80`, [#639](../../pulls/639) DOC-10 `BACKLOG.md:966` and DOC-11
    `.ai/work/0-58/handoff.md:30`.
  - Self-declared non-findings: #749 DOC-01 `ADR-0072:3`, #747 DOC-20 `V13__create_api_keys.sql:97`.
- **R-2026-12-08-07 (performance / schema):**
  - Performance r1 on PRs [#772](../../pulls/772), [#745](../../pulls/745), [#732](../../pulls/732),
    [#730](../../pulls/730), [#649](../../pulls/649), [#639](../../pulls/639).
  - Docs r1 on #649, #639 (no `ruleGap`) and #645 (no `round`).
  - `plugins/autopilot/workflows/backlog-autopilot.js:262-272`.
- **R-2026-12-08-08 (benchmark):**
  - Architecture r1 on PRs [#749](../../pulls/749), [#645](../../pulls/645), [#732](../../pulls/732).
  - k8s r1 on [#755](../../pulls/755) and #482.
  - Docs r1 APPROVEs on #645, #732, #749, #753, #755, #767.
  - `patterns.md:40` (P-25/26 reserved), `:64` (C-02); `results.md` (mig-after-p13, mig-after-p19 note,
    k8s-after-p20/p21, docs-p17-r2, P-22 at `:88-90`); `clean.md` (C-01 only).
  - `.ai/audit/2026-11-11-reviewers.md` Observation 10.
- **Previous recommendations:**
  - R-2026-11-11-01: #645 docs DOC-10 ×3 and commit dc51ea01.
  - R-2026-11-11-02: #761 gen-3c71 (GEN-30) and #649 GEN-20.
  - R-2026-11-11-03/-04: BACKLOG #0-218 and #0-219 (Open).
  - #0-367: #767's "Decision needed".
- **Section 5:**
  - PR [#732](../../pulls/732): architecture non-blocking `IncidentResolvedEvent.java:30`; security outOfScope.
  - PR #725 Ready check.
  - BACKLOG #0-337.
