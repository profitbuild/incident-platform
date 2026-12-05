# #0-360 A new service gets springdoc off by default only if a reviewer remembers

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
- [start] started by start-item.sh; branch `refactor/0-360-springdoc-start-up-guard`; base `94316fb21f8d1321004de29c109857ab1d9f55a9`
NEXT: architect
- [architect] plan: new `shared` start-up guard `com.incidentplatform.shared.security.ApiDocsGuard` (ApplicationListener<ApplicationEnvironmentPreparedEvent>, Ordered, registered in META-INF/spring.factories after StructuredLoggingGuard): when `org.springdoc.core.configuration.SpringDocConfiguration` is present (ClassUtils.isPresent by name, the application's class loader) and `springdoc.api-docs.enabled` / `springdoc.swagger-ui.enabled` is absent or blank in the environment, throw IllegalStateException naming the missing keys, ADR-0074 and backlog #0-360 (no value quoted); ApiDocsGuardTest with an injected class-presence predicate (unit cases, env-variable spelling, real SpringApplicationBuilder fail/start, no-springdoc no-op, spring.factories registration); ADR-0074 amended (enforcement, C over A and B, decision 4 and Consequences), its README index row, `.ai/context/architecture.md` shared list, README "Infrastructure Hardening" one sentence; six services' application.yml and *ApiDocsDisabledByDefaultTest untouched; ADR: none (ADR-0074 amended by the implementer per AC4); modules: shared, root; rules: GEN-01, GEN-02, GEN-20, GEN-24, GEN-30, ARC-02, ARC-03, ARC-05, SEC-31, DOC-01, DOC-10, DOC-11
NEXT: implementer
- [implementer r0] ApiDocsGuard + ApiDocsGuardTest + docs; tests: ApiDocsGuardTest, six *ApiDocsDisabledByDefaultTest
- [implementer rules] GEN-01: ApiDocsGuardTest every branch; GEN-02: ApiDocsGuardTest asserts exception and key names; GEN-20: ApiDocsGuard Javadoc; GEN-24: six services untouched; GEN-30: ApiDocsGuardTest#environmentVariableSpellingPasses, #blankCountsAsMissing, #explicitValuesPass; ARC-02: shape of StructuredLoggingGuard; ARC-03: no service-name branch, no-op without springdoc; ARC-05: ADR-0074 amended, decisions 1-3 intact; SEC-31: ApiDocsGuardTest#valueNotQuoted; DOC-01: README, ADR index, architecture.md; DOC-10: ADR decision 4 and Consequences; DOC-11: Javadoc and spring.factories comment
NEXT: tests
