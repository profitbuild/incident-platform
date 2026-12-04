# Execution queue — 2026-12-03

<!-- queue:start -->
| # | Item | Why here |
|---|---|---|
| 1 | #0-229 | ready; a guard: tests only, ingestion-service alone, no `shared` change; Risk low |
| 2 | #0-34 | ready; `shared` (security), Risk low; first of the two `shared` items |
| 3 | #0-133 | ready; Risk high (Kafka event field): the owner merges, so last of the ready rows; `shared` again, right after #0-34 |
| 4 | #0-4 | no `**Autopilot:**` line: the queue stops here until `/ready`; Medium, the only lost-notification defect not yet queued |
<!-- queue:end -->

## Items

### 1. #0-229 — ingestion's Redis dedup and rate limits are tested only against mocks
New Testcontainers tests on `redis:8-alpine` (the image compose runs, `docker/docker-compose.yml:55`, and the one
auth-service's `MfaResetRateLimiterTest` / `PlatformRateLimiterTest` use) for `DeduplicationService`, `RateLimitingService`
and `AuthFailureRateLimiter`, with the `ProxyManager` built through `RedisRateLimitConfig`, so the production Lua scripts
run. The mock-based tests stay. No production code, no new dependency.
· Touches: ingestion-service (com.incidentplatform.ingestion.service, com.incidentplatform.ingestion.ratelimit; src/test
only). Checked against the code and unchanged: the three classes and `RedisRateLimitConfig` are in
`ingestion-service/src/main/.../ingestion/{service,ratelimit}/`, and their tests in the same packages under `src/test`.
AC6's "no new dependency" holds today: `org.testcontainers:testcontainers` reaches ingestion-service through `shared`,
where it is `compile` scope (`shared/pom.xml:94-97`), and `junit-jupiter` from the root POM.
· Risk low / Complexity medium (real Redis, so Docker in the run's environment).
· First because it is a guard (a Redis or bucket4j/Lettuce upgrade would now fail ingestion's CI) and the smallest blast
radius of the three: test code in one service, nothing in `shared`. A cheap first item for the interim factory's first
continuous session (ADR-0066): early feedback on the loop itself before a change that rebuilds all 7 services.

### 2. #0-34 — `ServiceTokenProvider` cache has no metrics
A `CacheMeterBinder` subclass under `cache="service-token"` (as `AuthServiceTenantStatusProvider.Metrics` and
`CachingSlackWorkspaceClient.Metrics` already do) with hit/miss/puts/evictions/size plus `cache.puts.skipped`, counted on
`tokensByTenant` only; the `MeterRegistry` becomes a constructor parameter.
· Touches: shared (com.incidentplatform.shared.security). Checked against the code and unchanged: `ServiceTokenProvider` and
`AuthServiceTenantStatusProvider` (whose `Metrics` it copies) are in `shared/.../shared/security/`, and the only `new
ServiceTokenProvider(` calls are the two in `ServiceTokenProviderTest` (`:50`, `:109`); no service module builds it by hand.
· Risk low / Complexity medium (AC3 is a latch-based concurrency test).
· Second: Low like the others, Risk low, and `shared`, so all 7 services rebuild (AC6). It goes before #0-133 so that the
two `shared` items run back to back, and the Risk-high one comes last.

### 3. #0-133 — `IncidentResolvedEvent` carries no `openedAt`
An `Instant openedAt` component, last in the record, set from `incident.getCreatedAt()` in
`IncidentEventPublisher.publishResolved`; postmortem-service's `IncidentEventConsumer` uses it when present and keeps the
`resolvedAt - durationMinutes` fallback when it is absent or an explicit JSON `null` (AC4).
· Touches: shared (com.incidentplatform.shared.events), incident-service (com.incidentplatform.incident.service),
postmortem-service (com.incidentplatform.postmortem.kafka). Checked against the code, modules unchanged. Not in the line,
for the reader: `shared`'s test fixture `TestDataFactory` (`shared/src/test/.../testutils/TestDataFactory.java:161`) also
calls the record's constructor and must take the new component; it is `shared`, so the module set is right.
escalation-service's `openedAt` (`escalation/kafka/IncidentEventConsumer.java:194`) is derived from the *opened* event and
is not affected.
· Risk high (an additive field on a Kafka event another service reads) / Complexity medium.
· Third and last of the ready rows: a Risk-high item waits for the owner's merge and the queue waits with it, so it goes
where nothing ready follows it. After #0-34 because both change `shared` (different packages, no dependency between them).
Note for the owner: it reaches two services plus `shared`, beyond `ready.md` point 4's "one service plus `shared`"; the
owner readied it with that reach (the incident-service part is one setter), so it is queued as readied.

### 4. #0-4 — Escalation event is published at-most-once
`EscalationScheduler` marks the task `ESCALATED` and only then sends `IncidentEscalatedEvent`; a crash in between loses the
escalation's notification (`TODO` at `EscalationScheduler.java:353`). The approach is an outbox, as ADR-0014 (audit
outbox, which already names #0-4) and incident-service's `IncidentEventOutbox` do.
· Touches (proposed, for `/ready`; not written, the item has no `**Autopilot:**` line): escalation-service (scheduler,
domain, repository, a new migration `V<n>` after escalation-service's highest; src/test), possibly shared (if the outbox
relay is reused from `shared`'s audit outbox), root (.ai/context/architecture.md, if the outbox list there names the
`incidents.lifecycle` producers).
· Risk: for `/ready` (a new table is additive; the event contract does not change) / Complexity medium to high.
· Fourth: the only Medium item among the candidates that is not design, not human-only and not CI, and the failure it fixes
is the one the platform exists to prevent. **Not ready**: no `**Autopilot:**` line and prose acceptance only, so the
queue stops here until the owner runs `/ready #0-4`. After the three ready rows, so the first continuous session is not
held up by it.

## Not queued
- #0-5: no `**Autopilot:**` line. Medium, but it changes `shared/pom.xml` and the POM of every service that runs a
  Testcontainers test (6 services plus `shared`), beyond `ready.md` point 4: split first. Ordering note: it must come
  **after** #0-229, whose AC6 ("no new dependency in a `pom.xml`") relies on `shared`'s `compile`-scope Testcontainers.
- #0-28: no `**Autopilot:**` line, and the retention ages are still to decide (its "Approach" says so). A candidate for the
  next plan, in notification-service after #0-25's state guards.
- #0-6, #0-14, #0-17, #0-22, #0-33, #0-36, #0-38, #0-44, #0-45, #0-46, #0-71, #0-72, #0-86, #0-99, #0-102, #0-105, #0-246:
  no `**Autopilot:**` line, so each needs `/ready` first; #0-4 was chosen ahead of them (Medium, a lost notification).
  #0-14 has a "Decide" (roles per route, a shared-chain default) still open; #0-17 is an alert rule (k8s/monitoring);
  #0-33 waits for a third cache; #0-246 says itself it is no guard and must be split by service; #0-102 and #0-105 are
  measurements first.
- #0-15: no `**Autopilot:**` line; deferred to #0-35 (design).
- #0-73: no `**Autopilot:**` line; it changes the security filter chains (Risk high, `ready.md` point 3).
- #0-324: no `**Autopilot:**` line, and its option (A)/(B)/(C) is still to decide (its AC1).
- #0-325: no `**Autopilot:**` line; a new Maven plugin (forbidden-apis) in the root POM, Risk high (`ready.md` point 3).
- #0-2, #0-62, #0-68, #0-70, #0-134, #0-135, #0-151: no `**Autopilot:**` line, and their work is in `.github/`
  (workflows, CI scripts, repository settings), a protected path: human-only or an owner-first split.
- #0-74: no `**Autopilot:**` line; besides a `SECURITY.md`, it turns on repository settings (private vulnerability
  reporting, Dependabot alerts, the ruleset's bypass), which are the owner's (`.github/repository-settings/`).
- #0-218, #0-219: no `**Autopilot:**` line; seeded-bug measurement of the review panel (`.claude/` and the factory's
  tools), protected paths.
- #0-108: not-ready (human-only): `architecture-tests/` and `.ai/rules/` are Owner-only.
- #0-110: not-ready, Risk high (a new Maven Enforcer plugin in the root `pom.xml`).
- #0-111, #0-112: not-ready; each needs a new `.github/` step.
- #0-159: not-ready; `**Risk:** medium` is not a value of the convention, and its approach is still to analyse.
- #0-190: not-ready; its Touches is in protected paths (`scripts/factory/`, `.claude/`).
- #0-193: not-ready; its Touches names `.ai/rules/review/security.md`, and A or B is still to decide.
- #0-208: not-ready; its approach is still to decide, and it reaches five services plus `shared` (beyond point 4).
- #0-69, #0-116, #0-136, #0-152, #0-155, #0-156, #0-167, #0-171, #0-178, #0-183, #0-188, #0-201, #0-202, #0-204,
  #0-210, #0-211, #0-212, #0-214, #0-217, #0-221, #0-224, #0-225, #0-226, #0-228, #0-230, #0-231, #0-232, #0-234,
  #0-236, #0-239, #0-242, #0-243, #0-244, #0-254 to #0-265, #0-274, #0-279, #0-281, #0-282, #0-285, #0-287 to #0-298,
  #0-301, #0-302, #0-304 to #0-314, #0-316, #0-318, #0-320, #0-321, #0-322, #0-327, #0-329 to #0-334: human-only.
  Almost all are factory, CI or migration work in protected paths (several frozen as superseded by ADR-0055, the
  migration items paused by ADR-0066); #0-188 is a `shared` logging change for all 7 services the owner keeps.
- #0-3, #0-13, #0-20, #0-24, #0-31, #0-32, #0-35, #0-37, #0-40, #0-41, #0-43, #0-48, #0-55, #0-56, #0-64, #0-65,
  #0-66, #0-67, #0-75, #0-77, #0-79, #0-85, #0-87, #0-94, #0-95, #0-97, #0-98, #0-101, #0-106, #0-107, #0-139,
  #0-140, #0-143: type `design` (decide first, in an ADR; then an implementation item). #0-153, #0-158, #0-178,
  #0-202, #0-291, #0-297, #0-298, #0-322, #0-332, #0-333 are design too, and human-only.

## Changes to BACKLOG.md in this proposal
- #0-229, #0-133: Touches line joined onto one line, content unchanged. `plugins/autopilot/scripts/_backlog.sh` reads only the line
  that begins with `**Touches:**`, so #0-229's wrapped line left its "(" unclosed (check-queue.sh refused it), and
  #0-133's dropped postmortem-service from its modules without an error.
- Otherwise none. The Touches of #0-229, #0-34 and #0-133 (written in `/ready` on 2026-12-03) agree with the code at module
  level, and none of the three depends on another: #0-229 is ingestion-service tests, #0-34 is `shared.security`, #0-133 is
  `shared.events` plus its producer and consumer. #0-4 has no `**Autopilot:**` line, so there is no line to put a Touches
  under; its proposed Touches is above, for `/ready #0-4`.
- The open Renovate PRs do not reach these items: #165 (apache/kafka 4) changes the image `shared`'s
  `DeadLetterPublisherKafkaIntegrationTest` runs in the `verify` of #0-34 and #0-133, not their code; #166
  (eclipse-temurin 25) changes the images' base, which no test builds; #171 (postgres 18) is abandoned. #0-229 pins
  `redis:8-alpine`, which no open PR changes.
