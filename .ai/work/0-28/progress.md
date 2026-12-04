# #0-28 `notification_queue` rows are never purged

Append-only. One line per step: `- [<stage> r<round>] <result>` — never rewrite an earlier line. The
autopilot reads the last `NEXT:` line to resume an interrupted run.

- [picker] picked; branch `<prefix>/<item-id>-<slug>`; base `<sha>`
- [architect] plan: <one line>; ADR: <none | NNNN (Proposed)>
- [implementer r0] commits <sha>..<sha>; <n> files; tests: <classes>
- [tests r0] PASS | FAIL (exit <code>, log `.ai/runs/<item>/tests-r0.log`)
- [review r1] general APPROVE · architecture APPROVE · security CHANGES_REQUESTED (sec-7f3a) · …
- [implementer r1] fixed sec-7f3a in <sha>
- [acceptance] ACCEPT | REJECT (AC2 missing evidence) | NEEDS_HUMAN (<reason>)
NEXT: <stage>
- [start] started by start-item.sh; branch `refactor/0-28-notification-queue-retention-purge`; base `846d225c8839bfcc6e39748cb8a5b29ab8be59b7`
NEXT: architect
- [architect] plan: hourly ShedLocked purgeTerminalQueueEntries in NotificationScheduler via NotificationPersistenceService, one capped native DELETE (SENT/FAILED 30d, UNDELIVERABLE 90d by processed_at, PENDING never), retentions validated in NotificationSchedulerProperties; ADR: 0072 (Proposed); modules: notification-service, root (.ai/decisions); rules: ARC-02, ARC-23, ARC-26, SEC-06, SEC-31, GEN-04, GEN-07, GEN-20, GEN-24, PERF-03, PERF-22, DOC-01, DOC-11
NEXT: implementer
- [implementer r0] commits d4fcc6b1 (+ this record); 10 code files; tests: NotificationQueuePurgeIntegrationTest, NotificationSchedulerPropertiesTest, NotificationSchedulerTest, NotificationSchedulerDefaultsTest, NotificationQueueStaleWriteIntegrationTest; local `verify -pl notification-service -am` ended without error
- [implementer rules] ARC-02: NotificationScheduler.java:441 follows cleanupOldSlackMessageTs in the same class; the capped DELETE is AuditOutbox's `id IN (SELECT ... LIMIT)` shape (NotificationQueueRepository.java:207-218); no new helper or scheduler class
- [implementer rules] ARC-23: NotificationScheduler.java:437 `@SchedulerLock(name = "notification-service:purgeNotificationQueue", lockAtMostFor = "4m", lockAtLeastFor = "10s")`
- [implementer rules] ARC-26: NotificationQueueRepository.java:207 `@Modifying(flushAutomatically = true, clearAutomatically = true)`
- [implementer rules] SEC-06: NotificationQueueRepository.java:189 Javadoc states the platform-wide DELETE and why; returns only a count; NotificationQueuePurgeIntegrationTest#deletesAcrossTenants pins the behaviour
- [implementer rules] SEC-31: NotificationScheduler.java:447,451 log only the count and the two retentions
- [implementer rules] GEN-04: NotificationQueuePurgeIntegrationTest (Testcontainers postgres:16-alpine, real scheduler and persistence service, no test transaction)
- [implementer rules] GEN-07: NotificationQueuePurgeIntegrationTest backdates by days away from each cutoff, compares ids with containsExactlyInAnyOrder, no Instant read back; NotificationSchedulerTest#purgeLogsTheDeletedCountAtInfo checks cutoffs with isBetween(before, after)
- [implementer rules] GEN-20: NotificationScheduler.java purgeTerminalQueueEntries Javadoc (processed_at, 7-day floor, PENDING, no budget); NotificationSchedulerProperties MIN_QUEUE_RETENTION and class Javadoc; NotificationQueueRepository.java:198 (no index)
- [implementer rules] GEN-24: only the files of the plan; existing tests changed only by constructor arguments
- [implementer rules] PERF-03: NotificationQueueRepository.java:198 Javadoc justifies no index (hourly, capped, ADR-0072 point 6)
- [implementer rules] PERF-22: one capped statement (LIMIT :limit); NotificationScheduler.java:427 says why no budget is needed
- [implementer rules] DOC-01: ADR-0072 and its README row match the code (lock name, P30D/P90D/1000, hourly, processed_at, PENDING never); new keys have defaults in application.yml, so no README Step 2 change
- [implementer rules] DOC-11: NotificationSchedulerProperties YAML Javadoc block and NotificationScheduler class Javadoc ("Housekeeping jobs") updated
