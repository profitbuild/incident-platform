# #0-46 Personal API keys can be granted scopes their owner's role does not allow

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
- [start] started by start-item.sh; branch `fix/0-46-personal-key-scope-role-check`; base `e9177d8b2e6ac8bea47db3904bdf1fb88146b5e3`
NEXT: architect
- [architect] plan: a role list per ApiKeyScope constant (alerts:ingest ADMIN/INGESTOR, teams:write ADMIN, rest ADMIN/RESPONDER) and one ApiKeyScope method used by ApiKeyService at creation (whole request 403) and by ApiKeyLookupServiceImpl at use (personal key's scopes filtered by owner's current roles, unknown names dropped), Javadoc of ApiKeyAccess/ApiKeyIntrospectionService updated, README Infrastructure Hardening; ADR: 0071 (Proposed); modules: auth-service, root; rules: SEC-14, SEC-11, SEC-31, GEN-06, GEN-01, GEN-03, GEN-24, ARC-02, ARC-05, DOC-01, DOC-10, DOC-11
NEXT: implementer
- [implementer r0] commit 83f562b2; 9 files (ApiKeyScope, ApiKeyService, ApiKeyLookupServiceImpl, Javadoc of ApiKeyIntrospectionService/ApiKeyAccess, README, 3 test classes); tests: ApiKeyScopeTest (new), ApiKeyServiceTest, ApiKeyLookupServiceImplTest — passed locally
- [implementer rules] SEC-14: ApiKeyLookupServiceImpl.buildPrincipal filters PERSONAL scopes through ApiKeyScope.allowedScopeNames, TENANT keeps apiKey.getScopes() (ApiKeyLookupServiceImplTest#tenantKey, #personalKeyLosesScopeItsOwnersRolesNoLongerAllow)
- [implementer rules] SEC-11: ApiKeyScope constants use SecurityRoles.ROLE_* (full form); ApiKeyScopeTest#unknownRoleGetsNoScope asserts the short form ADMIN is refused
- [implementer rules] SEC-31: no log line added; ApiKeyScope.allowedScopeNames never throws, so no exception message quotes stored data
- [implementer rules] GEN-06: ApiKeyServiceTest.CreateApiKey#refusesAlertsIngestOnPersonalKeyForResponder (old switch default allowed ALERTS_INGEST to RESPONDER)
- [implementer rules] GEN-01: ApiKeyScopeTest (#allowedForRole 24 rows, #tableCoversEveryScope, #unknownRoleGetsNoScope, #allowedForAnyRole, #allowedScopeNames), ApiKeyLookupServiceImplTest PERSONAL/TENANT split
- [implementer rules] GEN-03: refusal tests assert status + ErrorCodes.FORBIDDEN and no interaction with userRepository/apiKeyRepository/email/audit; lookup tests assert principal.scopes() with containsExactly
- [implementer rules] GEN-24: diff limited to the plan's files; fromScopeName reuses the new byScopeName lookup in the same class (one lookup)
- [implementer rules] ARC-02: the rule lives only in ApiKeyScope (allowedForRole/allowedForAnyRole/allowedScopeNames), used by ApiKeyService.createApiKey and ApiKeyLookupServiceImpl.buildPrincipal
- [implementer rules] ARC-05: ADR-0012 route/role checks untouched; PERSONAL keys still introspect inactive (ApiKeyIntrospectionService code unchanged); ADR-0071 followed
- [implementer rules] DOC-01: README.md Infrastructure Hardening, API keys bullet
- [implementer rules] DOC-10: ApiKeyIntrospectionService class Javadoc, ApiKeyAccess "Scope and role", ApiKeyScope constants' "Available to RESPONDER+" replaced
- [implementer rules] DOC-11: ApiKeyLookupServiceImpl class Javadoc, ApiKeyService.createApiKey bullet, ApiKeyScope.allowedForRole and "Adding a new scope" step 2
NEXT: tests
