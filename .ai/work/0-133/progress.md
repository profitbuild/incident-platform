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
