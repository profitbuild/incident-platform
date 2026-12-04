# #0-14 `GET /by-slack/{id}` is open to any authenticated role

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
- [start] started by start-item.sh; branch `refactor/0-14-oncall-by-slack-roles`; base `d1a0f6303b8f1159cfea13d606dc65a37606c340`
NEXT: architect
- [architect] plan: add `.requestMatchers("/api/v1/oncall/by-slack/*").hasAnyRole(SERVICE, ADMIN)` to oncall-service `SecurityConfig` after the #0-1 by-user matcher (same pattern), a `BySlackEndpoint` nested class in `OncallScheduleControllerSecurityTest` (RESPONDER/INGESTOR/no-role 403, SERVICE/ADMIN 200/204, 401) plus real-token by-slack cases in `OncallServiceTokenAuthenticationTest`, Javadoc/OpenAPI of `SecurityConfig` and `OncallScheduleController` and the test's role matrix updated, README "Infrastructure Hardening" Application bullet + #0-352 gap line; ADR: none (follows #0-1's precedent); modules: oncall-service, root; rules: SEC-10, SEC-11, SEC-14, SEC-12, ARC-10, GEN-01, GEN-08, GEN-24, DOC-01, DOC-10, DOC-11
NEXT: implementer
- [implementer r0] by-slack matcher (SERVICE, ADMIN) in oncall SecurityConfig, Javadoc/OpenAPI, BySlackEndpoint + real-token tests, README; tests: OncallScheduleControllerSecurityTest, OncallServiceTokenAuthenticationTest, OncallDenyByDefaultTest, OncallScheduleControllerTest
- [implementer rules] SEC-10, SEC-11, SEC-12, ARC-10: SecurityConfig.java by-slack matcher in the shared chain; SEC-14: findBySlackUserId uses TenantContext, no principal; GEN-01: BySlackEndpoint tests; GEN-08: handoff "Tests changed and why"; GEN-24: oncall-service only; DOC-01, DOC-10, DOC-11: README, Javadoc, OpenAPI updated
NEXT: tests
