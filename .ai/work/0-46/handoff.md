# Handoff: 0-46

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `auth-service/.../domain/ApiKeyScope.java`: each constant takes its allowed roles (`SecurityRoles.ROLE_*`) in its
  constructor: `alerts:ingest` → ADMIN, INGESTOR; `teams:write` → ADMIN; every other scope → ADMIN, RESPONDER.
  `allowedForRole(role)` is `role != null && allowedRoles.contains(role)` (the switch and its default are gone). New:
  `getAllowedRoles()`, `allowedForAnyRole(Collection<String>)` (null/empty → false), static
  `allowedScopeNames(List<String>, Collection<String>)` (keeps allowed names in stored order, drops refused names and
  names with no constant, never throws), private `byScopeName` (now also used by `fromScopeName`). Class and constant
  Javadoc rewritten for the table (hand-kept, checked at creation and at use, ADR-0071).
- `auth-service/.../service/ApiKeyService.java`: `createApiKey`'s PERSONAL loop calls `scope.allowedForAnyRole(principal.roles())`;
  same 403 `FORBIDDEN` `BusinessException` and message, still before the creator lock, counts, save, email, audit.
  Method Javadoc bullet updated.
- `auth-service/.../service/ApiKeyLookupServiceImpl.java`: a PERSONAL key's principal gets
  `ApiKeyScope.allowedScopeNames(apiKey.getScopes(), ownerRoles)`; a TENANT key keeps `apiKey.getScopes()`. No new
  query, no log line. Class Javadoc updated.
- `auth-service/.../service/ApiKeyIntrospectionService.java`, `auth-service/.../config/ApiKeyAccess.java`: Javadoc only
  (the sentences describing the old mapping).
- `README.md` "Infrastructure Hardening", API keys bullet: one added passage on the rule (#0-46, ADR-0071).
- No endpoint, topic, migration or config key changed.

## How to verify
- `./mvnw -q test -pl auth-service -am -Dtest=ApiKeyScopeTest,ApiKeyServiceTest,ApiKeyLookupServiceImplTest` —
  the table per role and scope, creation refusals and grants, the at-use filter, tenant keys unchanged.

## Tests changed and why
- `ApiKeyLookupServiceImplTest#tenantKey`: extended, not weakened. The stored scopes are now
  `[alerts:ingest, teams:write]` and the assertion is `containsExactly` of both (was `[alerts:ingest]`), to show a
  TENANT key under `ROLE_RESPONDER` keeps scopes a RESPONDER's personal key would lose (AC5).

## Deliberately out of scope
- `ApiKeyIntrospectionService` behaviour (PERSONAL keys still introspect inactive, ADR-0004/#0-16), TENANT key rules,
  `CreateApiKeyRequest`: unchanged, as planned.
- Revoking or rewriting stored keys whose scopes their owner no longer qualifies for: refused at use instead (ADR-0071).

## Noticed, not touched
- auth-service's `Role` enum (`auth-service/src/main/java/com/incidentplatform/auth/domain/Role.java:26`) holds only
  `ROLE_ADMIN` and `ROLE_RESPONDER`, so no auth-service user can hold `ROLE_INGESTOR` today; the INGESTOR row of
  `ApiKeyScope`'s table is reachable only by a JWT principal carrying that role (tested at creation with such a
  principal; the creator entity there has no role). Proposed backlog item: decide whether auth-service grants
  `ROLE_INGESTOR` to users (enum value plus data), or document that INGESTOR exists only outside auth-service.

## Follow-up needed

## Disputed
