# Proofs: 0-73

Each acceptance criterion and the evidence that shows it (`.ai/rules/acceptance.md`). No pasted logs and
no secrets: the full output is in `.ai/runs/<item>/` (gitignored), named here.

| Criterion | Evidence | Kind |
|---|---|---|
| AC1 | `AuthApiDocsDisabledByDefaultTest`, `IngestionApiDocsDisabledByDefaultTest`, `IncidentApiDocsDisabledByDefaultTest`, `NotificationApiDocsDisabledByDefaultTest`, `OncallApiDocsDisabledByDefaultTest`, `PostmortemApiDocsDisabledByDefaultTest`: `#apiDocsAnswer404` asserts `GET /v3/api-docs` without a token is 404; `#swaggerUiAnswers404` asserts `GET /swagger-ui/index.html` and `GET /swagger-ui.html` are 404; `#bothKeysAreFalseInApplicationYml` asserts the `application.yml` property source holds `false` for both keys and the Environment resolves both to `false`; positive control `WhenEnabled#docsAreServed` (both keys `true`): `/v3/api-docs` 200 and describes a path of the service, `/swagger-ui/index.html` 200, `/swagger-ui.html` redirects to it | test |
| AC2 | `OpenApiDocumentTest#apiDocs_describesPostmortemEndpoints` with `springdoc.api-docs.enabled=true` and `springdoc.swagger-ui.enabled=true`: 200, title, `/api/v1/postmortems` summary, review endpoint, bearer scheme (assertions unchanged) | test |
| AC3 | `docker/docker-compose.yml`: both variables `"true"` on the six services' `environment`; `k8s/overlays/dev/kustomization.yml`: `app-config` patch adding both as `"true"`; `k8s/base`, staging and prod overlays add neither (base comment has no uppercase variable name). Render: `kubectl kustomize k8s/overlays/dev` / `k8s/overlays/prod`, not run in this session (kubectl not allowed); CI's validate-k8s-manifests renders every overlay | review / CI |

Test run (implementer, targeted): `./mvnw -q test -pl postmortem-service,incident-service,ingestion-service,notification-service,oncall-service,auth-service -am -Dtest=*ApiDocsDisabledByDefaultTest,OpenApiDocumentTest -Dsurefire.failIfNoSpecifiedTests=false` — PASS, 25 tests (6 x 4 + 1), per the surefire XML reports. The full gate log is the autopilot's, `.ai/runs/0-73/tests-r0.log`.
