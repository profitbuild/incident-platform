# #0-133 `IncidentResolvedEvent` carries no `openedAt`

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
- [start] started by start-item.sh; branch `refactor/0-133-resolved-event-opened-at`; base `30ff32a0ebfc96d67e0feb470ce1533cf621128e`
NEXT: architect
- [architect] plan: append nullable `Instant openedAt` to `IncidentResolvedEvent`, set it from `incident.getCreatedAt()` in `publishResolved`, postmortem reads it with `hasNonNull` (JSON null = absent) and keeps `resolvedAt - durationMinutes` as fallback; tests in IncidentEventTest, IncidentEventPublisherTest (createdAt with seconds via ReflectionTestUtils), postmortem IncidentEventConsumerTest (explicit null); ADR: 0067 (Proposed); modules: shared, incident-service, postmortem-service; rules: GEN-01, GEN-02, GEN-03, GEN-07, GEN-08, GEN-20, GEN-24, ARC-02, ARC-03, ARC-05, ARC-24, SEC-04, SEC-22, SEC-31, PERF-12, DOC-11, DOC-10
NEXT: implementer
- [implementer r0] commit 3d1c56ba; 7 files (shared IncidentResolvedEvent + IncidentEventTest + TestDataFactory, incident-service IncidentEventPublisher + test, postmortem IncidentEventConsumer + test); tests run: IncidentEventTest, IncidentEventPublisherTest, IncidentEventConsumerTest (pass); full verify left to the gate
- [implementer rules] GEN-01: IncidentEventPublisherTest#publishResolvedCarriesOpenedAtToTheInstant (red without the argument), IncidentEventConsumerTest#takesFallbackForExplicitNullOpenedAt (red with has(...))
- [implementer rules] GEN-02: fallback paths pinned by #recordsValidDurationAndOpenedAtFromResolution (absent) and #takesFallbackForExplicitNullOpenedAt (null)
- [implementer rules] GEN-03: exact openedAt asserted via eq(...) on createGeneratingRecord and isEqualTo(createdAt) on the deserialized payload
- [implementer rules] GEN-07: fixed Instant fixtures; payload read back with the test's own mapper; no Postgres, no Instant.now() for createdAt
- [implementer rules] GEN-08: only positional calls gained an argument and one helper Javadoc changed; no assertion removed (handoff "Tests changed and why")
- [implementer rules] GEN-20: Javadoc on IncidentResolvedEvent, comment at IncidentEventPublisher.publishResolved and above hasNonNull in IncidentEventConsumer.handleResolved, all citing #0-133 / ADR-0067
- [implementer rules] GEN-24: occurredAt and its has(...) untouched
- [implementer rules] ARC-02: Jackson's hasNonNull, the escalation teamId precedent; no new helper
- [implementer rules] ARC-03: additive nullable last component, no service-specific logic in shared
- [implementer rules] ARC-05: ADR-0067 points 1-2 followed; #0-119 parseInstant poison-pill path unchanged (deadLettersMalformedTimestamp)
- [implementer rules] ARC-24: null path reaches acknowledge(), asserted in takesFallbackForExplicitNullOpenedAt
- [implementer rules] SEC-04: listener loop, tenant resolution and finally untouched
- [implementer rules] SEC-22: consumer still reads a JsonNode tree
- [implementer rules] SEC-31: parseInstant unchanged, reason without the value (deadLettersMalformedTimestamp)
- [implementer rules] PERF-12: null openedAt acknowledged, malformed one dead-lettered once; no new catch or retry
- [implementer rules] DOC-11: postmortem IncidentEventConsumer Javadoc "Changed (backlog #0-133)" and the comment in handleResolved rewritten
- [implementer rules] DOC-10: git grep for "carries no", "has none, backlog", "sends no openedAt": no stale claim left; BACKLOG-DONE #0-119 row is history
NEXT: tests
