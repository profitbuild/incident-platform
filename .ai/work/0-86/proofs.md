# Proofs: #0-86

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `AuthRepositoryIntegrationTest.ApplicationScan#webSliceConfigurationIsNotLoaded` asserts no bean of `AuthApiTestApplication` or `AuthWebMvcTestConfig`, exactly one `TokenRevocationChecker` whose target class is `TokenRevocationService`, and exactly one `MfaSessionStatusService`, not a Mockito mock and the same instance as the autowired one. On the code before the fix (test only) the class ran 154 tests with 1 failure, and the other new test passed | test |
| AC2 | `AuthRepositoryIntegrationTest.ApplicationScan#sharedPackageIsScanned` asserts, in the context rooted at `AuthServiceApplication`, one `GlobalExceptionHandler` (`shared.exception`), the `AuditOutbox` of `shared.audit` (a package the slice application never scanned), and that the only `SecurityFilterChain` is `securityFilterChain` (SecurityConfig's; shared's default backed off) | test |
| AC3 | `./mvnw -q verify -pl auth-service -am` exit 0 on 7629df46; no assertion of a slice, `ApiKeyDenyByDefaultTest` or `AuthRepositoryIntegrationTest` changed (`git diff b2ebf393..HEAD -- auth-service/src/test` changes only Javadoc, the new nested class and `AuthWebMvcTestConfig`'s annotations) | command |

Test run: `./mvnw -q verify -pl auth-service -am` — PASS (exit 0), `AuthRepositoryIntegrationTest` 154 tests 0
failures; the implementer could not write the output to a file (no redirection allowed), so the full log is the test
gate's, `.ai/runs/0-86/tests-r0.log`.
