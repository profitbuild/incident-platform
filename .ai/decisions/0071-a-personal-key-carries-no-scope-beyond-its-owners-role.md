# ADR-0071: A personal API key carries no scope beyond its owner's current roles: a hand-kept table in `ApiKeyScope`, checked at creation and again at use

- **Status:** Proposed
- **Backlog:** #0-46
- **Date:** 2026-12-04
- **Author:** architect agent (autopilot run 20261204-132539)
- **Reversible:** yes

## Context

`ApiKeyScope.allowedForRole` decided which scopes a PERSONAL key may carry, but knew only `ROLE_ADMIN` and
`ROLE_RESPONDER`: a RESPONDER could create a personal key with `alerts:ingest`, which their own token cannot use
(`AlertIngestionController`: `hasRole('INGESTOR') or hasRole('ADMIN')`), and a `ROLE_INGESTOR` owner got no scope.
`ApiKeyService.createApiKey` checked each requested scope against the JWT's roles; `ApiKeyLookupServiceImpl` put
every stored scope in the principal, whatever the owner's roles are now. Latent today (#0-16 answers `active:false`
for personal keys at introspection; auth-service's team routes keep their role check, ADR-0012), real as soon as a
scope guards a route without a role check. The owner decided the open points in the item (2026-12-04): INGESTOR owners
get only `alerts:ingest`; the mapping stays a hand-kept table; stored keys are refused the scope at use, not revoked;
tenant keys are not affected.

## Decision

1. Each `ApiKeyScope` constant names the roles (`SecurityRoles.ROLE_*`) whose owner may hold it, in its constructor:
   `alerts:ingest` → ADMIN, INGESTOR; `teams:write` → ADMIN; every other scope → ADMIN, RESPONDER. A role not in a
   constant's list (`ROLE_SERVICE`, `ROLE_API_KEY_INTROSPECTION`, null, anything unknown) gets that scope never.
   The table is aligned by hand with the rule of the endpoint each scope opens; `ApiKeyScope`'s Javadoc says so.
2. A personal key's scope is allowed when **any** of its owner's roles allows it (the owner's roles are a union).
3. At creation (`ApiKeyService.createApiKey`, PERSONAL only): any refused scope refuses the whole request, 403
   `FORBIDDEN` "Scope '<name>' exceeds your role permissions", before anything is locked, counted or stored.
4. At use (`ApiKeyLookupServiceImpl`, PERSONAL only): the principal's scopes are the stored scopes its owner's
   **current** roles allow; a stored name with no `ApiKeyScope` constant is left out too (fail closed). The key
   stays active, the stored row is not changed. TENANT and integration keys keep their stored scopes unchanged.
5. One method of `ApiKeyScope` decides both places (no second copy of the rule in a service).

## Alternatives considered

- **Derive the mapping from each endpoint's `@PreAuthorize`** (the item's first idea): the scopes open routes in
  other services (ingestion-service), whose annotations auth-service cannot read at runtime; the owner ruled it out.
- **Revoke the stored keys whose scopes their owner no longer qualifies for**: needs a migration or a job, and a
  rule for every later role change; the owner chose refusal at use, which also follows a role change at once.
- **Check only at creation**: a key made before this fix, or before its owner lost a role, keeps the scope.
- **Silently drop the refused scope at creation**: the caller would get a key that does less than asked, without
  being told; a 403 on the whole request keeps creation all-or-nothing.

## Consequences

- A new scope must list its roles in its constant; a scope with no role list is grantable to no personal key.
  A change to an endpoint's role rule must change the table with it (by hand; nothing checks the alignment).
- A role change takes a personal key's scopes away on its next request, and gives them back if the role returns.
- Creation checks the JWT's roles, use the stored owner's: a token older than a role removal may still create a key
  whose scope is then dropped at use. Accepted: what the key can do is decided at use.
- A reviewer recognises a violation as: a scope check in a service that does not go through `ApiKeyScope`, a
  personal key principal built from `apiKey.getScopes()` unfiltered, or a constant without its roles.
