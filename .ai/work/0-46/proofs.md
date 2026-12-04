# Proofs: 0-46

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `ApiKeyServiceTest.CreateApiKey#refusesAlertsIngestOnPersonalKeyForResponder` asserts `BusinessException` with `HttpStatus.FORBIDDEN` and `ErrorCodes.FORBIDDEN`, and no interaction with `userRepository`, `apiKeyRepository`, `authEmailRequestService`, `auditEventPublisher`. On the code before the fix the old switch default allowed `alerts:ingest` to RESPONDER, so the request went on to the creator lookup (unstubbed mock → `ResourceNotFoundException`) and this test fails | test |
| AC2 | `ApiKeyServiceTest.CreateApiKey#createsAlertsIngestPersonalKeyForIngestor`, `#createsAlertsIngestPersonalKeyForAdmin` (saved key's scopes exactly `[alerts:ingest]`), `#refusesAnyScopeButAlertsIngestForIngestor` (INGESTOR + `incidents:read` → 403, nothing stored); `ApiKeyScopeTest#allowedForRole` (INGESTOR rows: only `ALERTS_INGEST` true) | test |
| AC3 | `ApiKeyScopeTest#allowedForRole` (24 rows: 3 roles × 8 scopes), `#tableCoversEveryScope` (literal table equals the enum's, a constant without its row fails), `#unknownRoleGetsNoScope` (every scope × `ROLE_SERVICE`, `ROLE_API_KEY_INTROSPECTION`, `ROLE_UNKNOWN`, `null`, short-form `ADMIN`); `ApiKeyScope` class Javadoc "Which roles may hold a scope" says the table is kept by hand to match the endpoints' rules | test + Javadoc |
| AC4 | `ApiKeyServiceTest.CreateApiKey#refusesWholeRequestWhenOneScopeIsRefused` (RESPONDER, `[incidents:read, alerts:ingest]` → 403, no save, no lock, no email, no audit) | test |
| AC5 | `ApiKeyLookupServiceImplTest#personalKeyLosesScopeItsOwnersRolesNoLongerAllow` (RESPONDER owner, stored `[incidents:read, alerts:ingest, teams:write]` → scopes exactly `[incidents:read]`), `#personalKeyOfAdminKeepsAllItsScopes`, `#personalKeyDropsUnknownStoredScopeName`, `#tenantKey` (TENANT key keeps `[alerts:ingest, teams:write]` under `ROLE_RESPONDER`); `ApiKeyScopeTest#allowedScopeNames` | test |
| AC6 | `README.md` "Infrastructure Hardening", API keys bullet: "A personal key carries no scope beyond its owner's role (backlog #0-46, ADR-0071) …" | docs |

Test run (implementer): `./mvnw -q test -pl auth-service -am -Dtest=ApiKeyScopeTest,ApiKeyServiceTest,ApiKeyLookupServiceImplTest`
— passed (`ApiKeyScopeTest`: 35 tests). The full gate's log is the autopilot's, `.ai/runs/0-46/`.
