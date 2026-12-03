# Handoff: 0-229

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `ingestion-service/src/test/java/com/incidentplatform/ingestion/service/DeduplicationServiceRedisIntegrationTest.java`
  (new): `DeduplicationService` on a Testcontainers `redis:8-alpine`, through a `LettuceConnectionFactory` +
  `StringRedisTemplate`; 4 tests.
- `ingestion-service/src/test/java/com/incidentplatform/ingestion/ratelimit/RateLimitingServiceRedisIntegrationTest.java`
  (new): `RateLimitingService` on `redis:8-alpine`; the `ProxyManager` comes from `RedisRateLimitConfig`'s
  `rateLimitRedisClient` / `rateLimitRedisConnection` / `rateLimitProxyManager`; 4 tests.
- `ingestion-service/src/test/java/com/incidentplatform/ingestion/ratelimit/AuthFailureRateLimiterRedisIntegrationTest.java`
  (new): `AuthFailureRateLimiter` on `redis:8-alpine`, same `RedisRateLimitConfig` wiring; 4 tests.
- No file under `src/main`, no `pom.xml`, no existing test changed.
- Waits use `org.awaitility.Awaitility.await().atMost(5 s).pollInterval(100 ms)`; Awaitility resolved on
  ingestion's test classpath without a pom change (the test compile and run succeeded), so no hand-written poll helper.
- Two deviations from the plan's step details:
  - In `DeduplicationServiceRedisIntegrationTest`, only `notDuplicateOnceTtlExpired` uses the 1 s TTL. The duplicate,
    tenant and release tests use a 5 min TTL, so a mark cannot expire between two calls.
  - In `RateLimitingServiceRedisIntegrationTest`, the tenant tests use a fresh IP per call and the IP test a fresh
    tenant per call, so only one bucket can run out in each test. The refill and other-tenant checks call from an IP
    that has not called before.

## How to verify
- `./mvnw -q test -pl ingestion-service -am -Dtest=DeduplicationServiceRedisIntegrationTest,RateLimitingServiceRedisIntegrationTest,AuthFailureRateLimiterRedisIntegrationTest`
  (Docker running): 12 tests, 0 failures, as seen in the surefire reports of this round.
- `./mvnw -q verify -pl ingestion-service -am`: ended without an error in this round (JaCoCo report written).

## Tests changed and why
- None.

## Deliberately out of scope
- The `@CircuitBreaker` fail-open paths (`isDuplicateFallback`, `releaseDedupKeyFallback`, `tryConsumeFallback`,
  `isBlockedFallback`, `recordFailureFallback`): the new tests call the methods directly. These paths stay covered by
  `DeduplicationServiceTest`, `RateLimitingServiceTest` and `AuthFailureRateLimiterTest` (AC6).

## Noticed, not touched
- None.

## Follow-up needed

## Disputed
- None.
