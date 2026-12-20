# #0-36 Nothing checks entity `@Index` annotations against the real schema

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
- [start] started by start-item.sh; branch `factory/0-36-notification-index-schema-test`; base `b296b0843906f08a526f39d7a80213b7096e0f41`
NEXT: architect
- [architect] plan: new `NotificationIndexSchemaIntegrationTest` (notification/repository, own `JpaSliceConfig` + `postgres:16-alpine` as the four sibling integration tests) reads the `@Index` names of `NotificationLog` and `NotificationQueueEntry` by reflection from `@Table.indexes()`, asserts exactly 3, and asserts none is missing from `pg_indexes` of `current_schema()`; negative control: the same missing-names helper reports `idx_notification_log_incident_type_channel` (V2, dropped by V5); `NotificationLog` Javadoc lines 26-28 name the test, nothing else in src/main; ADR: none; modules: notification-service; rules: GEN-01, GEN-03, GEN-04, GEN-07, GEN-22, GEN-24, GEN-20, ARC-02, DOC-11, DOC-40
NEXT: implementer
- [implementer r0] one commit; 4 files; tests: NotificationIndexSchemaIntegrationTest (2 pass; verify of notification-service passed)
- [implementer rules] GEN-01: reportsAnIndexTheMigrationsDropped | GEN-03: hasSize(3), containsExactly | GEN-04: Testcontainers postgres:16-alpine, real migrations | GEN-07: containsExactlyInAnyOrder, set lookup | GEN-22: notification/repository | GEN-24: only NotificationLog Javadoc | GEN-20: class Javadoc cites #0-36, why names only | ARC-02: sibling slice setup, no shared helper | DOC-11: NotificationLog Javadoc names the test | DOC-40: comments say why only
NEXT: tests
- [implementer self-check] .ai/rules/review/migration.md: MIG-01..MIG-09 checked; no migration added or changed, NotificationLog change is Javadoc only (no @Column/@Table/@Version/enum change), the test only reads the migrated schema — nothing to fix
