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
- [implementer r0] 3 new test-support files, 16 classes moved to `@AuthTestKeys`; tests: AuthTestKeysTest, AuthTestKeysOnlySourceTest, whole auth-service module PASS
- [implementer rules] GEN-01: AuthTestKeysOnlySourceTest#detectorFlagsALiteralAndIgnoresAPlaceholder | GEN-03: AuthTestKeysOnlySourceTest (directory assert, 60-file bound), AuthTestKeysTest (property values) | GEN-08: only key lines moved | GEN-20: AuthTestKeys Javadoc | GEN-22: names in auth.support | GEN-24: key lines, annotation, import only | SEC-30: one literal line with its allow marker and reason in AuthTestKeys.java | ARC-03: under auth-service/src/test | DOC-11: OpenRoute and AuthRepositoryIntegrationTest comments replaced | DOC-40: one comment at OpenRoute and one at AuthRepositoryIntegrationTest
NEXT: tests
- [blocked] NEEDS_HUMAN: the verifier could not settle 2 claims (ver-e9fab8e2, ver-4d6982f5); the owner accepts them by resuming with acceptUnverifiable
NEXT: owner
