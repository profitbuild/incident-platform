# #0-361 auth-service's two dev-only test keys are copied into every test that needs them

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
- [start] started by start-item.sh; branch `refactor/0-361-auth-test-keys-annotation`; base `1eba109f98cb917a56f362cf1f9fb540d3403f0d`
NEXT: architect
- [architect] plan: composed `@AuthTestKeys` (`com.incidentplatform.auth.support`, a `@TestPropertySource` meta-annotation, both keys on its one line with `gitleaks:allow: <reason>`) replaces the 17 copies in 16 files (OpenRoute repeats the annotation under OVERRIDE, AuthRepositoryIntegrationTest's all-A pair too, no exception expected); `AuthTestKeysTest` proves the context gets both keys alongside `jwt.*` (outer + `@Nested` OVERRIDE), `AuthTestKeysOnlySourceTest` scans `src/test/java` for a literal key with a positive control; ADR: none (decided by the owner in the item, Q1-Q4; recorded in the annotation's Javadoc); modules: auth-service; rules: GEN-01, GEN-03, GEN-08, GEN-20, GEN-22, GEN-24, SEC-30, ARC-03, DOC-11, DOC-40
NEXT: implementer
