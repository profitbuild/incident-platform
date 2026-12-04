# Proofs: 0-14

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `OncallScheduleControllerSecurityTest.BySlackEndpoint#returns403ForResponder`, `#returns403ForIngestor`, `#returns403ForUserWithoutRole`; `OncallServiceTokenAuthenticationTest#bySlackResponderTokenIsForbidden`, `#bySlackTokenWithoutRoleIsForbidden` | test |
| AC2 | `BySlackEndpoint#returns200ForService`, `#returns204ForAdmin`; `OncallServiceTokenAuthenticationTest#bySlackServiceTokenReachesTheController` | test |
| AC3 | `SecurityConfig` matcher; `ServiceRole#findBySlackUserId_returns204ForService` unchanged and green; no "authenticated only" left for /by-slack | diff, test |
| AC4 | README "Infrastructure Hardening" > Application, Service identity bullet | diff |

Test run: `./mvnw -q test -pl oncall-service -am -Dtest=...` — PASS (run by the implementer, no log file kept).
