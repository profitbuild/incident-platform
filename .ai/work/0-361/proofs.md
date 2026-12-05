# Proofs: 0-361

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `AuthTestKeysOnlySourceTest#noTestSourceSetsALiteralKey` (no copy elsewhere); one line in `AuthTestKeys.java` | test |
| AC2 | `AuthTestKeysOnlySourceTest#noTestSourceSetsALiteralKey` and `#detectorFlagsALiteralAndIgnoresAPlaceholder` | test |
| AC3 | `AuthTestKeysTest#keysAndOwnPropertiesApply`, `AuthTestKeysTest.Overridden#keysApplyUnderOverride`, `ApiKeyDenyByDefaultTest.OpenRoute` | test |
| AC4 | `./mvnw -q test -pl auth-service -am` | test |
| AC5 | `AuthRepositoryIntegrationTest` on `@AuthTestKeys`; no exception in the scan | test |

Test run: `./mvnw -q test -pl auth-service -am` — PASS (surefire reports under `auth-service/target/surefire-reports`).
