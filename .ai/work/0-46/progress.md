# #0-46 Personal API keys can be granted scopes their owner's role does not allow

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
- [start] started by start-item.sh; branch `fix/0-46-personal-key-scope-role-check`; base `e9177d8b2e6ac8bea47db3904bdf1fb88146b5e3`
NEXT: architect
- [architect] plan: a role list per ApiKeyScope constant (alerts:ingest ADMIN/INGESTOR, teams:write ADMIN, rest ADMIN/RESPONDER) and one ApiKeyScope method used by ApiKeyService at creation (whole request 403) and by ApiKeyLookupServiceImpl at use (personal key's scopes filtered by owner's current roles, unknown names dropped), Javadoc of ApiKeyAccess/ApiKeyIntrospectionService updated, README Infrastructure Hardening; ADR: 0071 (Proposed); modules: auth-service, root; rules: SEC-14, SEC-11, SEC-31, GEN-06, GEN-01, GEN-03, GEN-24, ARC-02, ARC-05, DOC-01, DOC-10, DOC-11
NEXT: implementer
