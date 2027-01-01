# ADR-0074: springdoc is off in every packaged configuration; compose, the dev overlay and a local run turn it on by environment

- **Status:** Proposed
- **Backlog:** #0-73
- **Date:** 2026-12-04
- **Author:** architect agent (autopilot run 20261204-194452)
- **Reversible:** yes (two configuration keys per service, two environment variables, tests; no API used by another
  service or the frontend, no event, no migration, no dependency, no change to `shared` or a filter chain)

## Context

springdoc-openapi 2.8.17 (`springdoc-openapi-starter-webmvc-ui`) is a dependency of auth, ingestion, incident,
notification, oncall and postmortem-service, with its defaults (enabled) and no `springdoc.*` key in any
`application.yml`. `SharedSecurityAutoConfiguration.PUBLIC_PATHS` permits `/v3/api-docs/**`, `/swagger-ui/**` and
`/swagger-ui.html` in every chain, so any caller that reaches a service port gets its whole API description, internal
endpoints included. Only the Ingress (routing `/api/v1/*` and `/ws`) hides it outside the cluster. escalation-service
has neither an HTTP API nor springdoc.

A Spring profile cannot carry the switch: nothing under `src/main/resources` may be a profile file or a
profile-specific document (#0-81, ARC-40, `check-packaged-profiles.sh`), and the only profile a deployment sets, `dev`
in the k8s dev overlay, exists to enable incident-service's `/dev/token` (#0-63). The owner's answers on #0-73
(2026-12-04): `PUBLIC_PATHS` stays as it is; the docs are enabled by environment variables in compose and the dev
cluster, and by the gitignored `application-local.yml` for `spring-boot:run`.

## Decision

1. Each service that has springdoc sets, in its `src/main/resources/application.yml`, the literals
   `springdoc.api-docs.enabled: false` and `springdoc.swagger-ui.enabled: false` (no `${VAR:false}` placeholder: an
   environment variable already overrides a packaged key). With them `/v3/api-docs` and `/swagger-ui/index.html`
   answer 404; the permit in `PUBLIC_PATHS` only lets the request reach a dispatcher that has no handler for it.
2. They are turned on only by `SPRINGDOC_API_DOCS_ENABLED=true` and `SPRINGDOC_SWAGGER_UI_ENABLED=true`: in
   `docker/docker-compose.yml`, on each of the six services' `environment`; in `k8s/overlays/dev`, by a patch that adds
   both to the `app-config` ConfigMap, as `SPRING_PROFILES_ACTIVE` is added there; and in a developer's
   `application-local.yml` as the two dotted keys (README "Step 2"). `k8s/base`, staging and prod set neither, so
   their render holds no `SPRINGDOC` string (no comment in base spells it in capitals either).
3. Each of the six services has `<Service>ApiDocsDisabledByDefaultTest` in its `api` test package: a `@WebMvcTest`
   with the service's real `SecurityConfig` and `SharedSecurityAutoConfiguration`, springdoc's api-docs and
   swagger-ui auto-configurations imported explicitly (a plain `@WebMvcTest` loads neither), no `springdoc.*` test
   property, asserting 404 on both paths and that the two keys read `false` from `application.yml`, with a positive
   control (both set to `true`: the document and the UI are served) so the 404 is the keys, not a context that never
   loaded springdoc. One copy per service, no shared test helper (as ADR-0048's walk tests).
4. A new service that adds springdoc adds the two keys, the compose and dev-overlay variables reach it, and it gets
   the same test. Since backlog #0-360 the keys are enforced, not remembered (see "Enforcement" below): a service
   without them does not start.

## Enforcement (backlog #0-360)

`ApiDocsGuard` in `shared` (an `ApplicationListener<ApplicationEnvironmentPreparedEvent>` in `META-INF/spring.factories`,
built like `StructuredLoggingGuard`) refuses to start a service when springdoc is on the class path (found by the name
of `org.springdoc.core.configuration.SpringDocConfiguration`, with no dependency of `shared` on springdoc) and
`springdoc.api-docs.enabled` or `springdoc.swagger-ui.enabled` has no value, or a blank one, in any property source
(environment-variable spellings included). Any explicit value passes, `true` included, so compose, the dev overlay and
`application-local.yml` are unchanged; without springdoc (escalation-service) it does nothing. The six services'
`application.yml` and tests do not change. This checks the two keys instead of a reviewer's memory. Chosen over:

- **A, change springdoc's default to off from `shared`**: it reverses decision 1, which keeps the literal in each
  service's `application.yml`, and it would hide the choice from whoever reads the service.
- **B, a test**: a test per service does not see a seventh service, and a test in `shared` that reads its sibling
  modules depends on paths outside its module.

The guard fails closed, as `StructuredLoggingGuard` does, and its message names the keys, never a value.

## Alternatives considered

- **Drop the springdoc paths from `PUBLIC_PATHS`, or permit them only when springdoc is enabled**: a change to
  `shared` and every filter chain (Risk high, `ready.md` point 3). The owner chose the 404 alone; the second layer
  (401 when disabled) is knowingly not taken and would be a later item.
- **A `dev`/`local` profile document enabling springdoc**: a profile in a jar, refused by ARC-40 and
  `check-packaged-profiles.sh`; and it would tie the docs to the profile that also opens `/dev/token`.
- **`${SPRINGDOC_API_DOCS_ENABLED:false}` in `application.yml`**: the same behaviour with a second spelling of the
  default; Spring's environment already takes precedence over the packaged file.
- **Remove springdoc from the services**: compose and the dev cluster lose the docs the owner wants there.
- **Base `app-config` with `"false"` and the overlay replacing it**: AC3 requires base, staging and prod to set
  neither; the packaged default is the one source of "off".

## Consequences

- Outside compose, the dev overlay and a local run, the OpenAPI document and Swagger UI are not served: README
  "Infrastructure Hardening" lists it as a control, and #0-73's gap line goes.
- A service with springdoc on its class path and without the two keys does not start (`ApiDocsGuard`, backlog
  #0-360); the per-service test stays. A reviewer still flags: a `springdoc.*` key set to `true` in a tracked
  `application.yml`, either variable in `k8s/base`, staging or prod, a `springdoc` dependency in a service without the
  test, or a profile file used to turn the docs on.
- The swagger-ui DOMPurify suppression in `owasp-suppressions.xml` stays (the bundle still ships in every jar); its
  note no longer says the UI is public in every profile. (Removed on 2026-12-31, backlog #0-69: springdoc 2.10.3 brings
  a DOMPurify with those fixes. The bundle still ships.)
- Left open: the paths remain in `PUBLIC_PATHS`, so a deployment that sets the two variables serves the docs without a
  token (by design for compose and dev).
