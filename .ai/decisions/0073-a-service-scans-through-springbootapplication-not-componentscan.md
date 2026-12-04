# ADR-0073: A service's scan is `@SpringBootApplication(scanBasePackages)`, and a test application carries `@TestComponent`

- **Status:** Proposed
- **Backlog:** #0-86 (auth-service); the six other services with an explicit `@ComponentScan` are a later item
- **Date:** 2026-12-04
- **Author:** architect agent (autopilot run 20261204-175401)
- **Reversible:** yes (the application class's annotations and test code; no API, event, migration or dependency)

## Context

`AuthServiceApplication` declares `@ComponentScan("com.incidentplatform.auth", "com.incidentplatform.shared")` next to
`@SpringBootApplication`. A directly present `@ComponentScan` replaces the one `@SpringBootApplication` carries, and
with it Boot's two exclude filters: `TypeExcludeFilter` (through which a test context's `TestTypeExcludeFilter` drops
`@TestConfiguration`/`@TestComponent` classes and classes nested in tests) and `AutoConfigurationExcludeFilter` (which
keeps `SharedSecurityAutoConfiguration` from being scanned as a plain `@Configuration` as well as auto-configured).
So a `@SpringBootTest` (`AuthRepositoryIntegrationTest`) scans the test sources: `AuthApiTestApplication`, which
`@Import`s `AuthWebMvcTestConfig`, and with it the slice's `@Primary` no-op `TokenRevocationChecker` and a mock
`MfaSessionStatusService` (#0-83 hit it; worked around with `@Fallback` and bean names of their own). Test classes
carry the scars: `ApiKeyDenyByDefaultTest.OpenRouteChain` is "deliberately not a `@Configuration`",
`PlatformRateLimiterTest.FailClosed.Config` likewise. ADR-0048 rule 1 names the plain `@ComponentScan` as why the walk
tests nest their own application.

`AuthApiTestApplication` is itself a `@SpringBootApplication` in `com.incidentplatform.auth.api`. Boot's filters do
not exclude a `@SpringBootConfiguration` (`TestTypeExcludeFilter` matches only `@TestComponent`-annotated classes and
test classes), so restoring Boot's scan alone still picks it up, and its `@Import` is processed whatever filter applies
to `AuthWebMvcTestConfig`.

## Decision

1. auth-service's application class is `@SpringBootApplication(scanBasePackages = {"com.incidentplatform.auth",
   "com.incidentplatform.shared"}, exclude = UserDetailsServiceAutoConfiguration.class)`, with no `@ComponentScan`
   (the owner's answer on #0-86). `shared`'s auto-configuration (`SharedSecurityAutoConfiguration`) is then loaded
   only as auto-configuration, its `@ConditionalOnMissingBean`s evaluated after the service's own beans.
2. A test-only `@SpringBootConfiguration` in a scanned package (`AuthApiTestApplication`) is also annotated
   `@TestComponent`: `TestTypeExcludeFilter` drops it from every Boot scan, while `@WebMvcTest` still finds it (its
   search for a `@SpringBootConfiguration` applies no exclude filter) and uses it as the slice's root. It stays where
   it is; no `@WebMvcTest` gains a `@ContextConfiguration`.
3. A test asserts it in the application's own context: no bean of `AuthApiTestApplication` or `AuthWebMvcTestConfig`,
   the one `TokenRevocationChecker` is `TokenRevocationService`, `MfaSessionStatusService` is not a mock, and a
   `shared` bean (`GlobalExceptionHandler`) exists.

## Alternatives considered

- **Keep `@ComponentScan` and add Boot's exclude filters to it**: the same result, but a hand copy of what
  `@SpringBootApplication` already declares, to keep in step with Boot; the owner chose `scanBasePackages`.
- **Move `AuthApiTestApplication` out of the scanned packages**: `@WebMvcTest` searches upward from the test's
  package, so the tests in `auth.api` would find `AuthServiceApplication` first; every slice (fourteen classes)
  would need `@ContextConfiguration(classes = …)`. The owner allowed a move only if AC1 shows it must be; it need not.
- **An exclude filter in `AuthServiceApplication` naming test classes**: production code that knows about tests.
- **Drop `shared` from the scan and rely on its auto-configuration**: `shared` ships one auto-configuration;
  `GlobalExceptionHandler`, the audit outbox and the observability beans are found only by the scan (AC2).

## Consequences

- A `@SpringBootTest` of auth-service holds production beans only, plus what the test itself declares; a
  `@TestConfiguration` or a class nested in a test no longer needs to avoid `@Configuration` to stay out.
- `SharedSecurityAutoConfiguration` is no longer component-scanned in auth-service; the other six services still scan
  it until the later item brings them to this ADR (escalation, notification and postmortem first).
- A reviewer flags a new `@ComponentScan` on a service's application class, and a new test `@SpringBootConfiguration`
  under a service's root package without `@TestComponent`.
- ADR-0048 rule 1's reason ("a plain `@ComponentScan` that bypasses the slice filter") no longer holds for
  auth-service; its walk tests keep their nested application, as the item decided.
