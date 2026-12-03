# #0-229 ingestion's Redis dedup and rate limits are tested only against mocks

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
- [start] started by start-item.sh; branch `refactor/0-229-ingestion-redis-real-tests`; base `fc6c1efcbd98ba0dab9db70d51750575d6ff69dc`
NEXT: architect
- [architect] plan: three new test classes on a Testcontainers `redis:8-alpine` (PlatformRateLimiterTest's pattern), `DeduplicationServiceRedisIntegrationTest`, `RateLimitingServiceRedisIntegrationTest`, `AuthFailureRateLimiterRedisIntegrationTest`; ProxyManager built through all three `RedisRateLimitConfig` bean methods from a `RedisProperties`; dedup on a plain `LettuceConnectionFactory` + `StringRedisTemplate`; waits by Awaitility (as DeadLetterPublisherKafkaIntegrationTest, via spring-kafka-test, no pom change) with 1-2 s TTL/refill; mock tests untouched, no production code; ADR: none; modules: ingestion-service; rules: GEN-01, GEN-03, GEN-05, GEN-07, GEN-08, GEN-20, GEN-22, GEN-24, ARC-02, SEC-50
NEXT: implementer
