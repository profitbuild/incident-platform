# #0-86 Integration tests load the web-slice test configuration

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
- [start] started by start-item.sh; branch `refactor/0-86-integration-tests-web-slice-config`; base `b2ebf3937b2c55b3408e17b9ef9d4d6d6d51cc7a`
NEXT: architect
- [architect] plan: AuthServiceApplication to @SpringBootApplication(scanBasePackages auth+shared, exclude UserDetailsServiceAutoConfiguration) without @ComponentScan; AuthApiTestApplication gets @TestComponent (Boot's filter does not drop a @SpringBootConfiguration); nested ApplicationScan test in AuthRepositoryIntegrationTest for AC1/AC2; @Fallback workaround and leak comments updated; ADR: 0073 (Proposed); modules: auth-service, root; rules: GEN-01, GEN-06, GEN-08, GEN-20, GEN-24, ARC-03, ARC-05, SEC-10, SEC-12, SEC-14, DOC-01, DOC-10, DOC-11
NEXT: implementer
