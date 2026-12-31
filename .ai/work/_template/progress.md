# <item id> <item title>

Append-only. One line per step: `- [<stage> r<round>] <result>` — never rewrite an earlier line. It says
what was true when each line was written: a resumed run starts at the test gate, whatever the last `NEXT:` says.

- [picker] picked; branch `<prefix>/<item-id>-<slug>`; base `<sha>`
- [architect] plan: <one line>; approach: <decided | none | decided, against it: <what speaks against it>>; ADR: <none | NNNN (Proposed)>; modules: <list>; rules: <ids>
- [implementer r0] commits <sha>..<sha>; <n> files; tests: <classes>
- [tests r0] PASS | FAIL (exit <code>, log `.ai/runs/<item>/tests-r0.log`)
- [review r1] general APPROVE · architecture APPROVE · security CHANGES_REQUESTED (sec-7f3a) · …
- [implementer r1] fixed sec-7f3a in <sha>
- [acceptance] ACCEPT | REJECT (AC2 missing evidence) | NEEDS_HUMAN (<reason>)
NEXT: <stage>
