# Handoff: 0-378

## Changed
- postmortem-service/src/test/java/com/incidentplatform/postmortem/client/GeminiClientImplTest.java: new, 10 tests (AC1-AC6). Nothing under src/main changes.

## How to verify
- `./mvnw -q test -pl postmortem-service -am -Dtest=GeminiClientImplTest` — 10 tests, 0 failures.
- `./mvnw -q verify -pl postmortem-service -am` — passed.

## Tests changed and why
- none

## Deliberately out of scope
- Retry and circuit-breaker behaviour: the client is built without a Spring proxy (Ready check (a)).
- buildRequestBody's catch stays uncovered (Ready check (b)).

## Noticed, not touched
- none

## Follow-up needed

## Disputed
