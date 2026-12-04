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
