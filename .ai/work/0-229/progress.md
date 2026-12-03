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
- [implementer r0] commits a51acb5f; 5 files (3 new tests, handoff, proofs); tests: DeduplicationServiceRedisIntegrationTest, RateLimitingServiceRedisIntegrationTest, AuthFailureRateLimiterRedisIntegrationTest (12 tests pass); `./mvnw -q verify -pl ingestion-service -am` passed; Awaitility resolved, so no poll helper was written
- [implementer rules] GEN-01: each AC behaviour has its own test: the TTL expiry (notDuplicateOnceTtlExpired), release (releaseDedupKeyMakesNextCheckNew), the N+1 refusals, refill (tenantBucketRefills, unblockedAfterRefill) and isolation (sameFingerprintOtherTenantIsNotDuplicate, otherTenantUnaffected, otherIpNotBlocked)
- [implementer rules] GEN-03: the tests assert the returned booleans, `RateLimitResult` equality with tenantLimited/ipLimited/permit, and exact counter values
- [implementer rules] GEN-05: DeduplicationServiceRedisIntegrationTest#sameFingerprintOtherTenantIsNotDuplicate, RateLimitingServiceRedisIntegrationTest#otherTenantUnaffected, AuthFailureRateLimiterRedisIntegrationTest#otherIpNotBlocked
- [implementer rules] GEN-07: flushall in each @BeforeEach and a new SimpleMeterRegistry per test; the waits are Awaitility atMost(5s), with no Thread.sleep; refill is 1 per 2 s, so no token returns during the 3 calls; the dedup tests other than the expiry test use a 5 min TTL
- [implementer rules] GEN-08: the existing tests are unchanged (not in the diff)
- [implementer rules] GEN-20: each new class's Javadoc names backlog #0-229, says what the mocks cannot show, and names the @CircuitBreaker fallbacks it does not claim
- [implementer rules] GEN-22: `<Class>RedisIntegrationTest`, each in its tested class's package (ratelimit, service)
- [implementer rules] GEN-24: the diff has only the 3 new test files and .ai/work/0-229; no src/main and no pom
- [implementer rules] ARC-02: the ProxyManager comes from the RedisRateLimitConfig bean methods (connect() in both rate-limit tests); waits use Awaitility as in DeadLetterPublisherKafkaIntegrationTest; the container setup follows PlatformRateLimiterTest
- [implementer rules] SEC-50: not applicable: no dependency or pom change; Awaitility is already on the test classpath
NEXT: tests
