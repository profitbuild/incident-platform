# #0-378 The rest of #0-246: postmortem-service's `GeminiClientImpl` tests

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
- [start] started by start-item.sh; branch `refactor/0-378-gemini-client-impl-tests`; base `e4d9edc79e1311354df21536dfcea9413f2505c5`
NEXT: architect
- [architect] plan: one new GeminiClientImplTest (postmortem-service, package client) builds GeminiClientImpl directly on a RestClient bound to MockRestServiceServer (OncallServiceClientTest's pattern), a real ObjectMapper and GeminiProperties with a test base URL; one test per AC1-AC6 case, no src/main change; ADR: none; modules: postmortem-service; rules: GEN-01, GEN-02, GEN-03, GEN-07, GEN-20, GEN-22, GEN-24, SEC-30
NEXT: implementer
- [implementer r0] new GeminiClientImplTest (10 tests, AC1-AC6), verify passes
- [implementer rules] GEN-01: GeminiClientImplTest, one test per branch | GEN-02: error-path tests (4xx/5xx, missing text, non-JSON, empty, fallback) | GEN-03: exact messages, cause type/identity, body fields, server.verify() | GEN-07: @BeforeEach builds fresh server and client | GEN-20: class Javadoc | GEN-22: path and name as required | GEN-24: only a test file added | SEC-30: API_KEY = "test-api-key"
NEXT: tests
- [implementer self-check] .ai/rules/review/performance.md: PERF-20, PERF-21, PERF-30, PERF-40 checked (test-only diff, no new thread, lock, findAll, cache or production client) — nothing to fix
