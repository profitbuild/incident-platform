# #0-86 Integration tests load the web-slice test configuration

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
- [start] started by start-item.sh; branch `refactor/0-86-integration-tests-web-slice-config`; base `b2ebf3937b2c55b3408e17b9ef9d4d6d6d51cc7a`
NEXT: architect
- [architect] plan: AuthServiceApplication to @SpringBootApplication(scanBasePackages auth+shared, exclude UserDetailsServiceAutoConfiguration) without @ComponentScan; AuthApiTestApplication gets @TestComponent (Boot's filter does not drop a @SpringBootConfiguration); nested ApplicationScan test in AuthRepositoryIntegrationTest for AC1/AC2; @Fallback workaround and leak comments updated; ADR: 0073 (Proposed); modules: auth-service, root; rules: GEN-01, GEN-06, GEN-08, GEN-20, GEN-24, ARC-03, ARC-05, SEC-10, SEC-12, SEC-14, DOC-01, DOC-10, DOC-11
NEXT: implementer
- [implementer r0] commits 7629df46 (+ records); 7 files; tests: AuthRepositoryIntegrationTest.ApplicationScan (red before the fix: 154 run, 1 failure; green after), ./mvnw -q verify -pl auth-service -am exit 0
- [implementer rules] GEN-06: ApplicationScan#webSliceConfigurationIsNotLoaded ran red on the code before the fix (test-only run, 1 failure of 154)
- [implementer rules] GEN-01: AuthRepositoryIntegrationTest ApplicationScan#webSliceConfigurationIsNotLoaded (fails if @ComponentScan or a leaking test application returns) and #sharedPackageIsScanned (fails if shared is no longer scanned or shared's default chain is registered)
- [implementer rules] GEN-03: ApplicationScan asserts bean counts, AopUtils target class, Mockito.mockingDetails(...).isMock() false, instance identity, exact chain bean name
- [implementer rules] GEN-08: no assertion changed; ApiKeyDenyByDefaultTest/PlatformRateLimiterTest Javadoc only; AuthWebMvcTestConfig @Fallback removal recorded in handoff.md "Tests changed and why"
- [implementer rules] GEN-20: AuthServiceApplication.java Javadoc "Fixed (backlog #0-86)"; AuthApiTestApplication.java "Fixed (backlog #0-86)"; AuthWebMvcTestConfig bean Javadoc says the @Fallback was reversed
- [implementer rules] GEN-24: only auth-service and .ai/context/architecture.md; six other services untouched
- [implementer rules] ARC-03: shared unchanged; still scanned (sharedPackageIsScanned)
- [implementer rules] ARC-05: follows ADR-0073 decision 1-3; ADR-0048 left as is (its rule still holds for the six other services), noted in handoff
- [implementer rules] SEC-10: not applicable: no endpoint added or changed
- [implementer rules] SEC-12: no chain changed; sharedPackageIsScanned asserts the only SecurityFilterChain is securityFilterChain
- [implementer rules] SEC-14: ApiKeyDenyByDefaultTest green in verify, assertions unchanged
- [implementer rules] DOC-01: .ai/context/architecture.md paragraph after "Changing `shared` changes all 7 services"; ADR-0073 by the architect
- [implementer rules] DOC-10: ApiKeyDenyByDefaultTest OpenRouteTestController/OpenRouteChain and PlatformRateLimiterTest FailClosed.Config Javadoc rewritten; git grep of ComponentScan in auth-service/.ai/context finds no stale current claim
- [implementer rules] DOC-11: AuthWebMvcTestConfig class and bean Javadoc, AuthApiTestApplication and AuthServiceApplication Javadoc describe the new behaviour
NEXT: tests
- [blocked] NEEDS_HUMAN: the verifier could not settle 2 claims (ver-b9a7449d, ver-9c34e863); the owner accepts them by resuming with acceptUnverifiable
NEXT: owner
- [review r1] general APPROVE · architecture APPROVE · security APPROVE · performance APPROVE · docs APPROVE; tests PASS (auth-service)
- [blocked] NEEDS_HUMAN: the verifier could not settle 2 claims of run 20261204-181850 (ver-ea96cf8d, ver-7f620d0c; new ids, so the earlier acceptUnverifiable ids do not match); the owner accepts them by resuming with acceptUnverifiable
NEXT: owner
- [review r1] general APPROVE · architecture APPROVE · security APPROVE · performance APPROVE · docs APPROVE; tests PASS (auth-service), run 20261204-184150
- [blocked] NEEDS_HUMAN: the verifier could not settle 2 claims of run 20261204-184150 (ver-6462aa04, ver-1cecb4aa; new ids every run); the owner accepts them by resuming with acceptUnverifiable
NEXT: owner
