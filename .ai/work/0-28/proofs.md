# Proofs: 0-28

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `NotificationQueuePurgeIntegrationTest#deletesSentAndFailedOlderThanRetentionKeepsYounger` runs a real `NotificationScheduler.purgeTerminalQueueEntries` on Postgres: SENT and FAILED at 31 d are gone, at 29 d remain (by id). The hourly `@Scheduled` and the own lock name `notification-service:purgeNotificationQueue` are on the method (`NotificationScheduler.java`), the hourly default in `NotificationSchedulerDefaultsTest#queueRetentionDefaults` (3600000) | test + code |
| AC2 | `NotificationQueuePurgeIntegrationTest#undeliverableHasItsOwnLongerRetention`: UNDELIVERABLE at 60 d kept, at 91 d deleted (a SENT at 60 d deleted in the same run) | test |
| AC3 | `NotificationQueuePurgeIntegrationTest#pendingIsNeverDeleted`: PENDING rows with `created_at`, `processed_at` and `first_lookup_failure_at` 400 d ago remain; a SENT one of the same age is deleted | test |
| AC4 | `NotificationSchedulerPropertiesTest#rejectsRetentionBelowSevenDays`, `#rejectsUndeliverableShorterThanTerminal`, `#rejectsNullRetentionAndNonPositiveBatch`; defaults P30D/P90D bound from `application.yml` through the record's constructor in `NotificationSchedulerDefaultsTest#queueRetentionDefaults` | test |
| AC5 | `NotificationQueuePurgeIntegrationTest#oneRunDeletesAtMostTheBatchOldestFirst` (batch 3 of 5: the 3 oldest by `processed_at` go, the 2 youngest stay, a second run removes them); `NotificationSchedulerTest$PurgeTerminalQueueEntries#purgeLogsTheDeletedCountAtInfo` (INFO line with the count 7, the configured batch 1000 passed), `#fullBatchSaysTheRestWaits`; default 1000 in `NotificationSchedulerDefaultsTest#queueRetentionDefaults` | test |
| AC6 | `NotificationQueuePurgeIntegrationTest#deletesAcrossTenants` (old rows of `acme` and `globex` deleted, a young row of each kept); `@Modifying(flushAutomatically = true, clearAutomatically = true)` and the platform-wide Javadoc on `NotificationQueueRepository#deleteTerminalProcessedBefore` | test + code |

Test run: `./mvnw verify -pl notification-service -am` — ran locally by the implementer and ended without error; the
gate's own run and log are `.ai/runs/0-28/tests-r0.log`.
