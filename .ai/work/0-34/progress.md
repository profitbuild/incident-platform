# #0-34 `ServiceTokenProvider` cache has no metrics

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
- [start] started by start-item.sh; branch `refactor/0-34-service-token-cache-metrics`; base `b17bdee95172753b5159f6c615dbd7fb9051d214`
NEXT: architect
- [architect] plan: `ServiceTokenProvider` takes a `MeterRegistry`, counts hits/misses/puts/evictions/skipped puts of `tokensByTenant` in `LongAdder`s and binds a private `Metrics extends CacheMeterBinder` under `cache="service-token"`, copied from `AuthServiceTenantStatusProvider.Metrics`; miss counted after the double check, right before `generateServiceToken`; tests in `ServiceTokenProviderTest` (SimpleMeterRegistry, latch + BLOCKED-state concurrency test, ListAppender for the WARN); ADR: none; modules: shared; rules: GEN-01, GEN-03, GEN-07, GEN-08, GEN-20, GEN-24, GEN-30, GEN-32, ARC-02, ARC-03, SEC-01, SEC-31, PERF-20, PERF-31, DOC-11
NEXT: implementer
