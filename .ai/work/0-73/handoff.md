# Handoff: 0-73

Facts only. No reasoning about why the change is good: reviewers judge it themselves. Updated by the
implementer after every round.

## Changed
- `auth-service`, `ingestion-service`, `incident-service`, `notification-service`, `oncall-service`,
  `postmortem-service` `src/main/resources/application.yml`: new top-level `springdoc.api-docs.enabled: false` and
  `springdoc.swagger-ui.enabled: false` (literals), with a comment citing backlog #0-73 / ADR-0074. escalation-service
  unchanged (no springdoc).
- New tests, one per service, in its `api` test package: `AuthApiDocsDisabledByDefaultTest`,
  `IngestionApiDocsDisabledByDefaultTest`, `IncidentApiDocsDisabledByDefaultTest`,
  `NotificationApiDocsDisabledByDefaultTest`, `OncallApiDocsDisabledByDefaultTest`,
  `PostmortemApiDocsDisabledByDefaultTest`. Each: `@WebMvcTest` with the service's real `SecurityConfig`,
  `@ImportAutoConfiguration` of `SharedSecurityAutoConfiguration`, `SpringDocConfiguration`,
  `SpringDocConfigProperties`, `SpringDocWebMvcConfiguration`, `SwaggerConfig`, `SwaggerUiConfigProperties`,
  `SwaggerUiOAuthProperties`; no `springdoc.*` test property in the outer class; a `@Nested WhenEnabled` sets both
  keys to `true` as the positive control. Five use a nested `@TestComponent @SpringBootApplication TestApplication`
  (root package scan, as each `<Service>DenyByDefaultTest`) via `@ContextConfiguration`; auth uses
  `@WebMvcTest(TenantSettingsController.class)` with the existing `AuthApiTestApplication` (as
  `TenantSettingsControllerSecurityTest`, mocked `JwtUtils`).
- `postmortem-service/.../api/OpenApiDocumentTest.java`: `springdoc.api-docs.enabled=true` and
  `springdoc.swagger-ui.enabled=true` added to `@TestPropertySource`; Javadoc updated. Assertions unchanged.
- `docker/docker-compose.yml`: `SPRINGDOC_API_DOCS_ENABLED: "true"` and `SPRINGDOC_SWAGGER_UI_ENABLED: "true"` on
  auth, ingestion, incident, notification, postmortem and oncall-service (not escalation-service).
- `k8s/overlays/dev/kustomization.yml`: new patch on ConfigMap `app-config`, `op: add` of
  `/data/SPRINGDOC_API_DOCS_ENABLED` and `/data/SPRINGDOC_SWAGGER_UI_ENABLED` = `"true"`.
- `k8s/base/infrastructure/app-config.yml`: comment only (no data key; the comment does not contain the uppercase
  variable names). Staging and prod overlays unchanged.
- `postmortem-service/.../config/OpenApiConfig.java`: Javadoc only. `postmortem-service/pom.xml`: comment text only,
  no element changed.
- `owasp-suppressions.xml`: DOMPurify block comment and `<notes>` text only; the `<suppress>` element, its `until`,
  `packageUrl` and CVEs unchanged.
- `README.md`: Tech Stack "API Docs" line; Infrastructure Hardening > Application gains the control "API docs off
  by default"; the #0-73 line under "Not done yet" > Application removed; Step 2 gains an optional
  `application-local.yml` snippet enabling the two keys.
- Not changed: `shared` (`PUBLIC_PATHS`, `SharedSecurityAutoConfiguration`, `JwtAuthFilter`), every
  `SecurityFilterChain`, every POM element.

## How to verify
- `./mvnw -q test -pl postmortem-service,incident-service,ingestion-service,notification-service,oncall-service,auth-service -am -Dtest=*ApiDocsDisabledByDefaultTest,OpenApiDocumentTest -Dsurefire.failIfNoSpecifiedTests=false`
  — run in this round: each `<Service>ApiDocsDisabledByDefaultTest` 4 tests, 0 failures (surefire XML);
  `OpenApiDocumentTest` 1 test, 0 failures.
- AC3, not run here (kubectl is not allowed in this session): `kubectl kustomize k8s/overlays/dev` shows both
  variables as `"true"` in `app-config`; `kubectl kustomize k8s/overlays/prod | grep SPRINGDOC` (and staging, base)
  prints nothing. CI's validate-k8s-manifests job renders and validates every overlay.
- The full `./mvnw verify` of the six modules was not run in this session; the autopilot's gate runs it.

## Tests changed and why
- `OpenApiDocumentTest` (postmortem-service): gains `springdoc.api-docs.enabled=true` and
  `springdoc.swagger-ui.enabled=true`; every assertion kept. AC1 makes the packaged default off, so without the two
  properties `/v3/api-docs` answers 404; AC2 asks for exactly this test with the two properties set.

## Deliberately out of scope
- Removing the springdoc paths from `PUBLIC_PATHS` / a 401 when disabled: owner's Q1 on #0-73 (ADR-0074,
  Alternatives).

## Noticed, not touched
- (none)

## Follow-up needed

## Disputed
