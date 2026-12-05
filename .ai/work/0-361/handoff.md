# Handoff: 0-361

## Changed
- auth-service/src/test/java/com/incidentplatform/auth/support/AuthTestKeys.java (new): composed `@TestPropertySource` with both dev-only keys on one line, one secret-scan allow marker.
- auth-service/src/test/java/com/incidentplatform/auth/support/AuthTestKeysTest.java (new): keys plus own `jwt.*` apply; same in a `@Nested` OVERRIDE class.
- auth-service/src/test/java/com/incidentplatform/auth/support/AuthTestKeysOnlySourceTest.java (new): scans `src/test/java` for a literal key outside AuthTestKeys, lower bound of 60 `*Test.java`, positive and negative control for the detector.
- 15 classes under `auth.api` and `AuthRepositoryIntegrationTest`: the two key lines (and their comments) replaced by `@AuthTestKeys`; `ApiKeyDenyByDefaultTest.OpenRoute` carries it too (OVERRIDE). AuthRepositoryIntegrationTest's all-`A` keys are gone, no exception kept.

## How to verify
- `./mvnw test -pl auth-service -am` (whole module; passed in this run).
- `git grep -n -e "encryption-key" -e "allow: dev-only" -- auth-service/src/test` lists only the new files once they are added.

## Tests changed and why
- The 16 existing classes changed only their key configuration (AC1, AC5); no assertion touched.

## Deliberately out of scope
- Other services' test keys.

## Noticed, not touched
- none

## Follow-up needed

## Disputed
