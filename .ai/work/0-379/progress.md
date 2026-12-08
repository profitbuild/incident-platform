# #0-379 The rest of #0-378: `SlackMessageTs.Key` tests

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
- [start] started by start-item.sh; branch `refactor/0-379-slack-message-ts-key-tests`; base `95519420c8a30dda36f39ea05bd0295a2f8c9826`
NEXT: architect
- [architect] plan: one new unit test class `SlackMessageTsKeyTest` (notification-service, package `domain`, JUnit 5 + AssertJ as `NotificationExceptionTest`), one test per AC1-AC5 building `SlackMessageTs.Key` directly, no production change; ADR: none; modules: notification-service; rules: GEN-01, GEN-03, GEN-07, GEN-22, GEN-24, GEN-20, DOC-40
NEXT: implementer
- [implementer r0] added SlackMessageTsKeyTest (5 tests, AC1-AC5); verify of notification-service passed
- [implementer rules] GEN-01: SlackMessageTsKeyTest#differentIncidentIdOrChannelIsNotEqual, #nullFieldsCompareNullSafely
- [implementer rules] GEN-03: equals called directly, hashCode/size/get values asserted (SlackMessageTsKeyTest)
- [implementer rules] GEN-07: each test builds its own keys and collections
- [implementer rules] GEN-22: notification-service/src/test/java/com/incidentplatform/notification/domain/SlackMessageTsKeyTest.java
- [implementer rules] GEN-24: only a test file added, nothing in src/main
- [implementer rules] GEN-20: class Javadoc cites backlog #0-379 and the SlackMessageStore lookup
- [implementer rules] DOC-40: Javadoc states the why only
NEXT: tests
