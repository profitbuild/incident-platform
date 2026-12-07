# Execution queue — 2026-12-07

<!-- queue:start -->
| # | Item | Why here |
|---|---|---|
| 1 | #0-379 | not ready (no `**Autopilot:**` line): the queue stops here until `/ready`, narrowed to notification-service's `SlackMessageTs.Key` tests; small, one module, tests only |
| 2 | #0-36 | not ready: `/ready` first, narrowed to notification-service; tests only, same module as row 1 |
| 3 | #0-6 | not ready: `/ready` first, narrowed to incident-service's two `TODO`s; comments and a source test, one module |
| 4 | #0-17 | not ready: `/ready` first; Medium; one rule and its promtool test in `docker/`, the first item outside a Maven module |
| 5 | #0-4 | not ready: `/ready` first; Medium, the larger work after the live-test items; escalation-service with a migration |
| 6 | #0-105 | not ready: `/ready` first; Low; notification-service, Complexity medium, an option still to pick |
<!-- queue:end -->

Every row is an item with no `**Autopilot:**` line (no open item is `ready` today), so `check-queue.sh` warns on each,
and the autopilot does nothing until the owner runs `/autopilot:ready #0-379` and merges it. Rows 1–4 are the
small items the owner asked for (live tests of the plugin, migration step 5): one module or area each, no `shared`, no
security control, Risk low and Complexity low expected. Rows 5–6 are the larger ones after them.

## Items

### 1. #0-379 — The rest of #0-378: incident-service's WebSocket controller, notification-service's `SlackMessageTs.Key` and a stale comment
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

### 2. #0-36 — Nothing checks entity `@Index` annotations against the real schema
A Testcontainers test reading `pg_indexes` after the migrations and asserting every `@Index` name of the entities
exists. Proposed for `/ready`: notification-service only (`NotificationLog`, the entity that drifted twice, and
`NotificationQueueEntry`; their three names are created in V2, V3 and V5), added to or next to the existing Postgres
integration tests (`notification/repository/*IntegrationTest`), no helper in `shared` (the item's Approach allows it; the
owner's focus excludes `shared`). The other five services, one item each, later.
· Touches (proposed): notification-service (com.incidentplatform.notification.repository; src/test only; reads
com.incidentplatform.notification.domain). API: none. Migration: none.
· Risk low / Complexity low (Docker needed for Testcontainers, as #0-229's run had it).
· Second: same module as row 1, small, a guard (an index renamed or dropped by a later migration then fails the build).

### 3. #0-6 — Untracked `TODO`s need a backlog reference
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
· Third: one module, comments and one test; a different module than rows 1–2, so the live tests cover a second service.

### 4. #0-17 — Alert on `service_client_fallback_total{reason="auth"}`
A `scope: platform` rule in `docker/prometheus.rules.yml` on `service_client_fallback_total{reason="auth"}` (a 401/403
from a peer is a misconfiguration, not an outage) and its case in `docker/prometheus.rules.test.yml`, checked by CI's
existing `promtool test rules` step (Validate Monitoring Config). Not in it: the `operation` tag (a `shared` change), and
no `amtool` route case (ci.yml, protected; the route follows from the labels, as `SlackCircuitOpen`'s, which has none).
· Touches (proposed): docker (prometheus.rules.yml, prometheus.rules.test.yml). API: none. Migration: none.
· Risk low / Complexity low.
· Fourth: Medium priority, and small, but outside a Maven module: the profile's test gate runs no promtool, so the
evidence is CI's. A live test of that path on purpose, after three on the Maven path; if the owner wants step 5's
tests on modules only, drop this row or move it after row 6.

### 5. #0-4 — Escalation event is published at-most-once
`EscalationScheduler` marks the task `ESCALATED` and only then sends `IncidentEscalatedEvent`; a crash in between loses
the escalation's notification (`TODO` at `EscalationScheduler.java:353`). An outbox for the event, as
incident-service's `IncidentEventOutbox` (ADR-0014 names #0-4).
· Touches (proposed): escalation-service (scheduler, domain, repository, a new migration `V10`, after `V9__create_escalation_paused_tenants.sql`;
src/test), possibly shared (if an outbox relay is reused from there), root (.ai/context/architecture.md, its outbox list).
API: none (the event's payload is unchanged). Migration: V10 in escalation-service, additive.
· Risk low or high for `/ready` (an additive table; the topic and payload stay) / Complexity medium to high.
· Fifth: the first of the larger items, Medium priority, the failure the platform exists to prevent. It also removes
escalation-service's `TODO` of #0-6.

### 6. #0-105 — The email channel's worst-case send is not checked against the scheduler lock
`EmailNotificationChannel` declares no `worstCaseSendTime()` (only Slack does, `SlackNotificationChannel.java:67`), so
`NotificationScheduler`'s start-up check (`:144`) leaves SMTP to the fixed 30 s margin. Either derive it from the
`spring.mail` timeouts or bound the send with a hard deadline: `/ready` picks the option.
· Touches (proposed): notification-service (com.incidentplatform.notification.channel,
com.incidentplatform.notification.scheduler; src/test). API: none. Migration: none.
· Risk low / Complexity medium (a start-up refusal can change with the configured timeouts: check compose and k8s values).
· Sixth: Low priority, after #0-4 (Medium); notification-service again, after rows 1–2 left it reviewed.

## Not queued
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
- #0-190: not-ready; its Touches is in protected paths.
- #0-193: not-ready; a security chain change, and A or B still to decide.
- #0-208: not-ready; five services plus `shared`, approach to decide.
- #0-3, #0-13, #0-20, #0-24, #0-31, #0-32, #0-35, #0-37, #0-40, #0-41, #0-43, #0-48, #0-55, #0-56, #0-64, #0-65,
  #0-66, #0-67, #0-75, #0-77, #0-79, #0-85, #0-87, #0-94, #0-95, #0-97, #0-98, #0-101, #0-106, #0-107, #0-139,
  #0-140, #0-143: type `design`.
- #0-69, #0-116, #0-136, #0-152, #0-153, #0-155, #0-158, #0-167, #0-171, #0-178, #0-183, #0-188, #0-201, #0-202,
  #0-204, #0-210, #0-211, #0-212, #0-214, #0-217, #0-221, #0-224, #0-225, #0-226, #0-228, #0-230, #0-231, #0-232,
  #0-234, #0-236, #0-239, #0-242, #0-243, #0-244, #0-255 to #0-265, #0-274, #0-279, #0-281, #0-282, #0-285,
  #0-287 to #0-298, #0-301, #0-302, #0-304 to #0-314, #0-316, #0-318, #0-320, #0-321, #0-322, #0-330 to #0-337,
  #0-342, #0-349 to #0-359, #0-362 to #0-366, #0-368 to #0-377: human-only (factory, CI, migration or plugin work in
  protected paths; #0-188 a `shared` logging change the owner keeps; #0-153, #0-158, #0-178, #0-291, #0-297, #0-298,
  #0-322, #0-332, #0-333, #0-352 are design too). #0-356 is a High bug, but human-only, so the High-bug lane does not
  take it.

## Changes to BACKLOG.md in this proposal
- None. No queued item has an `**Autopilot:**` line, so there is no line to put a `**Touches:**` or `**Depends on:**`
  under; each row's proposed Touches is above, for its `/autopilot:ready`.
- No unrecorded dependency between the rows: #0-4 removes escalation-service's `TODO`, which row 3 leaves out of #0-6
  on purpose, so neither waits for the other; rows 1 and 2 are different test classes of notification-service.
- The open Renovate PRs reach none of the rows: #165 (apache/kafka 4) changes no image these tests run (#0-36 runs
  `postgres:16-alpine`); #166 (eclipse-temurin 25) only the images' base; #171 (postgres 18) is abandoned.
