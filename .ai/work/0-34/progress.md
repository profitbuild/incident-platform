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
- [implementer r0] commit 6f50341e; 2 files (ServiceTokenProvider, ServiceTokenProviderTest); tests: ServiceTokenProviderTest 21/21 locally
- [implementer rules] GEN-01: each increment (ServiceTokenProvider.java:174, 238, 242, 252, 258, 260) has a test in ServiceTokenProviderTest.Metrics (fast-path hit/miss/put: countsHitAndMissAndPut; double-check hit: oneMissPerMintedTokenUnderContention; eviction: expiredEntriesRemovedAreEvictions; skip: skippedPutWhenFullOfLiveEntries)
- [implementer rules] GEN-03: every Metrics test asserts exact values/deltas found by name and cache=service-token (cacheCounter/cacheSize helpers)
- [implementer rules] GEN-07: oneMissPerMintedTokenUnderContention polls Thread.State.BLOCKED with a 5 s deadline, latches with timeouts, no Thread.sleep; fresh SimpleMeterRegistry per test in setUp
- [implementer rules] GEN-08: only the two constructor calls gained a SimpleMeterRegistry argument; no assertion changed (handoff "Tests changed and why")
- [implementer rules] GEN-20: class Javadoc "Metrics (backlog #0-34)" and refreshAndGet Javadoc say why the miss sits after the double check and why purpose tokens are left out
- [implementer rules] GEN-24: diff is ServiceTokenProvider + its test only; no alert, no Caffeine, no purpose-token meters
- [implementer rules] GEN-30: miss once before generateServiceToken (:242); evictions = before − after around removeIf (:252); puts/skipped on the two branches (:258, :260)
- [implementer rules] GEN-32: miss/put/eviction/skip counters only in synchronized refreshAndGet; fast-path hit is a LongAdder (:174)
- [implementer rules] ARC-02: Metrics extends CacheMeterBinder + LongAdders, copied from AuthServiceTenantStatusProvider.Metrics (ServiceTokenProvider.java:277)
- [implementer rules] ARC-03: shared component, constructor autowires actuator's MeterRegistry; all 7 service POMs have spring-boot-starter-actuator; no other `new ServiceTokenProvider` in the repo
- [implementer rules] SEC-01: Tags.empty() + cache name only, no tenant/audience tag (ServiceTokenProvider.java:277)
- [implementer rules] SEC-31: no new log statement; WARN/DEBUG lines unchanged and carry no token
- [implementer rules] PERF-20: only LongAdder increments added inside synchronized refreshAndGet, no I/O
- [implementer rules] PERF-31: MAX_CACHED_TENANTS bound and uncached fallback unchanged
- [implementer rules] DOC-11: class Javadoc "Metrics (backlog #0-34)" section, constructor @param, refreshAndGet Javadoc updated
NEXT: tests
