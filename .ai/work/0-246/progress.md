# #0-246 Service classes below 60% coverage, found with #0-57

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
- [start] started by start-item.sh; branch `refactor/0-246-incident-publisher-outbox-tests`; base `53fd768d597a5d23d808c761e990ff86f9a55bbf`
NEXT: architect
- [architect] plan: two Mockito unit tests in incident-service/src/test/.../service — IncidentWebSocketPublisherTest (topic, eventType, dto, metadata per method; convertAndSend throws -> no rethrow, ERROR logged via ListAppender as AuditEventConsumerTest) and IncidentEventOutboxPersistenceServiceTest (real IncidentEventOutbox.pending entity, mocked findById; found/unknown id), following PostmortemPersistenceServiceTest; no src/main change; ADR: none; modules: incident-service; rules: GEN-01, GEN-02, GEN-03, GEN-07, GEN-22, GEN-24, GEN-20, SEC-07
NEXT: implementer
- [implementer r0] two new test classes in incident-service/src/test/.../service; tests: IncidentWebSocketPublisherTest, IncidentEventOutboxPersistenceServiceTest; verify passed
- [implementer rules] GEN-01: both test classes, one assertion per AC behaviour | GEN-02: swallowsAndLogsSendFailure, unknownIdChangesNothing | GEN-03: message fields, entity state and ERROR log event asserted | GEN-07: no Instant equality, ListAppender detached in @AfterEach | GEN-22: package com.incidentplatform.incident.service | GEN-24: src/test only | GEN-20: class Javadoc cites #0-246 and the transaction reason | SEC-07: expectedTopic built from incident.tenantId()
NEXT: tests
