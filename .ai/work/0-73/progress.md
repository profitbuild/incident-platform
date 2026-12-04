# #0-73 Swagger UI and the OpenAPI document are public in every profile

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
- [start] started by start-item.sh; branch `refactor/0-73-springdoc-disabled-by-default`; base `555e76456e724d4fc654b3df6aa2cf68859cb213`
NEXT: architect
- [architect] plan: literal springdoc.api-docs/swagger-ui.enabled false in the six application.yml, SPRINGDOC_* true in compose (six services) and a dev-overlay app-config patch, one <Service>ApiDocsDisabledByDefaultTest per service (real chain + springdoc auto-config, 404s, keys read false, positive control), OpenApiDocumentTest sets both true, README/owasp note/Javadoc updated, shared untouched; ADR: 0074 (Proposed); modules: auth-service, ingestion-service, incident-service, notification-service, oncall-service, postmortem-service, k8s, docker, root; rules: GEN-01, GEN-06, GEN-08, GEN-22, GEN-24, SEC-10, SEC-50, ARC-03, ARC-40, K8S-03, K8S-04, K8S-05, DOC-01, DOC-10, DOC-11
NEXT: implementer
- [implementer r0] commits 705d1808..(this commit); 24 files; tests: AuthApiDocsDisabledByDefaultTest, IngestionApiDocsDisabledByDefaultTest, IncidentApiDocsDisabledByDefaultTest, NotificationApiDocsDisabledByDefaultTest, OncallApiDocsDisabledByDefaultTest, PostmortemApiDocsDisabledByDefaultTest, OpenApiDocumentTest (targeted run: 25 tests, 0 failures); kubectl render not run (not allowed here)
- [implementer rules] GEN-01: each <Service>ApiDocsDisabledByDefaultTest#bothKeysAreFalseInApplicationYml reads both keys from the application.yml property source; #apiDocsAnswer404 / #swaggerUiAnswers404 go red if the api-docs key is dropped
- [implementer rules] GEN-06: WhenEnabled#docsAreServed shows the same context serves 200 with the keys on, which is the pre-change default, so the 404 tests fail on the old application.yml
- [implementer rules] GEN-08: OpenApiDocumentTest gains two properties only, assertions unchanged; reason in handoff.md "Tests changed and why" (AC1/AC2)
- [implementer rules] GEN-22: <Service>ApiDocsDisabledByDefaultTest in com.incidentplatform.<service>.api of each service's src/test/java
- [implementer rules] GEN-24: diff limited to the plan's files (six application.yml, six new tests, OpenApiDocumentTest, OpenApiConfig Javadoc, postmortem pom comment, compose, dev overlay, base app-config comment, owasp note, README)
- [implementer rules] SEC-10: PUBLIC_PATHS and every SecurityFilterChain unchanged; no endpoint added
- [implementer rules] SEC-50: owasp-suppressions.xml DOMPurify block: comment and notes text only, suppress/until/packageUrl/cve unchanged; no dependency changed
- [implementer rules] ARC-03: keys live in each service's application.yml; shared untouched
- [implementer rules] ARC-40: no profile file or profile document added; enabled only by SPRINGDOC_* env vars (compose, dev overlay) or application-local.yml
- [implementer rules] K8S-03: dev overlay patch has the shape of the SPRING_PROFILES_ACTIVE patch (op: add on app-config /data); render and kubeconform not run here, CI validate-k8s-manifests runs them
- [implementer rules] K8S-04: k8s/overlays/dev/kustomization.yml only; base app-config gets a comment, staging/prod unchanged
- [implementer rules] K8S-05: SPRINGDOC_API_DOCS_ENABLED / SPRINGDOC_SWAGGER_UI_ENABLED bind by relaxed binding to springdoc.api-docs.enabled / springdoc.swagger-ui.enabled, the keys in application.yml; every service Deployment reads app-config via envFrom
- [implementer rules] DOC-01: README Infrastructure Hardening > Application "API docs off by default" added, #0-73 gap line removed; Step 2 optional snippet
- [implementer rules] DOC-10: README Tech Stack line, owasp note, postmortem pom comment and OpenApiConfig Javadoc no longer say public in every profile; git grep finds no other "#0-73"/"every profile" claim in README, .ai/context or .ai/rules/review
- [implementer rules] DOC-11: OpenApiDocumentTest and postmortem OpenApiConfig Javadoc describe the enabled-only behaviour
NEXT: tests
- [blocked] NEEDS_HUMAN: the verifier could not settle 4 claims (ver-dab8db8c, ver-0aa2e54e, ver-a94bdd40, ver-c2be0b1f) about the kubectl kustomize render of the dev overlay and of base, staging and prod; the owner accepts them by resuming with acceptUnverifiable
NEXT: owner
