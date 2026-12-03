# Proofs: 0-229

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `DeduplicationServiceRedisIntegrationTest#newAlertThenDuplicateWithinTtl` asserts false then true for the same tenant and fingerprint (a different alert id), and `dedup.duplicates.rejected` == 1. `#notDuplicateOnceTtlExpired` asserts duplicate within the 1 s TTL, then awaits (at most 5 s) until it is not. `#sameFingerprintOtherTenantIsNotDuplicate` asserts the same fingerprint under a second tenant is not a duplicate, while the first tenant's mark still holds | test (Testcontainers `redis:8-alpine`) |
| AC2 | `DeduplicationServiceRedisIntegrationTest#releaseDedupKeyMakesNextCheckNew`: false, true, `releaseDedupKey`, false. Uses a 5 min TTL, so only the release can make the last check false | test |
| AC3 | `RateLimitingServiceRedisIntegrationTest#tenantBucketRefusesPastCapacity`: 3 permitted, the 4th equals `RateLimitResult.tenantLimited(tenant)`, `rate_limit.tenant.rejected` == 1. `#ipBucketRefusesPastCapacity`: 3 permitted, the 4th equals `ipLimited(ip)`, `rate_limit.ip.rejected` == 1. `#tenantBucketRefills`: refused, then permitted again within a bounded 5 s wait (refill 1 per 2 s). `#otherTenantUnaffected`: another tenant is permitted | test |
| AC4 | `AuthFailureRateLimiterRedisIntegrationTest#blockedAfterCapacityFailures`: `isBlocked` false before each of 3 `recordFailure` calls, true after, and the `rate_limit.auth_failure.ip.rejected` counter goes from 0 to 1. `#unblockedAfterRefill`: false again within a bounded 5 s wait. `#otherIpNotBlocked`: a second IP is not blocked. `#isBlockedConsumesNothing`: 10 checks do not block, and the 3 failures are still needed | test |
| AC5 | `@BeforeAll connect()` of `RateLimitingServiceRedisIntegrationTest` and `AuthFailureRateLimiterRedisIntegrationTest`: `new RedisRateLimitConfig()` then `rateLimitRedisClient(props)`, `rateLimitRedisConnection(client)`, `rateLimitProxyManager(connection)`. The test has no `LettuceBasedProxyManager` builder of its own | test code |
| AC6 | `DeduplicationServiceTest`, `RateLimitingServiceTest` and `AuthFailureRateLimiterTest` are not in the diff, and no `pom.xml` is in the diff. The waits are Awaitility `atMost(5 s)` with a 1 s TTL or a 2 s refill. `./mvnw -q verify -pl ingestion-service -am` ended without an error | command |

Test run: `./mvnw -q verify -pl ingestion-service -am` passed in the implementer's round 0. The 3 new classes ran
4 tests each, 0 failures (surefire reports). The authoritative log is the gate's `.ai/runs/0-229/tests-r0.log`.
