# Handoff: 0-28

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `notification-service/.../scheduler/NotificationScheduler.java`: new `purgeTerminalQueueEntries()`,
  `@Scheduled(fixedDelayString = "${notification.scheduler.queue-purge-interval-ms:3600000}", initialDelayString = "90000")`,
  `@SchedulerLock(name = "notification-service:purgeNotificationQueue", lockAtMostFor = "4m", lockAtLeastFor = "10s")`.
  Cutoffs `Instant.now()` minus each retention; calls `NotificationPersistenceService.purgeTerminalEntries`; INFO with
  the count and both retentions when > 0 (with "the rest waits for the next run" when the count reaches the batch),
  DEBUG when 0. Constructor reads three new properties. Class Javadoc gains a "Housekeeping jobs" section.
- `notification-service/.../repository/NotificationQueueRepository.java`: new
  `int deleteTerminalProcessedBefore(Instant terminalCutoff, Instant undeliverableCutoff, int limit)`, native
  `DELETE ... WHERE id IN (SELECT id ... WHERE (status IN ('SENT','FAILED') AND processed_at < :terminalCutoff) OR
  (status = 'UNDELIVERABLE' AND processed_at < :undeliverableCutoff) ORDER BY processed_at LIMIT :limit)`,
  `@Modifying(flushAutomatically = true, clearAutomatically = true)`. No tenant predicate; the Javadoc states it is
  platform-wide and why, and why there is no index.
- `notification-service/.../service/NotificationPersistenceService.java`: new `@Transactional int purgeTerminalEntries(Instant, Instant, int)`
  delegating to the repository; class Javadoc section on the queue's retention.
- `notification-service/.../config/NotificationSchedulerProperties.java`: new components `Duration queueRetention`,
  `Duration undeliverableQueueRetention`, `@Min(1) int queuePurgeBatchSize`; `MIN_QUEUE_RETENTION = P7D`; a compact
  constructor throws `IllegalArgumentException` naming the property for a null retention, a retention below 7 days,
  and `undeliverable-queue-retention` shorter than `queue-retention`. Class Javadoc YAML block and a #0-28 section.
- `notification-service/src/main/resources/application.yml`, under `notification.scheduler` (new config keys, each
  with a default, no profile, no secret): `queue-retention: ${NOTIFICATION_QUEUE_RETENTION:P30D}`,
  `undeliverable-queue-retention: ${NOTIFICATION_QUEUE_UNDELIVERABLE_RETENTION:P90D}`,
  `queue-purge-batch-size: ${NOTIFICATION_QUEUE_PURGE_BATCH_SIZE:1000}`,
  `queue-purge-interval-ms: ${NOTIFICATION_QUEUE_PURGE_INTERVAL_MS:3600000}`.
- Tests: new `NotificationQueuePurgeIntegrationTest` (Testcontainers `postgres:16-alpine`, 5 tests, no test
  transaction), new `NotificationSchedulerPropertiesTest` (3 tests), new nested `PurgeTerminalQueueEntries` in
  `NotificationSchedulerTest` (3 tests), new `NotificationSchedulerDefaultsTest#queueRetentionDefaults`.
- No migration, no index, no new dependency. ADR-0072 and its README row were written by the architect; unchanged here.

## How to verify
- `./mvnw test -pl notification-service -am -Dtest=NotificationQueuePurgeIntegrationTest` — SENT/FAILED past 30 d
  deleted and younger kept, UNDELIVERABLE at 60 d kept and 91 d deleted, PENDING at 400 d kept, batch 3 of 5 deletes the
  3 oldest by `processed_at` then the rest on a second run, both tenants' old rows deleted (needs Docker).
- `./mvnw test -pl notification-service -am -Dtest=NotificationSchedulerPropertiesTest` — the 7-day floor on both
  retentions, UNDELIVERABLE >= SENT/FAILED, null refused, `@Min` on the batch.
- `./mvnw test -pl notification-service -am -Dtest=NotificationSchedulerTest` — the cutoffs and batch passed, the INFO
  count, the batch-limit note, no INFO on 0.
- `./mvnw test -pl notification-service -am -Dtest=NotificationSchedulerDefaultsTest` — `application.yml` binds P30D,
  P90D, 1000, 3600000 into the record (its checks run on them).
- `./mvnw verify -pl notification-service -am` — ran locally, ended without error.

## Tests changed and why
- `NotificationSchedulerTest` (5 constructor calls) and `NotificationQueueStaleWriteIntegrationTest` (1): the
  `NotificationSchedulerProperties` constructor gained three components (AC4); only the three arguments were added
  (P30D, P90D, 1000), no assertion changed.

## Deliberately out of scope
- An index for browsing UNDELIVERABLE rows: ADR-0072 "Left open"; no criterion asks for it, and it is a migration.

## Noticed, not touched
- none

## Follow-up needed

## Disputed
- none
