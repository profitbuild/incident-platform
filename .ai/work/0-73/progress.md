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
