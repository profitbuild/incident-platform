# Execution queue — 2026-12-20

<!-- queue:start -->
| # | Group | Item | Why here |
|---|---|---|---|
| 1 | 4a | #0-402 | one queue for the owner's sessions and the autopilot; closed by this pull request |
| 2 | 4a | #0-403 | `autopilot-backlog`: a command that shows the queue and what can start; after 4 (#0-335) |
| 3 | 4b | #0-413 | the factory's CI in parallel: every later factory pull request waits less for its review |
| 4 | 6 | #0-415 | an unverifiable claim is first settled by a test, then shipped; after 3 |
| 5 | 6a | #0-422 | the view shows what other sessions work on: before any other row is taken by it |
| 6 | 6a | #0-420 | the same script and the same pin |
| 7 | 6b | #0-425 | the owner's calibration is read in every review: every later review rests on it |
| 8 | 6b | #0-426 | with #0-425: small, the same factory pull request and pin |
| 9 | 7 | #0-226 | the scope the audit reads is recorded right; after 3 |
| 10 | 7 | #0-228 | the scope the audit reads is recorded right; after 3 |
| 11 | 8 | #0-396 | the secret scan of a commit cannot be skipped; after 1 |
| 12 | 8 | #0-363 | with #0-396 |
| 13 | 9 | #0-397 | its `ship`: `/autopilot:ship` in place of `/myship`; after 8 |
| 14 | 10 | #0-236 | the run's state out of the tree the agents' commands act on; after 1 |
| 15 | 10 | #0-353 | with #0-236 |
| 16 | 11 | #0-330 | a token for one repository; AC2's run and AC5 left |
| 17 | 11a | #0-116 | the autopilot in a VM of its own: right after 11 (the owner, 2026-12-15); until it, the autopilot runs only under the owner's watch, and package 30 writes the container it changes |
| 18 | 12 | #0-167 | git's writing options refused; after 9 |
| 19 | 12 | #0-211 | one list of secrets for Read, Bash, Grep and Glob; after 9 |
| 20 | 12 | #0-225 | with #0-211 |
| 21 | 12a | #0-423 | the one known way past the commit scan after #0-396; its guard is no file of group 12, only `test-hooks.sh` is shared, so it may run beside it |
| 22 | 12c | #0-436 | a secret in a commit message or in a pull request's title and body passes every scan, and the repository is public: a security gap the plan keeps (the owner, 2027-01-01) |
| 23 | 13 | #0-398 | no session runs on older or changed guards; after 1 |
| 24 | 13 | #0-359 | with #0-398 |
| 25 | 13a | #0-428 | `resume-item.sh` and its neighbours, the files package 13 changed |
| 26 | 14 | #0-358 | never a whole host; after 1 |
| 27 | 15 | #0-336 | the ntfy topic stays out of the logs |
| 28 | 16 | #0-366 | `/autopilot:review` of someone else's branch misses no file that steers the session |
| 29 | 17 | #0-204 | tokens, model and time per agent call; after 3, 8, 10 |
| 30 | 17 | #0-212 | closes with #0-204, whose trace answers it; the run and agent trailers are not built, on purpose (ADR-0077) |
| 31 | 17a | #0-429 | changes `rules/audit.md` after #0-204's part 2 (factory#75); the sooner it runs, the less work goes sideways |
| 32 | 17b | #0-439 | the review rounds of a factory change without a push and a CI run each: every later factory row goes faster (the owner, 2027-01-01) |
| 33 | 18 | #0-171 | failed measurements and refusals leave a record; after 10 |
| 34 | 18 | #0-190 | a failed seed run no longer leaves the tree on its branch; after 10 |
| 35 | 18 | #0-221 | recommendation ids are unique, across the reports of one day (#0-429's too); after 10 |
| 36 | 18 | #0-234 | after 10 |
| 37 | 19 | #0-178 | a defect the panel missed becomes a seeded pattern; after 18 |
| 38 | 20 | #0-218 | catches and false alarms of the dimensions not measured yet; after 18, 19 |
| 39 | 20 | #0-219 | after 18, 19 |
| 40 | 20 | #0-386 | after 18, 19 |
| 41 | 21 | #0-383 | the owner confirms the architecture before a run; after 4 |
| 42 | 21 | #0-257 | an old handoff is not a fact |
| 43 | 22 | #0-374 | the panel's rules for new checks and moved rules |
| 44 | 22 | #0-373 | first what `/autopilot:challenge` already covers |
| 45 | 22 | #0-427 | rules of `factory.md`, the file #0-373 changes: after it |
| 46 | 23 | #0-376 | a reviewer tries to get past the change; after 3, 20, 22 |
| 47 | 23 | #0-424 | `/autopilot:challenge` on a factory pull request: the same task as the challenger reviewer's |
| 48 | 24 | #0-263 | a fix's test must fail on the old code; after 1 |
| 49 | 25 | #0-260 | a dispute needs evidence; after 17, 20 |
| 50 | 26 | #0-259 | defects only a reviewer of another model catches; after 17, 20 |
| 51 | 27 | #0-365 | host and container on one Claude Code version |
| 52 | 27 | #0-312 | Anthropic's Claude Code signing key is watched (#0-322, a signal of a newer version and a bump in one command, waits for the paused #0-313: not queued) |
| 53 | 28 | #0-394 | a product's place for the core rules' calibration |
| 54 | 29 | #0-357 | one way to load a profile; after 1 |
| 55 | 29b | #0-405 | the fixture's token: #0-395 (AC6) and #0-388 need a run on the fixture |
| 56 | 30 | #0-395 | `autopilot-init`: a product starts with one command; after 1, 8-11, 15, 17, 27, 28 |
| 57 | 30 | #0-364 | with #0-395 |
| 58 | 30 | #0-217 | with #0-395 |
| 59 | 31 | #0-258 | a dry run shows a fault of the environment; after 3, 10 |
| 60 | 32 | #0-388 | the autopilot against a plain session; after 17, 30 |
| 61 | 33 | #0-333 | the `react` profile; after 23, 29, 30 |
| 62 | 34 | #0-387 | the Gradle profile, only if the new product builds with Gradle; after 29, 30 |
| 63 | 35 | #0-368 | the k8s manifests rendered by the gate, only if it deploys to Kubernetes; after 10, 14 |
| 64 | | #0-379 | product: the rest of #0-378; not ready, the queue's rows of 2026-12-07 follow the factory's plan |
| 65 | | #0-36 | product: entity `@Index` names against the schema (notification-service) |
| 66 | | #0-6 | product: incident-service's two `TODO`s |
| 67 | | #0-17 | product: one rule and its promtool test in `docker/` |
| 68 | | #0-4 | product: escalation-service with a migration |
| 69 | | #0-105 | product: notification-service, an option still to pick |
<!-- queue:end -->

One queue for the owner's sessions and the autopilot (backlog #0-402, ADR-0070 amended 2026-12-20).
- **Rows 1–63, the groups 4a to 35:** the factory's plan "Before a new product", moved here from
  `.ai/context/migration/plugin.md`, which keeps its reasons. Every one of these rows is `human-only`: the owner's work,
  which the autopilot passes over. Each package of the plan is a `Group`, kept whole until its last row is done. #0-413
  is package 4b. An "After" of the plan is the order of the rows, named in "Why here", and no `**Depends on:**`: only a
  real dependency is written as one (#0-212's on #0-204, so #0-212 moved from package 8 to 17).
- **Rows 64–69:** the product's rows of the queue of 2026-12-07, after the factory's groups. The autopilot takes them;
  their texts below are from that day (#0-36 has since been readied, PR #822). Every one without an `**Autopilot:**`
  line warns, and the autopilot stops at it until `/autopilot:ready`.

## Items

### Rows 1–63: the factory's plan
Importance and complexity per package, as the plan gave them (`~` an estimate); the reasons for the order are in
`.ai/context/migration/plugin.md` "Before a new product"; those of 6a, 6b, 12a, 12c, 13a,
17a, 17b, #0-424 and #0-427, added after that plan, are in "Why here", as are those of 11a and 29b, added 2026-12-31 (the
owner, from the trial of #0-429); 12c was added 2027-01-01 (the owner), when the plan's scope was frozen, and 17b
the same day by the owner's decision.
- 4a #0-402, #0-403: important, medium. 4b #0-413: important, low.
- 6 #0-415: important, medium. 6a #0-422, #0-420: important, low. 6b #0-425: important, low; #0-426: useful, low (6a and
  6b added 2026-12-31, the owner). 7 #0-226, #0-228: important, low.
- 8 #0-396, #0-363: critical, high. 9 #0-397's `ship`: important, medium. 10 #0-236, #0-353: critical, high.
- 11 #0-330: critical, medium. 11a #0-116: critical, high. 12 #0-167, #0-211, #0-225: important, medium.
  12a #0-423: important, low (12a, #0-424 and #0-427 added 2026-12-31, the owner). 12c #0-436: important, low (added
  2027-01-01, the owner). 13a #0-428 and 17a #0-429 were added 2026-12-31 (the owner).
- 13 #0-398, #0-359: important, medium. 13a #0-428: useful, low. 14 #0-358: important, low (#0-355 deferred,
  2026-12-29). 15 #0-336: useful, low.
  16 #0-366: useful, low.
- 17 #0-204, #0-212: critical, medium. 17a #0-429: important, medium. 17b #0-439: important, medium.
  18 #0-171, #0-190, #0-221, #0-234: important, low. 19 #0-178: important,
  medium. 20 #0-218, #0-219, #0-386: important, ~medium.
- 21 #0-383, #0-257: critical, ~medium. 22 #0-374, #0-373: important, medium; #0-427: useful, low.
  23 #0-376: important, medium; #0-424: useful, low.
  24 #0-263: important, medium. 25 #0-260: useful, low. 26 #0-259: useful, medium.
- 27 #0-365, #0-312: important, medium.
- 28 #0-394: important, medium. 29 #0-357: useful, low. 29b #0-405: important,
  low. 30 #0-395, #0-364, #0-217: critical, high. 31 #0-258:
  important, medium. 32 #0-388: useful, medium. 33 #0-333: critical, high. 34 #0-387: important, ~high, only for a
  Gradle product. 35 #0-368: useful, medium, only for a product on Kubernetes.


### 64. #0-379 — The rest of #0-378: incident-service's WebSocket controller, notification-service's `SlackMessageTs.Key` and a stale comment
Three unrelated leftovers of the coverage list of #0-246. Proposed for `/ready`: narrow it to notification-service's
`SlackMessageTs.Key` (`notification/domain/SlackMessageTs.java:62-93`: `equals`/`hashCode` of the embedded id, 0/8
branches), a unit test only, no production code, as #0-246 and #0-378 were narrowed; the WebSocket controller and the
`SlackWorkspace` comment go to a new item (the controller is Complexity medium and near a security control, the item
says so itself; the comment is to be fixed "when `SlackWorkspace` is next changed").
· Touches (proposed for `/ready`, not written: the item has no `**Autopilot:**` line): notification-service
(com.incidentplatform.notification.domain; src/test only). API: none. Migration: none.
· Risk low / Complexity low (expected).
· First: the smallest item open, one class, tests only, the same shape as the two plugin live tests that passed (#0-246,
#0-378), so a failure points at the plugin, not the item.

### 65. #0-36 — Nothing checks entity `@Index` annotations against the real schema
A Testcontainers test reading `pg_indexes` after the migrations and asserting every `@Index` name of the entities
exists. Proposed for `/ready`: notification-service only (`NotificationLog`, the entity that drifted twice, and
`NotificationQueueEntry`; their three names are created in V2, V3 and V5), added to or next to the existing Postgres
integration tests (`notification/repository/*IntegrationTest`), no helper in `shared` (the item's Approach allows it; the
owner's focus excludes `shared`). The other five services, one item each, later.
· Touches (proposed): notification-service (com.incidentplatform.notification.repository; src/test only; reads
com.incidentplatform.notification.domain). API: none. Migration: none.
· Risk low / Complexity low (Docker needed for Testcontainers, as #0-229's run had it).
· Second: same module as #0-379, small, a guard (an index renamed or dropped by a later migration then fails the build).

### 66. #0-6 — Untracked `TODO`s need a backlog reference
Checked against the code: of the item's list, auth-service's and ingestion-service's `TODO`s now cite an item
(#0-31, #0-48, #0-95). Left: escalation-service's `EscalationScheduler.java:353` (#0-4 replaces it), incident-service's
`IncidentKafkaConsumer.java:73` (per-severity topics) and `IncidentCommandService.java:552` (domain events), and
`shared`'s `TenantKafkaRecordInterceptor.java:69` (OpenTelemetry, #0-94 step 3). Proposed for `/ready`: incident-service's
two only — each gets a new item and `TODO (backlog #0-N)`, or is deleted (the owner's call at `/ready`) — with a source
test in incident-service that fails on a `TODO` without `backlog #` (the pattern of #0-361's `AuthTestKeysOnlySourceTest`;
a CI grep would be `.github/`, protected).
· Touches (proposed): incident-service (com.incidentplatform.incident.kafka, com.incidentplatform.incident.service;
src/test), root (BACKLOG.md, if new items). API: none. Migration: none.
· Risk low / Complexity low.
· Third: one module, comments and one test; a different module than #0-379 and #0-36, so the live tests cover a second service.

### 67. #0-17 — Alert on `service_client_fallback_total{reason="auth"}`
A `scope: platform` rule in `docker/prometheus.rules.yml` on `service_client_fallback_total{reason="auth"}` (a 401/403
from a peer is a misconfiguration, not an outage) and its case in `docker/prometheus.rules.test.yml`, checked by CI's
existing `promtool test rules` step (Validate Monitoring Config). Not in it: the `operation` tag (a `shared` change), and
no `amtool` route case (ci.yml, protected; the route follows from the labels, as `SlackCircuitOpen`'s, which has none).
· Touches (proposed): docker (prometheus.rules.yml, prometheus.rules.test.yml). API: none. Migration: none.
· Risk low / Complexity low.
· Fourth: Medium priority, and small, but outside a Maven module: the profile's test gate runs no promtool, so the
evidence is CI's. A live test of that path on purpose, after three on the Maven path; if the owner wants step 5's
tests on modules only, drop this row or move it after #0-105.

### 68. #0-4 — Escalation event is published at-most-once
`EscalationScheduler` marks the task `ESCALATED` and only then sends `IncidentEscalatedEvent`; a crash in between loses
the escalation's notification (`TODO` at `EscalationScheduler.java:353`). An outbox for the event, as
incident-service's `IncidentEventOutbox` (ADR-0014 names #0-4).
· Touches (proposed): escalation-service (scheduler, domain, repository, a new migration `V10`, after `V9__create_escalation_paused_tenants.sql`;
src/test), possibly shared (if an outbox relay is reused from there), root (.ai/context/architecture.md, its outbox list).
API: none (the event's payload is unchanged). Migration: V10 in escalation-service, additive.
· Risk low or high for `/ready` (an additive table; the topic and payload stay) / Complexity medium to high.
· Fifth: the first of the larger items, Medium priority, the failure the platform exists to prevent. It also removes
escalation-service's `TODO` of #0-6.

### 69. #0-105 — The email channel's worst-case send is not checked against the scheduler lock
`EmailNotificationChannel` declares no `worstCaseSendTime()` (only Slack does, `SlackNotificationChannel.java:67`), so
`NotificationScheduler`'s start-up check (`:144`) leaves SMTP to the fixed 30 s margin. Either derive it from the
`spring.mail` timeouts or bound the send with a hard deadline: `/ready` picks the option.
· Touches (proposed): notification-service (com.incidentplatform.notification.channel,
com.incidentplatform.notification.scheduler; src/test). API: none. Migration: none.
· Risk low / Complexity medium (a start-up refusal can change with the configured timeouts: check compose and k8s values).
· Sixth: Low priority, after #0-4 (Medium); notification-service again, after #0-379 and #0-36 left it reviewed.

## Not queued
- #0-430, #0-432, #0-408, #0-421, #0-404, #0-433, and #0-431 but its commit-message scan (now #0-436): after the
  product (the owner, 2027-01-01). The plan's scope is frozen: an item enters it only if it is a security gap
  something really passes through, or blocks an item of the plan (CLAUDE.md "Working style").
- #0-2, #0-62, #0-68, #0-70, #0-134, #0-135, #0-151: no `**Autopilot:**` line, and their work is in `.github/`, a
  protected path: human-only or an owner-first split.
- #0-5: no `**Autopilot:**` line; `shared/pom.xml` and every service POM with Testcontainers, beyond `ready.md` point 4:
  split first.
- #0-15: deferred to #0-35 (design).
- #0-22: no `**Autopilot:**` line; a plain-message path for Slack and SMS operator alerts, close to a decision (which
  channel, which address), Complexity medium; not a live-test item.
- #0-33: waits for a third cache (its trigger).
- #0-38: integration key format: authentication (`ready.md` point 3), Risk high.
- #0-44: a trigger item ("when a high-throughput integration appears"), and in the API-key authentication path.
- #0-45: a load test first.
- #0-71: k8s and Renovate config; the Renovate part is the owner's, and it is several images in two areas.
- #0-72: a security control of the dev compose (README "Infrastructure Hardening" names it), and no existing check
  could hold its criterion (a new one would be `.github/`): owner-first split.
- #0-74: repository settings, the owner's.
- #0-99: a security control (a new limiter on public auth endpoints), Risk high.
- #0-102: a measurement first.
- #0-324: its option (A)/(B)/(C) still to decide (its AC1), and a security control.
- #0-325: a new Maven plugin in the root POM, Risk high.
- #0-108: not-ready (human-only: `architecture-tests/`, `.ai/rules/`).
- #0-110: not-ready, a new Maven Enforcer plugin.
- #0-111, #0-112: not-ready; each needs a new `.github/` step.
- #0-159: not-ready; `**Risk:** medium` is not a value of the convention, and its approach is still to analyse.
- #0-193: not-ready; a security chain change, and A or B still to decide.
- #0-208: not-ready; five services plus `shared`, approach to decide.
- #0-3, #0-13, #0-20, #0-24, #0-31, #0-32, #0-35, #0-37, #0-40, #0-41, #0-43, #0-48, #0-55, #0-56, #0-64, #0-65,
  #0-66, #0-67, #0-75, #0-77, #0-79, #0-85, #0-87, #0-94, #0-95, #0-97, #0-98, #0-101, #0-106, #0-107, #0-139,
  #0-140, #0-143: type `design`.
- #0-322: waits for the paused #0-313 (package 27 of the factory's plan): queued once its narrowing drops that
  dependency.
- Every other open `human-only` item: the owner's, not planned yet; what the factory's plan leaves out on purpose is in
  `.ai/context/migration/plugin.md` "Before a new product".

## Changes to BACKLOG.md in this proposal
- #0-190 (was `not-ready`), #0-218, #0-219 and #0-386 (no `**Autopilot:**` line): `human-only`, so that every row of the
  factory's plan is the owner's.
- #0-413 added (package 4b).
- #0-414 added (a follow-up of #0-402 from its review: the rows passed over named as one entry); not queued yet.
- #0-402 closed; its AC4 moved to #0-403.
- No `**Depends on:**` added: the plan's "After" links are the order of the rows.
