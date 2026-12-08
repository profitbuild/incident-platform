# Handoff: #0-379

Facts only.

## Changed
- notification-service/src/test/java/com/incidentplatform/notification/domain/SlackMessageTsKeyTest.java: new unit test class (5 tests) for `SlackMessageTs.Key` equals/hashCode. Nothing under src/main changed.

## How to verify
- `./mvnw -q test -pl notification-service -am -Dtest=SlackMessageTsKeyTest` — the five tests of AC1-AC5
- `./mvnw -q verify -pl notification-service -am` — the module's tests and JaCoCo

## Deliberately out of scope
- The JPA-only protected `Key()` constructor stays uncovered; `getCreatedAt` (#0-378 rest), the SlackWorkspace comment (#0-382), IncidentWebSocketController (#0-381).

## Noticed, not touched
- none

## Follow-up needed

## Disputed
