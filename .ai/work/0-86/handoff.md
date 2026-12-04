# Handoff: #0-86

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `auth-service/src/main/java/com/incidentplatform/auth/AuthServiceApplication.java`: `@ComponentScan` and its import
  removed; `@SpringBootApplication(scanBasePackages = {"com.incidentplatform.auth", "com.incidentplatform.shared"},
  exclude = UserDetailsServiceAutoConfiguration.class)`; Javadoc section "Fixed (backlog #0-86)" citing ADR-0073.
- `auth-service/src/test/java/com/incidentplatform/auth/api/AuthApiTestApplication.java`: annotated
  `@org.springframework.boot.test.context.TestComponent`; Javadoc section "Fixed (backlog #0-86)". Not moved; its
  `scanBasePackages` and `@Import` unchanged.
- `auth-service/src/test/java/com/incidentplatform/auth/api/AuthWebMvcTestConfig.java`: `@Fallback` removed from
  `webSliceMfaSessionStatusService` and `webSliceMeterRegistry` (and the import); bean names kept; Javadoc ("How it
  is loaded", the two bean methods) rewritten to say the `@Fallback` was reversed by #0-86.
- `auth-service/src/test/java/com/incidentplatform/auth/repository/AuthRepositoryIntegrationTest.java`: new
  `@Nested class ApplicationScan` with `webSliceConfigurationIsNotLoaded` and `sharedPackageIsScanned`.
- `auth-service/src/test/java/com/incidentplatform/auth/api/ApiKeyDenyByDefaultTest.java`: Javadoc of
  `OpenRouteTestController` and `OpenRouteChain` only.
- `auth-service/src/test/java/com/incidentplatform/auth/ratelimit/PlatformRateLimiterTest.java`: Javadoc of
  `FailClosed.Config` only.
- `.ai/context/architecture.md`: one paragraph under "`shared` is platform-wide policy" on the scan through
  `scanBasePackages` and `@TestComponent` on a test `@SpringBootConfiguration` (ADR-0073).
- No endpoint, topic, migration, config key or dependency changed.

## How to verify
- `./mvnw -q test -pl auth-service -am -Dtest=AuthRepositoryIntegrationTest`: `ApplicationScan` (2 tests) in the
  application's own context. Run before the production change (only the test added), the class reported 154 tests,
  1 failure, with `sharedPackageIsScanned` passing; after the change, 154 tests, 0 failures.
- `./mvnw -q verify -pl auth-service -am`: exit 0 on commit 7629df46 (all `@WebMvcTest` slices in `auth.api`,
  `ApiKeyDenyByDefaultTest`, `IntrospectionTokenDenyByDefaultTest`, `PlatformRateLimiterTest`,
  `AuthRepositoryIntegrationTest`, JaCoCo check).

## Tests changed and why
- No assertion of an existing test changed. `ApiKeyDenyByDefaultTest` and `PlatformRateLimiterTest` changed in Javadoc
  only. `AuthWebMvcTestConfig` (a test helper, not a test) lost `@Fallback` on two beans. The `@Fallback` existed so
  the real beans won in `AuthRepositoryIntegrationTest` while it loaded this configuration. That context no longer
  loads it (`ApplicationScan#webSliceConfigurationIsNotLoaded`), and in the slices each bean is the only candidate.
  Every slice stayed green without it.

## Deliberately out of scope
- The six other services' `@ComponentScan` on their application classes: a later item (ADR-0073, GEN-24).
- `.ai/decisions/0048-every-route-is-walked-deny-by-default.md` rule 1 (line 25) still gives the plain
  `@ComponentScan` as the reason the walk tests nest their own application. That reason is still true of the six
  other services. ADR-0073's Consequences records that it no longer holds for auth-service. The accepted ADR was
  not edited.

## Noticed, not touched
- None.

## Follow-up needed

## Disputed
