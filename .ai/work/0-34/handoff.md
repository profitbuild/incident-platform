# Handoff: 0-34

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `shared/src/main/java/com/incidentplatform/shared/security/ServiceTokenProvider.java`:
  - constructor gains a third parameter `MeterRegistry meterRegistry` (null-checked); it binds a private
    `Metrics extends CacheMeterBinder<ServiceTokenProvider>` with `CACHE_NAME = "service-token"` and `Tags.empty()`.
  - five `LongAdder`s (hits, misses, puts, evictions, skippedPuts) for `tokensByTenant` only. Meters:
    `cache.gets{result=hit}`, `cache.gets{result=miss}`, `cache.puts`, `cache.evictions`, `cache.size`
    (from `CacheMeterBinder`) and `cache.puts.skipped` (`FunctionCounter` in `bindImplementationSpecificMetrics`).
  - `getToken` fast path: hit. `refreshAndGet`: hit when the double check finds a valid holder; miss after the
    double check, before `generateServiceToken`; evictions += size before − size after `removeIf`; put on the put
    branch; skipped put on the else branch (the WARN line is unchanged).
  - `getPurposeToken` / `refreshPurposeToken` unchanged, no counter.
  - class Javadoc: new section "Metrics (backlog #0-34)"; `refreshAndGet` Javadoc says where hit and miss are counted.
- `shared/src/test/java/com/incidentplatform/shared/security/ServiceTokenProviderTest.java`: the two
  `new ServiceTokenProvider(...)` calls take a `SimpleMeterRegistry`; new `@Nested class Metrics` with 5 tests.
- No bean definition, config key, endpoint, topic or migration changed. Every service has
  `spring-boot-starter-actuator`, whose `MeterRegistry` Spring autowires into the single public constructor.

## How to verify
- `./mvnw -q test -pl shared -am -Dtest=ServiceTokenProviderTest` — 21 tests, 0 failures (seen in
  `shared/target/surefire-reports/TEST-com.incidentplatform.shared.security.ServiceTokenProviderTest.xml`).
- `./mvnw verify -pl shared,service-parent,auth-service,ingestion-service,incident-service,notification-service,escalation-service,postmortem-service,oncall-service`
  — the Spring wiring in all 7 services (AC6). Not run by the implementer; left to the test gate.

## Tests changed and why
- `ServiceTokenProviderTest#setUp` and `TokenCaching#usesServiceExpirationMs`: each `new ServiceTokenProvider(...)`
  gains a `SimpleMeterRegistry` argument, because AC6 makes the constructor take the `MeterRegistry`. No assertion
  changed.

## Deliberately out of scope
- Prometheus alert on `cache.puts.skipped`: not asked by AC1–AC6.
- Moving the cache to Caffeine: backlog #0-33.
- Metrics for the purpose-token map: excluded by AC1.

## Noticed, not touched

## Follow-up needed

## Disputed
